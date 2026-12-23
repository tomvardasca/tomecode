package main

import (
	"crypto/tls"
	"net/http"
	"net/http/httptest"
	"net/url"
	"testing"
)

func TestForward(t *testing.T) {
	backend := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Host != "mac.example.ts.net" || r.Header.Get("X-Forwarded-For") != "100.72.1.1" || r.Header.Get("Tailscale-User-Login") != "" || r.Header.Get("X-Forwarded-Proto") != "https" || r.URL.RequestURI() != "/pair?a=1" {
			t.Error("wrong host, origin or forwarded headers")
		}
		w.WriteHeader(204)
	}))
	defer backend.Close()
	u, _ := url.Parse(backend.URL)
	handler := proxy(u, "mac.example.ts.net")
	for _, host := range []string{"mac.example.ts.net", "evil.example"} {
		r := httptest.NewRequest("GET", "/pair?a=1", nil)
		r.TLS = &tls.ConnectionState{}
		r.Host = host
		r.RemoteAddr = "100.72.1.1:12345"
		r.Header.Set("X-Forwarded-For", "127.0.0.1")
		r.Header.Set("Tailscale-User-Login", "spoof")
		w := httptest.NewRecorder()
		handler.ServeHTTP(w, r)
		if host == "evil.example" && w.Code != 400 || host != "evil.example" && w.Code != 204 {
			t.Fatal(w.Code)
		}
	}
}
