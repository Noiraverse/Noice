# Tables, trees and charts

[Tables](#tables) · [very long tables](#very-long-tables) · [cells that can be changed](#cells-that-can-be-changed) · [trees](#trees) · [charts](#charts)

## Tables

A table needs a `noice.Table()` that the program makes once, before its loop. It takes all of the room in its part of the layout, scrolls, sorts and remembers where it is, without anything more in the program:

```
let rows = [["cat.png", "812"], ["dog.png", "96"]]
if noice.table(ui, table, ["Name", "Size"], rows)
  open_file(rows[table.chosen][0])
```

- A click on a row chooses it. `table.chosen` is its place in `rows`, also when the table shows them in another order, and -1 when nothing is chosen. The program can set both.
- `noice.table` is true for a double click or Enter, and not for a simple click. To show something about the chosen row, look at `table.chosen` in every frame.
- The first click on a name sorts from the smallest to the largest, and the next one turns that around. Only the order on the screen changes, and `rows` stays as it is. `table.sort` is the column, or -1 for the order of `rows`, and `table.down` whether the largest is first. Set them before the loop to begin with an order. `table.sorts` is true in the frame of such a click, which only `start_rows` needs.
- When `rows` change, the table sorts again, and it stays where it was scrolled to.
- When the columns don't fit, it scrolls sideways, and the person can drag the lines between them.
- A million rows are fine once they are in memory: a frame takes about 6 ms then, and 10,000 rows take less than 1 ms. What costs memory is the text for each cell. With more, or when making them takes long, use [`start_rows`](#very-long-tables).

These are all fields that a program uses. They are written into `noice.Table(...)` or set later, and what stands after them is what they are without that:

| Field | What it does |
|---|---|
| `chosen=-1`, `sort=-1`, `down=false` | The row, the order, and whether the largest is first |
| `fixed=false` | With true, a click on a name does nothing. For rows with an order of their own, such as the lines of a log |
| `sorts` | True in the frame in which the person chose an order |
| `parts=[]` | The widths of the columns: a number, 0.0 to share what is left, or -1.0 for as wide as what is in it |
| `lines=1` | How many lines each row has. A line break in a cell begins the next one |
| `right=[]`, `numbers=false` | Columns that end at the right, or every cell that is a number |
| `several=false`, `marked=[]` | Lets the person mark several rows, and which those are |
| `key=-1` | The column that says which row is which, so that the chosen row stays the same when `rows` change |
| `strong`, `colors`, `strong_of`, `colors_of` | Rows with thicker letters or another color, by their place or by the text in `key` |
| `top=0`, `still=0` | So many first rows stay above the others, and so many first columns at the left |
| `edits=false`, `undo=false`, `locked=[]`, `changes`, `column`, `begins`, `draft`, `grows=false`, `left_out`, `works` | [Cells that can be changed](#cells-that-can-be-changed) |
| `offset`, `aside` | How far it is scrolled down and to the side, in dots |

Numbers are sorted as numbers, so "cell 2" comes before "cell 10", 900 KB before 2 MB, and "950" before "1,000". Empty cells are always last. With `noice.Table(several=true)`, Ctrl, Shift and Ctrl+A mark several rows, and `table.marked` has their places in `rows`, the smallest first. Remove rows from the last one up, and empty the list then:

```
if ui.key == "Delete"
  reverse(table.marked)
  for i in table.marked
    remove(rows, i)
  table.marked = []
  table.chosen = -1
```

`parts` says how wide the columns are: a number, 0 to share what is left, or -1 for as wide as what is in it. The widths have 20 dots of room for the sides in them, so a column for a sign needs about 40. `key` is the column that says which row is which. The chosen row stays the same one then when the program changes `rows`. Rows can have thicker letters and other colors, by their places in `rows`. `right=[1]` lets the texts of column 1 end at the right, together with its name. With a `key`, use `strong_of` and `colors_of` instead, which go by the text in that column and stay right when rows come and go, as in `people.strong_of["An"] = true`:

```
let people = noice.Table(parts=[0.0, 80.0], key=0)
people.strong = {1: true}
people.colors = {0: noice.rgb(220, 60, 60)}
noice.table(ui, people, ["Name", "Age"], [["Mai", "31"], ["An", "28"]])
```

`color_cell` colors a single cell, for example one that can't be right. It counts for one frame, so call it before the table each time:

```
let ages = noice.Table()
noice.color_cell(ages, 1, 1, noice.rgb(220, 60, 60))
noice.table(ui, ages, ["Name", "Age"], [["Mai", "31"], ["An", "280"]])
```

With `lines=2`, each row has two lines, such as a subject and a preview of the mail below it. A line break in a cell begins the second one, which is paler and never has thicker letters. When there is more text than lines, it goes on in the last one until the room ends, so the whole mail can stand in the cell. This works in very long tables too, and all rows are equally high:

```
let news = noice.Table(parts=[0.0, 60.0], lines=2)
let mail = "Hello,\n\nsee you at noon.\nMai"
noice.table(ui, news, ["Mail", "Day"], [[f"Lunch\n{mail}", "Mon"]])
```

## Very long tables

A table of 100,000 rows needs a text for each cell, and most of them are never seen. `start_rows` asks only for the rows on the screen, and they come from wherever the program has them. It doesn't sort by itself. When `mails.sorts` is true, somebody clicked on a name, and the program puts its rows in order by `mails.sort` and `mails.down`:

```
let mails = noice.Table(parts=[120.0, 0.0])
for i in noice.start_rows(ui, mails, ["From", "Subject"], 1000000)
  noice.table_row(ui, mails, ["Mai", f"Mail {i}"], i % 3 == 0, -1)
if noice.end_rows(ui, mails)
  app.said = f"Mail {mails.chosen} was opened"
```

The two values after the cells are whether the letters are thicker, and another color or -1. A column with -1 in `parts` is as wide here as the widest text that was on the screen so far, so it can grow while the person scrolls.

## Cells that can be changed

With `noice.Table(edits=true)`, the person can change the cells, as in a spreadsheet: with a double click, Enter, F2, or just by typing. The table is true when cells were changed, and `changes` has all of them. `still=1` keeps the first column in place when the others scroll sideways, and `numbers=true` puts numbers at the right. `locked=[2]` keeps column 2 as it is, such as one with sums that the program works out. Here, `prices` is `noice.Table(edits=true, still=1, numbers=true)`, made once before the loop:

```
if noice.table(ui, prices, ["What", "Price"], rows)
  for each in prices.changes
    rows[each.row][each.column] = each.text
```

With `undo=true`, Ctrl+Z takes changed cells back and Ctrl+Y does them again, a pasted block at once. Both come in `changes` like any other change, so the program does nothing for it. When the program has put other rows there meanwhile, they stay as they are. Rows that came by pasting stay too, with empty cells. It works with `noice.table` and not with `start_rows`.

What the person has typed into a cell is in `changes` before anything else happens: before a click on another widget or window counts, before Ctrl+S, and before the window closes. When the program changes `rows` while a cell is open, the text goes to its own row, wherever that is now. It is dropped when the row is gone, or when its texts are different. `prices.dropped` is that text in this frame, so the program can tell the person. In a table whose numbers change by themselves, set `key` to a column that stays the same, and the other cells of the row can change meanwhile.

The person marks a block of cells with the mouse, or with Shift and the arrows or a click. Ctrl+C, Ctrl+X and Ctrl+V copy, cut and paste it, also from and to Excel and LibreOffice, and Delete empties it. A single cell is pasted into all of the block. What doesn't fit into the table is left out, and `prices.left_out` says how many cells that were. With `grows=true`, the person can paste more rows than there are. `changes` then has rows behind the last one, and the program adds them first. All of this comes in `changes`. What is copied is what the cells show.

`prices.begins` is true when the person begins to change a cell, and the program can put another text into `prices.draft` then, such as the formula behind a number. `prices.chosen` and `prices.column` are the chosen cell. `noice.block` gives the first row and column of the marked cells, and the row and column after the last, for example to show their sum:

```
let block = noice.block(prices)
let sum = 0.0
for i in block[0]..block[2]
  for k in block[1]..block[3]
    sum += number(rows[i][k]) else 0.0
app.said = f"Sum: {sum}"
```

A cell that begins with = becomes a formula when somebody pastes it into Excel or LibreOffice. When texts come from strangers, a program can put an apostrophe before those.

`noice.text_of_cells(rows)` makes the text that other programs understand on the clipboard, and `noice.cells_of_text(noice.copied_text())` reads it.

Very long tables can be changed in the same way. The program keeps the changes wherever it has the rows. Before the loop, `sizes` is `noice.Table(edits=true, numbers=true)`, and `known` is an empty dictionary from numbers to texts:

```
for i in noice.start_rows(ui, sizes, ["Number", "Size"], 1000000)
  let size = f"{i * 3}"
  if contains(known, i)
    size = known[i]
  noice.table_row(ui, sizes, [f"{i}", size], false, -1)
if noice.end_rows(ui, sizes)
  for each in sizes.changes
    if each.column == 1
      known[each.row] = each.text
```

When the person copies a block, `start_rows` also asks for the rows in it that are not on the screen, some in each frame. Copying, pasting or emptying many cells goes on for several frames, so `changes` comes in parts, and the window can still be used. `sizes.works` goes from 0 to 1 meanwhile, for a progress bar, and is 0 otherwise. Escape stops it, and what was changed until then stays.

## Trees

A few `fold` rows with `item` rows in them are fine for a few hundred entries.

A `noice.Tree` takes 100,000 and more, because only those on the screen take time. Make it once, before the loop, and put the entries in once. In the loop, there is only the tree itself:

```
let pets = noice.Tree()
let cats = noice.add_folder(pets, -1, "Cats")
noice.add_entry(pets, cats, "Tom")
noice.add_entry(pets, -1, "Notes")
```

```
if noice.tree(ui, pets)
  app.said = noice.entry_path(pets, pets.chosen)
```

It is true when an entry that is no folder was opened, with a double click or Enter. The arrows, Page Up and Down, Home and End go through it, the right and left arrows open and close folders, and letters go to the next name that begins with them. When something opens, closes or changes above, what is on the screen stays where it is.

`add_entry` and `add_folder` give back a number, counted from 0. `pets.chosen` is such a number, or -1, so a program can keep what belongs to an entry in lists of its own, in the same order. `pets.names[i]` is the text and `pets.above[i]` the folder around it, or -1, and the program can change the text. `pets.colors[i]` and `pets.strong[i] = true` give an entry another color or thicker letters.

A folder can stay empty until somebody opens it. `asks` then has its number for one frame, and the program puts its content in:

```
let disk = noice.Tree()
noice.add_folder(disk, -1, "samples")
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
```

When something changed, `update_folder` says what is in a folder now, or at the top with -1. A name with `/` at its end is a folder. What was there before keeps its number, open folders in it stay open, and the chosen entry and the place on the screen stay too:

```
let disk = noice.Tree()
let samples = noice.add_folder(disk, -1, "samples")
let inside = noice.read_folder("samples") else []
let now: [text] = []
for each in inside
  if each.folder
    push(now, each.name + "/")
  else
    push(now, each.name)
noice.update_folder(disk, samples, now)
```

It takes the order of the names, and gives back their numbers. Something with a new name is another entry, unless the program changes `disk.names[i]` before. `noice.find_entry(disk, "samples/pets")` finds the number of a path. It gives -1 for what isn't in the tree yet, and that is also the top, so look at it first when the path could be missing. `empty_folder` throws away what is in a folder and asks again if it is open. `sort_entries` puts a folder in order, or the top with -1: folders first, and "Part 2" before "Part 10". `open_folder(disk, folder, true)` opens one, `open_all(disk, false)` closes all, and `show_entry` chooses an entry, opens what is around it and scrolls there. `remove_entry` removes one with everything in it. The numbers of the others stay the same, and a number never comes again. When everything changes, make a new `noice.Tree()`. A tree that reads the same folders again and again for hours grows with each of them. `noice.Tree(reuses=true)` doesn't, because a new entry gets the number of a removed one. What the program keeps by number has to be put at that number then, and not at the end of a list.

With `noice.Tree(several=true)`, Ctrl, Shift and Ctrl+A mark several, and `marked` has their numbers. Entries in a closed folder are never marked, so nothing happens to one that nobody sees:

```
if ui.key == "Delete"
  for i in copy(pets.marked)
    noice.remove_entry(pets, i)
```

## Charts

A chart from plain lists of numbers. Make the `noice.Chart` once, before the loop, and add the values in every frame, because the chart forgets them when it is drawn. `low` and `high` fix the ends of the side, and without them it finds round numbers. With `across=60`, the line comes from the right and shows the last 60 values. `bars=true` makes bars, and `labels` are the names along the bottom:

```
let warmth = noice.Chart(low=0.0, high=40.0, across=60)
noice.add_values(warmth, "Inside", app.heat)
noice.add_values(warmth, "Outside", [17.0, 18.5, 22.0])
noice.chart(ui, warmth)
```

`zero=true` begins at 0 when `low` and `high` aren't fixed.

`line_chart` and `bar_chart` take a list of series instead, each with a name and its values, and the names along the bottom, or `[]` for none. It finds round numbers for the side by itself, and a bar chart always starts at 0. Where a value is missing, `0.0 / 0.0` leaves a gap. Make the series once and keep them, instead of making them again in every frame:

```
let days = ["Mon", "Tue", "Wed"]
let weather = [noice.Series(name="Hanoi", values=[17.0, 18.5, 22.0]), noice.Series(name="Da Lat", values=[15.0, 14.5, 16.0])]
noice.line_chart(ui, weather, days)
noice.bar_chart(ui, weather, days)
```

The colors of the series come from `noice.chart_color(ui, 0)` to `noice.chart_color(ui, 7)`. People with color blindness can tell neighbors apart, in the dark and in the light theme. From the ninth on, series are gray, so add small ones up before.
