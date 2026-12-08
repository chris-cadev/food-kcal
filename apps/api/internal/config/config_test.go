package config

import (
	"testing"
)

func TestSQLitePathAcceptsFileURLs(t *testing.T) {
	c := Config{DatabaseURL: "sqlite://./data/foodkcal.db"}
	path, err := c.SQLitePath()
	if err != nil {
		t.Fatalf("SQLitePath: %v", err)
	}
	if path != "./data/foodkcal.db" {
		t.Fatalf("SQLitePath = %q, want ./data/foodkcal.db", path)
	}
}

func TestSQLitePathRejectsNonSQLite(t *testing.T) {
	for _, raw := range []string{"", "postgres://db:5432/x", "labserv002:8080"} {
		c := Config{DatabaseURL: raw}
		if _, err := c.SQLitePath(); err == nil {
			t.Fatalf("SQLitePath(%q) accepted, want error", raw)
		}
	}
}

func TestLoadDefaultsAreLocal(t *testing.T) {
	c := Load()
	if c.Addr == "" || c.DatabaseURL == "" || c.BackupDir == "" {
		t.Fatalf("Load left empty fields: %+v", c)
	}
}
