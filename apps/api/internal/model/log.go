// Package model holds the shared sync contract. Field names mirror
// DayEntry on mobile (Dart) and web (TypeScript): any shape change MUST
// land on all three sides together.
package model

// Log is one synced food log row.
type Log struct {
	ClientID  string `json:"clientId"`
	DeviceID  string `json:"deviceId"`
	ServerID  string `json:"serverId"`
	Name      string `json:"name"`
	Kind      string `json:"kind"`
	Status    string `json:"status"`
	Kcal      *int   `json:"kcal"`
	Carbs     *int   `json:"carbs"`
	Fat       *int   `json:"fat"`
	Protein   *int   `json:"protein"`
	CreatedAt string `json:"createdAt"`
	UpdatedAt string `json:"updatedAt"`
}

// BatchEntry is one log inside an ingest batch. The client generates
// ClientID once (stable per installation) so re-sends are idempotent.
type BatchEntry struct {
	ClientID  string `json:"clientId"`
	Name      string `json:"name"`
	Kind      string `json:"kind"`
	Kcal      *int   `json:"kcal"`
	Carbs     *int   `json:"carbs"`
	Fat       *int   `json:"fat"`
	Protein   *int   `json:"protein"`
	CreatedAt string `json:"createdAt"`
}

// BatchRequest is POST /v1/logs/batch.
type BatchRequest struct {
	DeviceID string       `json:"deviceId"`
	Logs     []BatchEntry `json:"logs"`
}

// BatchResult echoes the server id for one batch entry.
type BatchResult struct {
	ClientID string `json:"clientId"`
	ServerID string `json:"serverId"`
}

// BatchResponse is the answer to POST /v1/logs/batch.
type BatchResponse struct {
	Results []BatchResult `json:"results"`
}

// FieldError details one invalid batch entry (400 answers).
type FieldError struct {
	ClientID string `json:"clientId"`
	Reason   string `json:"reason"`
}

// EnrichRequest is POST /v1/enrich.
type EnrichRequest struct {
	DeviceID string `json:"deviceId"`
	ClientID string `json:"clientId"`
}

// EnrichResponse carries kcal/macros for one log.
type EnrichResponse struct {
	ClientID string `json:"clientId"`
	ServerID string `json:"serverId"`
	Kcal     int    `json:"kcal"`
	Carbs    int    `json:"carbs"`
	Fat      int    `json:"fat"`
	Protein  int    `json:"protein"`
}
