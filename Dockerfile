FROM golang:1.22 AS builder

WORKDIR /build

# Optimize build layer structure: copy dependency files first for better caching
COPY app/go.mod ./
RUN go mod download

# Copy source code and build
COPY app/*.go ./
RUN go build -o server .

FROM alpine:latest

# Install CA certificates for HTTPS connections
RUN apk --no-cache add ca-certificates

# Create non-root user for security
RUN addgroup -g 1000 appuser && \
    adduser -D -u 1000 -G appuser appuser

# Copy binary from builder stage
COPY --from=builder /build/server /bin/server

# Change ownership to non-root user
RUN chown appuser:appuser /bin/server

# Switch to non-root user
USER appuser

# Expose correct port (server runs on 8080, not 80)
EXPOSE 8080

ENTRYPOINT ["/bin/server"]
