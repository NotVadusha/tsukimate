// Command api is the Tsukimate backend. Today (spike T1) it only proves APNs push from Railway:
// GET /healthz and POST /spike/push. The real routes (mvp-spec §6) come with T2+.
package main

import (
	"context"
	"crypto/subtle"
	"encoding/base64"
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"

	"github.com/NotVadusha/tsukimate/backend/internal/apns"
)

type sender interface {
	Send(ctx context.Context, p apns.Push) error
}

// spikePush sends one test push. Disabled (404) unless SPIKE_SECRET is set; the caller must send it in X-Spike-Secret.
// shortcut: spike-only route, delete it when T7 sends real follow-ups.
func spikePush(secret string, push sender) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		if secret == "" || subtle.ConstantTimeCompare([]byte(r.Header.Get("X-Spike-Secret")), []byte(secret)) != 1 {
			http.NotFound(w, r)
			return
		}
		var in struct {
			Token string `json:"token"`
			Env   string `json:"env"`
		}
		dec := json.NewDecoder(http.MaxBytesReader(w, r.Body, 2048))
		dec.DisallowUnknownFields()
		if err := dec.Decode(&in); err != nil || in.Token == "" || (in.Env != "sandbox" && in.Env != "production") {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "bad_request", "message": `send {"token": "<hex>", "env": "sandbox|production"}`})
			return
		}
		if push == nil {
			writeJSON(w, http.StatusServiceUnavailable, map[string]string{"error": "apns_not_configured"})
			return
		}
		err := push.Send(r.Context(), apns.Push{
			Token: in.Token, Env: in.Env, Title: "Yuki", Body: "Yuki sent you a message",
			Data: map[string]string{"message_id": "spike"}, CollapseID: "spike",
		})
		var apnsErr *apns.Error
		switch {
		case err == nil:
			writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
		case errors.As(err, &apnsErr):
			writeJSON(w, http.StatusBadGateway, map[string]any{"error": "apns_rejected", "status": apnsErr.Status, "reason": apnsErr.Reason})
		default:
			slog.Error("spike push", "err", err)
			writeJSON(w, http.StatusBadGateway, map[string]string{"error": "apns_failed", "message": err.Error()})
		}
	}
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("content-type", "application/json")
	w.Header().Set("cache-control", "no-store")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(v)
}

func newMux(secret string, push sender) *http.ServeMux {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, _ *http.Request) { _, _ = w.Write([]byte("ok")) })
	mux.HandleFunc("POST /spike/push", spikePush(secret, push))
	return mux
}

// apnsFromEnv builds the APNs client. APNS_KEY holds the .p8 file contents, raw PEM or base64 of it.
func apnsFromEnv() (sender, error) {
	key := os.Getenv("APNS_KEY")
	if key == "" {
		return nil, nil
	}
	if !strings.Contains(key, "BEGIN") {
		raw, err := base64.StdEncoding.DecodeString(strings.TrimSpace(key))
		if err != nil {
			return nil, errors.New("APNS_KEY is neither PEM nor base64")
		}
		key = string(raw)
	}
	topic := os.Getenv("APNS_TOPIC")
	if topic == "" {
		topic = "app.tsukimate.ios"
	}
	return apns.New([]byte(key), os.Getenv("APNS_KEY_ID"), os.Getenv("APNS_TEAM_ID"), topic)
}

func main() {
	slog.SetDefault(slog.New(slog.NewJSONHandler(os.Stdout, nil)))
	push, err := apnsFromEnv()
	if err != nil {
		slog.Error("apns config", "err", err)
		os.Exit(1)
	}
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	srv := &http.Server{Addr: ":" + port, Handler: newMux(os.Getenv("SPIKE_SECRET"), push), ReadHeaderTimeout: 10 * time.Second}

	ctx, stop := signal.NotifyContext(context.Background(), syscall.SIGTERM, os.Interrupt)
	defer stop()
	go func() {
		slog.Info("listening", "port", port, "apns", push != nil)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			slog.Error("server", "err", err)
			os.Exit(1)
		}
	}()
	<-ctx.Done()
	// Railway sends SIGTERM and waits RAILWAY_DEPLOYMENT_DRAINING_SECONDS (set it to 60) before SIGKILL.
	shutdown, cancel := context.WithTimeout(context.Background(), 50*time.Second)
	defer cancel()
	if err := srv.Shutdown(shutdown); err != nil {
		slog.Error("shutdown", "err", err)
	}
}
