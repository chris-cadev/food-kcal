package store

import (
	"context"
	"os"
	"path/filepath"
	"testing"

	"food-kcal-api/internal/model"
)

func TestSnapshotProducesRestorableFile(t *testing.T) {
	dir := t.TempDir()
	st, err := Open(filepath.Join(dir, "live.db"))
	if err != nil {
		t.Fatalf("open: %v", err)
	}
	defer st.Close()

	ctx := context.Background()
	if _, err := st.UpsertBatch(ctx, "dev-1", []model.BatchEntry{
		{ClientID: "c1", Name: "huevo", Kind: "food", CreatedAt: "2024-05-01T10:00:00Z"},
	}); err != nil {
		t.Fatalf("batch: %v", err)
	}

	dst, err := st.Snapshot(ctx, filepath.Join(dir, "backups"), "snap.db")
	if err != nil {
		t.Fatalf("snapshot: %v", err)
	}
	info, err := os.Stat(dst)
	if err != nil {
		t.Fatalf("stat snapshot: %v", err)
	}
	if info.Size() == 0 {
		t.Fatal("snapshot is empty")
	}

	// The snapshot reopens as a working database with the same row.
	restored, err := Open(dst)
	if err != nil {
		t.Fatalf("reopen snapshot: %v", err)
	}
	defer restored.Close()
	logs, err := restored.Since(ctx, "dev-1", "2020-01-01T00:00:00Z")
	if err != nil {
		t.Fatalf("since on snapshot: %v", err)
	}
	if len(logs) != 1 || logs[0].ClientID != "c1" {
		t.Fatalf("snapshot lost rows: %+v", logs)
	}
}
