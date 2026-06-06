# flutter-rust-grpc-demo

> A working reference for **Flutter ⇄ Rust over gRPC** — Flutter mobile/desktop client
> talking to a Rust async backend, with strongly-typed protobuf contracts on both sides.

Most Flutter+Rust examples stop at FFI (Dart binding directly into a Rust shared lib). This repo shows the **other** integration pattern that real production systems use: Flutter as a client, Rust as a separate gRPC server. That's how I wire enterprise systems that need:

- A Rust core that multiple frontends (mobile, web, internal CLI) can share
- Streaming responses (server-sent updates over a long-lived connection)
- Strong, code-generated contracts between Dart and Rust
- The option to scale the backend separately from the app

## What's in this repo

```
flutter-rust-grpc-demo/
├── proto/                  # source of truth — both sides generate from this
│   └── notes.proto
├── server/                 # Rust gRPC server (tonic)
│   ├── Cargo.toml
│   ├── build.rs            # tonic-build codegen
│   └── src/
│       ├── main.rs
│       └── service.rs      # impl NotesService
└── client/                 # Flutter app
    ├── pubspec.yaml
    └── lib/
        ├── main.dart
        ├── generated/      # `protoc --dart_out` output (committed)
        ├── services/
        │   └── notes_client.dart
        └── screens/
            └── home_screen.dart
```

## The demo service

A tiny **Notes** API — small enough to read in 5 minutes, big enough to demonstrate every gRPC primitive:

| RPC | Pattern | Purpose |
|---|---|---|
| `CreateNote` | unary | classic request/response |
| `GetNote` | unary | classic lookup |
| `ListNotes` | server streaming | shows a stream from server to Flutter |
| `WatchNotes` | bidi streaming | shows a long-lived two-way connection |

## Quick start

### 1. Run the Rust server

```bash
cd server
cargo run
```

Server listens on `[::1]:50051`.

### 2. Run the Flutter client

```bash
cd client
flutter pub get
flutter run
```

### 3. Regenerate protobuf code (when you change `notes.proto`)

Rust side is automatic on `cargo build` via `build.rs`.

Dart side:
```bash
dart pub global activate protoc_plugin
protoc --dart_out=grpc:client/lib/generated proto/notes.proto -I proto
```

## Why gRPC instead of REST?

- **Strongly typed** — schema in one file, both sides get codegen
- **Streaming first-class** — server-sent and bidi streams without WebSocket plumbing
- **Smaller payloads** — protobuf binary vs JSON
- **Easier evolution** — proto3 field rules give explicit forward/backward compat

## Why gRPC instead of FFI?

FFI is great when the Rust code runs **in the same process** as Flutter (single binary). gRPC is the right pick when:

- The Rust service is shared across multiple clients
- The Rust service needs to scale independently
- You want process isolation (a panic in Rust shouldn't crash the app)
- You want the option to swap the backend's language later without breaking clients

I use FFI for tight desktop integration ([rust_flutter_ffi](https://github.com/Nahianether/rust_flutter_ffi)). I use gRPC for systems where the backend is a separately-deployed service.

## Tech stack

| Side | Stack |
|---|---|
| Server | Rust · tonic · tokio · prost |
| Client | Flutter · grpc-dart · protobuf |
| Wire | HTTP/2 + protobuf |
| Codegen | tonic-build (Rust) · protoc-dart (Dart) |

## Roadmap

- [ ] v0.1 — unary + server streaming working end-to-end
- [ ] v0.2 — bidi streaming with real-time note updates
- [ ] v0.3 — auth via metadata interceptors (JWT)
- [ ] v0.4 — TLS, deployment guide (Fly.io / Render)

## License

MIT — see [LICENSE](./LICENSE).
