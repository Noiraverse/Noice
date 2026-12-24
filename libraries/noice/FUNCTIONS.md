# All functions of Noice

[README.md](https://github.com/Noiraverse/Noice/blob/main/README.md) has a small app to begin with. Here is an example for everything else. Each section stands on its own.

- [Every function](#every-function): a program that all examples go into
- [Widgets that find their own place](#widgets-that-find-their-own-place): layouts, the shortest way to an app
- [Widgets at places of your own](#widgets-at-places-of-your-own): also dialogs, files, themes, text, shapes, pictures, the window, sounds and shaders
- [Trying a program](#trying-a-program) without a person: what is on the screen as text, and clicks by name
- [Widgets](#widgets), [shapes and smooth letters](#shapes-and-smooth-letters), and [shaders](#shaders), with pictures of them

## Every function

This is a whole program with a window, one widget and smooth letters. All examples after it go on from here:

```
use noice

fn main()
  let window = noice.open_window("My app", 640, 400, noice.resizable)
  let font = noice.system_letters(window, 13.0)
  let ui = noice.Ui()
  ui.font = font
  let input = noice.Input(x=-1.0, y=-1.0)
  let clicks = 0
  while noice.next_input(window, input, 200)
    noice.fit_window(window, 640, 400)
    noice.begin(ui, input)
    if noice.pixel_button(ui, font, f"Clicked {clicks} times", noice.Look(main=true), 20.0, 20.0, 200.0)
      clicks += 1
    noice.finish(ui)
    noice.clear(window, noice.night())
    noice.draw_boxes(window, ui)
    noice.show(window)
  noice.close_window(window)
```

With a size above 16, buttons, rows, lines and all other widgets get higher, so that the letters fit. In a layout with `[]` everything moves along. Heights that the program writes itself, such as `[26.0, 0.0]`, stay as they are.

`next_input` waits up to 200 milliseconds for something to happen, so the program does nothing while nobody uses it. After a click or a key, the next call doesn't wait, because the frame after it often looks different. `window.busy` is false once nothing happened for that long, which is a good moment to save. A game that always moves passes 0. The 32 lets the person change the size of the window, and 0 keeps it fixed.

### The frame

In a loop of your own, a layout can need a second try, because it only knows at its end how much room everything needs. `is_settled` says whether to show this one:

```
noice.finish(ui)
if noice.is_settled(window, ui)
  noice.clear(window, ui.back)
  noice.draw_boxes(window, ui)
  noice.show(window)
```

`noice.open_app` and `noice.next_frame` do all of this in two lines, with a layout that fills the window. They are enough for most programs with widgets:

```
use noice

fn main()
  let window = noice.open_app("My app", 640, 400)
  let ui = noice.Ui()
  let clicks = 0
  let saved = true
  let asks = false
  while noice.next_frame(window, ui, [])
    if noice.main_button(ui, f"Clicked {clicks} times")
      clicks += 1
      saved = false
    if noice.button(ui, "Save")
      saved = true
    window.asks = not saved
    if window.closes
      asks = true
    if asks
      let answer = noice.ask(ui, "Leave without saving?", "The clicks are lost then.", ["Leave", "Stay"])
      if answer >= 0
        asks = false
      window.quits = answer == 0
```

When the window is too small for everything in it, the page scrolls. When someone sets another scale in the settings of the system, the window grows with it as far as the screen allows.

A small program, such as a list of tasks or a form, can use `noice.open_quick` instead of `noice.open_app`. The processor draws it then, and it starts several times faster and takes about a tenth of the memory, because the graphics card isn't started. Boxes, letters and most widgets look the same. Keep `open_app` for charts, photos and anything that moves, and for large windows: circles and lines have rough edges in the other one. On macOS and Wayland, both are the same.

`next_frame` waits up to `window.wait` milliseconds, which is 500 unless the program sets it. A frame that looks like the one before isn't drawn again, so a program that waits hardly uses the processor. `window.quits = true` ends the loop. While `window.asks` is true, the window stays when the person closes it, and `window.closes` is true for one frame, which is the moment to ask with a dialog. For letters of your own, set `ui.font` before the loop. What the mouse and the keys did is in `ui`: `ui.key`, `ui.ctrl`, `ui.click`, `ui.mouse_x` and so on. `window.input` has the rest, such as the sticks of a gamepad. It can be empty before the first frame, so Noira wants a check:

```
let did = window.input
if did
  if noice.is_held(did, "Left")
    app.x -= 2.0
```

Colors, pictures, shapes and everything else below work with this loop too. It opens and closes the layout by itself, so leave out `start_layout` and `end_layout` then. A loop of your own is for several windows.

### Widgets that find their own place

Between `start_layout` and `end_layout`, widgets go one under the other, and the program works out no places. It needs `ui.font = font`, once before the loop, as the program above has it. This is a page with settings:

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

The list at the end of `start_layout`, `start_row` and `start_column` says how large each part is: heights in a layout and in a column, widths in a row. Parts with 0 share what is left. With `[]`, everything gets the size that it needs, and tables, lists, text areas and charts share what is left after that, also when buttons come below them. In a row without sizes, a text box takes the room that the others leave, and what doesn't fit goes into the next line. When rows begin with a label and a box to fill in, the boxes stand under each other and get at most 320 wide. A page that is still too small for its window scrolls. Each widget, row, column or list takes the next part. This is a window with menus, a list at the left, a text box that fills the rest, and a line at the bottom:

```
noice.start_layout(ui, noice.page(ui, 10.0), [26.0, 0.0, 16.0])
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

`start_column` puts parts under each other inside of a row, and `end_column` ends it: `noice.start_column(ui, [170.0, 0.0])`. `noice.tabs(ui, ["One", "Two"], app.page)` and `noice.table(ui, table, ["Name", "Size"], rows)` work the same way. `words_right` ends at the right edge of its part. `start_list` is the part that scrolls: any widgets can be in it, and it shows a bar when they don't fit. The program stops with a message when more or fewer things come than there are parts. When a part has nothing in it for now, call `noice.skip(ui)` for it, for example in an `else`. `noice.next_place(ui, 0.0, 0.0)` takes the next part and gives back left, top, width and height, so your own drawings can stand in a layout too. `app.paint = noice.color_box(ui, app.paint)` picks a color. Charts have a section of their own below.

`words` breaks a text into lines, and ends with "..." when its part has a fixed height that is too small. For a long text, such as a mail, `reader` scrolls, and the person can mark and copy the text but not change it. `start_group` puts a box with a name around widgets, and its list has heights, as in a column. `divider` is a line between two parts that the person can drag. Its own part is 6 wide, or 6 high in a column:

```
noice.start_layout(ui, noice.page(ui, 10.0), [])
noice.start_row(ui, [app.wide, 6.0, 0.0])
noice.start_group(ui, "Folders", [])
noice.words(ui, "Inbox", ui.front)
noice.end_group(ui)
app.wide = noice.divider(ui, app.wide, 80.0, 300.0)
noice.start_group(ui, "Mail", [0.0, 26.0])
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

`every` is true in the first frame and then once in so many seconds, and the window waits for just that long. A program that measures something once a second needs almost no processor time this way:

```
if noice.every(window, 1.0)
  push(app.heat, 21.5)
```

For what moves by itself, `noice.frame_seconds(window)` gives the seconds since the last frame. This ball flies as fast on every computer. `ui.soon = 1` asks for the next frame right away:

```
use noice

fn main()
  let window = noice.open_app("Ball", 400, 200)
  let ui = noice.Ui()
  let x = 0.0
  while noice.next_frame(window, ui, [])
    x += 120.0 * noice.frame_seconds(window)
    if x > 400.0
      x = -20.0
    noice.circle(ui, x, 100.0, 10.0, ui.front)
    ui.soon = 1
```

It is 0 in the first frame and never more than 0.1, so nothing jumps when the program had to wait. To measure how long something took, use `clock()`.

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

What is typed counts only when it is a whole date in the order that the program asked for, with a year of four digits. "03/04" and "3/4/26" are never taken for a date: the box turns red, the value stays as it was, and `describe` says `not a date: 3/4/26`. An empty box says how a date is written, such as DD/MM/YYYY, so nobody has to guess whether 03/04 is in March or in April. With `noice.Times(half=true)` a time is written as "2:30 PM", and "2:30" alone is no time.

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

The program has the text itself, so don't print it, and don't save it as it is.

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
- A picture is a link with its name. HTML is shown as it is written, apart from `<br>`.
- The person can mark text with the mouse, also over several texts in the same list, and copy it with Ctrl+C. `rich_marked` gives back what is marked, for a menu of your own. Programs have a button that copies them. `ui.copy_name = "Kopieren"` changes its name, and `""` leaves it out.
- A new line in a paragraph is only a space, as Markdown has it. An empty line begins a paragraph, and two spaces or a `\` at the end of a line begin a new line.
- A text that grows can be given to it in each frame. Only its last part is read again. For letters of programs that are all equally wide, set `ui.code_font`.
- In Hebrew and Arabic, a paragraph shows its links, but not what is bold or slanted.

A dialog of your own has a layout in it too. The two numbers are how large it is. With 0 as the second one, it's as high as what is in it. It gets higher when more is in it, and scrolls when the window is too small. A row at its end, such as the buttons, stays in sight then. The person can move it by its title:

```
if app.names_it
  noice.start_form(ui, "A new name", 240.0, 0.0)
  app.name = noice.edit(ui, app.name, "Name")
  if noice.main_button(ui, "Done") or ui.escape
    app.names_it = false
  noice.end_form(ui)
```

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

### Widgets at places of your own

Every place and size is a number with a point, from the top left. A widget gives its value back, so the program keeps it and hands it over again in the next frame. The three numbers at the end are left, top and width. Only `pixel_check`, `pixel_tabs` and `pixel_menu` work out their own width.

```
app.name = noice.pixel_edit(ui, font, app.name, 20.0, 60.0, 200.0)
app.notes = noice.pixel_area(ui, font, app.notes, 20.0, 90.0, 200.0, 100.0)
app.sound = noice.pixel_check(ui, font, "Sound", app.sound, 20.0, 200.0)
noice.tip(ui, font, "Turns all sounds on or off")
app.page = noice.pixel_tabs(ui, font, ["One", "Two"], app.page, 240.0, 20.0)
app.size = noice.pixel_choice(ui, font, ["Small", "Large"], app.size, 240.0, 60.0, 160.0)
app.color = noice.pixel_dropdown(ui, font, ["Red", "Green", "Blue"], app.color, 240.0, 110.0, 160.0)
app.volume = noice.pixel_slider(ui, font, "Volume", app.volume, 0.0, 1.0, 240.0, 140.0, 160.0)
app.lives = noice.pixel_number(ui, font, "Lives", app.lives, 0.0, 9.0, 1.0, 240.0, 170.0, 160.0)
noice.pixel_progress(ui, font, "Loading", 0.4, 240.0, 200.0, 160.0)
```

An arrow moves a slider by a tenth of its way, and by a hundredth with Shift. For whole numbers, call `noice.step_next` right before the slider. The mouse stops at these steps too:

```
noice.step_next(ui, 1.0)
app.red = noice.pixel_slider(ui, font, f"Red: {app.red}", app.red, 0.0, 255.0, 240.0, 230.0, 160.0)
```

A text box has no name in it, so write one into it while it is empty. `focus_next` gives the keys to the next widget, for example to a text box that just appeared. Call it once, not in every frame:

```
if app.adds
  noice.focus_next(ui)
  app.adds = false
app.search = noice.pixel_edit(ui, font, app.search, 20.0, 60.0, 200.0)
if app.search == ""
  noice.write(ui, font, "Search", 32.0, 66.0, 1.0, noice.slate())
```

`entered` is true when Enter was pressed in the widget right before it. So a person can add one thing after another without the mouse. The text box keeps the keys:

```
app.name = noice.pixel_edit(ui, font, app.name, 20.0, 60.0, 200.0)
if noice.entered(ui) and app.name != ""
  push(rows, [copy(app.name), "0"])
  app.name = ""
```

`noice.focus_on(ui, 0)` gives the keys to a widget by its number, counted from 0 in the order in which they are called. A menu that opens starts at its first item that way.

Widgets can come and go from one frame to the next. Noice recognizes each by its kind and its text, so the focus and a click stay with the right one. When it isn't sure, nothing is pressed. Widgets without a text of their own, such as text boxes, or rows that all have a button "Delete", need a name when rows can come and go. It counts for all widgets up to the next name:

```
for i, task in ["Buy milk", "Call An"]
  noice.set_name(ui, task)
  if noice.pixel_button(ui, font, "Delete", noice.Look(), 20.0, 40.0 + number(i) * 30.0, 80.0)
    save(app)
noice.set_name(ui, "")
```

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
- `after_move` says where something is after the move, for what the program has chosen. A table does this for `chosen` and `marked` by itself.
- Escape stops it, and so does letting go far away from every list. A list goes on when the mouse stays at its upper or lower edge.

A drawing area is a widget too. `noice.place` makes one, and `ui.over` says whether the mouse is on it, but not while a menu or a dialog covers it. Set something of your own to true at the click, and keep it until the button comes up, so the mouse can leave the area while it drags:

```
let me = noice.place(ui, 420.0, 240.0, 200.0, 100.0)
noice.box(ui, 420.0, 240.0, 200.0, 100.0, ui.panel)
if ui.over == me
  ui.pointer = noice.Pointer.cross
if ui.click and ui.over == me
  app.drags = true
if app.drags
  app.at = input.x - 420.0
  app.drags = input.down
noice.box(ui, 420.0 + clamp(app.at, 0.0, 196.0), 240.0, 4.0, 100.0, ui.main)
```

`noice.pressed(ui, me)` is true for a click on it, and for Enter while it has the keys, which is when `ui.focus == me`.

Menus give back which item was chosen in this frame, counted from 0, or -1. What comes after `\t` is at the right, and `-` is a line, which counts too. `pixel_context` is a menu for a right click in an area:

```
let chosen = noice.pixel_menu(ui, font, "File", ["Open\tCtrl+O", "Save\tCtrl+S", "-", "Quit"], 0.0, 0.0)
if chosen == 1 or input.ctrl and input.key == "S"
  save(app)
chosen = noice.pixel_menu(ui, font, "Help", ["Website"], 48.0, 0.0)
if chosen == 0
  noice.open_link("https://github.com/Noiraverse/Noice")
if noice.pixel_context(ui, font, ["Copy"], 20.0, 90.0, 200.0, 100.0) == 0
  noice.copy_text(app.notes)
```

A table needs a `noice.Table()` that the program makes once, before its loop. It sorts by itself when somebody clicks on a name, and `table.chosen` is still the place in `rows`. When the columns don't fit, it scrolls sideways:

```
let rows = [["cat.png", "812"], ["dog.png", "96"]]
if noice.pixel_table(ui, font, table, ["Name", "Size"], rows, 20.0, 220.0, 300.0, 120.0)
  open_file(rows[table.chosen][0])
```

Numbers are sorted as numbers, so "cell 2" comes before "cell 10", 900 KB before 2 MB, and "950" before "1,000". Empty cells are always last. With `noice.Table(several=true)`, Ctrl, Shift and Ctrl+A mark several rows, and `table.marked` has their places in `rows`, the smallest first. Remove rows from the last one up, and empty the list then:

```
if input.key == "Delete"
  reverse(table.marked)
  for i in table.marked
    remove(rows, i)
  table.marked = []
  table.chosen = -1
```

`parts` says how wide the columns are: a number, 0 to share what is left, or -1 for as wide as what is in it. `key` is the column that says which row is which. The chosen row stays the same one then when the program changes `rows`. Rows can have thicker letters and other colors, by their places in `rows`. With a `key`, use `strong_of` and `colors_of` instead, which go by the text in that column and stay right when rows come and go, as in `people.strong_of["An"] = true`:

```
let people = noice.Table(parts=[0.0, 80.0], key=0)
people.strong = {1: true}
people.colors = {0: noice.rgb(220, 60, 60)}
noice.pixel_table(ui, font, people, ["Name", "Age"], [["Mai", "31"], ["An", "28"]], 20.0, 220.0, 300.0, 120.0)
```

A table of 100,000 rows needs a text for each cell, and most of them are never seen. `start_rows` asks only for the rows on the screen, and they come from wherever the program has them. It doesn't sort by itself. When `mails.sorts` is true, somebody clicked on a name, and the program puts its rows in order by `mails.sort` and `mails.down`:

```
let mails = noice.Table(parts=[120.0, 0.0])
noice.start_layout(ui, noice.page(ui, 10.0), [0.0])
for i in noice.start_rows(ui, mails, ["From", "Subject"], 1000000)
  noice.table_row(ui, mails, ["Mai", f"Mail {i}"], i % 3 == 0, -1)
if noice.end_rows(ui, mails)
  app.said = f"Mail {mails.chosen} was opened"
noice.end_layout(ui)
```

The two values after the cells are whether the letters are thicker, and another color or -1. A column with -1 in `parts` is as wide here as the widest text that was on the screen so far, so it can grow while the person scrolls.

With `noice.Table(edits=true)`, the person can change the cells, as in a spreadsheet: with a double click, Enter, or just by typing. The table is true when a cell was changed. `table.begins` is true when the person begins, and the program can put another text into `table.text` then, such as the formula behind a number. `still=1` keeps the first column in place when the others scroll sideways:

```
if noice.pixel_table(ui, font, prices, ["What", "Price"], rows, 20.0, 220.0, 300.0, 120.0)
  rows[prices.chosen][prices.column] = prices.text
```

A color picker gives back the color, which is the same kind of number that `noice.rgb` makes. The four numbers are left, top, width and height:

```
app.paint = noice.pixel_color(ui, font, app.paint, 20.0, 40.0, 180.0, 160.0)
noice.box(ui, 210.0, 40.0, 40.0, 40.0, app.paint)
```

A chart from plain lists of numbers. Make the `noice.Chart` once, before the loop, and add the values in every frame, because the chart forgets them when it is drawn. `low` and `high` fix the ends of the side, and without them it finds round numbers. With `across=60`, the line comes from the right and shows the last 60 values. `bars=true` makes bars, and `labels` are the names along the bottom:

```
let warmth = noice.Chart(low=0.0, high=40.0, across=60)
noice.add_values(warmth, "Inside", app.heat)
noice.add_values(warmth, "Outside", [17.0, 18.5, 22.0])
noice.pixel_chart(ui, font, warmth, 20.0, 40.0, 280.0, 140.0)
```

In a layout, it is `noice.chart(ui, warmth)`. `zero=true` begins at 0 when `low` and `high` aren't fixed.

`line_chart` and `bar_chart` take a list of series instead, each with a name and its values, and the names along the bottom, or `[]` for none. It finds round numbers for the side by itself, and a bar chart always starts at 0. Where a value is missing, `0.0 / 0.0` leaves a gap. Make the series once and keep them, instead of making them again in every frame:

```
let days = ["Mon", "Tue", "Wed"]
let weather = [noice.Series(name="Hanoi", values=[17.0, 18.5, 22.0]), noice.Series(name="Da Lat", values=[15.0, 14.5, 16.0])]
noice.pixel_line_chart(ui, font, weather, days, 20.0, 40.0, 280.0, 140.0)
noice.pixel_bar_chart(ui, font, weather, days, 320.0, 40.0, 280.0, 140.0)
```

The colors of the series come from `noice.chart_color(ui, 0)` to `noice.chart_color(ui, 7)`. People with color blindness can tell neighbors apart, in the dark and in the light theme. From the ninth on, series are gray, so add small ones up before.

`pixel_fold` is a row that folds open, and `pixel_item` is a row that can be chosen. Together they make a tree:

```
app.open = noice.pixel_fold(ui, font, "Pictures", app.open, 20.0, 40.0, 140.0)
if app.open
  for i, name in ["Cats", "Dogs"]
    if noice.pixel_item(ui, font, name, app.folder == i, 36.0, 62.0 + number(i) * 22.0, 124.0)
      app.folder = i
```

That is fine for a few hundred entries. A `noice.Tree` takes 100,000 and more, because only those on the screen take time. Make it once, before the loop, and put the entries in once. In the loop, there is only the tree itself:

```
let pets = noice.Tree()
let cats = noice.add_folder(pets, -1, "Cats")
noice.add_entry(pets, cats, "Tom")
noice.add_entry(pets, -1, "Notes")
```

```
if noice.pixel_tree(ui, font, pets, 20.0, 40.0, 160.0, 200.0)
  app.said = noice.entry_path(pets, pets.chosen)
```

In a layout, it is `noice.tree(ui, pets)`, as large as its part. It is true when an entry that is no folder was opened, with a double click or Enter. The arrows, Page Up and Down, Home and End go through it, the right and left arrows open and close folders, and letters go to the next name that begins with them. When something opens, closes or changes above, what is on the screen stays where it is.

`add_entry` and `add_folder` give back a number, counted from 0. `pets.chosen` is such a number, or -1, so a program can keep what belongs to an entry in lists of its own, in the same order. `pets.names[i]` is the text and `pets.above[i]` the folder around it, or -1, and the program can change the text. `pets.colors[i]` and `pets.strong[i] = true` give an entry another color or thicker letters.

A folder can stay empty until somebody opens it. `asks` then has its number for one frame, and the program puts its content in:

```
let disk = noice.Tree()
noice.add_folder(disk, -1, "samples")
noice.start_layout(ui, noice.page(ui, 10.0), [0.0])
noice.tree(ui, disk)
for folder in disk.asks
  let path = noice.entry_path(disk, folder)
  let entries = noice.read_folder(path) else []
  for each in entries
    if each.folder
      noice.add_folder(disk, folder, each.name)
    else
      noice.add_entry(disk, folder, each.name)
  noice.sort_entries(disk, folder)
noice.end_layout(ui)
```

`empty_folder` throws away what is in a folder and asks again if it is open. `sort_entries` puts a folder in order, or the top with -1: folders first, and "Part 2" before "Part 10". `open_folder(disk, folder, true)` opens one, `open_all(disk, false)` closes all, and `show_entry` chooses an entry, opens what is around it and scrolls there. `remove_entry` removes one with everything in it. The numbers of the others stay the same, and a number never comes again. When everything changes, make a new `noice.Tree()`. A tree that reads the same folders again and again for hours grows with each of them. `noice.Tree(reuses=true)` doesn't, because a new entry gets the number of a removed one. What the program keeps by number has to be put at that number then, and not at the end of a list.

With `noice.Tree(several=true)`, Ctrl, Shift and Ctrl+A mark several, and `marked` has their numbers. Entries in a closed folder are never marked, so nothing happens to one that nobody sees:

```
if input.key == "Delete"
  for i in copy(pets.marked)
    noice.remove_entry(pets, i)
```

A part that scrolls, a question and a dialog of your own. Dialogs come after all other widgets:

```
app.offset = noice.start_scroll(ui, app.offset, 20.0, 40.0, 200.0, 100.0, 20.0 * 26.0)
for i in 0..20
  noice.pixel_button(ui, font, f"Item {i}", noice.Look(), 20.0, 40.0 - app.offset + number(i) * 26.0, 190.0)
noice.end_scroll(ui)

if app.asks
  let answer = noice.pixel_ask(ui, font, "Delete it?", "It can't be brought back.", ["Delete", "Cancel"])
  if answer >= 0
    app.asks = false
if app.names_it
  let at = noice.start_dialog(ui, font, "A new name", 240.0, 110.0)
  app.name = noice.pixel_edit(ui, font, app.name, at[0], at[1], 208.0)
  if noice.pixel_button(ui, font, "Done", noice.Look(main=true), at[0], at[1] + 36.0, 80.0) or ui.escape
    app.names_it = false
```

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

`save_text` writes a new file first, which then takes the place of the old one. So the old text stays when the disk is full. The file keeps its rights, and a locked one is a mistake. In a folder where the program can't make a new file, it can't save either. `file_time` says when a file was changed. This notices that another program wrote into the open file:

```
if window.woke and noice.file_time(app.file) != app.time
  app.said = "Another program changed this file"
```

`window.woke` is true when the person comes back to the window. Set `app.time = noice.file_time(app.file)` each time the app reads or saves the file.

A file that grows, such as a log, needn't be read again each time. `read_from` gives what came after a place, and the place for the next time. It never gives half a letter, but the last line can be there only in part. When the file became shorter, `again` is true, and `text` is all of it:

```
let new = noice.read_from("app.log", app.place) else noice.Grown(place=app.place)
if new.again
  app.log = ""
app.log += new.text
app.place = new.place
```

`read_folder` gives everything in a folder with its `name`, `size` in bytes and `time`, and says whether it is a `folder` and whether it is `hidden`. Use it in place of `list_folder` when the program needs more than the names. For a folder with 23,000 entries on Windows, that takes a fraction of a second, and asking for each name takes seconds:

```
let largest = noice.FolderEntry()
let entries = noice.read_folder("samples") else []
for each in entries
  if each.size > largest.size
    largest = copy(each)
app.said = f"{largest.name} has {largest.size} bytes"
```

`noice.now()` is the date and the time of day, and `noice.moment_of(noice.file_time(file))` those of a file:

```
let now = noice.now()
let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
app.said = f"{days[now.weekday - 1]}, {now.hour}:{now.minute}, {now.day}.{now.month}.{now.year}"
```

`ask_save` asks before it gives back a file that is there already, and adds the first end when the name has none. An end that the person typed stays, so with `[".csv"]`, "list" becomes "list.csv" and "list.txt" stays as it is. Set `files.name` before to suggest a name. `noice.ask_folder(ui, files, "Where to?")` chooses a folder. With `noice.Files(several=true)`, the person can open several files, and `files.files` has all of them. `files.folder` is where the dialog begins and where the person went.

A theme has the colors of all widgets. `dark_theme` is what they have by themselves, `light_theme` is the other one, and `set_theme` can be called again at any time. `main` is the color of the main button, ticks and sliders:

```
let theme = noice.dark_theme()
if noice.system_is_light()
  theme = noice.light_theme()
theme.main = noice.rgb(47, 91, 208)
noice.set_theme(ui, theme)
```

Write with these colors too, so that the text fits every theme: `ui.back` is behind everything, `ui.front` is for text and `ui.quiet` for text that matters less. There are also `ui.panel`, `ui.raised`, `ui.edge`, `ui.rim` for the frame of what can be changed, `ui.main` and `ui.on_main`. `noice.night()` and `noice.cream()` in the examples below are `ui.back` and `ui.front` of the dark theme, and never change.

`noice.end_of` is like `start_of` below, but keeps the end of a text that is too long, which says more for a path. `noice.pixel_reader(ui, font, app.notes, 20.0, 60.0, 200.0, 100.0)` is `reader` at a place of your own.

Text and shapes. The numbers of a color go from 0 to 255. The number after a text's left is the top of its line:

```
let red = noice.rgb(220, 60, 60)
noice.write(ui, font, "Hello", 20.0, 110.0, 1.0, noice.cream())
noice.write(ui, font, noice.start_of(font, app.notes, 100.0), 20.0, 130.0, 1.0, noice.slate())
let right = 300.0 - noice.width_of(font, "Right")
noice.write(ui, font, "Right", right, 110.0, 1.0, noice.cream())
for i, row in noice.wrapped(font, app.notes, 200.0)
  noice.write(ui, font, row, 20.0, 160.0 + number(i) * 16.0, 1.0, noice.cream())
noice.box(ui, 10.0, 10.0, 50.0, 20.0, red)
noice.frame(ui, 10.0, 40.0, 50.0, 20.0, noice.edge(), noice.panel())
noice.blend_box(ui, 10.0, 70.0, 50.0, 20.0, red, noice.night())
noice.round_box(ui, 70.0, 10.0, 50.0, 20.0, 6.0, noice.faded(red, 0.5))
noice.round_frame(ui, 70.0, 40.0, 50.0, 20.0, 6.0, 2.0, red)
noice.line(ui, 130.0, 10.0, 180.0, 60.0, 2.0, red)
noice.lines_through(ui, [130.0, 60.0, 150.0, 20.0, 180.0, 40.0], false, 2.0, red)
noice.bend(ui, [130.0, 80.0, 150.0, 40.0, 160.0, 120.0, 180.0, 80.0], 2.0, red)
noice.polygon(ui, [200.0, 60.0, 220.0, 20.0, 240.0, 60.0], noice.mixed(red, noice.cream(), 0.5))
noice.circle(ui, 270.0, 40.0, 20.0, red)
noice.circle_line(ui, 320.0, 40.0, 20.0, 3.0, red)
noice.arc(ui, 370.0, 40.0, 20.0, 0.0, 180.0, 3.0, red)
noice.start_clip(ui, 400.0, 20.0, 40.0, 40.0)
noice.circle(ui, 400.0, 20.0, 40.0, red)
noice.end_clip(ui)
noice.start_top(ui)
noice.box(ui, 0.0, 380.0, 640.0, 20.0, noice.panel())
noice.end_top(ui)
```

What is between `start_top` and `end_top` is drawn over everything else.

Load a picture once, before the loop. Nothing is drawn for a picture that is 0:

```
let cat = noice.load_picture(window, "cat.png", 64, 64) else 0
```

```
noice.picture(ui, cat, 20.0, 20.0, 64.0, 64.0)
noice.picture_part(ui, cat, [0.0, 0.0, 0.5, 0.5], 100.0, 20.0, 64.0, 64.0, 90.0, noice.faded(noice.cream(), 0.5))
```

`noice.draw_picture(window, cat, 20.0, 20.0, 64.0, 64.0)` draws it right away, over what `draw_boxes` drew before. Shapes of your own in `pixel_letters` have numbers from 1 to 31, and `noice.shape(ui, font, 1, 20.0, 20.0, 2.0, noice.cream())` draws one.

A program that shows one picture after another frees each with `noice.forget_picture(window, cat)`.

For photos, `preview` is easier. It loads a file while the program goes on, a few milliseconds in each frame, and draws it as large as fits into its place. It is true once the photo is there. For a file that can't be read, it draws a crossed frame and is true too. Only photos that can be seen are loaded, and those that nobody saw for the longest time are freed when all of them need more than 64 MB. So this can be a folder with thousands of photos, in a layout:

```
noice.start_list(ui)
for row in 0..(length(photos) + 3) // 4
  let at = noice.next_place(ui, 0.0, 100.0)
  for i in row * 4..min(row * 4 + 4, length(photos))
    if not noice.preview(window, ui, photos[i], at[0] + number(i - row * 4) * 140.0, at[1], 130.0, 100.0)
      noice.frame(ui, at[0] + number(i - row * 4) * 140.0, at[1], 130.0, 100.0, ui.edge, ui.panel)
noice.end_list(ui)
```

`noice.forget_previews(window)` frees them all, and also shows files that changed since. Call it before `restart_card`. Large PNG files still load in one piece.

`noice.picture_size("cat.png")` gives the width and the height of a picture without loading it, and a photo from a camera that was held upright is upright there too:

```
let size = noice.picture_size("cat.png") else [0, 0]
app.said = f"{size[0]} by {size[1]} dots"
```

`load_picture` is fast for small pictures of large .jpg files too, because it reads them at a half, a quarter or an eighth of their size.

A painting is a picture whose dots the program sets itself, such as the image of a paint program. This makes one before the loop, with 64 by 64 dots. `noice.load_painting(window, "cat.png")` makes one from a file:

```
let art = noice.new_painting(window, 64, 64)
```

After the dots changed, call `noice.update_painting` once. The mouse can move several times between two frames, and `input.trail` has all of these places as x, y, x, y and so on, so fast lines stay round:

```
if input.down and length(input.trail) > 0
  for i in 0..length(input.trail) // 2
    noice.set_dot(art, int(input.trail[i * 2]) - 20, int(input.trail[i * 2 + 1]) - 20, noice.cream())
  noice.update_painting(window, art)
noice.picture(ui, art.picture, 20.0, 20.0, 64.0, 64.0)
if noice.dot_at(art, 0, 0) == noice.cream()
  noice.save_painting(art, "art.png") else problem
    print(problem.message)
```

`noice.free_painting(window, art)` frees it. Pictures can have up to 67 million dots, such as 8192 by 8192, and larger ones are a mistake before they take any memory. For more, set `window.most_dots` before loading them. `save_painting` and `save_window` write a new file first, so the old one stays whole when something goes wrong. For lines and circles, a canvas is easier.

Things about the window. `save_window` comes after `draw_boxes` and before `show`:

```
noice.set_title(window, "My app: " + app.name)
noice.set_icon(window, "cat.png") else problem
  print(problem.message)
noice.set_smallest(window, 400, 240)
noice.set_full(window, app.full)
noice.set_pointer(window, ui.pointer)
app.notes = noice.copied_text()
if window.dropped != ""
  open_file(window.dropped)
noice.save_window(window, "picture.png") else problem
  print(problem.message)
```

A program can have several windows. Each needs a `Ui`, letters and an `Input` of its own, and pictures belong to the window that they were loaded for. Before the loop:

```
let tools = noice.Window()
let tools_ui = noice.Ui()
tools_ui.font = noice.pixel_letters("")
let tools_input = noice.Input()
```

In each frame, `noice.next_input` for the first window waits for all of them, and `noice.other_input` says what happened in another one. It is false when that one isn't open or when the person closed it. A new window goes beside the first one. When the person closes the first one, `next_input` is false, as always:

```
if noice.button(ui, "Tools") and not noice.is_open(tools)
  tools = noice.open_window("Tools", 200, 160, noice.resizable)
if noice.other_input(window, tools, tools_input)
  noice.fit_window(tools, 200, 160)
  noice.begin(tools_ui, tools_input)
  noice.start_layout(tools_ui, noice.page(tools_ui, 16.0), [])
  if noice.button(tools_ui, "Add one")
    app.size += 1
  noice.end_layout(tools_ui)
  noice.finish(tools_ui)
  noice.clear(tools, tools_ui.back)
  noice.draw_boxes(tools, tools_ui)
  noice.show(tools)
else if noice.is_open(tools)
  noice.close_window(tools)
```

A canvas is a picture that the program draws itself. Use one for an effect, for a painting, or for something that takes long to draw and rarely changes. Make it once. This one keeps what is in it, because of the -1. A color there, such as `noice.night()`, fills it first:

```
let canvas = noice.new_canvas(window, 200, 100)
```

```
let brush = noice.Ui()
noice.begin(brush, noice.Input())
noice.circle(brush, input.x, input.y, 4.0, noice.cream())
noice.finish(brush)
noice.start_canvas(window, canvas, noice.View(), -1)
noice.draw_boxes(window, brush)
noice.finish_canvas(window)
noice.picture(ui, canvas.picture, 0.0, 0.0, 200.0, 100.0)
noice.save_canvas(window, canvas, "painting.png") else problem
  print(problem.message)
```

A canvas has to be filled before `draw_boxes` puts it on the window. `noice.free_canvas(window, canvas)` frees it.

A new driver, for example, resets the graphics card while a program runs, and everything on it is gone. Letters and the pictures of `load_picture` come back by themselves. Canvases are empty after that, so a program that fills one only once has to do it again. `window.was_reset` is true for the one frame after it:

```
if window.was_reset
  noice.start_canvas(window, canvas, noice.View(), noice.night())
  noice.finish_canvas(window)
  noice.update_painting(window, art)
```

Sounds are .wav files, .ogg files with Vorbis in them, or numbers from -1 to 1 with 44,100 of them for each second. Many can play at once. Without a speaker, nothing is heard and nothing goes wrong. An .ogg file is unpacked when it is loaded, and 3 minutes of music take about half a second, so load it before the loop:

```
let speaker = noice.open_speaker()
let song = noice.load_sound("song.ogg") else noice.Sound()
let waves: [number] = []
for i in 0..4410
  push(waves, sin(number(i) * 0.06))
let beep = noice.make_sound(waves)
let music = noice.repeat_sound(speaker, song, 0.5)
```

And whenever something happens:

```
noice.play_sound(speaker, beep, 1.0)
noice.pause_sound(speaker, music, true)
noice.pause_sound(speaker, music, false)
noice.set_volume(speaker, music, 0.2)
noice.set_pitch(speaker, music, 1.5)
noice.set_loudness(speaker, app.volume)
if not noice.is_playing(speaker, music)
  music = noice.repeat_sound(speaker, song, 0.5)
noice.stop_sound(speaker, music)
```

`noice.free_sound(speaker, beep)` frees one sound, and `noice.close_speaker(speaker)` ends them all.

### Models in 3D

This is a whole program. It shows a model with the materials from its file, and the person turns it with the mouse and comes closer with the wheel:

```
use noice

fn main()
  let window = noice.open_shader_window("My model", 640, 400, noice.resizable)
  let ui = noice.Ui()
  let model = noice.load_model(window, "samples/tree.obj") else problem
    print(problem.message)
    return
  let view = noice.View()
  let size = 1.0
  while noice.next_frame(window, ui, [26.0, 0.0])
    size = noice.slider(ui, "Size", size, 0.2, 2.0)
    let at = noice.next_place(ui, 0.0, 0.0)
    noice.turn_view(ui, view, at[0], at[1], at[2], at[3])
    noice.start_shaders(window, view)
    noice.start_part(window, view, at[0], at[1], at[2], at[3])
    noice.draw_model(window, model, noice.Spot(size=size, color=noice.rgb(90, 170, 90)))
    noice.finish_shaders(window)
```

The first three values of `noice.open_shader_window` are those of `open_app`. The last one is 32 when the person may change the size of the window, and 0 when not. `next_frame` works with this window as it does with `open_app`: draw in 3D anywhere in the frame, and the widgets go on top. When something moves by itself, set `ui.soon = 1` in each frame.

`noice.load_model` reads .gltf, .glb and .obj files, which Blender and most other programs for 3D write. Load each model once, before the loop. `samples/tree.obj` has no materials, so it would be white without the `color` of the spot. A color goes over all of a model, and white changes nothing. Models with metal, bumps, glass, cloth and lamps look as their files say, with a light that `view` places and a plain room around them that metals and glass show.

Many models can move: they walk, wave or open a door. `model.moves` is a list of these moves, each with its `name` and how many `seconds` it takes. A model stands still until the program says which moment to show, in each frame and before `start_shaders`:

```
use noice

fn main()
  let window = noice.open_shader_window("A worm", 640, 400, noice.resizable)
  let ui = noice.Ui()
  let worm = noice.load_model(window, "samples/worm.glb") else problem
    print(problem.message)
    return
  let names: [text] = []
  for move in worm.moves
    push(names, move.name)
  let which = 0
  let time = 0.0
  while noice.next_frame(window, ui, [26.0, 0.0])
    which = noice.choice(ui, names, which)
    let at = noice.next_place(ui, 0.0, 0.0)
    time += noice.frame_seconds(window)
    noice.move_model(window, worm, names[which], time)
    noice.start_shaders(window, noice.View())
    noice.start_part(window, noice.View(), at[0], at[1], at[2], at[3])
    noice.draw_model(window, worm, noice.Spot())
    noice.finish_shaders(window)
    ui.soon = 1
```

After its end a move begins again. For one that happens once, such as a door, stop at its end: `noice.move_model(window, door, "Open", min(time, 1.5))`. The name can also be a part of it, in small or capital letters, and `""` is the first move. To go from walking to running without a jump, show both for a quarter of a second: `noice.mix_moves(window, robot, "Walk", time, "Run", time, way)`, where `way` grows from 0 to 1. To show the same model at two places in different moments, load it twice.

What a model can't do yet: the lights and cameras of a file, points and lines, WebP pictures, bent light in glass and colors that change with the angle are left out.

Every model is first made as large as `noice.cube()`, which goes from -1 to 1, and moved into the middle. For the size that the file says, set `model.fit = 1.0` and `model.x`, `model.y` and `model.z` to 0. `model.wide`, `model.high` and `model.deep` are its size in the file. `noice.free_model(window, model)` frees it.

`noice.View` is the camera:

| Field | What it is |
|---|---|
| `turn`, `tilt` | How many degrees the camera went around the middle, and up. 0 and 0 looks from the front |
| `away` | How far it is from there. At 4, it sees about 4.4 from top to bottom. It sees nothing that is farther away than 100 |
| `at_x`, `at_y`, `at_z` | The place that it looks at, when that isn't the middle |
| `light`, `light_turn`, `light_tilt` | How strong the light for models is, and the degrees around the middle and up where it comes from |
| `time`, `x`, `y`, `down`, `numbers` | What shaders get to know, as below. `turn_view` sets all but the numbers |

`noice.Spot` is where one thing goes: `x` to the right, `y` up and `z` to the front, `size`, and `turn` in degrees around itself. `color` is for its color, and `which` is a number for your own shader. Draw a model as often as you like, each time at another spot.

A model can only name files in its own folder and in those below it, so one from somewhere else can't read what is on the computer. When its pictures are in a folder next to its own, say how far it may look: `noice.load_model_in(window, "things", "things/house/house.gltf")` allows all of `things`.

[viewer.na](https://github.com/Noiraverse/Noice/blob/main/viewer.na) is a little more: it has a light to move and a floor from a shader of its own, and it opens the files that someone drops on it.

### Shaders of your own

Shaders need `noice.open_shader_window` too. Before the loop:

```
let colors = noice.load_shader(window, "float4 ps(Dot p) : SV_Target { return float4(p.at, 0.5 + 0.5 * sin(time), 1); }")
let light = noice.load_shader(window, "Dot vs(Corner c) { return seen(c); } float4 ps(Dot p) : SV_Target { return float4(p.color * (0.6 + 0.4 * p.normal.y), 1); }")
let gray = noice.load_shader(window, "float4 ps(Dot p) : SV_Target { return dot(picture0.Sample(smooth, p.at).rgb, 1.0 / 3); }")
if light.mistakes != ""
  print(light.mistakes)
let ball = noice.load_mesh(window, noice.ball())
let many = noice.load_copies(window, [noice.Spot(x=-1.0, size=0.3), noice.Spot(x=1.0, size=0.3)])
let scene = noice.new_canvas(window, 640, 400)
let view = noice.View()
```

In each frame, this draws a ball and two copies of it into a canvas, and then shows the canvas in gray, with the widgets on top. Without the effect, the four lines from `draw_shader` to `draw_copies` go between `start_shaders` and `finish_shaders`, and the canvas isn't needed:

```
view.time = number(clock()) / 1000000.0
noice.move_copies(window, many, [noice.Spot(x=-1.0, size=0.3), noice.Spot(y=sin(view.time), x=1.0, size=0.3)])
noice.start_canvas(window, scene, view, 0)
noice.draw_shader(window, colors, noice.Mesh(), noice.Spot(), [])
noice.draw_shader(window, light, ball, noice.Spot(size=0.5, color=noice.rgb(255, 200, 80)), [])
noice.draw_copies(window, light, ball, many, [])
noice.finish_canvas(window)
noice.start_shaders(window, view)
noice.draw_shader(window, gray, noice.Mesh(), noice.Spot(), [noice.picture_of(scene)])
noice.finish_shaders(window)
noice.draw_boxes(window, ui)
noice.show(window)
```

For 3D in a part of the window, beside widgets, call `noice.start_part` between `start_shaders` and `finish_shaders`. The numbers are left, top, width and height, in the size that the window draws in. The camera then looks at the middle of that part, and several parts can each have a view of their own. In a shader, `p.at` goes from 0 to 1 over the part:

```
noice.start_shaders(window, view)
noice.start_part(window, view, 200.0, 0.0, 440.0, 400.0)
noice.draw_shader(window, light, ball, noice.Spot(size=0.5), [])
noice.finish_shaders(window)
noice.draw_boxes(window, ui)
noice.show(window)
```

For a model with a shader of your own in place of its materials, `noice.read_model` reads the same files as `load_model`. It gives back one part for each material, with `material`, `color`, `corners` and a picture for `noice.load_part_picture`. That one is white when the part has none. `noice.fit_model` makes the model as large as `noice.cube()` and moves it into the middle. `noice.read_model_in` allows a wider folder, as `load_model_in` does.

```
let parts = try noice.read_model("samples/tree.obj")
noice.fit_model(parts)
let look = noice.load_shader(window, "Dot vs(Corner c) { return seen(c); } float4 ps(Dot p) : SV_Target { return float4(picture0.Sample(smooth, p.at).rgb * p.color * (0.6 + 0.4 * p.normal.y), 1); }")
let meshes: [noice.Mesh] = []
let pictures: [noice.Picture] = []
let spots: [noice.Spot] = []
for part in parts
  push(meshes, noice.load_mesh(window, part.corners))
  push(pictures, try noice.load_part_picture(window, part))
  push(spots, noice.Spot(color=part.color))
```

And in each frame, between `start_shaders` and `finish_shaders`:

```
for i in 0..length(meshes)
  noice.draw_shader(window, look, meshes[i], spots[i], [copy(pictures[i])])
```

`noice.free_shader`, `noice.free_mesh`, `noice.free_copies`, `noice.free_picture` and `noice.free_canvas` free what isn't needed any more, as in `noice.free_mesh(window, ball)`. Shaders and meshes can't be used after `noice.close_window`.

## Trying a program

A script does what a person would do. The environment variable `NOICE_SCRIPT` names it, and any program with `next_frame` or `next_input` follows it, without a change and without showing its window. Each step has its own line, and lines with `#` are for notes:

| Step | What it does |
|---|---|
| `show` | Prints what is on the screen: each widget with its name, what is in it, its place and its size, and each text |
| `save after.png` | Saves the window as a picture |
| `click Add` | Clicks the widget or the text with this name. A part of the name is enough when nothing else has it |
| `click Delete #2` | The second one of several with the same name |
| `click button "Save"` | The beginning of a line as `show` prints it, when a name alone fits something else too |
| `click text area` | The only widget of a kind, when it has no name |
| `click 120,40` | A place in the window |
| `double`, `right`, `move` | The same with a double click, with the right button, and without a click |
| `press`, `move`, `release` | Holds the left button down in between. `drag 10,20 to 200,20` is all three |
| `type Buy milk` | Types into the text box that has the keys |
| `key Enter`, `key Ctrl+S` | Presses a key. An app's first button only takes Enter or Space after `key Tab`, unless it is the main one |
| `down W`, `up W` | Holds a key, for games |
| `scroll -3` | Turns the wheel where the mouse is, below 0 to go down |
| `wait 500` | Lets milliseconds go by, for something that loads or moves, or for a program that saves by itself |
| `skip 60000` | Moves the clock of `noice.every` and `noice.frame_seconds` ahead by so many milliseconds, without waiting. `clock()` stays as it is |
| `size 800 600` | Makes the window another size, in the dots that the program counts with. In a loop of your own, `window.w` and `ui.w` follow it only after `noice.fit_window`, as when a person does it |
| `expect Saved`, `missing Error` | Ends the program with the exit code 1 when this text isn't on the screen, or when it is. `expect check "Sound" = "on"` compares with the beginning of a line of `show`, and `expect An \| 28` with the cells of a row |
| `close` | Closes the window as a person would. The end of the script does it too |

A widget without a name, such as a `pixel_edit`, has the name of the text right before it. In a dialog, only what is in the dialog can be clicked. An app for others can call `noice.ignore_scripts()` before it opens its window, and then `NOICE_SCRIPT` does nothing.

Tests do the same without a window. `noice.act` puts one step into an `Input`, and `noice.describe` gives the text that `show` prints. Both need `tells=true`, and one frame before the first step:

```
use noice

fn page(ui: noice.Ui, input: noice.Input, font: noice.Shapes, name: text) -> text
  noice.begin(ui, input)
  let out = noice.pixel_edit(ui, font, name, 20.0, 20.0, 160.0)
  if noice.pixel_button(ui, font, "Clear", noice.Look(), 190.0, 20.0, 60.0)
    out = ""
  noice.finish(ui)
  return out

fn test_clear()
  let ui = noice.Ui(tells=true)
  let input = noice.Input()
  let font = noice.pixel_letters("")
  let name = page(ui, input, font, "Mai")
  noice.act(ui, input, "click Clear")
  name = page(ui, input, font, name)
  expect(name == "")
  print(noice.describe(ui))
```

`noira test main.na` runs all functions that begin with `test_`.

## Widgets

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/widgets.png" alt="Four windows with widgets: an open dropdown, a question with two buttons, a text box with a selected word, and a list that scrolls" width="640"></p>

These have the look of the project manager, with a pixel font that has Vietnamese letters. [widgets.na](https://github.com/Noiraverse/Noice/blob/main/widgets.na) shows the first of them in one window, and [files.na](https://github.com/Noiraverse/Noice/blob/main/files.na) has the menus, a table, a list that folds open, sounds, and dialogs that open and save a file. [notes.na](https://github.com/Noiraverse/Noice/blob/main/notes.na) is a whole small app: it finds, writes and saves notes. Each works with the mouse and with the keys, except charts, which only show their values under the mouse.

| Name | What it is |
|---|---|
| `pixel_button` | A button, with or without an icon |
| `pixel_check` | A box that can be ticked |
| `pixel_choice`, `pixel_dropdown` | One of several items, as a list or as a button that opens one |
| `pixel_tabs` | A row of pages |
| `pixel_slider`, `pixel_number` | A number, on a line or with - and +. In a `pixel_number`, the person can also type it |
| `pixel_edit`, `pixel_area` | A text box with one line, or with several |
| `pixel_password` | A text box for a password, which shows dots |
| `pixel_date`, `pixel_time` | A box for a date with a calendar, and one for a time of day |
| `pixel_progress` | How far something is |
| `pixel_ask` | A question over everything else. `start_dialog` makes a dialog with widgets of your own |
| `tip` | A hint for the last widget, when the mouse stays on it |
| `start_scroll`, `end_scroll` | A part of the window that scrolls |
| `pixel_menu`, `pixel_context` | A menu at the top of the window, or one for a right click |
| `pixel_table` | Rows and columns that sort and scroll, with one row chosen or several |
| `ask_open`, `ask_save`, `ask_folder` | Dialogs to open a file, to save one and to choose a folder |
| `pixel_color` | A color, from a square, a bar of hues or a text such as FF8800 |
| `pixel_chart`, `pixel_line_chart`, `pixel_bar_chart` | Numbers as lines or as bars, with the values under the mouse |
| `pixel_fold`, `pixel_item` | A row that folds open, and one that can be chosen, for lists and small trees |
| `pixel_tree` | Folders in folders, for as many entries as there are |

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/files.png" alt="A window with an open File menu, a list that folds open, and a table of books" width="640"></p>

Text boxes take what an input method such as Telex writes, and show its letters while it still works on them. Without a text box of Noice, they are in `input.composing`. Text boxes can select with the mouse or with Shift. Ctrl+A, C, X and V work as in other programs, Ctrl+Z takes back a change, and Ctrl+Y brings it again.

Ctrl+Z keeps only what changed, so it costs little in a long text, up to 8 MB of changes for one text. A text box begins a new history whenever the keys come to it. `history_next` gives the next text box a history with a name, which stays while another text box or another text has the keys. So each tab of an editor takes back its own changes, and its cursor is where it was:

```
noice.history_next(ui, tab.file)
tab.text = noice.area(ui, tab.text)
```

When the program changes such a text itself, its history begins again. `noice.can_undo(ui, tab.file)` and `noice.can_redo(ui, tab.file)` say whether Ctrl+Z and Ctrl+Y would do something, for a menu. `noice.forget_history(ui, tab.file)` frees the history of a tab that was closed, and `noice.set_history_limit(ui, tab.file, 1000000)` sets another limit in bytes.

"Find" marks what it found with `noice.mark_next`. It is for the next text area or `reader`, so other boxes, such as "Replace with", can come in between. The text area scrolls to it, and the keys can stay in the box for what to find. `noice.cursor_of(ui, tab.file)` is where to look from, in bytes, and `noice.cursor_place(ui)` has the line and the column of the cursor, both from 1. It keeps telling them while a text box has the keys:

```
app.search = noice.edit(ui, app.search, "Find")
if noice.entered(ui) and app.search != ""
  let from = noice.cursor_of(ui, tab.file)
  let at = find(slice(tab.text, from, length(tab.text)), app.search)
  if at >= 0
    noice.mark_next(ui, from + at, from + at + length(app.search))
noice.history_next(ui, tab.file)
noice.type_tabs(ui)
tab.text = noice.area(ui, tab.text)
let place = noice.cursor_place(ui)
noice.words(ui, f"Line {place[0]}, column {place[1]}", ui.quiet)
```

With more than one text area, or for a text in another tab, `noice.mark_in(ui, tab.file, 0, 5)` marks a part of the text with that name from `history_next`, as soon as it is on the screen.

After "Save as", the file has another name. `rename_history` lets Ctrl+Z go on under it:

```
noice.rename_history(ui, tab.file, files.file)
tab.file = files.file
```

When the program changes the text itself, as "Replace all" does, `noice.add_change` makes that one step for Ctrl+Z. Without it, the history begins again:

```
let changed = replace(tab.text, "colour", "color")
noice.add_change(ui, tab.file, tab.text, changed)
tab.text = changed
```

A text area shows tabs, 4 digits apart, and keeps those in a text that is pasted. In `area`, the key Tab goes to the next widget, unless `noice.type_tabs(ui)` comes right before the text area. Then it types a tab, and Shift+Tab or the mouse lead out. [editor.na](https://github.com/Noiraverse/Noice/blob/main/editor.na) is a whole editor with all of this.

For programs, settings and logs, `noice.code` is a text area with the numbers of the lines and with colors. It takes the name of the file, or only its end:

```
let window = noice.open_app("Code", 760, 520)
let ui = noice.Ui()
ui.font = noice.pixel_letters("")
ui.code_font = noice.code_letters(window, 13.0)
let program = "fn main()\n  print(\"Hello\")\n"
while noice.next_frame(window, ui, [])
  program = noice.code(ui, program, "main.na")
```

`noice.code_letters` are letters of the system that are all equally wide. Enter keeps the distance from the left, Tab types what the language uses, and Tab and Shift+Tab move the lines that are marked. `history_next` and `mark_next` work as with `area`.

`noice.read_code(ui, log, "log")` is the same for reading only. In a log, words such as ERROR and WARN have colors. A person who scrolled to the end stays there when lines are added, and one who reads further up or marks something stays where they are. `reader` does the same. A long text begins at its start. To begin a log at its end, call `noice.mark_next(ui, length(log), length(log))` once, right before it. For words of your own, add them to `ui.word_colors`:

```
ui.word_colors["TODO"] = noice.rgb(240, 160, 80)
noice.read_code(ui, log, "log")
```

There are colors for Noira, Python, JavaScript, TypeScript, C, C++, C#, Java, Kotlin, HLSL, GLSL, Go, Rust, Swift, Lua, Ruby, PHP, shell scripts, SQL, CSS, JSON, TOML, YAML, INI and HTML. Other files have numbers only. A text of 10 MB takes about 0.2 ms a frame, and 5 ms for each letter that is typed.

Tab and Shift+Tab go from one widget to the next, and so do the up and down arrows where a widget has no use for them. The widget that has the keys takes these, as programs on Windows do:

| Widget | Keys |
|---|---|
| Menu | Enter, Space or the down arrow opens it. Alt with the first letter of its name opens it from anywhere, and F10 gives the keys to the first menu. In an open menu, Home, End and the first letter of an item go there, and the left and right arrows go to the menu beside it |
| Menu for a right click | Shift+F10 or the menu key opens it for the widget that has the keys |
| Tabs | The left and right arrows, Home and End. Ctrl+Tab, Ctrl+Shift+Tab, Ctrl+PageDown and Ctrl+PageUp turn the page from any widget after the tabs, and go around at the ends |
| Slider | The left and right arrows, Home and End for the ends, and PageUp and PageDown for a fifth of the way |
| Choice | The up and down arrows, Home, End, and the first letters of an item |
| Dropdown | Enter, Space, F4 or Alt with the down arrow opens it. Home, End, PageUp, PageDown and the first letters of an item choose, also while it is closed |
| Table | The arrows, PageUp, PageDown, Home, End, and the first letters of a row's first cell, unless it has `edits` or comes from `start_rows`. The up arrow in the first row goes to the names over the columns: there, the left and right arrows choose a name, Enter or Space sorts by it, and the down arrow goes back to the rows |
| Dialog | Enter in a text box, a choice or a slider presses the main button, unless the program asked for it with `entered`. Escape is in `ui.escape` |

Letters that are typed within a second make one word, so "da" finds "Date" and not "Apple". The same letter again goes to the next item that begins with it. A widget that used a key empties `ui.key`, and `input.key` still has it.

One thing differs from Windows, for games: a gamepad has no Tab, so the up and down arrows always lead out of a widget. They don't change a slider or a closed dropdown, and at the first and last item of a choice or a table they go on to the next widget.

`input.key` is the name of the key that was pressed, so a shortcut is `if input.key == "S" and input.ctrl`. `noice.is_held(input, "W")` is true for as long as a key is down. `input` also has the right and middle buttons of the mouse, double clicks, and the sticks of a gamepad.

`noice.set_title`, `noice.set_full` and `noice.set_pointer` change the window's title, make it cover the screen and change the mouse pointer. `noice.copy_text` and `noice.copied_text` use the clipboard, and `noice.open_link` opens a page in the browser or a new mail. It does nothing with other addresses. `noice.open_file("report.pdf")` opens a file or a folder with the program that the system has for it. That starts programs too, so don't give it a name that came from someone else.

## Shapes and smooth letters

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/drawing.png" alt="A window with smooth letters, three circles that show through each other, a ring, two lines, a round box with a picture, and widgets" width="640"></p>

[drawing.na](https://github.com/Noiraverse/Noice/blob/main/drawing.na) is this window. Shapes go between `begin` and `finish` too, and are drawn in the order in which they were added:

```
noice.circle(ui, 88.0, 112.0, 28.0, noice.faded(rose, 0.7))
noice.arc(ui, 168.0, 122.0, 34.0, 0.0, 180.0, 8.0, blue)
noice.round_box(ui, 404.0, 90.0, 60.0, 60.0, 10.0, noice.raised())
```

There are also `line`, `lines_through`, `bend`, `polygon`, `circle_line`, `round_frame` and `blend_box`, which goes from one color to another. `picture` draws a picture, and `picture_part` can turn it, in degrees as everything here, tint it or take only a part of it. `faded` lets what is behind a color show through, and `mixed` gives a color between two others. `save_window` saves what was drawn as a PNG.

`noice.system_letters(window, 13.0)` gives letters in the font of the system, and `noice.smooth_letters(window, "font.ttf", 13.0, "")` those from a .ttf or .otf file. All widgets take them in place of `pixel_letters`. `noice.system_font()` finds a font that comes with the system.

What the font doesn't have comes from other fonts of the system: Japanese, Chinese, Korean, Thai and signs, and emoji in their colors, also those of several signs such as families and flags. Windows has no flags in its font, and shows two letters instead. These fonts are only read when such a letter is on the screen for the first time, which takes a few hundredths of a second, and one for Japanese or Chinese takes a few MB of memory. When a program should look the same everywhere, it brings its fonts along and names them in the order in which they are tried:

```
noice.add_font(font, "fonts/japanese.otf") else problem
  print(problem.message)
```

The pixel letters have the letters of most European languages and Vietnamese, modern Greek, Russian, Ukrainian and Bulgarian, and more than 300 signs such as ✓ ✗ → ★ ▶ ≤ ∞ € ⚠ ♥ and ①. They have no Japanese or emoji, and lack some letters of Serbian, Macedonian and Kazakh. An empty box stands for what is missing. `show` in a script says so in a line `letters without a shape`.

A new line or a tab is a space in a button, a menu and a table. `label` gives each line of a text its own, and `words` also breaks long ones.

Hebrew and Arabic go from right to left, and Latin words and numbers in them from left to right. The letters of Arabic, Persian and Urdu join, and those of Hindi, Bengali, Tamil and the other languages of India form syllables. In Thai and Lao, vowels and tones stand over and under their letters. `width_of` and `wrapped` know this, and so do text boxes: a click, the arrows and marking go by what is on the screen. The first letter of a paragraph says which way it goes, on all of its lines. Those from right to left begin at the right in `words`, text boxes and text areas. The widgets stay where they are, and `write` always begins at the left that it's given.

A window of `open_window` starts with 2 dots of the screen for each of its own, and with more where the person set a larger scale. With `noice.fit_window`, everything has the size that the person chose in the settings of the system, and letters and shapes are sharp there. `noice.set_smallest(window, 400, 240)`, once before the loop, keeps the person from making such a window too small for its widgets. `noice.fill_window` is for pixel art: it makes everything larger by a whole number.

## Shaders

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/shaders.png" alt="The shader app: a shaded blue ring in 3D, and under it a box that says: Line 15: undeclared identifier 'light'" width="640"></p>

A shader is a small program that the graphics card runs for each dot of the window. [shaders.na](https://github.com/Noiraverse/Noice/blob/main/shaders.na) is an app for trying them out. It draws a file that you edit in any editor and reads it again each time you save. When the file has a mistake, the app names the line and keeps the last picture that worked. To build it, put `SDL3.dll` into `build`:

```
noira build shaders.na --window --out build/shaders.exe
build/shaders.exe samples/waves.hlsl
```

You can also drop a file on the window. The left and right arrows open the other files in its folder. In 3D, drag with the mouse to turn the camera, and use the wheel to move it closer or away.

Shaders are written in HLSL. This one fills the window:

```hlsl
float4 ps(Dot p) : SV_Target
{
  return float4(p.position.xy / size, 0.5 + 0.5 * sin(time), 1);
}
```

| Name | What it is |
|---|---|
| `time` | Seconds since the file was opened |
| `size` | Width and height of the window in dots |
| `mouse`, `down` | Where the mouse is, in dots from the top left, and 1 while its button is down |
| `p.position.xy` | The dot that `ps` gives a color to |
| `p.at` | The same place from 0 to 1, or the place on a picture in 3D |
| `picture0` to `picture3`, `smooth` | Up to 4 pictures, as in `picture0.Sample(smooth, p.at)` |
| `eye`, `camera` | Where the camera is, and the matrix that turns a place in space into one on the screen |
| `which` | The number of the mesh, from 0 |
| `p.place` | In 3D, where this dot is in space |
| `p.normal` | In 3D, the way that the side looks at this dot: `normalize(p.normal).y` is 1 for a side that looks up. Its length changes with the size of the spot |
| `c.place`, `c.normal`, `c.at` | In `vs`, the same for a corner before its mesh is at its spot. Change them there to bend or move the mesh |
| `p.color` | The color of the mesh, which is white unless the program gives one |
| `p.copy` | The number of the copy, from 0, when a program draws many copies of a mesh at once |
| `numbers` | 8 numbers from the program, as in `numbers[0].x`. The app fills them from sliders and buttons |

With a function `vs` too, the shader draws meshes in 3D. `vs` gets each corner as a `Corner c`, can move `c.place`, and ends with `return seen(c);`. This one lets a mesh sway, and its light comes from above. [samples/light.hlsl](https://github.com/Noiraverse/Noice/blob/main/samples/light.hlsl) is another short one:

```hlsl
Dot vs(Corner c)
{
  c.place.x += 0.05 * sin(time * 3 + c.place.y * 4);
  return seen(c);
}

float4 ps(Dot p) : SV_Target
{
  return float4(p.color * (0.6 + 0.4 * normalize(p.normal).y), 1);
}
```

Lines like these at the start tell the app which pictures and meshes to use, from the folder of the shader:

```hlsl
// picture: bricks.png
// mesh: floor.obj 0 -1 0
// mesh: ball 0.9 -0.4 0.6 0.6
// mesh: tree.obj 1.9 -1 -1.6 0.8 40
```

Pictures are PNG, JPEG or BMP files. A mesh is `cube`, `ball`, `ring` or an `.obj`, `.gltf` or `.glb` file, which most programs for 3D can write. The numbers are its x, y and z, its size, and how many degrees it is turned. You can leave out those at the end. This is [samples/scene.hlsl](https://github.com/Noiraverse/Noice/blob/main/samples/scene.hlsl), with five meshes:

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/shader_scene.png" alt="The shader app with a scene: two trees, a yellow ball and a blue ring on a floor of bricks" width="640"></p>

Sliders and buttons change the shader while it runs. They also go at the start of the file, up to 8 of them:

```hlsl
// slider: speed 0.6 0 3
// button: checks 1
```

`speed` is now a number in the shader. It starts at 0.6 and goes from 0 to 3. `checks` is 0 or 1. When you save the file, they stay where you put them. This is [samples/tunnel.hlsl](https://github.com/Noiraverse/Noice/blob/main/samples/tunnel.hlsl):

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/shader_sliders.png" alt="The shader app with a checkered tunnel in blue and purple, and on it four sliders and a button" width="640"></p>

In a program of your own, `noice.open_shader_window` opens the window. `noice.load_shader`, `noice.load_mesh` and `noice.load_shader_picture` put things on the graphics card, and `noice.obj_corners` reads an `.obj` file. In each frame, call `noice.draw_shader` for each mesh, between `noice.start_shaders` and `noice.finish_shaders`. Buttons and text go on top as in any other window, and `noice.pixel_slider` is the slider of the app. What the person sets goes to the shader through `view.numbers`. `noice.hurry` draws as many frames as the computer can, for measuring. With `window.kept = true`, a test can call `noice.look` and then read the colors of the frame through SDL3.

To draw one mesh hundreds of times, give all the places, sizes and colors to `noice.load_copies` and call `noice.draw_copies` once. That is much faster than `noice.draw_shader` for each. `noice.move_copies` gives them new places, before `noice.start_shaders`. [shader_test.na](https://github.com/Noiraverse/Noice/blob/main/shader_test.na) uses all of it.

Windows resets the graphics card when a shader keeps it busy for too long. `window.lost` is true then, and `noice.restart_card` starts again. The app does that by itself and says so.

On Windows, shaders need a graphics card with Direct3D 12. The compiler for them is a part of Windows, so programs need no file for it. On Linux, they need a driver with Vulkan and the program `glslc`, which compiles the same shaders. `draw_model` alone needs no `glslc`. On Ubuntu, `sudo apt install glslc mesa-vulkan-drivers` installs both. The people who get your program don't need `glslc` when it comes with its compiled shaders: call `noice.keep_shaders(window, "shaders")` before the first `load_shader`, start the program once on your computer so that it loads all of them, and hand on the folder `shaders` with it. Without a graphics card, the processor draws them, which is slow. Programs without shaders need neither. The edges of meshes are smoothed, with 4 samples for each dot. A program that draws no meshes can turn that off with `window.smooth = false`, before it loads a shader. `noice.obj_corners` leaves out the materials in `.obj` files, and `noice.read_model` reads them.

## Small widgets for menus of games

Without a layout and `ui.font`, `button`, `slider`, `choice` and `label` are small and stand under each other in the middle of `ui.x`. NoirEngine uses them:

```
noice.begin(ui, input)
ui.x = 160.0
ui.y = 20.0
if noice.button(ui, "PLAY")
  start_level(game)
volume = noice.slider(ui, "VOLUME", volume, 0.0, 1.0)
level = noice.choice(ui, ["EASY", "NORMAL", "HARD"], level)
noice.finish(ui)
```
