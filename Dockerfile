# ====================
# Stage 1: Builder
# ====================
FROM golang:1.24 AS builder

# Set working directory
WORKDIR /app

# Cache dependencies
COPY go.mod go.sum ./
RUN go mod download

# Copy seluruh source code
COPY . .

# Build binary statis
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o main ./cmd/main.go

# ====================
# Stage 2: Runtime
# ====================
FROM debian:12-slim

# Install dependencies (CA certificates, bash, coreutils)
RUN apt-get update && apt-get install -y \
    ca-certificates \
    bash \
    coreutils \
    && rm -rf /var/lib/apt/lists/*

# Set working dir
WORKDIR /app

# Copy binary dari builder stage
COPY --from=builder /app/main .

# Jalankan binary
CMD ["./main"]
