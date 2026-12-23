// Tomecode's private HTTPS endpoint. There is deliberately no local TCP listener.
package main

import (
	"context"
	"fmt"
	"io"
	"log"
	"net/http"
	"net/http/httputil"
	"net/url"
	"os"
	"os/exec"
	"os/signal"
	"path/filepath"
	"strconv"
	"strings"
	"syscall"
	"time"

	"tailscale.com/tsnet"
)

func proxy(target *url.URL, authority string) http.Handler {
	upstream := &httputil.ReverseProxy{Transport: &http.Transport{Proxy: nil}, Rewrite: func(r *httputil.ProxyRequest) {
		r.SetURL(target)
		r.Out.Host = authority
		r.SetXForwarded()
		for k := range r.Out.Header {
			lower := strings.ToLower(k)
			if strings.HasPrefix(lower, "tailscale-") || strings.HasPrefix(lower, "x-tailscale-") || lower == "x-real-ip" {
				r.Out.Header.Del(k)
			}
		}
	}}
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if !strings.EqualFold(r.Host, authority) || r.Method == http.MethodConnect || r.URL.IsAbs() {
			http.Error(w, "Invalid request", 400)
			return
		}
		upstream.ServeHTTP(w, r)
	})
}

func port(s string) int {
	n, err := strconv.ParseUint(s, 10, 16)
	if err != nil || n == 0 {
		log.Fatal("invalid port")
	}
	return int(n)
}

func main() {
	if len(os.Args) != 4 || !filepath.IsAbs(os.Args[1]) {
		log.Fatal("expected data directory and two ports")
	}
	dir := filepath.Join(os.Args[1], "embedded-tailscale")
	local, https := port(os.Args[2]), port(os.Args[3])
	if err := os.MkdirAll(dir, 0700); err != nil {
		log.Fatal(err)
	}
	ctx, cancel := signal.NotifyContext(context.Background(), syscall.SIGTERM, os.Interrupt)
	defer cancel()
	go func() { io.Copy(io.Discard, os.Stdin); cancel() }()
	node := &tsnet.Server{Dir: dir, Hostname: "tomecode", UserLogf: func(string, ...any) {}, Logf: func(string, ...any) {}}
	if err := run(ctx, node, local, https); err != nil && ctx.Err() == nil {
		log.Print(err)
		os.Exit(1)
	}
}

func run(ctx context.Context, node *tsnet.Server, local, https int) error {
	client, err := node.LocalClient()
	if err != nil {
		return err
	}
	defer node.Close()
	go func() {
		ticker := time.NewTicker(time.Second)
		defer ticker.Stop()
		for {
			select {
			case <-ctx.Done():
				return
			case <-ticker.C:
			}
			status, e := client.Status(ctx)
			if e != nil || status.AuthURL == "" {
				continue
			}
			u, e := url.Parse(status.AuthURL)
			if e == nil && u.Scheme == "https" && u.User == nil && (u.Host == "login.tailscale.com" || u.Host == "controlplane.tailscale.com") {
				if exec.CommandContext(ctx, "/usr/bin/open", u.String()).Run() == nil {
					return
				}
			}
		}
	}()
	_, err = node.Up(ctx)
	if err != nil {
		return err
	}
	domains := node.CertDomains()
	if len(domains) == 0 {
		return fmt.Errorf("enable HTTPS certificates in Tailscale DNS settings")
	}
	name := strings.TrimSuffix(domains[0], ".")
	if _, _, err := client.CertPair(ctx, name); err != nil {
		return fmt.Errorf("Tailscale HTTPS certificate unavailable: %w", err)
	}
	authority := name
	if https != 443 {
		authority += ":" + strconv.Itoa(https)
	}
	ln, err := node.ListenTLS("tcp", ":"+strconv.Itoa(https))
	if err != nil {
		return err
	}
	defer ln.Close()
	target := &url.URL{Scheme: "http", Host: "127.0.0.1:" + strconv.Itoa(local)}
	server := &http.Server{Handler: proxy(target, authority), ReadHeaderTimeout: 15 * time.Second}
	go func() { <-ctx.Done(); server.Close() }()
	fmt.Println(name)
	return server.Serve(ln)
}
