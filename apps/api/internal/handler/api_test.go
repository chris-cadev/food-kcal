package handler

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"path/filepath"
	"testing"

	"food-kcal-api/internal/model"
	"food-kcal-api/internal/store"
)

func testAPI(t *testing.T) *API {
	t.Helper()
	st, err := store.Open(filepath.Join(t.TempDir(), "test.db"))
	if err != nil {
		t.Fatalf("open store: %v", err)
	}
	t.Cleanup(func() { st.Close() })
	return &API{Store: st, Enricher: StubEnricher{}}
}

func postBatch(t *testing.T, api *API, body string) *httptest.ResponseRecorder {
	t.Helper()
	mux := http.NewServeMux()
	api.Routes(mux)
	req := httptest.NewRequest("POST", "/v1/logs/batch", bytes.NewBufferString(body))
	rec := httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	return rec
}

func TestBatchResendDoesNotDuplicate(t *testing.T) {
	api := testAPI(t)
	body := `{"deviceId":"dev-1","logs":[
		{"clientId":"c1","name":"huevo","kind":"food","kcal":640,"createdAt":"2024-05-01T10:00:00Z"},
		{"clientId":"c2","name":"agua 250ml","kind":"water","createdAt":"2024-05-01T11:00:00Z"}
	]}`
	first := postBatch(t, api, body)
	if first.Code != http.StatusOK {
		t.Fatalf("first batch: got %d, want 200", first.Code)
	}
	var res1 model.BatchResponse
	if err := json.Unmarshal(first.Body.Bytes(), &res1); err != nil {
		t.Fatalf("decode first: %v", err)
	}
	if len(res1.Results) != 2 {
		t.Fatalf("first batch results: got %d, want 2", len(res1.Results))
	}

	second := postBatch(t, api, body)
	if second.Code != http.StatusOK {
		t.Fatalf("resend: got %d, want 200", second.Code)
	}
	var res2 model.BatchResponse
	if err := json.Unmarshal(second.Body.Bytes(), &res2); err != nil {
		t.Fatalf("decode resend: %v", err)
	}
	for i := range res1.Results {
		if res1.Results[i] != res2.Results[i] {
			t.Fatalf("resend changed ids: %+v vs %+v", res1.Results, res2.Results)
		}
	}
}

func TestBatchInvalidPersistsNothing(t *testing.T) {
	api := testAPI(t)
	rec := postBatch(t, api, `{"deviceId":"","logs":[{"clientId":"","name":"x"}]}`)
	if rec.Code != http.StatusBadRequest {
		t.Fatalf("missing deviceId: got %d, want 400", rec.Code)
	}

	rec = postBatch(t, api, `{"deviceId":"dev-1","logs":[{"clientId":"","name":"x"}]}`)
	if rec.Code != http.StatusBadRequest {
		t.Fatalf("empty clientId: got %d, want 400", rec.Code)
	}

	mux := http.NewServeMux()
	api.Routes(mux)
	req := httptest.NewRequest("GET", "/v1/logs?deviceId=dev-1", nil)
	get := httptest.NewRecorder()
	mux.ServeHTTP(get, req)
	var logs []model.Log
	if err := json.Unmarshal(get.Body.Bytes(), &logs); err != nil {
		t.Fatalf("decode since: %v", err)
	}
	if len(logs) != 0 {
		t.Fatalf("invalid batch persisted %d rows, want 0", len(logs))
	}
}

func TestSinceFiltersByUpdatedAt(t *testing.T) {
	api := testAPI(t)
	rec := postBatch(t, api, `{"deviceId":"dev-9","logs":[
		{"clientId":"k1","name":"a","kind":"food","createdAt":"2024-01-01T00:00:00Z"}
	]}`)
	if rec.Code != http.StatusOK {
		t.Fatalf("batch: got %d", rec.Code)
	}
	mux := http.NewServeMux()
	api.Routes(mux)

	get := func(since string) []model.Log {
		req := httptest.NewRequest("GET", "/v1/logs?deviceId=dev-9&since="+since, nil)
		rec := httptest.NewRecorder()
		mux.ServeHTTP(rec, req)
		if rec.Code != http.StatusOK {
			t.Fatalf("since %q: got %d", since, rec.Code)
		}
		var logs []model.Log
		if err := json.Unmarshal(rec.Body.Bytes(), &logs); err != nil {
			t.Fatalf("decode: %v", err)
		}
		return logs
	}
	if n := len(get("2020-01-01T00:00:00Z")); n != 1 {
		t.Fatalf("old since: got %d rows, want 1", n)
	}
	if n := len(get("2999-01-01T00:00:00Z")); n != 0 {
		t.Fatalf("future since: got %d rows, want 0", n)
	}
}

func TestEnrichStubReturnsMacros(t *testing.T) {
	api := testAPI(t)
	if rec := postBatch(t, api, `{"deviceId":"dev-2","logs":[
		{"clientId":"e1","name":"huevo","kind":"food","createdAt":"2024-05-01T10:00:00Z"}
	]}`); rec.Code != http.StatusOK {
		t.Fatalf("batch: got %d", rec.Code)
	}
	mux := http.NewServeMux()
	api.Routes(mux)
	req := httptest.NewRequest("POST", "/v1/enrich",
		bytes.NewBufferString(`{"deviceId":"dev-2","clientId":"e1"}`))
	rec := httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("enrich: got %d, want 200", rec.Code)
	}
	var res model.EnrichResponse
	if err := json.Unmarshal(rec.Body.Bytes(), &res); err != nil {
		t.Fatalf("decode enrich: %v", err)
	}
	if res.Kcal != 350 || res.ServerID == "" {
		t.Fatalf("unexpected enrich answer: %+v", res)
	}
}

func TestHealthz(t *testing.T) {
	api := testAPI(t)
	mux := http.NewServeMux()
	api.Routes(mux)
	req := httptest.NewRequest("GET", "/healthz", nil)
	rec := httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Fatalf("healthz: got %d, want 200", rec.Code)
	}
}
