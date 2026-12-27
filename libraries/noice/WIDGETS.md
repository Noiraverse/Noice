# Widgets

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/widgets.png" alt="Four windows with widgets: an open dropdown, a question with two buttons, a text box with a selected word, and a list that scrolls" width="640"></p>

- [Layouts](#layouts), [text boxes and states](#text-boxes-and-states), [dates and times](#dates-and-times), [Markdown](#markdown), [dialogs](#dialogs), [short messages](#short-messages)
- [Which widget is which](#which-widget-is-which), [another order](#another-order), [keys](#keys), [themes](#themes), [menus of games](#menus-of-games)

[files.na](https://github.com/Noiraverse/Noice/blob/main/files.na) and [notes.na](https://github.com/Noiraverse/Noice/blob/main/notes.na) are small apps with most of this.

## Layouts

Widgets go one under the other, and the program works out no places. This is a page with settings. `next_frame` opens and closes the layout by itself, so leave out the first and the last line there:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.label(ui, "Settings", 2.0)
noice.words(ui, "A longer text, which breaks into lines by itself.", ui.quiet)
app.name = noice.edit(ui, app.name, "Your name")
app.sound = noice.check(ui, "Sound", app.sound)
noice.hint(ui, "Turns all sounds on or off")
app.size = noice.choice(ui, ["Small", "Large"], app.size)
app.volume = noice.slider(ui, "Volume", app.volume, 0.0, 1.0)
app.lives = noice.number_box(ui, "Lives", app.lives, 0.0, 9.0, 1.0)
app.color = noice.dropdown(ui, ["Red", "Green", "Blue"], app.color)
noice.progress(ui, "Loading", 0.4)
noice.start_row(ui, [100.0, 100.0])
if noice.button(ui, "Cancel")
  app.page = 0
if noice.main_button(ui, "Save")
  save(app)
noice.end_row(ui)
noice.end_layout(ui)
```

With the mouse, a button, a box to tick and a link count when the person lets go over them. Moving away first takes it back, so nothing is lost after a press on the wrong button. Items, menus, tabs and tables count when the mouse goes down, and so do keys.

With `[]`, tables, lists, text areas and charts share what is left after that, also when buttons come below them. In a row without sizes, a text box takes the room that the others leave, and what doesn't fit goes into the next line. When rows begin with a label and a box to fill in, the boxes stand under each other and get at most 320 wide. A page that is still too small for its window scrolls. This is a window with menus, a list at the left, a text box that fills the rest, and a line at the bottom:

```
noice.start_layout(ui, noice.page(ui, 10.0), [-1.0, 0.0, -1.0])
noice.start_row(ui, [])
if noice.menu(ui, "File", ["Save", "Quit"]) == 0
  save(app)
if noice.menu(ui, "Help", ["Website"]) == 0
  noice.open_link("https://github.com/Noiraverse/Noice")
noice.end_row(ui)
noice.start_row(ui, [160.0, 0.0])
noice.start_list(ui)
app.open = noice.fold(ui, "Notes", app.open)
if app.open
  for i in 0..50
    if noice.item(ui, f"Note {i}", app.folder == i)
      app.folder = i
noice.end_list(ui)
if noice.context(ui, ["Delete"]) == 0
  app.asks = true
app.notes = noice.area(ui, app.notes)
noice.end_row(ui)
noice.start_row(ui, [0.0, 80.0])
noice.words(ui, "Saved", ui.quiet)
noice.words_right(ui, "50 notes", ui.quiet)
noice.end_row(ui)
noice.end_layout(ui)
if app.asks
  let answer = noice.ask(ui, "Delete it?", "It can't be brought back.", ["Delete", "Cancel"])
  if answer >= 0
    app.asks = false
```

A grid keeps what is in its columns under each other. Its list has a width for each column: a number, 0 for a share of what is left, or -1 for as wide as what is in it. After the last column, the next widget begins a new line by itself:

```
noice.start_grid(ui, [-1.0, 0.0, 80.0])
noice.label(ui, "Name", 1.0)
app.name = noice.edit(ui, app.name, "Your name")
if noice.button(ui, "Clear")
  app.name = ""
noice.label(ui, "Notes", 1.0)
noice.span_next(ui, 2)
app.search = noice.edit(ui, app.search, "Search")
noice.end_grid(ui)
```

`span_next` gives the next widget several columns, and `skip` leaves one empty. Rows, columns and groups can stand in a grid as well, such as a card in each of `[0.0, 0.0, 0.0]`. For the keys of a calculator, `[0.0, 0.0, 0.0, 0.0]` and a loop over their names are enough. Rows of text that people sort or choose from belong into a table.

A `start_column` goes into a row in the same way, and `start_list` shows a bar when what is in it doesn't fit. `noice.next_place(ui, 0.0, 0.0)` takes the next part and gives back left, top, width and height, so your own drawings can stand in a layout too. With `noice.open_next(ui, 480.0)` right before it in each frame, a list opens 480 further down, such as a day that begins at 8 o'clock. `app.paint = noice.color_box(ui, app.paint)` picks a color, which is the same kind of number that `noice.rgb` makes. It is 160 high, and `noice.color_button` is one line with the same picker behind it, for a window with settings. Lists on different pages each keep how far they are scrolled. Noice tells them apart by the texts in them.

`words` breaks a text into lines, and ends with "..." when its part has a fixed height that is too small. For a long text, such as a mail, `reader` scrolls, and the person can mark and copy the text but not change it. `start_group` puts a box with a name around widgets, and its list has heights, as in a column. `divider` is a line between two parts that the person can drag. Its own part is 6 wide, or 6 high in a column:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.start_row(ui, [app.wide, 6.0, 0.0])
noice.start_group(ui, "Folders", [])
noice.words(ui, "Inbox", ui.front)
noice.end_group(ui)
app.wide = noice.divider(ui, app.wide, 80.0, 300.0)
noice.start_group(ui, "Mail", [0.0, -1.0])
noice.reader(ui, app.notes)
noice.button(ui, "Answer")
noice.end_group(ui)
noice.end_row(ui)
noice.end_layout(ui)
```

`draw_text` puts text at a place of your own, in the font of `ui`. This is a tile with a large number:

```
noice.start_layout(ui, noice.page(ui, 10.0), [60.0])
let tile = noice.next_place(ui, 0.0, 0.0)
noice.round_box(ui, tile[0], tile[1], tile[2], tile[3], 6.0, ui.panel)
noice.draw_text(ui, "Visitors", tile[0] + 10.0, tile[1] + 8.0, 1.0, ui.quiet)
noice.draw_text(ui, noice.format_int(1234567), tile[0] + 10.0, tile[1] + 26.0, 2.0, ui.front)
noice.end_layout(ui)
```

`noice.text_width(ui, "Visitors", 1.0)` says how wide that is. `format_int(1234567)` is "1,234,567", `format_number(1234.5, 2)` is "1,234.50", and `format_size(1536)` is "1.5 KB".

A `number` has only 7 digits that are right, so 1,234,567.89 in one is some cents off. Keep money as an int in cents:

```
let price = noice.read_cents("411,522.63") else 0
let sum = 3 * price
let tax = (sum * 19 + 50) // 100
noice.words_right(ui, f"Total {noice.format_cents(sum + tax)}", ui.front)
```

`read_cents` takes "1234.5", "1,234.50", "1.234,50" and "1 234,50 €", and fails for anything that isn't an amount. A comma or point with three digits after it is between thousands. Adding 50 before `// 100` rounds to the nearest cent.

A new line or a tab is a space in a menu and a table. `button` and `label` give each line of a text a line of its own, and `words` also breaks long ones.

`high_next` makes the next button higher, for fingers on a screen or for the keys of a till. 44 is a good height for a finger. Call it before each such button:

```
noice.start_grid(ui, [0.0, 0.0, 0.0])
for name in ["Coffee\n2.50", "Tea\n2.20", "Cake\n3.80"]
  noice.high_next(ui, 60.0)
  if noice.button(ui, name)
    app.said = name
noice.end_grid(ui)
```

In a menu, a line with `-` counts too when the program looks at which item was chosen.

## Panels that a person can move

Tools such as editors have panels that each person puts where they like: next to each other, below each other, or on top of each other as tabs. This is a whole app with three of them, and it keeps their places for the next start:

```
use noice

fn main()
  let window = noice.open_app("Panels", 900, 600)
  let ui = noice.Ui()
  let settings = noice.open_settings(window, "Panels")
  let panels = noice.panels_from(noice.setting(settings, "panels", ""))
  let notes = ""
  let size = 0.5
  while noice.next_frame(window, ui, [])
    noice.start_panels(ui, panels)
    if noice.start_panel(ui, panels, "Files", "left", [])
      noice.label(ui, "Nothing here yet", 1.0)
      noice.end_panel(ui, panels)
    if noice.start_panel(ui, panels, "Brush", "right", [])
      size = noice.slider(ui, "Size", size, 0.0, 1.0)
      noice.end_panel(ui, panels)
    if noice.start_panel(ui, panels, "Text", "middle", [])
      notes = noice.area(ui, notes)
      noice.end_panel(ui, panels)
    noice.end_panels(ui, panels)
    if panels.changed
      noice.set_setting(settings, "panels", noice.panels_text(panels))
```

- `start_panel` says where a panel is until the person moves it, and later that has no effect. Those that come first are further out: with "bottom" after "left", the lower panel is only as wide as what "left" leaves. The name of another panel makes it a tab next to that one.
- `end_panel` only comes when `start_panel` was true, as in the example. It is false while another tab hides the panel.
- To close a panel, leave out its `start_panel`. The others take its room, and it comes back at the same place. `show_panel` brings it in front of other tabs.
- The person drags a tab to the middle of another panel, to one of its sides, between other tabs, or to an edge of the whole. Escape stops that. With the keys, Alt and an arrow move the panel whose tab has the keys. The lines between panels can be dragged too.
- A panel scrolls when its widgets need more room. The names have to be different, and a name is also what `panels_text` knows a panel by, so don't put numbers that change into it.

## Icons

`noice.icon(ui, "save.svg")` reads an icon and gives it back as a letter. So it goes into the text of anything: buttons, menus, tabs, labels and tables, alone or beside words. Call it where you need it, in every frame, because the file is read only once:

```
if noice.button(ui, noice.icon(ui, "samples/save.svg") + " Save")
  app.said = "Saved"
let done = noice.icon(ui, "<svg viewBox='0 0 10 10'><circle cx='5' cy='5' r='4' fill='#2a4'/></svg>")
noice.label(ui, done + " Online", 1.0)
```

The second one has no file: a text that begins with `<svg` is the icon itself. An icon in black or gray, as most sets of icons have them, takes the color of the text. Others keep their colors, but not with pixel letters.

`describe`, scripts and screen readers leave icons out. A button with nothing but an icon has the name of the file there, "save" for this one, and `noice.named` gives it a better one. When a file can't be read, a crossed box is in its place, and `describe` says why.

## Text boxes and states

A box for a password shows a dot for each letter. Nobody can copy the text out of it, Ctrl+Z doesn't keep it, and `describe` and scripts only say "hidden". With `eye_next` right before it, it has an eye that shows the letters until the keys go elsewhere:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
app.name = noice.edit(ui, app.name, "Name")
noice.eye_next(ui)
app.secret = noice.password(ui, app.secret, "Password")
let enter = noice.entered(ui)
if noice.main_button(ui, "Log in") or enter
  log_in(app)
noice.end_layout(ui)
```

The program has the text itself, so don't print it, and don't save it as it is.

`start_off` turns all widgets up to `end_off` off while its condition is true: they are gray, and nothing works in them. `wrong_next` marks the next text box in red:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.wrong_next(ui, contains(app.name, "/"))
app.name = noice.edit(ui, app.name, "Name of the file")
noice.start_off(ui, app.name == "" or contains(app.name, "/"))
if noice.main_button(ui, "Save")
  save(app)
noice.end_off(ui)
noice.end_layout(ui)
```

A slider only shows its name, so a number has to be in that: `f"Volume: {int(app.volume * 100.0)}%"`. An arrow moves a slider by a tenth of its way, and by a hundredth with Shift. For whole numbers, call `noice.step_next` right before the slider. The mouse stops at these steps too:

```
noice.step_next(ui, 1.0)
app.red = noice.slider(ui, f"Red: {app.red}", app.red, 0.0, 255.0)
```

`tall_slider` is a vertical slider, as in a mixer or an equalizer. Its lowest value is at the bottom, its name is below, and it takes the height that is left. In a row without sizes it is 48 wide, or as wide as its name:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.start_row(ui, [])
app.volume = noice.tall_slider(ui, "Volume", app.volume, 0.0, 1.0)
app.red = noice.tall_slider(ui, f"{round(app.red)}", app.red, -12.0, 12.0)
noice.named(ui, "Bass")
noice.end_row(ui)
noice.end_layout(ui)
```

With `""` as the name, nothing is written below it. `named` says to scripts and screen readers what it is for then.

`suggest` is a text box with a list of what the person could mean. It shows the items that have what was typed in them, those that begin with it first. Case and accents don't matter, so "ha noi" finds "Hà Nội":

```
app.name = noice.suggest(ui, app.name, "City", ["Berlin", "Bern", "Hà Nội", "Đà Nẵng"])
if noice.entered(ui)
  save(app)
```

Down and Up go through the list, and Enter, Tab or a click takes an item. That Enter isn't for the program, so `entered` is true only for an Enter without a choice in the list. Alt+Down or F4 shows all items. People can also type something that isn't in the list, so compare with the items when only those are allowed, or use a dropdown. The items can change in every frame, for example when they come from a search. With 10,000 items, a frame takes about 3 ms longer while the list is open.

Longer texts, undo and "Find" are in [TEXT.md](TEXT.md).

A `hint` comes when the mouse stays for `ui.patience` seconds, which is half a second.

## Parts that stay as they are

In a window with hundreds of widgets, most frames change only a few of them. `start_still` skips the parts that didn't change and shows them as they were. Make a `noice.Still()` for each part once, before the loop:

```
use noice

fn main()
  let window = noice.open_app("Songs", 500, 400)
  let ui = noice.Ui()
  let songs = ["Morning", "Rain", "Night train"]
  let chosen = 0
  let changes = 0
  let list = noice.Still()
  while noice.next_frame(window, ui, [0.0])
    noice.start_list(ui)
    if noice.start_still(ui, list, f"{changes} {chosen}")
      for i, song in songs
        if noice.item(ui, song, i == chosen)
          chosen = i
    noice.end_still(ui, list)
    if noice.button(ui, "Add a song")
      push(songs, f"Song {length(songs) + 1}")
      changes += 1
    noice.end_list(ui)
```

The text after the `Still` has to change whenever the part would look different. Here it has the chosen song, and a number that goes up when the list changes. **What you leave out of it can stay old on the screen**, until the person clicks, presses a key or moves the mouse onto something in the part.

- `end_still` comes in every frame, outside the `if`.
- In a layout, the part is a column, as from `start_column`.
- Noice builds the part anyway when the person clicks or presses a key, when the theme, the font or the size changes, and when it isn't sure for another reason.
- Parts with text boxes, tabs, tables, lists that scroll, menus or pictures in them work, but Noice builds them in every frame. The same goes for `smooth`. Without the graphics card, it also goes for parts with lines or round shapes. A list that scrolls goes around the parts, as above.
- A long list can have a `Still` for each row, or for each hundred rows. Then a change in one row only builds that part again.

## Dates and times

A box for a date gives the program a text such as "2026-12-24", or "" for no date, whatever the person sees. A `noice.Dates` says how they see it: the order of day, month and year, the sign between them, whether weeks begin on Sunday, and the first and last date that can be chosen. A box for a time gives "14:30":

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.words(ui, "Born on", ui.front)
app.born = noice.date(ui, app.born, noice.Dates(order="dmy", sign="/", last=noice.today()))
noice.words(ui, "Starts at", ui.front)
app.starts = noice.time(ui, app.starts, noice.Times(first="08:00", last="17:30", step=15))
noice.end_layout(ui)
```

People type the date or open a calendar: with the arrow at the right, Alt+Down, F4, or the button of a gamepad. In the calendar the arrows go through the days, PageUp and PageDown through the months, with Shift through the years, and Home and End to the ends of the month. Enter or a click chooses, and Escape leaves the date as it was. The small box of a time has a part for the hours and one for the minutes: left and right go from one to the other, up and down change it, and Escape brings back the old time.

What is typed counts only when it is a whole date in the order that the program asked for, with a year of four digits. "03/04" and "3/4/26" are never taken for a date: the box turns red, the value stays as it was, and `describe` says `not a date: 3/4/26`. An empty box says how a date is written, such as DD/MM/YYYY, so nobody has to guess whether 03/04 is in March or in April. `noice.Times(seconds=true)` takes seconds too. With `noice.Times(half=true)` a time is written as "2:30 PM", and "2:30" alone is no time.

The names in the calendar are English unless the program gives its own, twelve months and seven short days from Monday to Sunday:

```
let months: [text] = []
for i in 1..13
  push(months, f"Tháng {i}")
let viet = noice.Dates(order="dmy", sign="/", months=months, days=["T2", "T3", "T4", "T5", "T6", "T7", "CN"], hint="Ngày sinh")
app.born = noice.date(ui, app.born, viet)
app.starts = noice.time(ui, app.starts, noice.Times(half=true, am="SA", pm="CH"))
```

A program can count with these texts too. `noice.today()` is today, `add_days("2026-12-24", 10)` is "2027-01-03", and `add_months("2026-01-31", 1)` is "2026-02-28", because February has no 31st. `days_between(from, to)` counts the days, and `weekday_of` is 1 for Monday up to 7 for Sunday. `written_date(app.born, viet)` is the date as the person reads it, "24/12/2026", and `read_date("24/12/2026", viet)` is the way back, which gives "" for anything that isn't a whole date. `written_time` and `read_time` do the same for times. Dates sort right as texts, and can be saved as they are.

In a script and in `describe`, the open calendar has a button for each arrow, "Month before", "Next month", "Year before" and "Next year", and an item for each day by its date, so `click 24/12/2026` chooses it. The box of a time has "Hours up", "Hours down", "Minutes up" and "Minutes down". `type 24/12/2026` into the box works as well.

## Markdown

`rich` shows a text written as Markdown, such as the answer of an AI or a page of help: headings, **bold**, *slanted* and ~~crossed out~~ words, `code`, links, lists, ticks, quotes, tables and programs with their colors. It's as high as it needs, so put it into a list. With `stay_next`, the list stays at its end when more comes, unless the person scrolled up:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.stay_next(ui)
noice.start_list(ui)
for message in app.chat
  let address = noice.rich(ui, message)
  if address != ""
    noice.open_link(address)
noice.end_list(ui)
app.name = noice.edit(ui, app.name, "Ask something")
noice.end_layout(ui)
```

- `rich` gives back the address of a link in the frame in which the person clicks it, and nothing opens by itself. The text can come from a stranger, so open links with `open_link`, which only takes http, https and mailto. The address is shown next to the mouse.
- A picture is a link with its name, because the text can come from a stranger. For texts of your own, `ui.picture_folder = "help"` shows the pictures in this folder and in the folders there: a line with `![A cat](cat.png)`, also with several next to each other. Each is as large as it is, or as wide as there is room, and loads while the program goes on. HTML is shown as it is written, apart from `<br>`.
- The person can mark text with the mouse, also over several texts in the same list, and copy it with Ctrl+C. `rich_marked` gives back what is marked, for a menu of your own. Programs have a button that copies them. `ui.copy_name = "Kopieren"` changes its name, and `""` leaves it out.
- A new line in a paragraph is only a space, as Markdown has it. An empty line begins a paragraph, and two spaces or a `\` at the end of a line begin a new line.
- A text that grows can be given to it in each frame. Only its last part is read again. For letters of programs that are all equally wide, set `ui.code_font`.
- In Hebrew and Arabic, a paragraph shows its links, but not what is bold or slanted.

## Dialogs

A dialog of your own has a layout in it too. The two numbers are how large it is. With 0 as the second one, it's as high as what is in it. It gets higher when more is in it, and scrolls when the window is too small. A row at its end, such as the buttons, stays in sight then. The person can move it by its title:

```
if app.names_it
  noice.start_form(ui, "A new name", 240.0, 0.0)
  app.name = noice.edit(ui, app.name, "Name")
  if noice.main_button(ui, "Done") or ui.escape
    app.names_it = false
  noice.end_form(ui)
```

Dialogs for files are in [FILES.md](FILES.md).

## Short messages

`notice` tells what happened without asking for an answer. The message stands at the bottom of the window for four seconds, or longer when the text is long or the mouse is over it. Call it once, when it happens, not in every frame:

```
if noice.button(ui, "Save")
  save(app)
  noice.notice(ui, "Saved")
if noice.button(ui, "Delete")
  let which = noice.notice_with(ui, "Deleted " + app.name, "Undo")
  app.deleted[which] = app.name
  app.name = ""
let pressed = noice.notice_pressed(ui)
if contains(app.deleted, pressed)
  app.name = app.deleted[pressed]
  remove(app.deleted, pressed)
```

`notice_with` adds a button and stays for eight seconds or more. A way back after "Delete" is often better than a question before it. Two such messages can stand there at the same time, so each has a number of its own. Keep what was deleted under that number, as `app.deleted: {int: text}` does here, or "Undo" brings back the wrong thing. `notice_pressed` gives the number once after a click on the button and 0 otherwise, so ask for it in every frame, outside of the code that called `notice_with`. Tab reaches the button after the last widget. Three messages fit at the same time, and the same message without a button only stays longer when it comes again. What the person has to know before going on belongs into a dialog.

In a loop of your own, `noice.finish` draws them, and `ui.font` has to be set. A script reaches the end of a message with `skip 5000`.

## Which widget is which

Widgets can come and go from one frame to the next. Noice recognizes each by its kind and its text, so the focus and a click stay with the right one. When it isn't sure, nothing is pressed. When rows change while a "Delete" is held down or a menu is open, the texts in the row tell whether it is still the same one. If it isn't, the button does nothing and the menu closes. Widgets without a text of their own, such as text boxes, or rows that all have a button "Delete", need a name when rows can come and go. `set_name` gives them one, as in [the form of an app](FUNCTIONS.md#the-form-of-an-app). It counts for all widgets up to the next name.

`noice.focus_on(ui, 0)` gives the keys to a widget by its number, counted from 0 in the order in which they are called. A menu that opens starts at its first item that way.

## Another order

A person can bring things into another order with the mouse, or with Alt and the arrows while they have the keys. Say `movable` after each thing, with a name for all that can change places, the number of its list and its place there. `moved` tells what went where, and the program moves it:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.start_list(ui)
for i, task in app.chat
  noice.set_name(ui, task)
  if noice.item(ui, task, i == app.folder)
    app.folder = i
  noice.movable(ui, "tasks", 0, i)
noice.set_name(ui, "")
noice.end_list(ui)
let move = noice.moved(ui, "tasks")
if move.from >= 0
  let task = remove(app.chat, move.from)
  insert(app.chat, move.to, task)
  app.folder = noice.after_move(move, 0, app.folder)
noice.end_layout(ui)
```

- The program can add, remove and sort things while the person holds one, for example when a download ends. The move is for the thing in the hand then, wherever it is by now, and there is none when it's gone. `set_name` before each thing says which one it is, such as the number of a task. Without it, Noice goes by the text of its first widget. The drag ends when that text changes, or when several have the same and their count changes.
- After `end_group`, `end_column` or `end_row`, `movable` is for everything in there, such as a card with buttons in it. The buttons still work.
- For several lists, give each a number. The card goes from list `move.from_list` to `move.to_list`. Say `noice.move_into(ui, "cards", 1)` after `end_list` or `end_column`, so that something can fall into the list while it's empty.
- For tabs and tables, `noice.moves_next(ui, "tabs")` right before them is enough. The rows of a table can only be moved while it isn't sorted by a column.
- For rows of a table that go into something else, such as mails into a folder, call `drags_next` right before the table instead, and `move_into` after each folder, with the numbers from 1. `move.from` is the row and `move.to_list` the folder. The rows keep their order in the table, so it can be sorted. With `several=true`, all marked rows go along, and `table.marked` has them. The program takes them out of its rows, or leaves them there, as when a label is put on them. Only the mouse can drag them, so give the person a menu or a button for it too:

```
for i, name in ["Archive", "Trash"]
  noice.item(ui, name, false)
  noice.move_into(ui, "mails", i + 1)
noice.drags_next(ui, "mails")
noice.table(ui, table, ["From", "Subject"], rows)
let dragged = noice.moved(ui, "mails")
if dragged.from >= 0
  app.said = f"{rows[dragged.from][1]} goes into folder {dragged.to_list}"
```

- Rows can also go into folders of a tree and into other rows. After `tree`, `noice.move_into_tree(ui, folders, "files", 1)` makes its folders take them, and `move.to` is the number of the entry then. A closed folder opens when the person holds something over it for a moment. After a `table_row`, `move_into` is for that row, as for the folders in a list of files. Rows that are dragged never go into themselves. `folders` and `found` are made once, before the loop:

```
let folders = noice.Tree()
let found = ["Photos/", "cat.png"]
```

```
noice.tree(ui, folders)
noice.move_into_tree(ui, folders, "files", 1)
noice.drags_next(ui, "files")
for i in noice.start_rows(ui, table, ["Name"], length(found))
  noice.table_row(ui, table, [found[i]], false, -1)
  if ends_with(found[i], "/")
    noice.move_into(ui, "files", 1000 + i)
noice.end_rows(ui, table)
let file = noice.moved(ui, "files")
if file.from >= 0 and file.to_list == 1
  app.said = f"{found[file.from]} goes into {noice.entry_path(folders, file.to)}"
if file.from >= 0 and file.to_list >= 1000
  app.said = f"{found[file.from]} goes into {found[file.to_list - 1000]}"
```

- `after_move` says where something is after the move, for what the program has chosen. A table does this for `chosen` and `marked` by itself.
- Escape stops it, and so does letting go far away from every list. A list goes on when the mouse stays at its upper or lower edge.

## Keys

All widgets work with the mouse and with the keys, except charts, which only show their values under the mouse.

Tab and Shift+Tab go from one widget to the next, and so do the up and down arrows where a widget has no use for them. The widget that has the keys takes these, as programs on Windows do:

| Widget | Keys |
|---|---|
| Menu | Enter, Space or the down arrow opens it. Alt with the first letter of its name opens it from anywhere, and F10 gives the keys to the first menu. In an open menu, Home, End and the first letter of an item go there, and the left and right arrows go to the menu beside it |
| Menu for a right click | Shift+F10 or the menu key opens it for the widget that has the keys |
| Tabs | The left and right arrows, Home and End. Ctrl+Tab, Ctrl+Shift+Tab, Ctrl+PageDown and Ctrl+PageUp turn the page from any widget after the tabs, and go around at the ends |
| Slider | The left and right arrows, Home and End for the ends, and PageUp and PageDown for a fifth of the way |
| Vertical slider | The up and down arrows, and the others of a slider. The left and right arrows go to the widgets beside it |
| Choice | The up and down arrows, Home, End, and the first letters of an item |
| Dropdown | Enter, Space, F4 or Alt with the down arrow opens it. Home, End, PageUp, PageDown and the first letters of an item choose, also while it is closed |
| Table | The arrows, PageUp, PageDown, Home, End, and the first letters of a row's first cell unless it comes from `start_rows`. The up arrow in the first row goes to the names over the columns: there, the left and right arrows choose a name, Enter or Space sorts by it, and the down arrow goes back to the rows |
| Table with `edits` | The arrows, PageUp and PageDown go to other cells. Home and End go to the first and last column, and with Ctrl to the first and last cell. With Shift, all of them mark a block, and Ctrl+A marks everything. Enter and F2 change a cell. After that, Enter goes down, Shift+Enter up, and Tab and Shift+Tab to the next cell and the one before. After some cells with Tab, Enter goes to the next row, below the first of them. At the ends of a row, Tab leaves the table |
| Dialog | Enter in a text box, a choice or a slider presses the main button, unless the program asked for it with `entered`. Escape is in `ui.escape` |

Letters that are typed within a second make one word, so "da" finds "Date" and not "Apple". The same letter again goes to the next item that begins with it. A widget that used a key empties `ui.key`, and `input.key` still has it.

One thing differs from Windows, for games: a gamepad has no Tab, so the up and down arrows lead out of a widget, and the left and right arrows out of a vertical slider. They don't change a slider that isn't vertical or a closed dropdown, and at the first and last item of a choice or a table they go on to the next widget.

The names of the keys, the mouse and gamepads are in [WINDOWS.md](WINDOWS.md#what-the-person-did).

## Themes

A theme has the colors of all widgets. `dark_theme` is what they have by themselves, `light_theme` is the other one, and `set_theme` can be called again at any time. `main` is the color of the main button, ticks and sliders:

```
let theme = noice.dark_theme()
if noice.system_is_light()
  theme = noice.light_theme()
theme.main = noice.rgb(47, 91, 208)
noice.set_theme(ui, theme)
```

`theme.corner` is how round buttons, boxes and lists are. It is 0.0 by itself, which is square, and 9.0 looks soft.

A desktop can choose the look of all programs. When `NOICE_THEME` has the path of such a file, `dark_theme`, `system_letters` and `code_letters` follow it, and so does a program that never calls `set_theme`:

```text
back 0d0a18
main ffdca8
corner 9
font /usr/share/fonts/opentype/inter/Inter-Regular.otf
```

The colors have the names of the fields of `Theme`. What the file leaves out stays as it is. On Android, the file is `/product/media/norizon/theme`, where only the system can put it. `code_font` is for `code_letters`, and of several lines with a font, the first one that is there counts. `noice.theme_of` reads such lines too, for a program that lets people choose its look.

Write with these colors too, so that the text fits every theme: `ui.back` is behind everything, `ui.front` is for text and `ui.quiet` for text that matters less. There are also `ui.panel`, `ui.raised`, `ui.edge`, `ui.rim` for the frame of what can be changed, `ui.main` and `ui.on_main`.

They can also be changed for a single widget and put back after it, for a text box on a yellow note, for example. `ui.edge` is behind letters that are marked there:

```
let was = [ui.panel, ui.front, ui.edge]
ui.panel = noice.rgb(255, 230, 140)
ui.front = noice.rgb(40, 36, 30)
ui.edge = noice.rgb(230, 190, 90)
app.notes = noice.area(ui, app.notes)
ui.panel = was[0]
ui.front = was[1]
ui.edge = was[2]
```

`noice.night()` and `noice.cream()` in the examples below are `ui.back` and `ui.front` of the dark theme, and never change.

## Menus of games

Without a layout and `ui.font`, `button`, `slider`, `choice` and `label` are small and stand under each other in the middle of `ui.x`. NoirEngine uses them:

```
noice.begin(ui, input)
ui.x = 160.0
ui.y = 20.0
if noice.button(ui, "PLAY")
  app.page = 1
app.volume = noice.slider(ui, "VOLUME", app.volume, 0.0, 1.0)
app.size = noice.choice(ui, ["EASY", "NORMAL", "HARD"], app.size)
noice.finish(ui)
```
