# Sill Viewer for Windows and macOS

> A fork of [Sill](https://github.com/Saffsanity/sill), which is the work of
> [Noah Saffer (@Saffsanity)](https://github.com/Saffsanity) and the Sill contributors. The fork adds the viewer in `WindowsClient/` and its build scripts. Agents and maintainers: read [`../AGENTS.md`](../AGENTS.md) and
> [`../HANDOFF.md`](../HANDOFF.md) first.

A viewer for Sill for Mac on Windows 10 and 11: pair once with the Mac's code, then stream one of its
windows, or the Desktop, and use it with this PC's mouse and keyboard, at home or through
Tailscale or a VPN. The plan, decisions and tickets are in `../docs/windows-client-plan.md`.

## Use one Mac from another

On the viewing Mac (macOS 14 or later), install Rust and FFmpeg 8 with Homebrew. From the
repository root, build and launch the viewer:

```sh
brew install rust ffmpeg@8
./script/build_and_run.sh
```

The script builds and ad-hoc signs `WindowsClient/target/Sill Viewer.app`. Use `--build` to
package it without opening it. Keep FFmpeg 8 installed for video and audio. The viewer searches
Homebrew's Apple silicon and Intel paths, or a directory set in `SILL_FFMPEG_DIR`.

1. On the other Mac, run [Sill for Mac](https://getsill.app/download) and grant Screen Recording
   and Accessibility. Put both Macs on the same network.
2. Allow local network access for Sill Viewer if prompted. Select the host in the viewer or use
   **Add a Mac…** to enter its address. For a VPN connection, enable Remote Access on the host.
3. On the host, choose **Pair iPhone or iPad…** in the Sill menu. Enter the 12-digit code in
   Sill Viewer. Select a window or **Desktop**. Use the mouse, trackpad and keyboard as usual.
   Command, Control, Option and Shift map directly. macOS reserves system shortcuts such as ⌘Tab.
4. Use **Disconnect** in the viewer's Settings to end the session.

Sill Viewer stores its pairing key and preferences in `~/Library/Application Support/Sill Viewer`.
The key file is readable only by the current user. The host manages access in Settings › Devices.

## Use it on Windows

1. On the Mac, Sill for Mac 0.6 or later. Away from home: Sill › Settings › Remote Access on.
2. Unzip `Sill-windows-x64.zip` and run `Sill.exe` (unsigned for now: SmartScreen › More info ›
   Run anyway).
3. A Mac on the same network is listed; click it. Otherwise **Add a Mac…**, type the Mac's
   address (its Tailscale name or address, shown in Sill › Settings › Remote Access) and the
   12-digit code from Sill › Settings › Devices › Pair iPhone or iPad….

Keys: Ctrl is ⌘ (Ctrl+C, Ctrl+V, Ctrl+Tab…), Alt is ⌥. Your settings and this PC's key live in
`%APPDATA%\Sill`.

## Build

Workspace crates: `sill-proto` (the wire), `sill-net` (identity, pairing, TLS, the session),
`sill-media` (FFmpeg decode loaded at run time, sound playout), `sill-app` (the app: egui on wgpu).

```
cargo test --workspace                       # on Linux, macOS or Windows
cargo build --release -p sill-app            # on Windows: target/release/Sill.exe
scripts/package-windows.sh                   # from Linux: target/dist/Sill-windows-x64.zip
```
`package-windows.sh` cross-compiles with cargo-zigbuild (`pip install --user ziglang`,
`cargo install cargo-zigbuild`) and adds FFmpeg 8.1.3's LGPL shared DLLs (pinned, checksum
checked) beside `Sill.exe`. On Windows itself, copy `avcodec-62.dll`, `avutil-60.dll`,
`swscale-9.dll` and `swresample-6.dll` from an FFmpeg LGPL shared build next to `Sill.exe`.

## Test hooks (TEST ONLY, inert unless set)

- `SILL_TEST_MOCK=<case>`: labelled sample data, no network (cases in `ui/connect.rs`,
  `ui/stream.rs`).
- `SILL_TEST_SHOT="a.png@2;b.png@5"`, `SILL_TEST_QUIT_AFTER=6`, `SILL_TEST_WINDOW=WxH`:
  screenshots of what the app drew.
- `SILL_TEST_CONNECT=<Mac ID>`: connect to a saved Mac at launch. `SILL_HOME=<dir>`: the
  settings folder.
- `scripts/run-headless.sh <cmd>`: runs the Linux build under Xvfb with software GL.
- `crates/sill-net/examples/sill_cli.rs`: pair, open a session, `--dump` a capture.
