# Files, the web, the clipboard and the clock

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

All values are texts. `set_setting` can stand in every frame, because the same value again does nothing. A change is saved half a second later, and what is left when the window closes. The file is `settings.txt` in a folder with the app's name, in `%APPDATA%`. When it couldn't be read or saved, `settings.problem` says why, and the app goes on without it. Two copies of the app can be open: each saves only what it changed itself, and sees the other's values from then on. Programs that a script tries begin without settings and save none.

`noice.app_folder("My notes")` gives that folder, for files that the app keeps by itself. `noice.open_settings_in(window, "settings.txt")` takes a file of your own, such as next to the program. Passwords don't belong into either, because every program of the person can read them.

## PDF and printing

Invoices, reports and tickets are pages of a PDF. A page takes the same widgets as a window, in a `Ui` of its own: labels, words, tables, charts, Markdown, icons, pictures, lines and shapes. Texts stay texts, which a person can search and copy, and all but pictures is sharp in every size. Links in Markdown can be clicked.

```
use noice

fn main()
  let window = noice.open_app("Invoice", 300, 120)
  let ui = noice.Ui()
  let said = ""
  while noice.next_frame(window, ui, [])
    if noice.main_button(ui, "Print")
      save_invoice(window, ui) else problem
        said = problem.message
    noice.label(ui, said, 1.0)

fn save_invoice(window: noice.Window, ui: noice.Ui) or mistake
  let rows = [["Paper", "2", "7.00"], ["Pens", "10", "12.50"]]
  let paper = noice.new_paper(ui, "a4")
  paper.title = "Invoice 8"
  let sheet = noice.Ui()
  while noice.fill_page(paper, sheet, [])
    noice.label(sheet, "Invoice 8", 2.0)
    noice.words(sheet, "Thank you for your order.", sheet.front)
    noice.table(sheet, noice.Table(), ["What", "Count", "Price"], rows)
  try noice.save_pdf(window, paper, "invoice.pdf")
  noice.open_file("invoice.pdf")
```

To print, open the file as above: the program that shows it can print it.

What is in the `while` can run more than once for a page, until everything has its place. So don't count anything up in it, and set what the page changes to the same value each time. The next `while` with the same paper is the next page. 96 dots are an inch: an "a4" is 794 wide and 1123 high, and 60 stay empty on each side unless `paper.margin` says something else.

A table is as high as its rows here, and a long text in a cell breaks into lines, because nobody can scroll on paper. A long table goes on with the next page through `table_from`, and a long text through `rich_from`. Both draw what still fits and give back where the next page goes on, or -1 at the end:

```
let report = read_file("report.md") else ""
let paper = noice.new_paper(ui, "letter")
let sheet = noice.Ui()
let from = 0.0
while from >= 0.0
  let next = from
  while noice.fill_page(paper, sheet, [])
    next = noice.rich_from(sheet, report, from)
  from = next
let long = noice.Table()
let row = 0
while row >= 0
  let next = row
  while noice.fill_page(paper, sheet, [0.0, 16.0])
    next = noice.table_from(sheet, long, ["Name", "Count"], rows, row)
    noice.words_right(sheet, f"Page {length(paper.pages) + 1}", sheet.quiet)
  row = next
```

No row is cut in two. Only one that is higher than a whole page ends with "...". The columns are as wide on each page, and at least as wide as their longest word, unless `parts` says something else. `sort`, `right`, `colors` and `strong` of the table count too. With `lines=2`, rows stay equally high in `noice.table`, and `rows_left` says how many of those still fit.

The page is white with black texts in the font of `ui`. For other colors, call `noice.set_theme(sheet, ...)`, and for other letters set `sheet.font`, both before the first page. A canvas or a painting on a page has to stay until `save_pdf` is done, because its picture is read there. A color over a picture only makes it paler.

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

`noice.moment_at("2026-12-24", "18:00")` goes from a date and a time of day to a number as in `file_time`, for an alarm or for how long something takes, and `noice.moment_now()` is right now. The difference of two is right on days when the clock changes too:

```
let begins = noice.moment_at("2026-12-24", "18:00")
let ends = noice.moment_at("2026-12-25", "01:30")
app.said = f"{(ends - begins) // 60000} minutes"
if noice.moment_now() >= begins
  app.said = "It has begun"
```

A time that doesn't exist, such as 2:30 when the clock goes from 2 to 3, comes an hour later. Of one that comes twice, it is the first. When the date or the time isn't right, it is 0.

[WIDGETS.md](WIDGETS.md#dates-and-times) has boxes for dates and times, and how to count with them.

## Other programs

A tool that takes a while, such as one that converts a film, tests a program or talks to a server, runs beside the app. `start_program` takes its name and what comes after it as a list, so spaces need no quotes, and the folder it works in, or `""`. The window stays alive meanwhile, and the app gets a frame whenever the program says something or ends:

```
if app.job == 0 and noice.button(ui, "Show the changes")
  app.log = ""
  app.job = noice.start_program(window, ["git", "log", "--oneline"], "") else problem
    app.said = problem.message
    return
if app.job > 0
  app.log += noice.program_text(window, app.job)
  if noice.button(ui, "Stop")
    noice.stop_program(window, app.job, false)
  if not noice.is_running(window, app.job)
    app.said = f"It ended with {noice.program_code(window, app.job)}"
    app.job = 0
noice.reader(ui, app.log)
```

- `program_text` gives what is new since the last call, with the mistakes that the program printed. Ask for it before `is_running`, so that the last lines aren't lost.
- The code is 0 when all went well. On Linux it is below 0 when something stopped the program.
- `start_program` fails when there is no such program. For a whole line as in a terminal, use `["sh", "-c", line]`, or `["cmd", "/c", line]` on Windows. Never put a text from a stranger into such a line.
- On Windows, a bare name such as `"git"` stands for a program of Windows itself or one in the `PATH`. One that lies beside the app needs its path, such as `"tools\\convert.exe"`, so that a program beside a document from a stranger never runs by accident.
- `start_talk` is for a program that waits for input. `noice.tell_program(window, job, "1 + 2\n")` sends it some, and `noice.end_telling(window, job)` says that nothing more comes.
- `stop_program` and closing the window ask the program to end, and what it started itself too. On Windows they end at once. Elsewhere a program can still say no, unless `stop_program` has `true` at the end.
- A `.bat` or `.cmd` file on Windows can't take a text with a quote, `%`, `&`, `|`, `<`, `>`, `^`, `!` or a new line, because `cmd` would read them as orders. `start_program` fails then.
- Noira has no threads, so an app with long work of its own can start itself once more, with a word that `args()` finds.

[runner.na](https://github.com/Noiraverse/Noice/blob/main/runner.na) is a whole app with it.

## The web

`ask_web` asks a website for something, and the window goes on meanwhile. `web_answer` says in each frame whether the answer is there:

```
if app.job == 0 and noice.button(ui, "Look")
  app.job = noice.ask_web(window, "https://api.github.com/repos/Noiraverse/Noice") else problem
    app.said = problem.message
    return
let answer = noice.web_answer(window, app.job)
if answer.done
  app.job = 0
  app.said = f"{answer.status} {answer.problem}"
  if answer.status == 200
    let data = try noice.read_json(answer.body)
    let stars = noice.json_number(data, noice.json_at(data, 0, "stargazers_count"), 0.0)
    app.said = f"{stars} stars"
```

- `status` is what the server said: 200 is good, 404 means that there is no such page. It is 0 when no answer came, and `problem` says why, for example when the computer is offline.
- An answer comes once. It can have 16 MB. `noice.save_web(window, address, file)` puts a larger one, or a picture, into a file, which changes only when all of it has arrived. It stops at 1 GB, so that a server can't fill the disk. Set `window.most_saved` to another number of bytes, or to 0 for no limit.
- `noice.send_web(window, "POST", address, ["Content-Type: application/json"], body)` sends something. The lines are for the head, such as `"Authorization: Bearer " + key`.
- When a page has moved, `ask_web` goes on to the new address by itself. `send_web` does so only when its lines hold nothing but `Accept`, `Accept-Language`, `Accept-Encoding`, `Cache-Control`, `Content-Type` or `User-Agent`, because a key in another line would go to a server that it isn't for. Otherwise `answer.moved` has the new address, and the program can ask there if it trusts it.
- A server that says nothing for five minutes is given up, and `problem` says so.
- `stop_program` with the same number stops waiting, and closing the window does too. `noice.is_running` is true as long as it waits.
- Only addresses with http:// and https:// work. The program `curl` does the asking. Windows 10 and later have it. On some Linux systems people have to install it first, and `problem.message` says so.

## JSON

`read_json` reads a text, and gives a mistake with the place when something is wrong in it. Every value then has a number. 0 is the whole, and -1 stands for one that isn't there. In -1 there is nothing either, so a whole path needs no checks between:

```
let data = try noice.read_json("{\"town\": \"Huế\", \"days\": [{\"warm\": 24.5}, {\"warm\": 26}]}")
app.name = noice.json_text(data, noice.json_at(data, 0, "town"))
for day in noice.json_all(data, noice.json_at(data, 0, "days"))
  push(app.heat, noice.json_number(data, noice.json_at(data, day, "warm"), 0.0))
```

`json_kind` says what a value is, and `json_name` which name it has in its object. A `number` has about seven digits, so take long ones, such as those that name a thing, with `json_text`, or `int` of it. To write JSON, put it together and let `json_quoted` write each text:

```
let body = "{\"name\": " + noice.json_quoted(app.name) + f", \"page\": {app.page}" + "}"
```

`json_lines(data, 0)` gives it back with a line for each value, for people to read. [asks.na](https://github.com/Noiraverse/Noice/blob/main/asks.na) is a whole app for trying out web services.

`noice.copy_text` and `noice.copied_text` use the clipboard, and `noice.open_link` opens a page in the browser or a new mail. It does nothing with other addresses. `noice.open_file("report.pdf")` opens a file or a folder with the program that the system has for it. That starts programs too, so don't give it a name that came from someone else.

A picture can go to another program and come from one. `copy_painting` is false when the system didn't take it:

```
let art = noice.load_painting(window, "cat.png") else noice.Painting()
noice.copy_painting(window, art)
let pasted = noice.copied_painting(window) else noice.Painting()
if pasted.w > 0
  app.said = f"{pasted.w} by {pasted.h} dots"
```

`copied_painting` fetches the whole picture, so call it when the person pastes. `noice.picture_copied(window)` only says whether there is one, and is quick enough for every frame.

`noice.tell_person(window, "Export", "The film is ready.")` shows a message of the system, which the person also sees while they use another program. Keep it for the end of something long, and use `noice.notice` for all that happens in front of them. It has the title of the window as its program, and as its own title when that is empty. It is false when the system has no way to show it, but true says only that the system got it. On a Mac, an app from `noira build main.na --for mac --out Notes.app` sends it in its own name. macOS asks the person the first time whether the app may do that. That first message, those of a program without an app, and those that come while the app is in front are in the name of the Script Editor. The person can turn off both in the settings.
