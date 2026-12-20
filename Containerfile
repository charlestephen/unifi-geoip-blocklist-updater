# Stage 1: Build
FROM golang:1.27-alpine AS builder
WORKDIR /src
COPY go.mod ./
RUN go mod download
COPY *.go ./
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/geoip-updater .

# Stage 2: Runtime
FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
RUN apk add --no-cache ca-certificates tzdata
WORKDIR /app
COPY --from=builder /app/geoip-updater .

# Default config and data directories
RUN mkdir -p /config /data
VOLUME ["/config", "/data"]

ENTRYPOINT ["/app/geoip-updater"]
