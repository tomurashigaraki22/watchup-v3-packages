# Changelog — watchup-go-sdk

## 1.1.0

Versioned above the June 2026 `v1.0.0` tag so `go get` without a version installs this SDK, not the older one. Same code as 0.1.1.

## 0.1.1

### Changed
- WatchUp moved to watchup.dev: the default API address is now `https://api.watchup.dev` and docs links point at watchup.dev. Set the base URL option to keep a custom endpoint.

## 0.1.0

First release from this repository (mirrored to github.com/tomurashigaraki22/watchup-go-sdk).

- `net/http` middleware: route templates (Go 1.23 `ServeMux` patterns, or `Options.Route` for chi/Gin), real status codes, a per-request `Scope`, panic capture and re-panic.
- `CaptureError`, `Track`, `CaptureLog`, `StartTrace`/`End`, `Run`, `TraceQuery` (sanitized SQL) and `Recover` for goroutines.
- Goroutine-safe delivery queue with byte-aware chunking, truncation, redaction, idempotency keys, retries, `Flush(ctx)` and `Close(ctx)` with a deadline.
- Local feature-flag evaluation identical to the other SDKs.
