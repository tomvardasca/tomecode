//go:build ios

// This loopback CONNECT adapter is private to the app's WebKit data store.
// TLS terminates at the paired computer, never at the adapter.
package main

/*
#include <stdlib.h>
*/
import "C"
import (
	"context"
	"crypto/rand"
	"crypto/subtle"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/url"
	"os"
	"strings"
	"sync"
	"time"

	"tailscale.com/tsnet"
)

type state struct {
	Port                   int
	Password, Login, Error string
}

var mu sync.Mutex
var current state
var once sync.Once

//export StartTailnet
func StartTailnet(dir *C.char) {
	path := C.GoString(dir)
	once.Do(func() {
		go func() {
			if err := start(path); err != nil {
				mu.Lock()
				current = state{Error: err.Error()}
				mu.Unlock()
			}
		}()
	})
}

//export TailnetState
func TailnetState() *C.char {
	mu.Lock()
	defer mu.Unlock()
	data, _ := json.Marshal(current)
	return C.CString(string(data))
}

func start(dir string) error {
	os.Setenv("TS_NO_LOGS_NO_SUPPORT", "true")
	node := &tsnet.Server{Dir: dir, Hostname: "tomecode-iphone", UserLogf: func(string, ...any) {}, Logf: func(string, ...any) {}}
	client, err := node.LocalClient()
	if err != nil {
		return err
	}
	defer node.Close()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Minute)
	defer cancel()
	go func() {
		for {
			st, e := client.Status(ctx)
			if e == nil && st.AuthURL != "" {
				u, e := url.Parse(st.AuthURL)
				if e == nil && u.Scheme == "https" && u.User == nil && (u.Host == "login.tailscale.com" || u.Host == "controlplane.tailscale.com") {
					mu.Lock()
					if current.Port == 0 && current.Error == "" {
						current.Login = u.String()
					}
					mu.Unlock()
				}
			}
			select {
			case <-ctx.Done():
				return
			case <-time.After(time.Second):
			}
		}
	}()
	if _, err = node.Up(ctx); err != nil {
		return fmt.Errorf("Unable to join Tailscale. Reopen Tomecode to retry.")
	}
	cancel()
	ln, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		return err
	}
	var secret [32]byte
	rand.Read(secret[:])
	password := hex.EncodeToString(secret[:])
	token := "Basic " + base64.StdEncoding.EncodeToString([]byte("tome:"+password))
	handler := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if subtle.ConstantTimeCompare([]byte(r.Header.Get("Proxy-Authorization")), []byte(token)) != 1 {
			w.Header().Set("Proxy-Authenticate", `Basic realm="Tomecode"`)
			w.WriteHeader(407)
			return
		}
		host, port, e := net.SplitHostPort(r.Host)
		if e != nil || r.Method != "CONNECT" || !strings.HasSuffix(host, ".ts.net") {
			w.WriteHeader(403)
			return
		}
		status, e := client.Status(r.Context())
		if e != nil {
			w.WriteHeader(503)
			return
		}
		address := ""
		for _, peer := range status.Peer {
			if strings.EqualFold(strings.TrimSuffix(peer.DNSName, "."), host) && len(peer.TailscaleIPs) > 0 {
				address = net.JoinHostPort(peer.TailscaleIPs[0].String(), port)
				break
			}
		}
		if address == "" {
			w.WriteHeader(403)
			return
		}
		dialCtx, stop := context.WithTimeout(r.Context(), 20*time.Second)
		defer stop()
		remote, e := node.Dial(dialCtx, "tcp", address)
		if e != nil {
			w.WriteHeader(502)
			return
		}
		defer remote.Close()
		local, buf, e := w.(http.Hijacker).Hijack()
		if e != nil {
			return
		}
		defer local.Close()
		io.WriteString(local, "HTTP/1.1 200 Connection Established\r\n\r\n")
		go func() { io.Copy(remote, buf.Reader); remote.Close() }()
		io.Copy(local, remote)
	})
	mu.Lock()
	current = state{Port: ln.Addr().(*net.TCPAddr).Port, Password: password}
	mu.Unlock()
	srv := http.Server{Handler: handler, ReadHeaderTimeout: 10 * time.Second}
	return srv.Serve(ln)
}
func main() {}
