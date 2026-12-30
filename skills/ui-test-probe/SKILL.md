---
name: ui-test-probe
description: protorpc, DewTestProbe, UiTestProbe, DewNoRemote, ProtorpcNoNetwork, AssertTestableUi, AssertValidProtoSchema, "@probeAnchor", UI test probe, D GUI IPC, gRPC D, Protobuf UI testing, dew.probe, dui.probe, DuiProbeHost, Vibrato probe, Harness RPC, rpc-serve, rpc-call
---

# UI test probe and multi-transport Protobuf IPC (`protorpc`)

Use this skill when adding or testing Protobuf/gRPC/local-IPC endpoints or compile-time UI probing in D applications (`dew`, `dui`, `vibrato`, `harness`, or new DevCentr D apps).

## Dependency and DUB configurations

Depend on published `protorpc` (`~>0.1.1` or newer) from `code.dlang.org`. Expose three standard configurations:

```sdl
dependency "protorpc" version="~>0.1.1"

# Default: remote/local IPC available, test-probe CTFE checks off.
configuration "library" { ... }

# Compile-time test probe mode: enforces @probeAnchor + probeSnapshot/probeDispatch via CTFE.
configuration "test-probe" {
    versions "DewTestProbe" "UiTestProbe"
}

# Weak-hardware opt-out: strips sockets, Named Pipes, UDS, and gRPC; keeps mem:// + wire codec.
configuration "minimal" {
    versions "DewNoRemote" "ProtorpcNoNetwork"
    subConfiguration "protorpc" "minimal"
}
```

> **Warning (`dui` / library dependencies):** Do **not** put `versions "DewHeadless"` inside a library's `library`, `minimal`, or `test-probe` configuration — DUB propagates dependency `versions` to root apps and would silently stub out GPU rendering.

## Authoring a testable UI bridge

1. Define stable lowercase anchor IDs (`[a-z0-9._-]+`) using `@probeAnchor("nav.infra")`.
2. Implement:
   - `UiSnapshot probeSnapshot() @safe`
   - `UiCommandResult probeDispatch(const UiCommand cmd) @safe`
3. Mix in `mixin AssertTestableUi!MyBridge;` (safe with selective imports — `protorpc >= 0.1.1` uses local CTFE imports inside the mixin).
4. Bind through `UiProbeService` onto an `RpcDispatcher`, and host with `DuiProbeHost` (or `VibratoProbeHost` / `PipeServer` / `UnixServer` / `GrpcTcpServer`).
5. In live GUI event loops, marshal snapshot/dispatch callbacks onto the UI thread with a bounded timeout (e.g. 5 seconds).

## Defining custom service RPCs (e.g. Harness)

1. Declare structs with `@protoField(1..N)` and `mixin AssertValidProtoSchema!MyMsg;`.
2. Register handlers via `registerProto!(Req, Resp)(dispatcher, "/org.app.v1.Svc/Method", handler)`.
3. Call via `callProto!(Req, Resp)(connect("auto://..."), ...)` so callers transparently pick `mem://`, OS local IPC (`pipe://` / `unix://`), or `grpc://`.

## Verification checklist

```powershell
$env:CI = 'true'
dub test --compiler=ldc2
dub build --compiler=ldc2 --config=test-probe
dub build --compiler=ldc2 --config=minimal
```

- Assert `mem://` round-trips work under every configuration (including `minimal`).
- When `uiRemoteControlEnabled` is true, verify at least one live OS IPC (`pipe://` on Windows or `unix://` on POSIX) or `grpc://127.0.0.1:0` round-trip via `connect("auto://...")`.
- Ensure release builds without `UiTestProbe`/`DewTestProbe` remain clean and carry zero probe-check bloat.
