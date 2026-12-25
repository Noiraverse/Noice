# The helper for screen readers

This folder builds the file that the library `noice_access` needs next to an app: `libnoice_access.so` for Linux and `noice_access.dll` for Windows. It hands the widgets of a Noice app to screen readers, Orca through AT-SPI and Narrator or NVDA through UI Automation, and gives back what they ask for. Noice itself doesn't use it, so an app without `use noice_access` has nothing of it. `libraries/noice_access/ACCESS.md` is the page for people who write apps.

## Build

```
./build.sh
```

It runs on Linux with rustup and mingw-w64 (Ubuntu: `sudo apt install gcc-mingw-w64-x86-64`), and writes into `out`:

| File | What is in it | Size |
|---|---|---|
| `noice_access-0.1.0-linux-x64.tar.gz` | `libnoice_access.so` (2.0 MB), `LICENSES.txt` | 0.90 MB |
| `noice_access-0.1.0-windows-x64.zip` | `noice_access.dll` (0.48 MB), `LICENSES.txt` | 0.25 MB |
| `noi.txt` | the lines for Noice's `noi.txt`, with the fingerprints of both archives | |

The same sources give the same archives, byte for byte: built in two folders with two places for Cargo's files, both had the same SHA-256. Three things make that so. `rust-toolchain.toml` names the Rust (1.97.0), `Cargo.toml` names AccessKit's versions exactly and `Cargo.lock` holds the fingerprint of every package, and `build.sh` keeps the machine's folder names and the time out of the files.

For a quick try on Linux, `cargo build --release --locked` and a copy of `target/release/libnoice_access.so` next to the app are enough.

## Where it comes from

The helper is about 900 lines in `src/lib.rs`. The work is done by [AccessKit](https://github.com/AccessKit/accesskit), which egui, Slint and Bevy use too.

| Package | Version | For | License |
|---|---|---|---|
| accesskit | 0.25.2 | both | MIT or Apache-2.0 |
| accesskit_consumer | 0.39.3 | both | MIT or Apache-2.0 |
| accesskit_unix | 0.24.2 | Linux | MIT or Apache-2.0 |
| accesskit_atspi_common | 0.21.2 | Linux | MIT or Apache-2.0 |
| atspi | 0.29.0 | Linux | Apache-2.0 or MIT |
| zbus | 5.19.0 | Linux | MIT |
| accesskit_windows | 0.35.3 | Windows | MIT or Apache-2.0 |
| windows | 0.62.2 | Windows | MIT or Apache-2.0 |

All come from crates.io. The file for Linux is made of 88 packages and the one for Windows of 24. All can be used under the MIT license but two: one is under Zlib, and one adds the Unicode-3.0 license for its data. None asks for the source of an app.

`licenses.py` writes `LICENSES.txt` for each system: the name, version and license of every package that is built in, and each license text once. The texts come from the packages' own files. AccessKit's packages come without them, so `licenses/` holds its two texts from https://github.com/AccessKit/accesskit. An app has to ship that file with the helper, next to it as `noice_access-licenses.txt`.

## What it offers

| Function | What it does |
|---|---|
| `noice_access_start(title, window)` | Begins to answer screen readers. `window` is the HWND on Windows, and isn't used on Linux |
| `noice_access_listens()` | 1 while a screen reader asks |
| `noice_access_update(read, x, y, w, h, front)` | Takes what `noice.read_out` says about a frame, and where the window is |
| `noice_access_say(what)` | Something for the reader to say that isn't a widget |
| `noice_access_asked(into, size)` | What a reader asked for: `focus 3`, `press 3` or `cursor 3 10 4` |

Noira can't be called back, so the app asks in every frame.

**Linux** answers on a thread of its own, over D-Bus. **Windows** asks the window itself with the message WM_GETOBJECT, so the helper reads the window's messages before Noice does, and puts the reader from before back when the window closes. AccessKit's own way to do that only works on a window that nobody has seen yet, and a Noice window is already open, so the helper has its own.

## What the kinds of Noice become

`src/lib.rs` turns each line of `read_out` into a part of AccessKit's tree. A menu, a dropdown, tabs, a choice, a table and a tree are one widget for Noice, with their items as texts inside. The helper makes parts of them: a menu bar with menus and items, a list with options, a table with rows and cells, a tree with entries. The keys of such a widget go to the part that Enter would take, which Noice marks as "chosen". While a dialog is open, only the dialog is handed over. A long text is cut into lines and runs of at most 200 letters, because AccessKit wants every letter's size in bytes.

## How it was tried

On Linux with Orca 46.1 on a virtual desktop: every kind of widget in `try/all.na` by keys, with what Orca said written to a log (`try/orca-walk.txt`), and `try/test_notes.py`, which asks over AT-SPI what a screen reader asks: names, kinds, states, the text at the cursor by letter, word and line, moving the cursor, pressing.

For Windows, built from Linux and started under Wine 9.0 with `try/windows/t.c`: the DLL loads, refuses a number that isn't a window, takes over a window that is already shown, answers WM_GETOBJECT by building the tree, raises the events for keys and for `say`, and lets go when the window closes. Wine 9.0 can't read AccessKit's tree as a client, so what Narrator and NVDA say is still open. `t.exe` on a real Windows prints the whole tree and presses a button through UI Automation.
