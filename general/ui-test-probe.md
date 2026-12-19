# Multi-transport Protobuf IPC and compile-time UI test probing

DevCentr D applications, UI kits, and local daemons share a single wire contract and compile-time test probe pattern powered by `dlang-supplemental/protorpc` (`code.dlang.org/packages/protorpc`).

## Core rules

1. **One Protobuf schema, multiple transports.** Define RPC request/response structs with `@protoField(n)` and `mixin AssertValidProtoSchema!T`. Bind handlers once onto `protorpc.envelope.RpcDispatcher` and connect via `protorpc.router.connect(uri)`.
2. **Locality-aware routing (`auto://`).** Prefer `auto://<name>` or `auto://<host:port>` for clients:
   - `mem://<name>` — zero-syscall in-process transport (always compiled in; exercises full Protobuf wire round-trip).
   - `pipe://<name>` (Windows Named Pipe with `PIPE_REJECT_REMOTE_CLIENTS`) / `unix://<path>` (POSIX Unix Domain Socket) — local OS IPC.
   - `grpc://<host:port>` (HTTP/2 cleartext h2c) / `tcp://<host:port>` — remote or cross-machine calls.
3. **Compile-time test probe mode (`UiTestProbe` / `DewTestProbe`).**
   - Keep probe contracts in the shared library/runtime layer (`protorpc.probe`, `dew.probe`, `dui.probe`), not duplicated ad hoc inside each app.
   - Declare stable lowercase `@probeAnchor("section.item")` IDs and `mixin AssertTestableUi!AppBridge;` on app probe bridges.
   - When compiled with `versions "DewTestProbe"` or `versions "UiTestProbe"`, CTFE enforces unique valid `@probeAnchor` IDs and exact `probeSnapshot()` / `probeDispatch(const UiCommand)` signatures at compile time.
   - When compiled in normal release builds without those version flags, `AssertTestableUi` compiles to a no-op with zero runtime overhead.
4. **Weak-hardware opt-out (`DewNoRemote` / `ProtorpcNoNetwork`).**
   - Expose a `minimal` (or `no-remote`) DUB configuration setting `versions "DewNoRemote"` / `versions "ProtorpcNoNetwork"` and `subConfiguration "protorpc" "minimal"` so resource-constrained hosts can strip sockets, Named Pipes, Unix sockets, and HTTP/2 gRPC while keeping `mem://` and wire codecs intact.
   - Never add `versions "DewHeadless"` to library-facing `minimal` or `test-probe` configurations of `dui` (DUB propagates dependency versions to root packages and would disable GPU rendering in consumers).
5. **UI thread marshaling.** Live windowed apps (e.g., Vibrato Win32) must marshal `probeSnapshot()` and `probeDispatch(...)` onto the UI thread with a bounded wait timeout; headless regression checks execute directly on the caller thread.

## Reference implementations

- Core library: `dlang-supplemental/protorpc` (`wire`, `codec`, `envelope`, `grpc`, `transport`, `router`, `probe`)
- Retained engine probe: `dlang-supplemental/dew` (`dew.probe`, configs `minimal`, `test-probe`)
- App-kit probe & host: `dlang-supplemental/dui` (`dui.probe`, `DuiProbeHost`, configs `minimal`, `test-probe`)
- Desktop app probe: `dev-centr/vibrato` (`modules.infra.ui_probe`, `--probe=<uri>`, `VIBRATO_PROBE_URI`, `--probe-test`, configs `test-probe`, `no-remote`)
- Actor-graph daemon RPC: `dev-centr/harness` (`harness.protorpc_service`, `rpc-serve`, `rpc-call`, config `minimal`)

Skill: `ui-test-probe`.
