# Stage 1: Build
FROM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS builder
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY *.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/geoip-updater .

# Stage 2: Runtime
FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY --from=builder /app/geoip-updater .

# Default config and data directories
RUN mkdir -p /config /data
VOLUME ["/config", "/data"]

ENTRYPOINT ["/app/geoip-updater"]
