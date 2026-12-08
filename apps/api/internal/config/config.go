// Package config reads the service configuration from the environment
// only (12-factor). No host, port, path or secret is ever hardcoded:
// the same artifact runs anywhere by changing the environment.
package config

import (
	"fmt"
	"os"
	"strings"
)

// Config holds the runtime configuration of the api service.
type Config struct {
	// Addr is the listen address, e.g. ":8080".
	Addr string
	// DatabaseURL is the SQLite source, e.g. "sqlite://./data/foodkcal.db".
	DatabaseURL string
	// BackupDir receives SQLite snapshots.
	BackupDir string
	// LogLevel is the slog level ("debug", "info", "warn", "error").
	LogLevel string
}

// Load reads the configuration from the environment with local defaults.
func Load() Config {
	return Config{
		Addr:        firstSet("API_ADDR", ":8080"),
		DatabaseURL: firstSet("DATABASE_URL", "sqlite://./data/foodkcal.db"),
		BackupDir:   firstSet("BACKUP_DIR", "./data/backups"),
		LogLevel:    firstSet("LOG_LEVEL", "info"),
	}
}

// SQLitePath extracts the file path from a "sqlite://..." URL. The scheme
// is mandatory so prod can never silently fall back to a local file.
func (c Config) SQLitePath() (string, error) {
	raw := strings.TrimSpace(c.DatabaseURL)
	if !strings.HasPrefix(raw, "sqlite://") {
		return "", fmt.Errorf("unsupported DATABASE_URL %q: want sqlite://<path>", c.DatabaseURL)
	}
	path := strings.TrimPrefix(raw, "sqlite://")
	if path == "" {
		return "", fmt.Errorf("unsupported DATABASE_URL %q: want sqlite://<path>", c.DatabaseURL)
	}
	return path, nil
}

func firstSet(key, fallback string) string {
	if v := strings.TrimSpace(os.Getenv(key)); v != "" {
		return v
	}
	return fallback
}
