# Texts, programs and letters

[Text boxes](#text-boxes) · [undo](#undo) · [Find](#find) · [programs and logs](#programs-and-logs) · [letters](#letters) · [languages](#languages)

[editor.na](https://github.com/kynthesis/Noice/blob/main/editor.na) is a whole editor with all of this.

## Text boxes

Text boxes take what an input method such as Telex writes, and show its letters while it still works on them. A click into another box, or a key with Ctrl such as Ctrl+S, ends the word first, so it's in its box before anything else happens. The input method only works while a text box has the keys. Otherwise, Space presses the button and letters come as they are on the keys, for lists and games. A text box that you draw yourself sets `ui.types = true` in each frame in which it has the keys, and finds unfinished letters in `ui.composing`. Text boxes can select with the mouse or with Shift. Ctrl+A, C, X and V work as in other programs, Ctrl+Z takes back a change, and Ctrl+Y brings it again.

A text area shows tabs, 4 digits apart, and keeps those in a text that is pasted. In `area`, the key Tab goes to the next widget, unless `noice.type_tabs(ui)` comes right before the text area. Then it types a tab, and Shift+Tab or the mouse lead out.

## Undo

Ctrl+Z keeps only what changed, so it costs little in a long text, up to 8 MB of changes for one text. A text box begins a new history whenever the keys come to it. `history_next` gives the next text box a history with a name, which stays while another text box or another text has the keys. So each tab of an editor takes back its own changes, and its cursor is where it was:

```
noice.history_next(ui, tab.file)
tab.text = noice.area(ui, tab.text)
```

When the program changes such a text itself, its history begins again. `noice.can_undo(ui, tab.file)` and `noice.can_redo(ui, tab.file)` say whether Ctrl+Z and Ctrl+Y would do something, for a menu. `noice.forget_history(ui, tab.file)` frees the history of a tab that was closed, and `noice.set_history_limit(ui, tab.file, 1000000)` sets another limit in bytes.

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

## Find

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

## Programs and logs

For programs, settings and logs, `noice.code` is a text area with the numbers of the lines and with colors. It takes the name of the file, or only its end:

```
use noice

fn main()
  let window = noice.open_app("Code", 760, 520)
  let ui = noice.Ui()
  ui.code_font = noice.code_letters(window, 13.0)
  let program = "fn main()\n  print(\"Hello\")\n"
  while noice.next_frame(window, ui, [])
    program = noice.code(ui, program, "main.na")
```

`noice.code_letters` are letters of the system that are all equally wide. Enter keeps the distance from the left, Tab types what the language uses, and Tab and Shift+Tab move the lines that are marked. `history_next` and `mark_next` work as with `area`.

`noice.read_code(ui, log, "log")` is the same for reading only. In a log, words such as ERROR and WARN have colors. A person who scrolled to the end stays there when lines are added, and one who reads further up or marks something stays where they are. `reader` does the same. A long text begins at its start. To begin a log at its end, call `noice.mark_next(ui, length(log), length(log))` once, right before it. For words of your own, add them to `ui.word_colors`:

```
ui.word_colors["TODO"] = noice.rgb(240, 160, 80)
noice.read_code(ui, app.log, "log")
```

There are colors for Noira, Python, JavaScript, TypeScript, C, C++, C#, Java, Kotlin, HLSL, GLSL, Go, Rust, Swift, Lua, Ruby, PHP, shell scripts, SQL, CSS, JSON, TOML, YAML, INI and HTML. Other files have numbers only. A text of 10 MB takes about 0.2 ms a frame, and 5 ms for each letter that is typed.

## Letters

Apps with `next_frame` have the letters of the system, 13 large. `ui.font = noice.system_letters(window, 16.0)` before the loop makes them larger, `ui.font = noice.pixel_letters("")` gives small ones made of squares, and those also come when the system has no font. `noice.smooth_letters(window, "font.ttf", 13.0, "")` gives those from a .ttf or .otf file. All widgets take them in place of `pixel_letters`. `noice.system_font()` finds a font that comes with the system.

What the font doesn't have comes from other fonts of the system: Japanese, Chinese, Korean, Thai and signs, and emoji in their colors, also those of several signs such as families and flags. Windows has no flags in its font, and shows two letters instead. These fonts are only read when such a letter is on the screen for the first time, which takes a few hundredths of a second, and one for Japanese or Chinese takes a few MB of memory. When a program should look the same everywhere, it brings its fonts along and names them in the order in which they are tried:

```
noice.add_font(font, "fonts/japanese.otf") else problem
  print(problem.message)
```

`noice.read_letters(data, 13.0)` reads a font that is in the memory already, such as one from the internet. It needs no window, so another process can measure texts with it. `noice.add_letters(window, font)` lets a window draw with it, and `noice.add_font_data(font, data)` is `add_font` for the memory. These letters also use the shapes that a font has for several letters together, as fonts with icons need.

The pixel letters have the letters of most European languages and Vietnamese, modern Greek, Russian, Ukrainian and Bulgarian, and more than 300 signs such as ✓ ✗ → ★ ▶ ≤ ∞ € ⚠ ♥ and ①. They have no Japanese or emoji, and lack some letters of Serbian, Macedonian and Kazakh. An empty box stands for what is missing. `show` in a script says so in a line `letters without a shape`.

With a size above 16, buttons, rows, lines and all other widgets get higher, so that the letters fit. In a layout with `[]` everything moves along. Heights that the program writes itself, such as `[26.0, 0.0]`, stay as they are, so write `[-1.0, 0.0]` there.

## Languages

Hebrew and Arabic go from right to left, and Latin words and numbers in them from left to right. The letters of Arabic, Persian and Urdu join, and those of Hindi, Bengali, Tamil and the other languages of India form syllables. In Thai and Lao, vowels and tones stand over and under their letters. `width_of` and `wrapped` know this, and so do text boxes: a click, the arrows and marking go by what is on the screen. The first letter of a paragraph says which way it goes, on all of its lines. A phone number such as `+966 50 123 4567` turns around in a line like that. `noice.keep_order(phone)` puts signs around it that nobody sees and that keep it as it is, also in an Arabic name in an English line. Those from right to left begin at the right in `words`, text boxes and text areas. `write` always begins at the left that it's given.

For a program in Arabic, Hebrew, Persian or Urdu, `ui.from_right = true` turns the whole window around. Set it once before the loop, or change it when the person picks another language. Rows then begin at the right, labels stand at the right of their boxes, tables have their first column there, and scroll bars, menus and dialogs change sides too. The program stays the same: places in the code still count from the left, and Noice puts what is drawn there, and the mouse, at the other side. All texts begin at the right, also English ones, except for English paragraphs in a text area. Left and Right go where they point.

Charts, boards, code boxes, pictures and 3D views aren't turned around, only where they stand. What you draw yourself is, so put a clock, a painting or the progress of a song between `start_unturned` and `end_unturned`. There, `next_place`, `ui.mouse_x` and everything you draw count from the left of the window:

```
ui.from_right = true
while noice.next_frame(window, ui, [-1.0, -1.0, 0.0])
  noice.label(ui, "أغنية", 1.0)
  noice.start_unturned(ui)
  app.volume = noice.slider(ui, "Song", app.volume, 0.0, 1.0)
  let at = noice.next_place(ui, 0.0, 0.0)
  noice.box(ui, at[0], at[1], at[2] * app.volume, 4.0, ui.main)
  noice.end_unturned(ui)
```

A page of a PDF is turned around when the `ui` of `new_paper` was. `describe`, scripts and screen readers get the places that a person sees.
