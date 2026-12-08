// Package store persists sync logs in hardened SQLite: WAL mode,
// bounded busy timeout, single writer, idempotent upserts keyed by
// (device_id, client_id). Postgres is out of scope for v0.x.
package store

import (
	"context"
	"crypto/rand"
	"database/sql"
	"encoding/hex"
	"fmt"
	"path/filepath"
	"time"

	_ "modernc.org/sqlite"

	"food-kcal-api/internal/model"
)

// Store is a hardened SQLite queue database.
type Store struct {
	db *sql.DB
}

// Open creates the parent directory, applies the hardening pragmas and
// migrates the schema. One Store owns the single writer.
func Open(path string) (*Store, error) {
	if dir := filepath.Dir(path); dir != "" {
		// MkdirAll on "." is a no-op; keep the call unconditional.
		if err := mkdirAll(dir); err != nil {
			return nil, err
		}
	}
	db, err := sql.Open("sqlite", path)
	if err != nil {
		return nil, fmt.Errorf("open sqlite: %w", err)
	}
	db.SetMaxOpenConns(1)
	db.SetMaxIdleConns(1)
	db.SetConnMaxLifetime(time.Hour)

	pragmas := []string{
		"PRAGMA journal_mode=WAL;",
		"PRAGMA synchronous=NORMAL;",
		"PRAGMA busy_timeout=5000;",
		"PRAGMA foreign_keys=ON;",
	}
	for _, p := range pragmas {
		if _, err := db.Exec(p); err != nil {
			db.Close()
			return nil, fmt.Errorf("pragma %q: %w", p, err)
		}
	}
	s := &Store{db: db}
	if err := s.migrate(); err != nil {
		db.Close()
		return nil, err
	}
	return s, nil
}

// Close releases the database.
func (s *Store) Close() error { return s.db.Close() }

// Ping verifies the database answers (used by /healthz).
func (s *Store) Ping(ctx context.Context) error {
	ctx, cancel := context.WithTimeout(ctx, 2*time.Second)
	defer cancel()
	return s.db.PingContext(ctx)
}

func (s *Store) migrate() error {
	_, err := s.db.Exec(`CREATE TABLE IF NOT EXISTS logs (
		device_id TEXT NOT NULL,
		client_id TEXT NOT NULL,
		server_id TEXT NOT NULL,
		name TEXT NOT NULL DEFAULT '',
		kind TEXT NOT NULL DEFAULT '',
		status TEXT NOT NULL DEFAULT 'pending',
		kcal INTEGER,
		carbs INTEGER,
		fat INTEGER,
		protein INTEGER,
		created_at TEXT NOT NULL DEFAULT '',
		updated_at TEXT NOT NULL DEFAULT '',
		PRIMARY KEY (device_id, client_id)
	);`)
	if err != nil {
		return fmt.Errorf("migrate logs: %w", err)
	}
	_, err = s.db.Exec(`CREATE INDEX IF NOT EXISTS idx_logs_device_updated
		ON logs (device_id, updated_at);`)
	if err != nil {
		return fmt.Errorf("migrate index: %w", err)
	}
	return nil
}

// UpsertBatch inserts a batch atomically: validate-then-write inside one
// transaction, so an invalid batch persists nothing. Re-sends return the
// already assigned server ids without inserting duplicates.
func (s *Store) UpsertBatch(ctx context.Context, deviceID string, entries []model.BatchEntry) ([]model.BatchResult, error) {
	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()

	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return nil, fmt.Errorf("begin: %w", err)
	}
	defer tx.Rollback()

	now := time.Now().UTC().Format(time.RFC3339Nano)
	results := make([]model.BatchResult, 0, len(entries))
	for _, e := range entries {
		var serverID string
		err := tx.QueryRowContext(ctx,
			`SELECT server_id FROM logs WHERE device_id = ? AND client_id = ?`,
			deviceID, e.ClientID,
		).Scan(&serverID)
		switch {
		case err == nil:
			// Already stored: idempotent echo.
		case err == sql.ErrNoRows:
			serverID = newServerID()
			if _, err := tx.ExecContext(ctx, `
				INSERT INTO logs (device_id, client_id, server_id, name, kind,
					status, kcal, carbs, fat, protein, created_at, updated_at)
				VALUES (?, ?, ?, ?, ?, 'pending', ?, ?, ?, ?, ?, ?)`,
				deviceID, e.ClientID, serverID,
				e.Name, e.Kind,
				e.Kcal, e.Carbs, e.Fat, e.Protein,
				e.CreatedAt, now,
			); err != nil {
				return nil, fmt.Errorf("insert %q: %w", e.ClientID, err)
			}
		default:
			return nil, fmt.Errorf("lookup %q: %w", e.ClientID, err)
		}
		results = append(results, model.BatchResult{ClientID: e.ClientID, ServerID: serverID})
	}
	if err := tx.Commit(); err != nil {
		return nil, fmt.Errorf("commit: %w", err)
	}
	return results, nil
}

// Since returns logs for a device updated after `since` (UTC RFC3339),
// ordered by updated_at for incremental sync.
func (s *Store) Since(ctx context.Context, deviceID, since string) ([]model.Log, error) {
	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()

	rows, err := s.db.QueryContext(ctx, `
		SELECT device_id, client_id, server_id, name, kind, status,
			kcal, carbs, fat, protein, created_at, updated_at
		FROM logs WHERE device_id = ? AND updated_at > ?
		ORDER BY updated_at ASC LIMIT 1000`,
		deviceID, since,
	)
	if err != nil {
		return nil, fmt.Errorf("since: %w", err)
	}
	defer rows.Close()

	var out []model.Log
	for rows.Next() {
		var l model.Log
		if err := rows.Scan(
			&l.DeviceID, &l.ClientID, &l.ServerID, &l.Name, &l.Kind,
			&l.Status, &l.Kcal, &l.Carbs, &l.Fat, &l.Protein,
			&l.CreatedAt, &l.UpdatedAt,
		); err != nil {
			return nil, fmt.Errorf("scan: %w", err)
		}
		out = append(out, l)
	}
	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("rows: %w", err)
	}
	return out, nil
}

// Enrich marks one log enriched with macros and bumps updated_at so
// incremental readers pick the change up.
func (s *Store) Enrich(ctx context.Context, deviceID, clientID string, kcal, carbs, fat, protein int) (model.EnrichResponse, error) {
	ctx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()

	now := time.Now().UTC().Format(time.RFC3339Nano)
	res, err := s.db.ExecContext(ctx, `
		UPDATE logs SET status = 'enriched', kcal = ?, carbs = ?,
			fat = ?, protein = ?, updated_at = ?
		WHERE device_id = ? AND client_id = ?`,
		kcal, carbs, fat, protein, now, deviceID, clientID,
	)
	if err != nil {
		return model.EnrichResponse{}, fmt.Errorf("enrich: %w", err)
	}
	n, err := res.RowsAffected()
	if err != nil {
		return model.EnrichResponse{}, fmt.Errorf("enrich rows: %w", err)
	}
	if n == 0 {
		return model.EnrichResponse{}, sql.ErrNoRows
	}
	var serverID string
	if err := s.db.QueryRowContext(ctx,
		`SELECT server_id FROM logs WHERE device_id = ? AND client_id = ?`,
		deviceID, clientID,
	).Scan(&serverID); err != nil {
		return model.EnrichResponse{}, fmt.Errorf("enrich lookup: %w", err)
	}
	return model.EnrichResponse{
		ClientID: clientID, ServerID: serverID,
		Kcal: kcal, Carbs: carbs, Fat: fat, Protein: protein,
	}, nil
}

// Snapshot copies a consistent image of the database to dir with VACUUM
// INTO (online-safe). Callers schedule it; a backup without a tested
// restore does not exist.
func (s *Store) Snapshot(ctx context.Context, dir, name string) (string, error) {
	ctx, cancel := context.WithTimeout(ctx, 30*time.Second)
	defer cancel()

	if err := mkdirAll(dir); err != nil {
		return "", err
	}
	dst := filepath.Join(dir, name)
	if _, err := s.db.ExecContext(ctx, `VACUUM INTO '`+escapeLiteral(dst)+`'`); err != nil {
		return "", fmt.Errorf("snapshot: %w", err)
	}
	return dst, nil
}

func newServerID() string {
	var b [16]byte
	if _, err := rand.Read(b[:]); err != nil {
		return fmt.Sprintf("srv-%d", time.Now().UTC().UnixNano())
	}
	return "srv-" + hex.EncodeToString(b[:])
}

func escapeLiteral(s string) string {
	out := make([]byte, 0, len(s)+2)
	for i := 0; i < len(s); i++ {
		if s[i] == '\'' {
			out = append(out, '\'', '\'')
		} else {
			out = append(out, s[i])
		}
	}
	return string(out)
}
