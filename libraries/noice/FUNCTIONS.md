# How to write programs with Noice

The first half of this page is enough for most apps: [the form of an app](#the-form-of-an-app), [what to know](#what-to-know) and [trying it](#try-it-without-a-screen). After it comes [every function](#every-function), sorted by task. The details are in files of their own next to this one, so read only those that your program needs:

| File | What is in it |
|---|---|
| [WIDGETS.md](WIDGETS.md) | Layouts, widgets, dialogs, dates, Markdown, dragging, keys, themes |
| [TEXT.md](TEXT.md) | Text areas, undo, "Find", programs and logs, fonts and languages |
| [TABLES.md](TABLES.md) | Tables, trees and charts |
| [FILES.md](FILES.md) | File dialogs, saving, PDF and printing, logs that grow, folders, the clipboard, the clock |
| [DRAWING.md](DRAWING.md) | Widgets and shapes at places of your own, pictures, photos, painting |
| [WINDOWS.md](WINDOWS.md) | How a frame works, things that move, a loop of your own, several windows |
| [3D.md](3D.md) | Models, the camera and shaders |
| [SOUND.md](SOUND.md) | Sounds and music |
| [SCRIPTS.md](SCRIPTS.md) | Every step of a script, and tests |

## The form of an app

This is a whole program: a list of tasks that saves itself.

```
use noice

record Task what="" done=false

record App tasks:[Task] new="" said=""

fn main()
  let window = noice.open_app("Tasks", 420, 360)
  noice.set_smallest(window, 300, 200)
  let ui = noice.Ui()
  let app = App()
  load(app)
  # From top to bottom: a row, a list that gets the room that is left, and a line of text.
  while noice.next_frame(window, ui, [-1.0, 0.0, -1.0])
    page(ui, app)

fn page(ui: noice.Ui, app: App)
  noice.start_row(ui, [0.0, 80.0])
  app.new = noice.edit(ui, app.new, "What is to do?")
  let enter = noice.entered(ui)
  if (noice.main_button(ui, "Add") or enter) and trim(app.new) != ""
    push(app.tasks, Task(what=trim(app.new)))
    app.new = ""
    save(app)
  noice.end_row(ui)
  noice.start_list(ui)
  let gone = -1
  for i, task in app.tasks
    # A name that stays with the task, so that clicks and keys stay with it when others go.
    noice.set_name(ui, task.what)
    noice.start_row(ui, [0.0, 70.0])
    let done = noice.check(ui, task.what, task.done)
    if done != task.done
      task.done = done
      save(app)
    if noice.button(ui, "Delete")
      gone = i
    noice.end_row(ui)
  noice.set_name(ui, "")
  noice.end_list(ui)
  if gone >= 0
    remove(app.tasks, gone)
    save(app)
  noice.words(ui, app.said, ui.quiet)

fn load(app: App)
  let source = read_file("tasks.txt") else ""
  for line in lines(source)
    if length(line) > 2
      push(app.tasks, Task(what=slice(line, 2, length(line)), done=starts_with(line, "x")))

fn save(app: App)
  let out = ""
  for task in app.tasks
    if task.done
      out += "x "
    else
      out += "- "
    out += task.what + "\n"
  app.said = f"{length(app.tasks)} tasks, saved"
  noice.save_text("tasks.txt", out) else problem
    app.said = problem.message
```

This builds it. Without `--window`, it has a console for what it prints:

```sh
noira build tasks.na --window --out tasks.exe
```

To give the app to someone, put `libraries/noice/NOTICES.txt` next to it. The app needs no other file. Our own code asks nothing of you, but the letters, the Unicode data and some other parts come from others, and this file has their licenses.

## What to know

1. **Every frame asks for every widget.** A widget draws itself and gives back its value, changed or not. Keep the values in a record and hand them in again. Only a `noice.Table()`, a `noice.Tree()`, a `noice.Files()`, a `noice.Still()` and what is loaded from files are made once, before the loop.
2. **The list of a layout is a promise.** `[-1.0, 0.0, -1.0]` means that exactly three things come. `-1.0` is as high as what is in that part, parts with `0.0` share what is left, and any other number is a height. In a row the numbers are widths, such as `[120.0, 0.0]`, and `-1.0` isn't for those. The program stops with a message when more or fewer come, so call `noice.skip(ui)` for a part that is empty this time. With `[]`, any number of things can come, and each gets the size that it needs. Buttons and text boxes are 26 high and a line of text 16, but only with letters of the usual size, so `-1.0` is better than writing that down.
3. **Numbers need their point**, as in `26.0`. Only what counts something has none, such as the size of a window or the item that is chosen.
4. **The order is `ui`, the name, the value, the limits:** `check(ui, "Done", done)`, `slider(ui, "Size", size, 0.0, 10.0)`. In `edit(ui, value, hint)`, `suggest` and `password`, the value comes first.
5. **Enter in a text box** is `noice.entered(ui)`, asked right after that box. The box keeps the keys, so the person can type the next thing.
6. **Rows that come and go** need `noice.set_name(ui, something_that_stays)` before each and `noice.set_name(ui, "")` after the last. Otherwise two buttons "Delete" are the same one for Noice.
7. **The first widget has the keys** when the app starts. When that is a text box, the person can type at once, and Enter leaves the keys there. When a button comes first, the button has them, and `noice.focus_next(ui)` right before the text box in the first frame gives them to it. After a click on a button, they are at the button. To give them back, keep a bool such as `app.again`, set it to true at the click, and write this right before the text box, where the next frame finds it: `if app.again`, then `noice.focus_next(ui)` and `app.again = false`.
8. **Dialogs come last in the frame.** Keep a bool, call `ask` while it is true, and act when the answer is 0 or more.
9. **A shortcut** is `if noice.shortcut(ui, "Ctrl+S")`, after the widgets. It is quiet while a dialog is open, and when a widget used the key. `ui.ctrl and ui.key == "S" and ui.modal < 0` says the same. The key Enter is called `"Return"`, and with Ctrl it types no new line in a text area, so `ui.ctrl and ui.key == "Return"` can send what is written there.
10. **Colors** come from the theme: `ui.front` for text and `ui.quiet` for text that matters less. `noice.rgb(220, 60, 60)` makes others.
11. **The program sleeps** until something happens. For a clock, put what changes into `if noice.every(window, 1.0)`. For something that moves, set `ui.soon = 1` in each frame and move it by `speed * noice.frame_seconds(window)`. After a click or a key, one more frame comes by itself, so what your program changed is on the screen at once and needs no `ui.soon`.
12. **Letters** are those of the system, 13 large. For larger ones, write `ui.font = noice.system_letters(window, 16.0)` once before the loop, and the widgets grow along.
13. **Files** are read with Noira's `read_file` and written with `noice.save_text`, and both need an `else`. `lines(source)` takes away the `\r` of files from Windows, and `split(source, "\n")` doesn't.

A form has the names at the left of its boxes. With `[]`, boxes that follow each other begin at the same place, whatever the names are:

```
use noice

record Person name="" city="" age=30.0 news=true

fn main()
  let window = noice.open_app("Person", 360, 190)
  let ui = noice.Ui()
  let one = Person()
  let said = ""
  while noice.next_frame(window, ui, [])
    noice.start_row(ui, [])
    noice.label(ui, "Name", 1.0)
    one.name = noice.edit(ui, one.name, "")
    noice.end_row(ui)
    noice.start_row(ui, [])
    noice.label(ui, "City or town", 1.0)
    one.city = noice.edit(ui, one.city, "")
    noice.end_row(ui)
    one.age = noice.number_box(ui, "Age", one.age, 0.0, 120.0, 1.0)
    one.news = noice.check(ui, "Send me news", one.news)
    if noice.main_button(ui, "Send")
      said = f"Thank you, {one.name}"
    noice.words(ui, said, ui.quiet)
```

This app asks before it closes with something unsaved. While `window.asks` is true, the window stays when the person closes it, and `window.closes` is true for one frame. `window.quits = true` ends the loop:

```
use noice

fn main()
  let window = noice.open_app("Note", 400, 300)
  let ui = noice.Ui()
  let note = read_file("note.txt") else ""
  let saved = copy(note)
  let asks = false
  let said = ""
  while noice.next_frame(window, ui, [0.0, -1.0, -1.0])
    note = noice.area(ui, note)
    let saves = noice.main_button(ui, "Save") or ui.ctrl and ui.key == "S" and ui.modal < 0
    noice.words(ui, said, ui.quiet)
    if window.closes
      asks = true
    let leaves = false
    if asks
      let answer = noice.ask(ui, "Save the note?", "What you wrote is lost otherwise.", ["Save", "Leave", "Cancel"])
      if answer >= 0
        asks = false
      saves = saves or answer == 0
      leaves = answer == 0 or answer == 1
    if saves
      said = "Saved"
      noice.save_text("note.txt", note) else problem
        said = problem.message
        leaves = false
      if said == "Saved"
        saved = copy(note)
    window.asks = note != saved
    window.quits = leaves
```

## Try it without a screen

An AI that writes an app can also use it. Write what a person would do into a file:

```text
show
click What is to do?
type Buy milk
click Add
expect 1 tasks, saved
save after.png
```

Then start the app with the name of that file in `NOICE_SCRIPT`. It needs no change for that, and ends after the last step. In PowerShell, `$env:NOICE_SCRIPT = "steps.txt"` comes first:

```sh
NOICE_SCRIPT=steps.txt ./tasks
```

`show` prints each widget with its name, its value and its place, so it's the first thing to try when a click finds nothing. `faults` finds texts that are cut, widgets that lie on each other and colors that are hard to read. `save` makes a picture. `expect` ends the app with the exit code 1 when the text isn't on the screen. The other steps are in [SCRIPTS.md](SCRIPTS.md).

```text
text box "What is to do?" at 10,10 314x26, has the keys
button "Add" at 330,10 80x26
```

## Every function

In a program, all names start with `noice.`. Here, what has no type is a `number`, `ui` is a `noice.Ui`, `window` a `noice.Window` and `font` a `noice.Shapes`. What ends with `or mistake` needs an `else` or a `try`. Places count from the top left.

### The program

- `open_app(title: text, w: int, h: int) -> Window`: a window for widgets, `w` by `h` large
- `open_quick(title: text, w: int, h: int) -> Window`: the same without the graphics card, for small programs that should start fast
- `next_frame(window, ui, parts: [number]) -> bool`: shows the last frame and starts the next one, until the person closes the window. The numbers are the heights of the parts
- `every(window, seconds) -> bool`: true once in so many seconds, for a clock or a measurement
- `frame_seconds(window) -> number`: since the last frame, for what moves
- `screen_rate(window) -> int`: how many pictures a second the screen shows, such as 60 or 120. 0 when the system doesn't say it
- `smooth(ui, name: text, to, seconds) -> number`: goes to a new value in so many seconds instead of jumping there
- `moves_less(ui) -> bool`: whether the person asked for less motion. `smooth` follows it by itself
- `set_name(ui, name: text)`: says which thing the next widgets belong to, for rows that come and go
- `start_off(ui, off: bool)`, `end_off(ui)`: the widgets up to `end_off` are gray and don't work while `off` is true
- `start_still(ui, part: Still, what: text) -> bool`, `end_still(ui, part: Still)`: builds a part of the window only when `what` changed. See [WIDGETS.md](WIDGETS.md#parts-that-stay-as-they-are)

### Layout

- `start_row(ui, parts: [number])`, `end_row(ui)`: parts from left to right. The numbers are widths
- `start_column(ui, parts: [number])`, `end_column(ui)`: parts from top to bottom inside a row. The numbers are heights
- `start_grid(ui, columns: [number])`, `end_grid(ui)`: fills columns line by line, so that they stand under each other. The numbers are widths, 0 shares what is left, and -1 is as wide as what is in it
- `span_next(ui, columns: int)`: the next widget of a grid gets several columns
- `start_group(ui, name: text, parts: [number])`, `end_group(ui)`: a box with a name around parts from top to bottom
- `start_list(ui)`, `end_list(ui)`: a part that scrolls, with any widgets in it
- `stay_next(ui)`: the next list stays at its end when more comes, as in a chat
- `open_next(ui, down)`: how far down the next list opens the first time
- `pull_next(ui)`: the next list goes on by itself while the mouse is at its upper or lower edge, for something that you drag
- `divider(ui, size, low, high) -> number`: a line that the person drags. Gives the new size of the part before it
- `start_panels(ui, panels: Panels)`, `end_panels(ui, panels: Panels)`: panels that the person can move, as in an editor
- `start_panel(ui, panels: Panels, name: text, where: text, parts: [number]) -> bool`, `end_panel(ui, panels: Panels)`: one of them. "left", "right", "top", "bottom", "middle" or the name of another panel, to be a tab next to it. False when another tab hides it
- `show_panel(panels: Panels, name: text)`: brings it in front of the other tabs
- `panels_text(panels: Panels) -> text`, `panels_from(what: text) -> Panels`: where all panels are, to keep it in the settings
- `skip(ui)`: leaves a part empty
- `next_place(ui, w, h) -> [number]`: takes a part for a drawing of your own: left, top, width and height
- `start_layout(ui, place: [number], parts: [number])`, `end_layout(ui)`: a layout for a loop of your own. `next_frame` has one already
- `start_place(ui, left, top, w, h, parts: [number])`, `end_place(ui)`: a layout at a place of your own, inside of any other. 0 for `h` is as high as needed
- `page(ui, margin) -> [number]`: the place of the whole window for `start_layout`, without the margin

### Widgets

- `button(ui, label: text) -> bool`: true when it was pressed
- `main_button(ui, label: text) -> bool`: the same in the main color. Enter presses it in a dialog
- `high_next(ui, high)`: how high the next button is at least, for fingers
- `icon(ui, file: text) -> text`: an icon from a .svg file as a letter, for the text of any widget: `noice.icon(ui, "save.svg") + " Save"`
- `label(ui, what: text, size)`: a line of text. `size` is 1.0, or 2.0 for a heading
- `words(ui, what: text, color: int)`: text that breaks into lines, such as with the color `ui.front` or `ui.quiet`
- `words_right(ui, what: text, color: int)`: a line that ends at the right edge
- `edit(ui, value: text, hint: text) -> text`: a text box. `hint` stands in it while it is empty
- `entered(ui) -> bool`: true when Enter was pressed in the widget right before
- `wrong_next(ui, wrong: bool)`: a red frame around the next text box
- `password(ui, value: text, hint: text) -> text`: a text box that shows dots
- `eye_next(ui)`: an eye in the next password box, to see the letters
- `area(ui, value: text) -> text`: a text box with many lines
- `check(ui, what: text, value: bool) -> bool`: a box to tick
- `choice(ui, items: [text], chosen: int) -> int`: one of several items that can all be seen. Gives its number from 0
- `dropdown(ui, items: [text], chosen: int) -> int`: one of several items in a list that opens. -1 is none
- `slider(ui, label: text, value, low, high) -> number`: a number on a line
- `tall_slider(ui, label: text, value, low, high) -> number`: a vertical one, as in a mixer, with its name below. It takes the height that is left
- `step_next(ui, step)`: how far an arrow moves the next slider
- `number_box(ui, what: text, value, low, high, step) -> number`: a number with - and +, which can also be typed
- `notice(ui, what: text)`: a short message that goes away by itself, such as "Saved". Call it once
- `notice_with(ui, what: text, button: text) -> int`: the same with a button, such as "Undo". Gives back a number for this message
- `notice_pressed(ui) -> int`: the number of the message whose button was pressed, or 0. Ask in every frame
- `suggest(ui, value: text, hint: text, items: [text]) -> text`: a text box that shows which of the items have what was typed in them
- `date(ui, value: text, dates: Dates) -> text`: a date with a calendar, as a text such as "2026-12-24"
- `time(ui, value: text, times: Times) -> text`: a time of day such as "14:30"
- `progress(ui, what: text, done)`: how far something is, from 0.0 to 1.0
- `tabs(ui, names: [text], chosen: int) -> int`: gives the number of the page
- `item(ui, what: text, chosen: bool) -> bool`: a row of a list. True when it was clicked
- `fold(ui, what: text, open: bool) -> bool`: a row that opens and closes what comes after it
- `menu(ui, name: text, items: [text]) -> int`: gives the item that was chosen, or -1. `"-"` is a line, and `"Save\tCtrl+S"` has a shortcut at the right
- `context(ui, items: [text]) -> int`: a menu for a right click on the last widget
- `hint(ui, what: text)`: what the mouse shows when it stays on the last widget
- `color_box(ui, color: int) -> int`: a color picker
- `color_button(ui, color: int) -> int`: one line with the color, which opens the picker
- `shortcut_box(ui, value: text) -> text`: asks for keys and gives a text such as "Ctrl+Shift+S". Backspace empties it
- `shortcut(ui, keys: text) -> bool`: whether these keys were pressed
- `rich(ui, what: text) -> text`: text in Markdown. Gives the address of a link when it was clicked, or ""
- `rich_marked(ui) -> text`: what the person marked in it
- `reader(ui, what: text)`: a long text to read and copy

### Dialogs

- `ask(ui, title: text, what: text, buttons: [text]) -> int`: a question. Gives the button from 0, or -1 so far
- `start_form(ui, title: text, wide, high)`, `end_form(ui)`: a dialog with a layout. A height of 0.0 fits what is in it
- `ask_open(ui, files: Files, title: text, ends: [text]) -> int`: a dialog to open a file. 0 is chosen, 1 is Cancel, -1 is nothing so far. The path is in `files.file`
- `ask_save(ui, files: Files, title: text, ends: [text]) -> int`: the same to save one
- `ask_folder(ui, files: Files, title: text) -> int`: the same for a folder

### Tables, trees and charts

- `table(ui, table: Table, names: [text], rows: [[text]]) -> bool`: true when a row was opened with a double click or Enter. The row is `table.chosen`
- `start_rows(ui, table: Table, names: [text], count: int) -> [int]`: a table for very many rows. Gives those on the screen
- `table_row(ui, table: Table, cells: [text], strong: bool, color: int)`: one of them
- `end_rows(ui, table: Table) -> bool`: true when a row was opened
- `color_cell(table: Table, row: int, column: int, color: int)`: another color for one cell, before the table in each frame
- `block(table: Table) -> [int]`: the marked cells of a table with `edits`: first row and column, and those after the last
- `text_of_cells(rows: [[text]]) -> text`: cells for the clipboard, as Excel has them
- `cells_of_text(what: text) -> [[text]]`: the way back
- `tree(ui, tree: Tree) -> bool`: folders in folders. True when an entry was opened, which is `tree.chosen`
- `add_folder(tree: Tree, above: int, name: text) -> int`: a folder in the folder `above`, or at the top with -1. Gives its number
- `add_entry(tree: Tree, above: int, name: text) -> int`: the same for something else
- `remove_entry(tree: Tree, which: int)`: also removes what is in it
- `update_folder(tree: Tree, which: int, names: [text]) -> [int]`: says what is in it now, such as `["old ones/", "cat.png"]`. What was there stays, and open folders stay open
- `empty_folder(tree: Tree, which: int)`: removes what is in it, and asks for it again
- `open_folder(tree: Tree, which: int, open: bool)`: opens or closes it
- `open_all(tree: Tree, open: bool)`: the same for all folders
- `show_entry(tree: Tree, which: int)`: chooses an entry and scrolls to it
- `sort_entries(tree: Tree, which: int)`: sorts a folder, or the top with -1
- `entry_path(tree: Tree, which: int) -> text`: such as "samples/cat.png"
- `find_entry(tree: Tree, path: text) -> int`: the way back from such a path to the number, or -1
- `chart(ui, chart: Chart)`: a chart with the values of `add_values`
- `add_values(chart: Chart, name: text, values: [number])`: the values of one line for this frame
- `line_chart(ui, series: [Series], labels: [text])`: lines from a list of series
- `bar_chart(ui, series: [Series], labels: [text])`: bars from a list of series
- `chart_color(ui, i: int) -> int`: the color of a series

### Putting things into another order

- `movable(ui, name: text, list: int, i: int)`: the last widget, row, column or group can be dragged. It is at place `i` of the list with this number
- `moves_next(ui, name: text)`: the same for the next tabs or table
- `drags_next(ui, name: text)`: rows of the next table can be dragged into what has `move_into`, such as mails into a folder
- `move_into(ui, name: text, list: int)`: something can be dropped into the last list, also while it is empty
- `move_into_tree(ui, tree: Tree, name: text, list: int)`: the same for the folders of the tree right before. `to` in the move is the entry
- `moved(ui, name: text) -> Move`: what went where. `from` is -1 when nothing did
- `after_move(move: Move, list: int, place: int) -> int`: where something else is after the move

### Keys

- `is_held(input: Input, name: text) -> bool`: true as long as a key is down, for games
- `focus_next(ui)`: gives the keys to the next widget. Call it right before that widget, in one frame only
- `focus_on(ui, which: int)`: gives them to a widget by its number from 0

### Texts and programs

- `history_next(ui, name: text)`: a name for the next text, which then has its own Ctrl+Z
- `rename_history(ui, old: text, new: text)`: after "Save as"
- `forget_history(ui, name: text)`: after a tab was closed
- `set_history_limit(ui, name: text, bytes: int)`: how much it may keep
- `can_undo(ui, name: text) -> bool`: whether Ctrl+Z would do something
- `can_redo(ui, name: text) -> bool`: the same for Ctrl+Y
- `add_change(ui, name: text, before: text, after: text)`: makes a change by the program one step for Ctrl+Z
- `mark_next(ui, from: int, to: int)`: marks a part of the next text and scrolls there, for "Find"
- `mark_in(ui, name: text, from: int, to: int)`: the same for the text with this name
- `cursor_of(ui, name: text) -> int`: where the cursor is, in bytes
- `cursor_place(ui) -> [int]`: its line and its column, both from 1
- `type_tabs(ui)`: the key Tab types a tab in the next text
- `code(ui, value: text, language: text) -> text`: a text area with line numbers and colors. `language` is a file name or its end
- `read_code(ui, what: text, language: text)`: the same to read only, also for logs
- `code_letters(window, size) -> Shapes`: letters that are all equally wide, for `ui.code_font`

### Files and time

- `open_settings(window, app: text) -> Settings`: what the app keeps for the next time, and the window opens where it was. Changes are saved by themselves
- `setting(settings: Settings, name: text, otherwise: text) -> text`: a value from an earlier run, or `otherwise`
- `set_setting(settings: Settings, name: text, value: text)`: changes it. The same value again costs nothing
- `open_settings_in(window, file: text) -> Settings`: the same with a file of your own
- `app_folder(app: text) -> text or mistake`: a folder of the user for the app's own files
- `folder_of_person(which: text) -> text`: the `home`, `desktop`, `documents` or `downloads` of the person, or "" when there is none
- `language_of_person() -> text`: the language that the person chose for the computer, such as `vi` or `en_US`, or ""
- `save_text(file: text, what: text) or mistake`: writes a file. The old one stays whole when something goes wrong
- `read_from(file: text, place: int) -> Grown or mistake`: what came to a file after `place`, such as in a log
- `file_time(file: text) -> int`: when it was changed, or 0
- `file_size(file: text) -> int`: how many bytes it has, or 0 when it isn't there
- `read_folder(folder: text) -> [FolderEntry] or mistake`: everything in a folder, with sizes and times
- `is_link(path: text) -> bool`: whether a path only leads to a file or folder somewhere else
- `to_trash(path: text) or mistake`: puts a file or a folder into the system's trash
- `why_kept(path: text, own: text) -> text`: why `to_trash`, `delete_all` and `move_file` would refuse a path, such as the top of a disk, or "". `own` is "" for the person's own folder
- `delete_all(path: text) or mistake`: deletes a file, or a folder with everything in it, for good. Never goes through a link
- `move_file(from: text, to: text) or mistake`: moves or renames a file or folder. Never replaces anything
- `copy_file(from: text, to: text) or mistake`: copies a file or folder. Never replaces anything
- `sort_key(name: text) -> text`: a text to sort names by, so that "r2.txt" comes before "r10.txt"
- `open_file(file: text) -> bool`: opens it with the program that the system has for it
- `open_link(address: text) -> bool`: opens a web page or a new mail
- `copy_text(what: text) -> bool`: to the clipboard
- `copied_text() -> text`: from the clipboard
- `copy_painting(window, painting: Painting) -> bool`: a picture to the clipboard, for other programs
- `copied_painting(window) -> Painting or mistake`: a picture from the clipboard
- `picture_copied(window) -> bool`: whether there is one, for every frame
- `start_program(window, words: [text], folder: text) -> int or mistake`: another program that runs beside the app. Gives a number for the next ones
- `start_talk(window, words: [text], folder: text) -> int or mistake`: the same for one that reads what the app sends
- `program_text(window, job: int) -> text`: what it printed since the last call
- `is_running(window, job: int) -> bool`, `program_code(window, job: int) -> int`: whether it still runs, and the number it ended with. 0 is good
- `tell_program(window, job: int, what: text)`, `end_telling(window, job: int)`: sends it text, and says that nothing more comes
- `stop_program(window, job: int, now: bool)`: asks it to end, or ends it at once
- `ask_web(window, address: text) -> int or mistake`: asks a website without waiting. Gives a number for `web_answer`
- `send_web(window, way: text, address: text, heads: [text], body: text) -> int or mistake`: the same with "POST" and others, and with a text to send
- `save_web(window, address: text, file: text) -> int or mistake`: puts the answer into a file
- `web_answer(window, job: int) -> Answer`: `done`, `status`, `kind`, `body`, `problem` and `moved`
- `read_json(source: text) -> Json or mistake`: its values have numbers, 0 is the whole
- `json_at(data: Json, at: int, name: text) -> int`: the value with this name in an object, or -1
- `json_all(data: Json, at: int) -> [int]`: all values in a list or an object
- `json_text(data: Json, at: int) -> text`, `json_number(data: Json, at: int, otherwise) -> number`: what a value is
- `json_kind(data: Json, at: int) -> text`: "object", "list", "text", "number", "bool", "null" or ""
- `json_name(data: Json, at: int) -> text`: the name of a value in its object
- `json_lines(data: Json, at: int) -> text`: a value as JSON, for people to read
- `json_quoted(what: text) -> text`: a text with its quotes, to write JSON
- `tell_person(window, title: text, what: text) -> bool`: a message of the system, also while the person uses another program
- `now() -> Moment`: the date and the time of day
- `moment_of(when: int) -> Moment`: the same for a time from `file_time`
- `moment_now() -> int`: right now, as such a number
- `moment_at(date: text, time: text) -> int`: the way back, from "2026-12-24" and "14:30"
- `today() -> text`: such as "2026-12-24"
- `add_days(value: text, days: int) -> text`: the date some days later
- `add_months(value: text, months: int) -> text`: the date some months later
- `days_between(from: text, to: text) -> int`: how many days `to` is after `from`
- `weekday_of(value: text) -> int`: 1 is Monday, 7 is Sunday
- `written_date(value: text, dates: Dates) -> text`: a date as the person reads it
- `read_date(typed: text, dates: Dates) -> text`: the way back, or ""
- `written_time(value: text, times: Times) -> text`: a time as the person reads it
- `read_time(typed: text, times: Times) -> text`: the way back, or ""
- `new_paper(ui, size: text) -> Paper`: pages for a PDF, to print or to send. "a3", "a4", "a5", "letter" or "legal", or such as "a4 wide". It has `title` and `margin`
- `fill_page(paper: Paper, ui, parts: [number]) -> bool`: one page. The condition of a `while` with the widgets of the page in it. Give the page a `Ui` of its own
- `rich_from(ui, what: text, from) -> number`: as much of a long text in Markdown as still fits, and where the next page goes on, or -1.0
- `table_from(ui, table: Table, names: [text], rows: [[text]], from: int) -> int`: as many rows of a long table as still fit, and where the next page goes on, or -1
- `rows_left(ui, table: Table) -> int`: how many rows of a table still fit when all are equally high
- `room_left(ui) -> number`: how much height is left under the last widget
- `save_pdf(window, paper: Paper, file: text) or mistake`: writes the pages into a file
- `format_number(x, digits: int) -> text`: 1234.5 as "1,234.50"
- `read_cents(what: text) -> int or mistake`, `format_cents(cents: int) -> text`: money as an int, exact to the cent. "1,234.50" and "1.234,50" are both 123450
- `format_int(n: int) -> text`: 1234567 as "1,234,567"
- `format_size(count: int) -> text`: 1536 as "1.5 KB"

### Colors and themes

- `rgb(red: int, green: int, blue: int) -> int`: each from 0 to 255
- `faded(color: int, much) -> int`: lets what is behind show through. 1.0 is all of the color
- `mixed(a: int, b: int, way) -> int`: between two colors. 0.0 is the first
- `dark_theme() -> Theme`: the colors that widgets have by themselves
- `light_theme() -> Theme`: the other ones
- `theme_of(lines: text) -> Theme`: from lines such as `back 0d0a18` and `corner 9`
- `system_is_light() -> bool`: what the person chose in the system
- `set_theme(ui, theme: Theme)`: puts them on
- `night() -> int`: dark theme: behind everything
- `panel() -> int`: dark theme: parts of the window
- `raised() -> int`: dark theme: buttons
- `edge() -> int`: dark theme: lines
- `slate() -> int`: dark theme: quiet text
- `cream() -> int`: dark theme: text

### Drawing

- `draw_text(ui, what: text, left, top, size, color: int)`: in the font of `ui`
- `text_width(ui, what: text, size) -> number`: how wide that is
- `box(ui, left, top, w, h, color: int)`: a filled box
- `start_boxes(ui, most: int) -> int`, `end_boxes(ui, at: int)`: room for thousands of boxes, which the program writes into `ui.packed` itself. Gives -1 when they have to go through `box`. The lines above it in noice.na say what a box looks like there
- `frame(ui, left, top, w, h, color: int, inside: int)`: a frame, 2 thick, with open corners
- `blend_box(ui, left, top, w, h, above: int, below: int)`: from one color at the top to another at the bottom
- `round_box(ui, left, top, w, h, radius, color: int)`: with round corners
- `round_frame(ui, left, top, w, h, radius, thick, color: int)`: its line
- `shadow(ui, left, top, w, h, radius, blur, color: int)`: the soft shadow of such a box, to draw before it
- `line(ui, x, y, to_x, to_y, thick, color: int)`: from one point to another
- `lines_through(ui, points: [number], closed: bool, thick, color: int)`: x and y in turn. `closed` goes back to the first point
- `bend(ui, points: [number], thick, color: int)`: a curve. The two points in the middle pull it
- `polygon(ui, points: [number], color: int)`: a filled shape without dents, x and y in turn
- `circle(ui, x, y, radius, color: int)`: filled
- `circle_line(ui, x, y, radius, thick, color: int)`: its line
- `arc(ui, x, y, radius, from, to, thick, color: int)`: a part of it, in degrees. 0 is right and 90 is down
- `start_board(ui, board: Board, left, top, w, h)`, `end_board(ui, board: Board)`: a drawing that the person moves and comes closer to
- `fit_board(board: Board, area: [number])`: shows this left, top, width and height of the board
- `start_clip(ui, left, top, w, h)`, `end_clip(ui)`: cuts off what is outside, up to `end_clip`
- `start_top(ui)`, `end_top(ui)`: draws over everything else, up to `end_top`
- `above(ui) -> [number]`: the places of the menus, dialogs, tips and messages of the last frame, for a library that shows something in a lent place: left, top, width and height of each
- `put_above(ui, left, top, w, h)`: says that something of your own between `start_top` and `end_top` covers this place. What `frame` draws there counts by itself
- `place(ui, left, top, w, h) -> int`: makes a widget out of a drawing. Gives its number, for `ui.over` and `ui.focus`
- `pressed(ui, me: int) -> bool`: whether it was clicked, or got Enter
- `inside(area: [number], x, y) -> bool`: whether a point is in an area of left, top, width and height

### Pictures

- `load_picture(window, file: text, w: int, h: int) -> int or mistake`: a PNG, JPEG, GIF, WebP, BMP or SVG file, once before the loop. A GIF or WebP that moves does so by itself. The size is in dots
- `picture(ui, which: int, left, top, w, h)`: draws it
- `picture_part(ui, which: int, area: [number], left, top, w, h, turn, color: int)`: draws a part of it, turned by degrees and tinted. `area` goes from 0 to 1
- `round_picture(ui, which: int, area: [number], left, top, w, h, radius, color: int)`: the same with round corners, and not turned
- `picture_shape(ui, which: int, area: [number], points: [number], left, top, w, h, color: int)`: a picture that fills a shape without dents, such as an oval. `points` has its corners as x and y in turn, and the whole picture would be at `left`, `top`, `w` and `h`
- `draw_picture(window, picture: int, left, top, w, h)`: draws it over what `draw_boxes` drew
- `forget_picture(window, picture: int)`: frees it
- `picture_size(file: text) -> [int] or mistake`: width and height of a file without loading it
- `preview(window, ui, file: text, left, top, w, h) -> bool`: a photo that loads by itself, for folders full of them
- `photo(window, ui, file: text) -> int`: a whole photo, loaded without a stop. 0 until it is there, -1 when it can't be read
- `forget_previews(window)`: frees them all, and shows files that changed
- `new_painting(window, w: int, h: int) -> Painting`: a picture whose dots the program sets
- `load_painting(window, file: text) -> Painting or mistake`: one from a file
- `read_painting(data: text, most: int) -> Painting or mistake`: one from the bytes of a PNG, JPEG, GIF, WebP, BMP or SVG, with at most so many dots. It needs no window
- `read_painting_for(data: text, most: int, w: int, h: int) -> Painting or mistake`: the same, but an SVG is drawn large enough to cover this size, so that it stays sharp there
- `Sketch()`: keeps the SVG drawing and its `painting` between calls to `redraw`
- `redraw(sketch: Sketch, data: text, most: int, w: int, h: int) -> [int] or mistake`: draws an SVG at the same size as `read_painting_for` and gives the changed area as left, top, width and height. The first call gives the whole painting. An unchanged drawing gives `[]`. Free an uploaded painting before changing its size
- `png_of_painting(painting: Painting) -> text`: the bytes of a PNG with its dots
- `painting_sized(painting: Painting, w: int, h: int) -> Painting`: another one with this size
- `add_painting(window, painting: Painting)`: gives one of these two a `picture`
- `set_dot(painting: Painting, x: int, y: int, color: int)`: the color of a dot
- `dot_at(painting: Painting, x: int, y: int) -> int`: gives it
- `fill_painting(painting: Painting, color: int)`: gives all dots one color
- `update_painting(window, painting: Painting)`: shows what changed
- `update_part(window, painting: Painting, left: int, top: int, w: int, h: int)`: the same for a part, for a brush on a large painting
- `enlarge_smoothly(window, painting: Painting)`: from now on, mixes its dots where it is drawn larger than it is, instead of showing them as squares. Call it before the painting is drawn for the first time
- `save_painting(painting: Painting, file: text) or mistake`, `free_painting(window, painting: Painting)`: as a PNG
- `new_canvas(window, w: int, h: int) -> Canvas`: a picture that the program draws into
- `start_canvas(window, canvas: Canvas, view: View, back: int)`, `finish_canvas(window)`: what is drawn goes there. `back` is a color, or -1 to keep what is in it
- `save_canvas(window, canvas: Canvas, file: text) or mistake`, `free_canvas(window, canvas: Canvas)`: as a PNG
- `picture_of(canvas: Canvas) -> Picture`: the canvas as a picture for shaders

### Sound

- `open_speaker() -> Speaker`, `close_speaker(speaker: Speaker)`
- `load_sound(file: text) -> Sound or mistake`: a .wav, .ogg, .mp3 or .flac file, for short sounds
- `make_sound(waves: [number]) -> Sound`: from numbers between -1 and 1, 44,100 for each second
- `play_sound(speaker: Speaker, sound: Sound, volume) -> int`: plays it once. 1.0 is as loud as the file. Gives a number for the functions below
- `repeat_sound(speaker: Speaker, sound: Sound, volume) -> int`: plays it again and again
- `play_music(speaker: Speaker, file: text, volume) -> int or mistake`, `repeat_music(speaker: Speaker, file: text, volume) -> int or mistake`: a long file, unpacked while it plays. The number is for the functions below, too
- `sound_place(speaker: Speaker, playing: int) -> number`, `set_sound_place(speaker: Speaker, playing: int, seconds)`, `sound_length(speaker: Speaker, playing: int) -> number`: where it is and how long it is, in seconds
- `read_tags(file: text) -> Tags or mistake`: `title`, `artist`, `album`, `genre`, `year`, `track` and `seconds` of an .ogg, .mp3, .flac or .wav file, without loading it
- `stop_sound(speaker: Speaker, playing: int)`
- `pause_sound(speaker: Speaker, playing: int, paused: bool)`
- `is_playing(speaker: Speaker, playing: int) -> bool`
- `set_volume(speaker: Speaker, playing: int, volume)`: of one that plays
- `open_stream(speaker: Speaker, rate: int, channels: int) -> Flow`, `close_stream(speaker: Speaker, stream: Flow)`: sound that the program hands over while it plays
- `feed_stream(speaker: Speaker, stream: Flow, data: bytes, count: int) -> bool`: `count` frames more, with 16 bits for each channel. False when 60 pieces wait already
- `hold_stream(speaker: Speaker, stream: Flow, held: bool)`: a new one is held. `empty_stream(speaker: Speaker, stream: Flow)`: forgets what is in it
- `frames_heard(stream: Flow) -> int`, `frames_waiting(stream: Flow) -> int`
- `set_stream(speaker: Speaker, stream: Flow, volume, speed)`
- `unpack_frame(frames: Frames, frame: bytes) -> bytes`: one frame of an .mp3 file that comes in pieces, for a stream. `Frames()` keeps what the next one needs, and has the `rate` and the `channels`. `frame_size(data: bytes, at: int) -> int`: how many bytes the frame there has, or 0. `forget_frames(frames: Frames)`: before a jump
- `set_pitch(speaker: Speaker, playing: int, pitch)`: 2.0 is twice as fast and higher
- `set_loudness(speaker: Speaker, volume)`, `free_sound(speaker: Speaker, sound: Sound)`: of everything

### Letters

- `system_letters(window, size) -> Shapes`: smooth letters in the font of the system. Apps have these by themselves, 13.0 large
- `smooth_letters(window, file: text, size, more: text) -> Shapes or mistake`: from a .ttf or .otf file
- `pixel_letters(more: text) -> Shapes`: small letters made of squares, which look the same everywhere. `more` has shapes of your own, or ""
- `add_font(font, file: text) or mistake`: another file for letters that the font lacks
- `read_letters(data: text, size) -> Shapes or mistake`: from what is in a .ttf or .otf file, without a window
- `add_letters(window, font)`: lets a window draw what `read_letters` gave
- `add_font_data(font, data: text) or mistake`: `add_font` with what is in a file
- `system_font() -> text`: the file of the system's font, or ""
- `write(ui, font, what: text, left, top, size, color: int)`: text at a place of your own, in any font. A size of 1.0 is as large as the font, and 2.0 twice that
- `width_of(font, what: text) -> number`: how wide it is
- `keep_order(what: text) -> text`: a phone number, price or name that keeps its own order in a line that goes the other way, as in Arabic
- `start_unturned(ui)`, `end_unturned(ui)`: in a window with `ui.from_right = true`, for Arabic and Hebrew, what is between them isn't turned around, such as a clock, a painting or the progress of a song
- `start_of(font, what: text, room) -> text`: the start of a text and "..." when it is too long
- `end_of(font, what: text, room) -> text`: "..." and the end of it
- `wrapped(font, what: text, room) -> [text]`: breaks it into lines
- `shape(ui, from: Shapes, which: int, left, top, size, color: int)`: draws a shape of your own by its number

### Widgets at places of your own

- `pixel_button(ui, font, what: text, look: Look, left, top, w) -> bool`: 26 high. `look` is `noice.Look()`, or `noice.Look(main=true)`
- `pixel_check(ui, font, what: text, value: bool, left, top) -> bool`: 18 high
- `pixel_choice(ui, font, items: [text], chosen: int, left, top, w) -> int`: 22 for each item
- `pixel_tabs(ui, font, names: [text], chosen: int, left, top) -> int`: 26 high
- `pixel_dropdown(ui, font, items: [text], chosen: int, left, top, w) -> int`: 26 high
- `pixel_slider(ui, font, what: text, value, low, high, left, top, w) -> number`: 26 high
- `pixel_tall_slider(ui, font, what: text, value, low, high, left, top, w, h) -> number`: a vertical one
- `pixel_number(ui, font, what: text, value, low, high, step, left, top, w) -> number`: 26 high
- `pixel_progress(ui, font, what: text, done, left, top, w)`: 26 high
- `pixel_edit(ui, font, value: text, left, top, w) -> text`: 26 high. It has no hint
- `bare_edit(ui, font, value: text, hint: text, left, top, w, h) -> text`: a text box with only its text and its cursor, for one that the program draws around it
- `has_keys(ui) -> bool`: whether the last widget has the keys, such as to draw the edge of a `bare_edit` in another color
- `has_all_keys(ui) -> bool`: the same right after `place`, for a part that you draw and that uses every key itself, such as a terminal. Tab, Enter and the arrows do nothing else then, and `ui.key` and `ui.typed` say what was pressed
- `pixel_password(ui, font, value: text, left, top, w) -> text`: 26 high
- `pixel_suggest(ui, font, value: text, items: [text], left, top, w) -> text`: 26 high
- `pixel_date(ui, font, value: text, dates: Dates, left, top, w) -> text`: 26 high
- `pixel_time(ui, font, value: text, times: Times, left, top, w) -> text`: 26 high
- `pixel_area(ui, font, value: text, left, top, w, h) -> text`
- `pixel_reader(ui, font, what: text, left, top, w, h)`
- `pixel_item(ui, font, what: text, chosen: bool, left, top, w) -> bool`: 22 high
- `pixel_fold(ui, font, what: text, open: bool, left, top, w) -> bool`: 22 high
- `pixel_menu(ui, font, name: text, items: [text], left, top) -> int`: 26 high, as wide as its name and 20 more
- `pixel_context(ui, font, items: [text], left, top, w, h) -> int`: for a right click in this area
- `pixel_table(ui, font, table: Table, names: [text], rows: [[text]], left, top, w, h) -> bool`
- `pixel_rows(ui, font, table: Table, names: [text], count: int, left, top, w, h) -> [int]`: `start_rows`. `end_rows` ends it too
- `pixel_tree(ui, font, tree: Tree, left, top, w, h) -> bool`
- `pixel_color(ui, font, color: int, left, top, w, h) -> int`
- `pixel_chart(ui, font, chart: Chart, left, top, w, h)`
- `pixel_line_chart(ui, font, series: [Series], labels: [text], left, top, w, h)`
- `pixel_bar_chart(ui, font, series: [Series], labels: [text], left, top, w, h)`
- `pixel_ask(ui, font, title: text, what: text, buttons: [text]) -> int`
- `start_dialog(ui, font, title: text, wide, high) -> [number]`: a dialog without a layout. Gives the place for what is in it
- `tip(ui, font, what: text)`: `hint` with a font
- `start_scroll(ui, offset, left, top, w, h, inside) -> number`, `end_scroll(ui)`: a part that scrolls. `inside` is how high all of it is. Gives the new `offset`

### The window

- `set_title(window, title: text)`
- `set_icon(window, file: text) or mistake`: from a picture or a .svg
- `set_smallest(window, w: int, h: int)`: how small the person can make it, which is 160 by 120 without this
- `set_full(window, full: bool) -> bool`: covers the screen
- `follow_screen(window, on: bool)`: whether `show` waits for the screen, as it does at first
- `start_with_card(window)`: before the first frame, for a program that knows it will draw a lot. The graphics card then draws from the start, which takes a part of a second to open. Without it, a window finds that out by itself
- `fit_to_card(ui, window)`: for a new `Ui` before its first `begin`, in a window that the graphics card draws. A first frame with thousands of boxes then takes much less memory
- `resize_window(window, w: int, h: int)`: the inside of the window, in dots of the screen
- `card_of(window) -> text`: the name of the graphics card that draws the window, or "" while the processor does
- `noice.resizable + noice.unseen` as the last value of `open_window` opens a window that never comes to the screen
- `own_bar(window, ui, high) -> [number]`: lets the program draw the title bar, such as with tabs in it. Gives the room for the buttons at the left and at the right
- `bar_buttons(window, ui)`: the buttons that minimize, maximize and close, in such a bar
- `bar_button(window, ui, what: text, left, top, w, h) -> text`: one of them that the program draws itself: `"minimize"`, `"maximize"` or `"close"`. Gives `"over"`, `"down"` or `""`
- `blur_behind(window, how: text) -> bool`: `"blur"` or `"wallpaper"` shows what is behind the window, blurred, where `ui.back` is a color of `faded`. `""` ends it. False where the system can't
- `is_maximized(window) -> bool`: whether the window is maximized
- `lend_place(window, place: [number]) -> [int]`: a part of the window for a library that shows a window of the system there, such as a web page. Gives back the place in dots of the screen, or an empty list where it doesn't work yet, which is everywhere but on Windows
- `take_back_keys(window)`: takes the keyboard back from what is in a lent place
- `wake_window(handle: int)`: asks for the next frame right away, for a function that the system calls. `handle` is `window.handle`
- `hold_mouse(window, holds: bool) -> bool`: hides the mouse and keeps it in the window, and `input.turn_x` and `input.turn_y` say how far it moved
- `tray_menu(window, file: text, tip: text, items: [text]) -> int`: an icon next to the clock with a menu. Gives which item was chosen, or -1
- `hide_window(window) -> bool`, `show_window(window)`: the app goes on without its window, and brings it back. `hide_anyway(window) -> bool` hides it without an icon too
- `apps() -> [Installed]`: the other apps of an Android phone, each with `name`, `id` and `paused`, for a home screen. Empty on other systems
- `app_icon(window, id: text, size: int) -> Painting?`: the icon of one, `size` dots of the screen wide and high
- `whole_app_icon(window, id: text, size: int) -> Painting?`: the same without the shape that the phone cuts icons into
- `start_app(id: text) -> bool`: opens one
- `start_app_from(window, id: text, x, y, w, h, how: text) -> bool`: the same, and the app comes out of this part of the window, such as its icon. `how` is "reveal", "grow" or "still" for no animation
- `icon_places(window, ids: [text], places: [number])`: where the icons of a home screen are, with 4 numbers for each app: left, top, width and height. The system can then let an app shrink into its icon when the person swipes up
- `set_wallpaper(picture: Painting, screens: text) -> bool`: makes a picture the wallpaper of an Android phone, on the "home" screen, the "locked" one or "both". False when it didn't work
- `ask_java(question: text) -> bytes`: asks the Java part that an Android app brings itself. `window.java_says` has what that part says by itself
- `lent_picture(window, number: int) -> Painting?`: a picture that this Java part has in the memory of the graphics card, without copying it
- `phone_widget_kinds(window) -> [PhoneWidget]`: the widgets that other apps of an Android phone bring, with `shows_widgets` in `app.txt`
- `phone_widget_preview(window, id: text, size: int) -> Painting?`: what one looks like
- `add_phone_widget(window, id: text)`: adds one. Its number comes later in `window.new_phone_widget`, or -1
- `phone_widget_picture(window, number: int, w, h) -> int`: the picture of one, for `picture`, or 0 until it is there
- `touch_phone_widget(window, number: int, what: text, x, y)`: hands a finger over to it: "down", "move", "up" or "gone"
- `remove_phone_widget(window, number: int)`: removes it
- `owns_phone() -> bool`: whether this app is the owner of the phone, which `owner` in `app.txt` allows
- `pause_apps(ids: [text], on: bool) -> [text]`: as the owner, pauses other apps or lets them go on. Gives back those that Android refuses
- `forbid(what: text, on: bool) -> bool`: as the owner, forbids something such as "no_install_apps", or allows it again
- `owner_says(locked: text, paused: text) -> bool`: as the owner, sets what the locked screen says about it, and what a person reads who opens a paused app
- `leave_phone() -> bool`: stops being the owner
- `open_notifications() -> bool`: opens the notifications of an Android phone, with `opens_notifications` in `app.txt`
- `lock_phone() -> bool`: locks it, with `locks_phone` in `app.txt`, when the person has allowed that
- `may_lock_phone() -> bool`: whether they have
- `ask_to_lock_phone() -> bool`: opens the page of the settings where they can
- `phone_switches(window) -> PhoneSwitches?`: the battery, the network and the switches of an Android phone, with `switches_phone` in `app.txt`
- `switch_phone(what: text, much) -> bool`: changes "torch", "turns", "sound", "volume" or "brightness"
- `open_phone_settings(page: text) -> bool`: opens the page "internet", "bluetooth", "airplane", "battery", "change" or "all" of its settings
- `open_strip(title: text, strip: Strip) -> Window?`: a window that sticks to the edges of the screen, such as a panel, on Linux and Windows. None where the desktop has no such windows. `noice.Strip(level="top", edges="bottom left right", w=0, h=48, keeps=48, margin=0, keys="none", screen="")` says where
- `open_lock(title: text) -> Window?`: locks the desktop on Linux and gives a window that fills a screen, or none when that isn't possible
- `unlock(window) -> bool`: shows the desktop again. Closing the window or a crash doesn't
- `screens(window) -> [Screen]`: the screens on Linux, each with `name`, `x`, `y`, `w` and `h`. The next frame comes at once when one is plugged in or out
- `change_strip(window, strip: Strip)`: another size, place or level, or the keyboard
- `open_sheet(w: int, h: int, scale) -> Window?`, `size_sheet(window, w: int, h: int, scale)`: a window without a desktop on Linux, whose picture goes into memory
- `take_sheet(window, block: bytes) -> bool`: puts its picture into `block` after `draw_boxes`, as blue, green, red and alpha
- `keyboard(layout: text, variant: text) -> Keyboard or mistake`: a layout from the files of the system on Linux, for a program that gets the numbers of keys itself. `layout_text` in it is the whole layout for other programs
- `key_moved(keys: Keyboard, code: int, down: bool)`, `key_text(keys: Keyboard, code: int) -> text`, `key_label(keys: Keyboard, code: int) -> text`: that a key went down or up, what it types, and its name for shortcuts
- `also_wait(window, file: int) -> bool`, `stop_waiting(window, file: int)`: `next_frame` and `next_input` also come back when there is something to read from this file or socket. On Windows, it takes the handle of an event, a process or something else that Windows can wait for
- `set_pointer(window, pointer: Pointer)`: the mouse pointer, one of `arrow`, `text`, `wait`, `cross`, `hand`, `move`, `wide`, `high` and `refused`. `next_frame` does it
- `save_window(window, file: text) or mistake`, `close_window(window)`: as a PNG, before `show`
- `open_window(title: text, w: int, h: int, flags: int) -> Window`: a window for a loop of your own. `flags` is `noice.resizable` or 0
- `next_input(window, input: Input, longest: int) -> bool`: waits for up to `longest` milliseconds. False when the person closed the window
- `begin(ui, input: Input)`: before the first widget
- `finish(ui)`: after the last one
- `is_settled(window, ui) -> bool`: whether a frame with a layout is ready to be shown
- `clear(window, back: int)`: fills it with a color. On Linux, the desktop shows through one of `faded`, and on Android the wallpaper
- `draw_boxes(window, ui)`: draws the widgets
- `show(window)`: puts the frame on the screen
- `fit_window(window, w: int, h: int)`: keeps sizes right on every screen. Call it in each frame
- `fill_window(window, w: int, h: int)`: the same for pixel art, in whole steps
- `other_input(first: Window, window, input: Input) -> bool`: `next_input` for a second window
- `is_open(window) -> bool`: whether a second window is open
- `hurry(window)`: draws as fast as possible, for measuring
- `ignore_scripts()`: turns `NOICE_SCRIPT` off

### 3D and shaders

- `open_shader_window(title: text, w: int, h: int, flags: int) -> Window`: `open_app` or `open_window` for these
- `load_model(window, file: text) -> Model or mistake`: a .gltf, .glb or .obj file
- `load_model_in(window, folder: text, file: text) -> Model or mistake`: the same, with pictures from anywhere in `folder`
- `draw_model(window, model: Model, spot: Spot)`
- `move_model(window, model: Model, move: text, seconds)`: shows it at a moment of one of its moves, such as "Walk"
- `mix_moves(window, model: Model, from: text, from_seconds, to: text, to_seconds, way)`, `free_model(window, model: Model)`: between two moves
- `turn_view(ui, view: View, left, top, w, h)`: the mouse turns the camera in this place, and the wheel moves it
- `start_shaders(window, view: View)`: before drawing in 3D
- `start_part(window, view: View, left, top, w, h)`, `finish_shaders(window)`: draws into a part of the window
- `load_shader(window, source: text) -> Shader`: HLSL as a text. What is wrong with it is in `mistakes`
- `draw_shader(window, shader: Shader, mesh: Mesh, spot: Spot, pictures: [Picture])`: draws a mesh with it, or fills the window
- `load_mesh(window, corners: [number]) -> Mesh`: from corners, 8 numbers each
- `cube() -> [number]`: corners of a cube from -1 to 1
- `ball() -> [number]`: corners of a ball
- `ring() -> [number]`: corners of a ring
- `obj_corners(source: text) -> [number] or mistake`: from the text of an .obj file
- `load_copies(window, spots: [Spot]) -> Copies`: many places for one mesh
- `move_copies(window, copies: Copies, spots: [Spot])`: new places for them
- `draw_copies(window, shader: Shader, mesh: Mesh, copies: Copies, pictures: [Picture])`: draws them all at once
- `load_shader_picture(window, file: text) -> Picture or mistake`: a picture for shaders
- `read_model(file: text) -> [ModelPart] or mistake`: the parts of a model, for shaders of your own
- `read_model_in(folder: text, file: text) -> [ModelPart] or mistake`: the same, with pictures from anywhere in `folder`
- `read_figure(file: text) -> Figure or mistake`: a model that moves, for stages of your own
- `pose_figure(figure: Figure, move: int, seconds)`: moves its corners to where they are then. `move` is a place in `figure.moves`, or -1
- `load_figure_picture(window, part: FigurePart) -> Picture or mistake`: the picture of a part of a figure, with colors as light
- `fit_model(parts: [ModelPart])`: makes them as large as `cube`
- `load_part_picture(window, part: ModelPart) -> Picture or mistake`, `free_shader(window, shader: Shader)`, `free_mesh(window, mesh: Mesh)`, `free_copies(window, copies: Copies)`, `free_picture(window, picture: Picture)`: the picture of a part
- `new_plate(window, kind: text, w: int, h: int, layers: int, samples: int) -> Plate`, `free_plate(window, plate: Plate)`: a picture for a pass of your own, as [3D.md](3D.md#passes-of-your-own) shows. `kind` is "color", "light", "shown", "bright", "numbers" or "depth"
- `picture_of_plate(plate: Plate) -> Picture`: the plate as a picture for `draw_shader`
- `new_block(window, size: int) -> Block`, `fill_block(window, block: Block, what: bytes)`, `free_block(window, block: Block)`: memory on the card for values, corners and their order
- `add_values_of(inputs: Inputs, block: Block)`, `add_list(inputs: Inputs, block: Block)`, `add_plate(inputs: Inputs, plate: Plate)`, `add_picture(inputs: Inputs, picture: Picture)`, `add_reader(inputs: Inputs, how: text)`, `free_inputs(window, inputs: Inputs)`: what a shader reads, in the order of its bindings
- `new_stage(window, plan: StagePlan) -> Stage`, `free_stage(window, stage: Stage)`: a pair of shaders as SPIR-V, such as [those in Noira](3D.md#shaders-in-noira), with what they read and draw into
- `start_plates(window, color: Plate, even: Plate, depth: Plate, layer: int, back: [number])`, `finish_plates(window)`: a pass into plates. `back` is the color that it begins with, or empty to keep what is there
- `start_window_plates(window, depth: Plate, back: [number]) -> bool`: begins a pass straight into the picture that the window shows next. False when that isn't possible for this frame
- `measure_passes(window)`, `pass_times(window) -> [number]`: how many thousandths of a second each pass of a frame took on the card
- `use_inputs(window, which: int, inputs: Inputs)`, `use_corners(window, which: int, block: Block)`, `use_order(window, block: Block)`: what the next draws of the pass take
- `draw_stage(window, stage: Stage, count: int, first: int, copies: int, first_copy: int)`, `draw_ordered(window, stage: Stage, count: int, first: int, copies: int, first_copy: int)`: draws `count` corners, `copies` times. The second takes them in the order of `use_order`
- `restart_card(window)`: starts again when `window.lost` is true
- `look(window) -> Painting`: the frame so far, for a test

### Tests

- `describe(ui) -> text`: what is on the screen, as text
- `faults(ui) -> [text]`: what is wrong with it, such as texts that are cut and widgets that lie on each other, one line for each. The step `faults` of a script finds colors that are hard to read, too
- `named(ui, name: text)`: what a screen reader and `describe` call the last widget, for one without a name of its own: a text area, a dropdown, a choice, a table, a tree
- `read_out(ui) -> text`: the same for a helper program, a line per widget and text with its number, id, kind, flags, place, cursor, name and value, with tabs between them
- `press_next(ui, which: int)`: presses the widget with this number in the next frame, as a screen reader does
- `act(ui, input: Input, step: text)`: does one step of a script
