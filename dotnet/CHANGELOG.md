# Changelog — Watchup (.NET)

## 1.1.2

### Changed
- WatchUp moved to watchup.dev: the default API address is now `https://api.watchup.dev` and docs links point at watchup.dev. Set the base URL option to keep a custom endpoint.

## 1.1.1

- Release the current contract-aligned .NET SDK implementation, including the
  delivery queue, request-scoped user context, database query tracing, and
  diagnostics APIs.

## 1.1.0

### Added
- Shared transport contract: byte-aware chunking, truncation, redaction, an `Idempotency-Key` per chunk, retries with backoff and jitter, a bounded queue, and diagnostics (`OnDiagnostic`).
- `AsyncLocal` request scope (`WatchupScope`): `SetUser()` inside a request is request-scoped.
- `AddWatchup(IConfiguration)` overload; the client sends through `IHttpClientFactory`.
- `TraceQueryAsync` (sanitized SQL spans), `SetUser`, `WatchupUser`, W3C trace IDs from `Activity`.
- A `net10.0` target; analyzers with warnings as errors; a symbols package (`.snupkg`) and SourceLink.

### Changed (migration)
- ASP.NET Core middleware and DI extensions are built for `net8.0`+ on the shared framework (`Microsoft.AspNetCore.App`). The deprecated ASP.NET Core 2.2 packages are gone; the `netstandard2.1` build contains the core client only.
- The hosted service now awaits delivery on shutdown (up to `ShutdownTimeout`).
- Exception types are reported with their full name (`System.InvalidOperationException`).

### Removed
- The internal `Batcher` (replaced by the delivery queue).
