# Files, the clipboard and the clock

[Dialogs](#dialogs) · [saving](#saving) · [settings](#settings) · [files that grow](#files-that-grow) · [folders](#folders) · [deleting, moving and copying](#deleting-moving-and-copying) · [the clock](#the-clock) · [other programs](#other-programs)

## Dialogs

Dialogs for files need `ui.font = font`, once before the loop, and a `noice.Files()` that the program makes there too. Each gives back 0 when something was chosen, 1 for Cancel and -1 for nothing so far. What was chosen is in `files.file`, with its whole path. The list at the end says which files it shows, and `[]` shows all:

```
if app.opens
  let answer = noice.ask_open(ui, files, "Open a picture", [".png", ".jpg"])
  if answer >= 0
    app.opens = false
  if answer == 0
    open_file(files.file)
if app.saves
  let answer = noice.ask_save(ui, files, "Save the text", [".txt"])
  if answer >= 0
    app.saves = false
  if answer == 0
    noice.save_text(files.file, app.notes) else problem
      app.said = problem.message
```

`ask_save` asks before it gives back a file that is there already, and adds the first end when the name has none. An end that the person typed stays, so with `[".csv"]`, "list" becomes "list.csv" and "list.txt" stays as it is. Set `files.name` before to suggest a name. `noice.ask_folder(ui, files, "Where to?")` chooses a folder. With `noice.Files(several=true)`, the person can open several files, and `files.files` has all of them. `files.folder` is where the dialog begins and where the person went.

## Saving

`save_text` writes a new file first, which then takes the place of the old one. So the old text stays when the disk is full. The file keeps its rights, and a locked one is a mistake. In a folder where the program can't make a new file, it can't save either. `file_time` says when a file was changed. This notices that another program wrote into the open file:

```
if window.woke and noice.file_time(app.file) != app.time
  app.said = "Another program changed this file"
```

`window.woke` is true when the person comes back to the window. Set `app.time = noice.file_time(app.file)` each time the app reads or saves the file.

## Settings

This keeps what the person chose for the next time. The window also opens where it was and as large, or fills the screen again. Call `open_settings` right after opening the window:

```
use noice

fn main()
  let window = noice.open_app("My notes", 640, 400)
  let settings = noice.open_settings(window, "My notes")
  let ui = noice.Ui()
  let name = noice.setting(settings, "name", "")
  let dark = noice.setting(settings, "dark", "true") == "true"
  let size = number(noice.setting(settings, "size", "0.5")) else 0.5
  while noice.next_frame(window, ui, [])
    name = noice.edit(ui, name, "Your name")
    dark = noice.check(ui, "Dark", dark)
    size = noice.slider(ui, "Size", size, 0.0, 1.0)
    noice.set_setting(settings, "name", name)
    noice.set_setting(settings, "dark", text(dark))
    noice.set_setting(settings, "size", text(size))
```

All values are texts. `set_setting` can stand in every frame, because the same value again does nothing. A change is saved half a second later, and what is left when the window closes. The file is `settings.txt` in a folder with the app's name, in `%APPDATA%` on Windows and `~/.local/share` on Linux. When it couldn't be read or saved, `settings.problem` says why, and the app goes on without it. Two copies of the app can be open: each saves only what it changed itself, and sees the other's values from then on. Programs that a script tries begin without settings and save none.

`noice.app_folder("My notes")` gives that folder, for files that the app keeps by itself. `noice.open_settings_in(window, "settings.txt")` takes a file of your own, such as next to the program. Passwords don't belong into either, because every program of the person can read them.

## Files that grow

A file that grows, such as a log, needn't be read again each time. `read_from` gives what came after a place, and the place for the next time. It never gives half a letter, but the last line can be there only in part. When the file became shorter, `again` is true, and `text` is all of it:

```
let new = noice.read_from("app.log", app.place) else noice.Grown(place=app.place)
if new.again
  app.log = ""
app.log += new.text
app.place = new.place
```

## Folders

`read_folder` gives everything in a folder with its `name`, `size` in bytes and `time`, and says whether it is a `folder` and whether it is `hidden`. Use it in place of `list_folder` when the program needs more than the names. For a folder with 23,000 entries on Windows, that takes a fraction of a second, and asking for each name takes seconds:

```
let largest = noice.FolderEntry()
let entries = noice.read_folder("samples") else []
for each in entries
  if each.size > largest.size
    largest = copy(each)
app.said = f"{largest.name} has {largest.size} bytes"
```

An entry with `link` only leads to a file or folder somewhere else, and `folder`, `size` and `time` are about what is there. A program that goes through folders in folders should leave links out, because they can lead anywhere, also back to where it began.

The entries come in the order that people expect, with "r2.txt" before "r10.txt". For names from elsewhere, `noice.sort_key(name)` gives a text to sort by, which can be a field of a record: `sort(files, by=key)`.

## Deleting, moving and copying

When a person presses "Delete", put the file into the trash. They can get it back there:

```
let old = "samples/old.txt"
if noice.button(ui, "Delete")
  noice.to_trash(old) else problem
    app.said = problem.message
```

| Function | What it does |
|---|---|
| `noice.to_trash(path)` | Puts a file or folder into the system's trash. Disks in a network often have none, which is a mistake |
| `noice.delete_all(path)` | Deletes a file, or a folder with everything in it, for good |
| `noice.move_file(from, to)` | Moves or renames a file or folder, also to another disk |
| `noice.copy_file(from, to)` | Copies a file, or a folder with everything in it |
| `noice.is_link(path)` | Whether the path is itself a link |

All of them work with files and with folders, and each can go wrong, so it needs an `else`. `to` is always the whole new path with the name, and not the folder to put it into:

```
let name = "cat.png"
noice.move_file("samples/" + name, "samples/pets/" + name) else problem
  app.said = problem.message
```

- **Nothing is replaced.** When something with the new name is there already, it stays, and it's a mistake. Noira's own `rename_file` and `write_file` replace it without a word.
- **They never go through a link.** When a folder is deleted, the links in it go, and what they lead to stays. When a file itself is a link, `copy_file` copies what is in the file. Folders with links in them can't be copied on Windows.
- The top of a disk and the person's own folder can't be moved or deleted.
- `noice.why_kept(path, "")` says beforehand why something can't go, or "". When the system can't say what the folders around the person's own one are, as on some shares in a company, nothing can be deleted or moved at all.
- When `delete_all` stops in the middle of a folder, a part of it is gone already. A copy that stops leaves nothing behind.
- The window waits until it is done. A folder of a few hundred megabytes on the same disk takes no time to move, but some to copy.

## The clock

`noice.now()` is the date and the time of day, and `noice.moment_of(noice.file_time(file))` those of a file:

```
let now = noice.now()
let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
app.said = f"{days[now.weekday - 1]}, {now.hour}:{now.minute}, {now.day}.{now.month}.{now.year}"
```

[WIDGETS.md](WIDGETS.md#dates-and-times) has boxes for dates and times, and how to count with them.

## Other programs

`noice.copy_text` and `noice.copied_text` use the clipboard, and `noice.open_link` opens a page in the browser or a new mail. It does nothing with other addresses. `noice.open_file("report.pdf")` opens a file or a folder with the program that the system has for it. That starts programs too, so don't give it a name that came from someone else.
