# Files, the clipboard and the clock

[Dialogs](#dialogs) · [saving](#saving) · [settings](#settings) · [files that grow](#files-that-grow) · [folders](#folders) · [the clock](#the-clock) · [other programs](#other-programs)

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
