# CatchMouse

Jump the mouse cursor between displays with a global keyboard shortcut.

![Schematic of the CatchMouse menu-bar menu and Preferences window](docs/catchmouse-overview.svg)

Version 2.1.1, December 2026 · macOS 11 or later · Apple Silicon and Intel ·
MIT license · [download](#install) or [build from source](#build-from-source).

A modern, **Apple-Silicon-native** reimplementation of the classic
[CatchMouse](https://github.com/round/CatchMouse) utility (v1.2, ftnew.com,
2011), which shipped only as a 32/64-bit **Intel** binary and runs on Apple
Silicon Macs solely through Rosetta. This is a clean rewrite in Swift — it
builds and runs natively on `arm64`, with no original code or assets reused.

## Why

The original `CatchMouse.app` is an Intel-only (`i386` + `x86_64`) binary with no
published source, so it cannot be rebuilt for Apple Silicon. This project
reproduces its behaviour — move the cursor to a chosen display instantly — as a
small, dependency-free menu-bar agent built with the modern toolchain.

## Features

- **Per-display hotkeys** — `⌃⌘,` / `⌃⌘.` / `⌃⌘/` warp the cursor to the
  centre of the **first / second / third display from the left**.
- **Cycle** — `⌃⌥→` / `⌃⌥←` move to the next / previous display, wrapping
  around.
- **Customisable** — set your own shortcut for each display (and for cycling)
  in the **Preferences** window; bindings are saved per monitor and survive
  reconnects.
- **Identify Displays** — flash a big number on each screen so you know which
  is which.
- **Menu-bar agent** — lives in the menu bar (no Dock icon); the menu lists
  every attached display and its size, and updates live as you plug monitors
  in and out.
- **No Accessibility permission required** — cursor movement uses
  `CGWarpMouseCursorPosition` rather than synthetic events.
- **Scriptable** — the same actions are available as CLI verbs, so you can
  bind them to your own launcher or window manager.
- **Native** — the download is a universal binary with `arm64` and `x86_64`
  slices, so it runs on Apple Silicon and Intel Macs without Rosetta.

## Install

### Download

1. From the [latest release](https://github.com/zhouyi-xiaoxiao/CatchMouse/releases/latest),
   download `CatchMouse-2.1.1.zip` and `CatchMouse-2.1.1.zip.sha256` into the
   same folder.
2. Check the download. In Terminal:

   ```sh
   cd ~/Downloads
   shasum -a 256 -c CatchMouse-2.1.1.zip.sha256
   ```

   It should print `CatchMouse-2.1.1.zip: OK`. This shows that the file matches
   the one on the release page; it does not prove who built it. If your browser
   unpacked the zip and removed it, download it again with automatic unpacking
   turned off.
3. Unzip it, move `CatchMouse.app` to `/Applications`, and open it. macOS will
   block it the first time.
4. Allow this one app:
   - **macOS 15 or later:** click **Done** in the warning, not **Move to
     Trash**. Open **System Settings → Privacy & Security** and scroll down to
     **Security**. Next to *“CatchMouse” was blocked to protect your Mac*, click
     **Open Anyway**; it is there for about an hour after you tried to open the
     app. macOS asks once more: confirm, and enter your password if it wants one.
   - **macOS 11 to 14:** Control-click the app in Finder, choose **Open**, then
     click **Open** in the dialog.

   macOS remembers the choice for this copy of the app. A new version has to be
   allowed again. On a Mac managed by an organisation these options may be
   missing.
5. A cursor icon appears in the menu bar. There is no Dock icon or window.

**Why macOS blocks it.** The app is signed ad hoc, not with an Apple Developer ID,
and it has not been notarised, so Apple has neither identified the developer nor
scanned the app. Apple explains the warning and the risk in
[Safely open apps on your Mac](https://support.apple.com/en-us/102445). If you
would rather not allow it, build it yourself; an app built on your own Mac is
not blocked this way.

### Build from source

Requires the Xcode Command Line Tools (`xcode-select --install`). A full Xcode
install is **not** needed.

```sh
git clone https://github.com/zhouyi-xiaoxiao/CatchMouse.git
cd CatchMouse
./build_app.sh
```

This produces `build/CatchMouse.app`. Move it to `/Applications` and launch it:

```sh
cp -R build/CatchMouse.app /Applications/
open /Applications/CatchMouse.app
```

A cursor icon appears in the menu bar. The app launches as a background agent,
so there is no Dock icon or window.

## Usage

### Global hotkeys

| Shortcut | Action |
| --- | --- |
| `⌃⌘,` / `⌃⌘.` / `⌃⌘/` | Jump to the first / second / third display from the left |
| `⌃⌥→` | Move to the next display |
| `⌃⌥←` | Move to the previous display |

Displays are numbered left → right by their position in the global desktop.
`⌃⌘,` `⌃⌘.` `⌃⌘/` jump to the first, second and third display from the left —
with three displays that is left / centre / right; with two, `⌃⌘.` is the
right-hand display. With more than three, use `⌃⌥→` / `⌃⌥←` (or assign your
own shortcuts in Preferences) to reach the rest.

**Customise shortcuts:** open **Preferences…** from the menu-bar icon, click any
recorder and press the combination you want (⎋ cancels, ⌫ clears). Each
display's binding is stored per monitor by its UUID, so it sticks even after you
unplug and replug. **Identify Displays** flashes a number on every screen so you
can tell them apart.

### Command line

Running the binary with an argument performs a single action and exits — handy
for scripting or binding to another tool:

```sh
CatchMouse --list        # list displays: number, id, size, position
CatchMouse --move 2      # warp the cursor to the centre of display 2
CatchMouse --move-next   # warp to the next display
CatchMouse --move-prev   # warp to the previous display
CatchMouse --preferences # launch the menu-bar agent and open Preferences
CatchMouse --version     # print the version
CatchMouse --help        # print all verbs and their short forms
```

(The binary is inside the app, for example at
`/Applications/CatchMouse.app/Contents/MacOS/CatchMouse`.)

## Development

```sh
swift build            # debug build
swift run CatchMouse --list
./scripts/test.sh      # unit tests
./build_app.sh         # release .app bundle (universal when possible)
./scripts/package.sh   # universal bundle packed as dist/CatchMouse-<version>.zip
./scripts/verify_package.sh dist/CatchMouse-2.1.1.zip
```

- `DisplayManager.swift` — enumerate displays, compute centres, warp the cursor
- `DisplayLayout.swift` — display ordering, cycling and matching, without system calls
- `HotKeyCenter.swift` — Carbon `RegisterEventHotKey` wrapper for global hotkeys
- `Shortcuts.swift` / `KeyCombo.swift` — default shortcuts and key-combo model
- `HotKeyStore.swift` — per-display bindings saved by display UUID
- `PreferencesWindowController.swift` / `HotKeyRecorderView.swift` — Preferences window and click-to-record control
- `AppDelegate.swift` / `StatusMenuController.swift` — menu-bar item, wiring, display-change handling
- `CLI.swift` / `main.swift` — scriptable `--list` / `--move*` verbs and entry point

### Releasing

Update the version in `Resources/Info.plist`, `CLI.swift`, this README and
`CHANGELOG.md`, then push a tag such as `v2.1.1`. The release workflow runs the
tests, builds and checks the zip, and attaches it to a GitHub release with its
SHA-256 file. It publishes nothing if a check fails or the tag does not match the
version.

### What notarisation would need

Releases are not notarised yet. It would take a paid Apple Developer Program
membership, a Developer ID Application certificate, signing with that certificate
with the hardened runtime and a secure timestamp turned on, submitting the build
with `xcrun notarytool`, and attaching the ticket with `xcrun stapler`. The
release workflow would also need the certificate and an App Store Connect key as
repository secrets.

## Credits

Inspired by the original **CatchMouse** by ftnew.com. This is an independent
reimplementation of its behaviour, written from scratch — no source, binary,
or artwork from the original is included.

## License

[MIT](LICENSE).

---

Xiaoxiao Zhouyi · [zhouyixiaoxiao.com](https://zhouyixiaoxiao.com/)

## Related Projects & Author

- [Apple Silicon Memory Governor](https://github.com/zhouyi-xiaoxiao/apple-silicon-memory-governor) and [Apple Silicon Media Arbiter](https://github.com/zhouyi-xiaoxiao/apple-silicon-media-arbiter) cover related Apple Silicon tooling.
- [Author and portfolio](https://zhouyixiaoxiao.com/) · [GitHub](https://github.com/zhouyi-xiaoxiao).
