# syntax=docker/dockerfile:1

# Build stage: runs on the build host's platform and cross-compiles for the target.
FROM --platform=$BUILDPLATFORM golang:1.24.3-alpine3.21 AS builder
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY *.go ./
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH GOARM=${TARGETVARIANT#v} \
    go build -o /app/ruuvi-gateway-prometheus

# Test stage (docker build --target test .)
FROM builder AS test
COPY testdata ./testdata
RUN go test -v ./...

# Runtime image
FROM scratch
COPY --from=builder /app/ruuvi-gateway-prometheus /ruuvi-gateway-prometheus
ENTRYPOINT ["/ruuvi-gateway-prometheus"]
EXPOSE 9090
LABEL org.opencontainers.image.source=https://github.com/jkjuopperi/ruuvi-gateway-prometheus
LABEL org.opencontainers.image.description="Ruuvi Gateway Prometheus Exporter"
LABEL org.opencontainers.image.licenses=BSD-2-Clause
