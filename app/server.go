package main

import (
	"fmt"
	"log"
	"net/http"
	"sync"
	"time"

	"github.com/prometheus/client_golang/prometheus"
	"github.com/prometheus/client_golang/prometheus/promauto"
	"github.com/prometheus/client_golang/prometheus/promhttp"
)

var counter int
var lock sync.Mutex

// Prometheus metrics
var (
	httpRequestsTotal = promauto.NewCounterVec(
		prometheus.CounterOpts{
			Name: "http_requests_total",
			Help: "Total number of HTTP requests",
		},
		[]string{"method", "endpoint", "status"},
	)

	httpRequestDuration = promauto.NewHistogramVec(
		prometheus.HistogramOpts{
			Name:    "http_request_duration_seconds",
			Help:    "HTTP request duration in seconds",
			Buckets: prometheus.DefBuckets,
		},
		[]string{"method", "endpoint"},
	)

	httpRequestsInFlight = promauto.NewGauge(
		prometheus.GaugeOpts{
			Name: "http_requests_in_flight",
			Help: "Number of HTTP requests currently being processed",
		},
	)

	requestCounter = promauto.NewGauge(
		prometheus.GaugeOpts{
			Name: "app_request_counter",
			Help: "Application request counter value",
		},
	)
)

func handler(w http.ResponseWriter, r *http.Request) {
	start := time.Now()
	httpRequestsInFlight.Inc()
	defer httpRequestsInFlight.Dec()

	lock.Lock()
	counter++
	currentCounter := counter
	lock.Unlock()

	// Update Prometheus counter metric
	requestCounter.Set(float64(currentCounter))

	// Removed artificial 2-second sleep to fix latency issues
	// Removed memory leak: leak slice that was growing indefinitely

	log.Printf("Request from %s: counter=%d", r.RemoteAddr, currentCounter)

	statusCode := http.StatusOK
	fmt.Fprintf(w, "counter=%d", currentCounter)

	duration := time.Since(start).Seconds()
	log.Printf("Request completed in %v", duration)

	// Record metrics
	httpRequestsTotal.WithLabelValues(r.Method, r.URL.Path, fmt.Sprintf("%d", statusCode)).Inc()
	httpRequestDuration.WithLabelValues(r.Method, r.URL.Path).Observe(duration)
}

func health(w http.ResponseWriter, r *http.Request) {
	// Fixed: Health endpoint now always returns 200 OK
	// Previously it randomly failed based on Unix timestamp being even/odd
	log.Printf("Health check from %s", r.RemoteAddr)

	start := time.Now()
	statusCode := http.StatusOK
	w.WriteHeader(statusCode)
	w.Write([]byte("ok"))

	duration := time.Since(start).Seconds()
	httpRequestsTotal.WithLabelValues(r.Method, r.URL.Path, fmt.Sprintf("%d", statusCode)).Inc()
	httpRequestDuration.WithLabelValues(r.Method, r.URL.Path).Observe(duration)
}

func main() {
	http.HandleFunc("/", handler)
	http.HandleFunc("/healthz", health)
	http.Handle("/metrics", promhttp.Handler())

	log.Println("Starting server on :8080")
	log.Println("Prometheus metrics available at /metrics")
	if err := http.ListenAndServe(":8080", nil); err != nil {
		log.Fatalf("Server failed to start: %v", err)
	}
}

