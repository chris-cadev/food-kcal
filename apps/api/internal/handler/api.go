// Package handler exposes the sync HTTP surface: health, batch ingest,
// incremental reads and the enrich stub. No panics on bad input: every
// failure is a JSON error with a status code.
package handler

import (
	"database/sql"
	"encoding/json"
	"errors"
	"net/http"
	"strings"
	"time"

	"food-kcal-api/internal/model"
	"food-kcal-api/internal/store"
)

const maxBodyBytes = 1 << 20 // 1 MiB per request: batches stay bounded.

// Enricher computes kcal/macros for a log. StubEnricher answers fixed
// sample macros in v0.x; the real LLM implementation replaces it behind
// this same interface (never a client-side key).
type Enricher interface {
	Enrich(deviceID, clientID, name string) (kcal, carbs, fat, protein int)
}

// StubEnricher is the v0.x enrich hook placeholder.
type StubEnricher struct{}

func (StubEnricher) Enrich(_, _, _ string) (int, int, int, int) {
	return 350, 30, 12, 25
}

// API wires the store to HTTP routes.
type API struct {
	Store    *store.Store
	Enricher Enricher
}

// Routes registers every endpoint on mux.
func (a *API) Routes(mux *http.ServeMux) {
	mux.HandleFunc("GET /healthz", a.healthz)
	mux.HandleFunc("POST /v1/logs/batch", a.batch)
	mux.HandleFunc("GET /v1/logs", a.since)
	mux.HandleFunc("POST /v1/enrich", a.enrich)
}

func (a *API) healthz(w http.ResponseWriter, r *http.Request) {
	if err := a.Store.Ping(r.Context()); err != nil {
		writeError(w, http.StatusServiceUnavailable, "db unavailable")
		return
	}
	writeJSON(w, http.StatusOK, map[string]string{"status": "ok"})
}

func (a *API) batch(w http.ResponseWriter, r *http.Request) {
	var req model.BatchRequest
	if !decode(w, r, &req) {
		return
	}
	if strings.TrimSpace(req.DeviceID) == "" {
		writeError(w, http.StatusBadRequest, "deviceId is required")
		return
	}
	if len(req.Logs) == 0 {
		writeError(w, http.StatusBadRequest, "logs must not be empty")
		return
	}
	var invalid []model.FieldError
	for _, e := range req.Logs {
		if strings.TrimSpace(e.ClientID) == "" {
			invalid = append(invalid, model.FieldError{
				ClientID: e.ClientID, Reason: "clientId is required",
			})
		}
	}
	if len(invalid) > 0 {
		writeJSON(w, http.StatusBadRequest, map[string]any{"errors": invalid})
		return
	}
	results, err := a.Store.UpsertBatch(r.Context(), req.DeviceID, req.Logs)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "batch failed")
		return
	}
	writeJSON(w, http.StatusOK, model.BatchResponse{Results: results})
}

func (a *API) since(w http.ResponseWriter, r *http.Request) {
	deviceID := strings.TrimSpace(r.URL.Query().Get("deviceId"))
	since := strings.TrimSpace(r.URL.Query().Get("since"))
	if deviceID == "" {
		writeError(w, http.StatusBadRequest, "deviceId is required")
		return
	}
	if since != "" {
		if _, err := time.Parse(time.RFC3339, since); err != nil {
			writeError(w, http.StatusBadRequest, "since must be RFC3339")
			return
		}
	}
	logs, err := a.Store.Since(r.Context(), deviceID, since)
	if err != nil {
		writeError(w, http.StatusInternalServerError, "read failed")
		return
	}
	if logs == nil {
		logs = []model.Log{}
	}
	writeJSON(w, http.StatusOK, logs)
}

func (a *API) enrich(w http.ResponseWriter, r *http.Request) {
	var req model.EnrichRequest
	if !decode(w, r, &req) {
		return
	}
	if strings.TrimSpace(req.DeviceID) == "" ||
		strings.TrimSpace(req.ClientID) == "" {
		writeError(w, http.StatusBadRequest, "deviceId and clientId are required")
		return
	}
	kcal, carbs, fat, protein := a.Enricher.Enrich(req.DeviceID, req.ClientID, "")
	res, err := a.Store.Enrich(r.Context(), req.DeviceID, req.ClientID,
		kcal, carbs, fat, protein)
	if errors.Is(err, sql.ErrNoRows) {
		writeError(w, http.StatusNotFound, "log not found")
		return
	}
	if err != nil {
		writeError(w, http.StatusInternalServerError, "enrich failed")
		return
	}
	writeJSON(w, http.StatusOK, res)
}

func decode(w http.ResponseWriter, r *http.Request, v any) bool {
	r.Body = http.MaxBytesReader(w, r.Body, maxBodyBytes)
	defer r.Body.Close()
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()
	if err := dec.Decode(v); err != nil {
		writeError(w, http.StatusBadRequest, "invalid JSON body")
		return false
	}
	return true
}

func writeJSON(w http.ResponseWriter, code int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(code)
	_ = json.NewEncoder(w).Encode(v)
}

func writeError(w http.ResponseWriter, code int, msg string) {
	writeJSON(w, code, map[string]string{"error": msg})
}
