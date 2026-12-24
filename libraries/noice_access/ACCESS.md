# Screen readers

A blind person uses an app with a screen reader: Orca on Linux, Narrator or NVDA on Windows. It speaks the widget that has the keys, the letters that are typed and what the app announces. `noice_access` hands a Noice app to these programs. It is an extra, so an app that doesn't ask for it stays as small and as fast as before.

## Switch it on

Three steps by hand, because `noi add` doesn't know this extra yet:

1. Copy the folder `libraries/noice_access` of Noice into the `libraries` of your project, next to `noice`. Take it from the same version of Noice.
2. Build the helper once with `access/build.sh` of Noice (see `access/README.md`), or take the archive for your system from where you got Noice.
3. Put `libnoice_access.so` (Linux) or `noice_access.dll` (Windows) next to the built app, with `LICENSES.txt` as `noice_access-licenses.txt`.

```
use noice
use noice_access

fn main()
  let window = noice.open_app("Notes", 640, 480)
  let ui = noice.Ui()
  noice_access.turn_on(window, ui)
  while noice.next_frame(window, ui, [])
    ...the widgets...
    noice_access.update(window, ui)
```

Two lines: `turn_on` once after `open_app`, and `update` in every frame after the last widget. With a loop of your own, call `update` before or after `noice.finish`.

The helper is 2.0 MB on Linux and 0.5 MB on Windows, and its license file has to stay with it wherever the app goes. Without the helper next to it the app doesn't start. While no screen reader runs, a frame takes about 0.04 thousandths of a second longer.

- `turn_on(window: noice.Window, ui: noice.Ui)`: begins to answer screen readers, which call the window by its title
- `update(window: noice.Window, ui: noice.Ui)`: tells them what this frame shows, and does what they asked for
- `announce(what: text)`: something to say that isn't a widget, such as "Saved"
- `listens() -> bool`: whether a screen reader is listening right now

## What a program has to do

Noice knows most names by itself: a button is called by what is on it, a check box and a slider by their text, a text box by its hint or the text before it. Four things are left to the program.

1. **Name what has no name.** A text area, a code box, a dropdown, a choice, a table and a tree have no text of their own, and so does a button that only shows a picture. Say `noice.named(ui, "Note")` right after the widget. Without it the reader says only "entry" or "table".

   ```
   note = noice.area(ui, note)
   noice.named(ui, "Note")
   ```

2. **Say what happened.** A blind person doesn't see a line at the bottom change to "Saved" or a box turn red. `noice.notice(ui, "Saved")` is spoken by itself. Everywhere else, call `noice_access.announce("Saved")` where the app shows the result of something, and for mistakes too: `announce("The date is missing")`.

3. **Don't say it with color or place alone.** "The red rows are late" needs the word "late" in the row. A picture that means something needs `noice.named`.

4. **Give drawings a text.** What a program draws itself with `draw` calls, a chart, a board or 3D isn't read. Put the same facts into a text or a table beside it.

Everything else comes from Noice: every widget is reached with Tab, menus open with Alt and their letter, and dialogs keep the keys until they close.

## What the reader says

| Widget | What Orca says, for example |
|---|---|
| button, link | "Delete push button" |
| check box | "Sound check box checked" |
| choice | "Color panel, Green selected radio button" |
| dropdown | "Fruit combo box, Apple", and the items while it is open |
| slider, number box | "Size slider 3", "Count 5 spin button" |
| text box, password box | "Name entry Lan", each typed letter, and letters, words and lines at the cursor. A password is never handed over |
| text box with suggestions | the same, and with the down arrow each item: "Hà Nội" |
| text area, code box | the line when the cursor moves up or down, the word with Ctrl and an arrow |
| date and time box | "Date entry 2026-12-24" |
| tabs | "Lists page tab" |
| fold | "More push button, closed" |
| list | "List with 4 items, Milk" |
| table | the whole row: "Minh, Hà Nội" |
| tree | "Documents, open folder, level 1" |
| menu | "File menu, New", with the shortcut |
| dialog | "Delete dialog, Delete this note?", and only what is in it until it closes |

## Try it

On Linux, start Orca (`orca`, on Ubuntu `sudo apt install orca`), then the app, and use it with the screen switched off or your eyes closed: Tab through everything, type, open a menu, answer a dialog. Whatever you can't follow, a blind person can't either.

Without a screen reader, the step `show` of a script (see SCRIPTS.md) lists every widget with its name. A widget that has no name in quotes there, such as `table = "3 rows"`, has none for the reader either, and needs `noice.named`.

## Limits

- One window per app is read, the one given to `turn_on`.
- A table is read row by row, not cell by cell.
- A tree says how deep an entry is and whether it is open in words, in English.
- The Windows part is built and starts, but nobody has listened to it with Narrator or NVDA yet.
- There is no helper for Macs.

## Where the helper comes from

The helper is written in Rust and is in the folder `access` of Noice. It uses [AccessKit](https://github.com/AccessKit/accesskit) 0.25.2 (MIT or Apache-2.0), which egui and Slint use too, with exact versions of all 88 packages in `Cargo.lock`. `access/build.sh` builds both files from them and gives the same bytes on every machine. `noice_access-licenses.txt` has the license of every package that is built in.
