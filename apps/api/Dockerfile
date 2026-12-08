# Build stage: single static binary, no cgo (modernc.org/sqlite is pure Go).
FROM golang:1.24-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /out/api ./cmd/api

# Run stage: distroless, non-root, no shell.
FROM gcr.io/distroless/static-debian12:nonroot
WORKDIR /srv
COPY --from=build /out/api /srv/api
# Data and backups live on mounted volumes, never inside the image.
VOLUME ["/srv/data"]
EXPOSE 8080
ENV API_ADDR=:8080
# The image ships no DATABASE_URL default: the deploy environment injects it.
ENTRYPOINT ["/srv/api"]
