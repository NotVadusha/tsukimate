package main

import (
	"context"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/NotVadusha/tsukimate/backend/internal/apns"
)

type fakeSender struct {
	got apns.Push
	err error
}

func (f *fakeSender) Send(_ context.Context, p apns.Push) error { f.got = p; return f.err }

func call(mux http.Handler, secret, body string) *httptest.ResponseRecorder {
	r := httptest.NewRequest(http.MethodPost, "/spike/push", strings.NewReader(body))
	if secret != "" {
		r.Header.Set("X-Spike-Secret", secret)
	}
	w := httptest.NewRecorder()
	mux.ServeHTTP(w, r)
	return w
}

func TestSpikePush(t *testing.T) {
	f := &fakeSender{}
	mux := newMux("s3cret", f)
	ok := `{"token":"abcd","env":"sandbox"}`

	if w := call(mux, "", ok); w.Code != http.StatusNotFound {
		t.Fatalf("no secret: want 404, got %d", w.Code)
	}
	if w := call(mux, "wrong", ok); w.Code != http.StatusNotFound {
		t.Fatalf("wrong secret: want 404, got %d", w.Code)
	}
	if w := call(newMux("", f), "", ok); w.Code != http.StatusNotFound {
		t.Fatalf("route must be off without SPIKE_SECRET, got %d", w.Code)
	}
	for _, bad := range []string{`{"token":"abcd","env":"dev"}`, `{"env":"sandbox"}`, `{"token":"a","env":"sandbox","x":1}`, `nope`} {
		if w := call(mux, "s3cret", bad); w.Code != http.StatusBadRequest {
			t.Fatalf("%s: want 400, got %d", bad, w.Code)
		}
	}
	if w := call(mux, "s3cret", ok); w.Code != http.StatusOK || f.got.Token != "abcd" || f.got.Env != "sandbox" || f.got.Body != "Yuki sent you a message" {
		t.Fatalf("send: %d %+v", w.Code, f.got)
	}
	f.err = &apns.Error{Status: 400, Reason: "BadDeviceToken"}
	if w := call(mux, "s3cret", ok); w.Code != http.StatusBadGateway || !strings.Contains(w.Body.String(), "BadDeviceToken") {
		t.Fatalf("apns error must surface the reason: %d %s", w.Code, w.Body)
	}
	if w := call(newMux("s3cret", nil), "s3cret", ok); w.Code != http.StatusServiceUnavailable {
		t.Fatalf("no APNs config: want 503, got %d", w.Code)
	}
}

func TestHealthz(t *testing.T) {
	w := httptest.NewRecorder()
	newMux("", nil).ServeHTTP(w, httptest.NewRequest(http.MethodGet, "/healthz", nil))
	if w.Code != http.StatusOK {
		t.Fatalf("healthz: %d", w.Code)
	}
}
