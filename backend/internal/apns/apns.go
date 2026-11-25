// Package apns sends push notifications straight to Apple (HTTP/2, token auth). Standard library only.
package apns

import (
	"bytes"
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"crypto/x509"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"encoding/pem"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strconv"
	"sync"
	"time"
)

// Apple rejects tokens refreshed more often than every 20 min and older than 60 min.
const tokenTTL = 40 * time.Minute

var hosts = map[string]string{"sandbox": "https://api.sandbox.push.apple.com", "production": "https://api.push.apple.com"}

// Client holds the signing key and one reusable provider token.
type Client struct {
	keyID, teamID, topic string
	key                  *ecdsa.PrivateKey
	HTTP                 *http.Client            // net/http negotiates HTTP/2 over TLS on its own
	BaseURL              func(env string) string // replaced in tests
	Now                  func() time.Time        // replaced in tests

	mu     sync.Mutex
	token  string
	issued time.Time
}

// New parses the .p8 auth key (PEM, PKCS#8, P-256) from Apple Developer → Keys.
func New(p8 []byte, keyID, teamID, topic string) (*Client, error) {
	block, _ := pem.Decode(p8)
	if block == nil {
		return nil, errors.New("apns: key is not PEM")
	}
	k, err := x509.ParsePKCS8PrivateKey(block.Bytes)
	if err != nil {
		return nil, fmt.Errorf("apns: parse key: %w", err)
	}
	ec, ok := k.(*ecdsa.PrivateKey)
	if !ok || ec.Curve != elliptic.P256() {
		return nil, errors.New("apns: key must be an ECDSA P-256 key")
	}
	if keyID == "" || teamID == "" || topic == "" {
		return nil, errors.New("apns: key id, team id and topic are required")
	}
	return &Client{
		keyID: keyID, teamID: teamID, topic: topic, key: ec,
		HTTP:    &http.Client{Timeout: 15 * time.Second},
		BaseURL: func(env string) string { return hosts[env] },
		Now:     time.Now,
	}, nil
}

// providerToken returns the cached ES256 JWT, signing a new one when it is older than tokenTTL.
func (c *Client) providerToken() (string, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	now := c.Now()
	if c.token != "" && now.Sub(c.issued) < tokenTTL {
		return c.token, nil
	}
	enc := base64.RawURLEncoding
	head, _ := json.Marshal(map[string]string{"alg": "ES256", "kid": c.keyID})
	claims, _ := json.Marshal(map[string]any{"iss": c.teamID, "iat": now.Unix()})
	input := enc.EncodeToString(head) + "." + enc.EncodeToString(claims)
	sum := sha256.Sum256([]byte(input))
	r, s, err := ecdsa.Sign(rand.Reader, c.key, sum[:])
	if err != nil {
		return "", fmt.Errorf("apns: sign: %w", err)
	}
	sig := make([]byte, 64) // JWS wants raw r||s, 32 bytes each, not ASN.1 DER
	r.FillBytes(sig[:32])
	s.FillBytes(sig[32:])
	c.token, c.issued = input+"."+enc.EncodeToString(sig), now
	return c.token, nil
}

// Push is one alert notification.
type Push struct {
	Token      string // hex device token from registerForRemoteNotifications
	Env        string // "sandbox" (debug builds) or "production" (TestFlight / App Store)
	Title      string
	Body       string            // keep generic: it shows on the lock screen
	Data       map[string]string // e.g. {"message_id": "..."}; the app fetches the private text
	CollapseID string
	Expiration time.Time // zero = Apple's default (store and retry)
}

// Error is a non-200 answer from APNs.
type Error struct {
	Status int
	Reason string
}

func (e *Error) Error() string { return fmt.Sprintf("apns: %d %s", e.Status, e.Reason) }

// Unregistered reports that the device token is dead and should be cleared (spec §9 step 6).
func (e *Error) Unregistered() bool {
	return e.Status == http.StatusGone || e.Reason == "BadDeviceToken"
}

// Send delivers one push. A returned *Error carries Apple's status and reason.
func (c *Client) Send(ctx context.Context, p Push) error {
	base := c.BaseURL(p.Env)
	if base == "" {
		return fmt.Errorf("apns: unknown environment %q", p.Env)
	}
	if _, err := hex.DecodeString(p.Token); err != nil || len(p.Token) < 64 {
		return errors.New("apns: device token must be hex")
	}
	payload := map[string]any{"aps": map[string]any{"alert": map[string]string{"title": p.Title, "body": p.Body}, "sound": "default"}}
	for k, v := range p.Data {
		if k != "aps" {
			payload[k] = v
		}
	}
	body, _ := json.Marshal(payload)
	tok, err := c.providerToken()
	if err != nil {
		return err
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, base+"/3/device/"+p.Token, bytes.NewReader(body))
	if err != nil {
		return fmt.Errorf("apns: request: %w", err)
	}
	req.Header.Set("authorization", "bearer "+tok)
	req.Header.Set("apns-topic", c.topic)
	req.Header.Set("apns-push-type", "alert")
	req.Header.Set("apns-priority", "10")
	req.Header.Set("content-type", "application/json")
	if p.CollapseID != "" {
		req.Header.Set("apns-collapse-id", p.CollapseID)
	}
	if !p.Expiration.IsZero() {
		req.Header.Set("apns-expiration", strconv.FormatInt(p.Expiration.Unix(), 10))
	}
	res, err := c.HTTP.Do(req)
	if err != nil {
		return fmt.Errorf("apns: send: %w", err)
	}
	defer res.Body.Close()
	if res.StatusCode == http.StatusOK {
		return nil
	}
	var out struct{ Reason string }
	raw, _ := io.ReadAll(io.LimitReader(res.Body, 4096))
	_ = json.Unmarshal(raw, &out)
	return &Error{Status: res.StatusCode, Reason: out.Reason}
}
