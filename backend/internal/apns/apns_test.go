package apns

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"encoding/pem"
	"errors"
	"io"
	"math/big"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

const token = "0f5c4a3e9b1d2c7a8e6f0b4d3c2a1e9f8d7c6b5a4e3f2d1c0b9a8f7e6d5c4b3a"

func newClient(t *testing.T) (*Client, *ecdsa.PrivateKey) {
	t.Helper()
	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	der, _ := x509.MarshalPKCS8PrivateKey(key)
	c, err := New(pem.EncodeToMemory(&pem.Block{Type: "PRIVATE KEY", Bytes: der}), "KEY123", "TEAM456", "app.tsukimate.ios")
	if err != nil {
		t.Fatal(err)
	}
	return c, key
}

func TestProviderTokenIsAValidES256JWTAndIsReused(t *testing.T) {
	c, key := newClient(t)
	now := time.Unix(1_800_000_000, 0)
	c.Now = func() time.Time { return now }
	tok, err := c.providerToken()
	if err != nil {
		t.Fatal(err)
	}
	parts := strings.Split(tok, ".")
	if len(parts) != 3 {
		t.Fatalf("want 3 JWT parts, got %d", len(parts))
	}
	var head, claims map[string]any
	dec := base64.RawURLEncoding
	h, _ := dec.DecodeString(parts[0])
	cl, _ := dec.DecodeString(parts[1])
	_ = json.Unmarshal(h, &head)
	_ = json.Unmarshal(cl, &claims)
	if head["alg"] != "ES256" || head["kid"] != "KEY123" || claims["iss"] != "TEAM456" || claims["iat"] != float64(now.Unix()) {
		t.Fatalf("bad header/claims: %v %v", head, claims)
	}
	sig, _ := dec.DecodeString(parts[2])
	if len(sig) != 64 {
		t.Fatalf("signature must be raw r||s (64 bytes), got %d", len(sig))
	}
	sum := sha256.Sum256([]byte(parts[0] + "." + parts[1]))
	if !ecdsa.Verify(&key.PublicKey, sum[:], new(big.Int).SetBytes(sig[:32]), new(big.Int).SetBytes(sig[32:])) {
		t.Fatal("signature does not verify")
	}
	now = now.Add(39 * time.Minute)
	if again, _ := c.providerToken(); again != tok {
		t.Fatal("token must be reused inside the TTL (Apple rejects frequent refresh)")
	}
	now = now.Add(2 * time.Minute)
	if again, _ := c.providerToken(); again == tok {
		t.Fatal("token must be re-signed after the TTL")
	}
}

func TestSendUsesHTTP2AndApplesHeaders(t *testing.T) {
	var got *http.Request
	var body map[string]any
	srv := httptest.NewUnstartedServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		got = r
		raw, _ := io.ReadAll(r.Body)
		_ = json.Unmarshal(raw, &body)
	}))
	srv.EnableHTTP2 = true
	srv.StartTLS()
	defer srv.Close()

	c, _ := newClient(t)
	c.HTTP = srv.Client()
	c.BaseURL = func(env string) string {
		if env == "sandbox" {
			return srv.URL
		}
		return ""
	}
	exp := time.Unix(1_800_003_600, 0)
	err := c.Send(context.Background(), Push{Token: token, Env: "sandbox", Title: "Yuki", Body: "Yuki sent you a message", Data: map[string]string{"message_id": "m1"}, CollapseID: "f1", Expiration: exp})
	if err != nil {
		t.Fatal(err)
	}
	if got.ProtoMajor != 2 {
		t.Fatalf("want HTTP/2, got %s", got.Proto)
	}
	checks := map[string]string{"apns-topic": "app.tsukimate.ios", "apns-push-type": "alert", "apns-collapse-id": "f1", "apns-expiration": "1800003600"}
	for h, want := range checks {
		if got.Header.Get(h) != want {
			t.Errorf("%s = %q, want %q", h, got.Header.Get(h), want)
		}
	}
	if !strings.HasPrefix(got.Header.Get("authorization"), "bearer ey") || got.URL.Path != "/3/device/"+token {
		t.Fatalf("bad auth or path: %q %q", got.Header.Get("authorization"), got.URL.Path)
	}
	if body["message_id"] != "m1" || body["aps"].(map[string]any)["alert"].(map[string]any)["body"] != "Yuki sent you a message" {
		t.Fatalf("bad payload: %v", body)
	}

	err = c.Send(context.Background(), Push{Token: token[:62] + "ff", Env: "production"})
	if err == nil || !strings.Contains(err.Error(), "unknown environment") {
		t.Fatalf("production host must come from BaseURL, got %v", err)
	}
	if err := c.Send(context.Background(), Push{Token: "not-hex", Env: "sandbox"}); err == nil {
		t.Fatal("non-hex token must be rejected before any request")
	}
}

func TestUnregisteredTokenIsReported(t *testing.T) {
	srv := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusGone)
		_, _ = w.Write([]byte(`{"reason":"Unregistered"}`))
	}))
	defer srv.Close()
	c, _ := newClient(t)
	c.HTTP = srv.Client()
	c.BaseURL = func(string) string { return srv.URL }
	err := c.Send(context.Background(), Push{Token: token, Env: "sandbox"})
	var apnsErr *Error
	if !errors.As(err, &apnsErr) || !apnsErr.Unregistered() || apnsErr.Reason != "Unregistered" {
		t.Fatalf("want an Unregistered *Error, got %v", err)
	}
}

func TestNewRejectsBadKeys(t *testing.T) {
	if _, err := New([]byte("nope"), "k", "t", "x"); err == nil {
		t.Fatal("non-PEM key must fail")
	}
	key, _ := ecdsa.GenerateKey(elliptic.P384(), rand.Reader)
	der, _ := x509.MarshalPKCS8PrivateKey(key)
	if _, err := New(pem.EncodeToMemory(&pem.Block{Type: "PRIVATE KEY", Bytes: der}), "k", "t", "x"); err == nil {
		t.Fatal("P-384 key must fail")
	}
}
