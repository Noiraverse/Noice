# Trying a program

A script does what a person would do. The environment variable `NOICE_SCRIPT` names it, and any program with `next_frame` or `next_input` follows it, without a change and without showing its window. Each step has its own line, and lines with `#` are for notes:

| Step | What it does |
|---|---|
| `show` | Prints what is on the screen: each widget with its name, what is in it, its place and its size, and each text |
| `save after.png` | Saves the window as a picture |
| `film out.png 8 40 click Folders` | Saves 8 moments that are 40 milliseconds apart [in one picture](#seeing-something-move). The first is right before the step at the end, which can be left out |
| `faults` | Prints [what is wrong with the window](#finding-mistakes-without-looking), such as a text that is cut. The program goes on, and ends with the exit code 1 after its last step |
| `wander 200 7` | Does 200 steps [at random](#using-an-app-at-random) that come from the number 7. Without a second number they come from 1 |
| `click Add` | Clicks the widget or the text with this name. A part of the name is enough when nothing else has it |
| `click Delete #2` | The second one of several with the same name |
| `click "Save"` | The same as without the quotes |
| `click button "Save"` | The beginning of a line as `show` prints it, when a name alone fits something else too |
| `click text area` | The only widget of a kind, when it has no name |
| `click 120,40` | A place in the window |
| `double`, `right`, `move` | The same with a double click, with the right button, and without a click |
| `press`, `move`, `release` | Holds the left button down in between. `drag 10,20 to 200,20` is all three |
| `type Buy milk` | Types into the text box that has the keys |
| `key Enter`, `key Ctrl+S` | Presses a key. An app's first button only takes Enter or Space after `key Tab`, unless it is the main one |
| `down W`, `up W` | Holds a key, for games. Between `down Left Ctrl` and `up Left Ctrl`, a click has Ctrl with it, and the same goes for `Left Shift` and `Left Alt` |
| `scroll -3` | Turns the wheel where the mouse is, below 0 to go down |
| `turn 30,-5` | Moves the mouse 30 steps to the right and 5 up while the program holds it with `noice.hold_mouse` |
| `wait 500` | Lets milliseconds go by, for something that loads or moves, or for a program that saves by itself |
| `skip 60000` | Moves the clock of `noice.every` and `noice.frame_seconds` ahead by so many milliseconds, without waiting. `clock()` stays as it is |
| `motion less`, `motion full` | As if the person had asked the system for [less motion](WINDOWS.md#less-motion), or not. A script begins with `full`, whatever the computer says |
| `size 800 600` | Makes the window another size, in the dots that the program counts with. In a loop of your own, `window.w` and `ui.w` follow it only after `noice.fit_window`, as when a person does it |
| `drop 120,40 cat.png` | Drops a file from another program at this place |
| `window Tools` | All steps after it, `show` and `save` too, are for the window with this title. `window 1` goes back to the first one, which `skip` and `tray` need |
| `tray Quit` | Chooses this entry in the menu next to the clock |
| `expect Saved`, `missing Error` | Ends the program with the exit code 1 when this text isn't on the screen, or when it is. `expect check "Sound" = "on"` compares with the beginning of a line of `show`, and `expect An \| 28` with the cells of a row |
| `close` | Closes the window as a person would. The end of the script does it too |

A widget without a name, such as a `pixel_edit`, has the name of the text right before it. In a dialog, only what is in the dialog can be clicked. An app for others can call `noice.ignore_scripts()` before it opens its window, and then `NOICE_SCRIPT` does nothing.

A script neither reads nor saves settings, so that a test never changes those of a person. Each run begins with the values that `noice.setting` gets as its last one, so a script can't show whether something is still there after a new start.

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

## Finding mistakes without looking

`faults` checks what is on the screen at that moment and prints a line for each mistake:

```text
> faults
  button "Delete everything" at 10,10 80x26: only has room for "Delete ev..."
  text area at 10,42 300x120: has no name, so nobody hears what it is for. Call noice.named(ui, "...") after it
```

It finds:

- texts that are cut, outside of tables and trees
- widgets and texts that lie on each other or go out of the window
- widgets that are less than 16 dots wide or high
- widgets without a name, which a screen reader can't say
- letters that the font doesn't have
- texts whose color is too close to what is behind them. The least contrast is 4.5, and 3.0 for letters 28 high or more. Texts on photos and on a board aren't checked, and neither is what is turned off

A window often breaks only when it is small or has long texts in it. So use the step again after `size`, and after typing something long:

```text
faults
size 420 300
faults
```

In a test, `noice.faults(ui)` gives the same lines as a list. It has no picture, so it leaves out the colors.

## Using an app at random

`wander` clicks, drags, types and presses keys at random, mostly on the widgets that are there. It finds the crashes that nobody thought of testing. The same number always throws the same dice, so a crash comes back as long as the app does the same each time:

```text
wander 300 7
```

Each step is printed before it happens, with the widget that it is for in a line that begins with `#`. The lines that begin with `> ` are a script again without those two characters. Put them into a file, write `wander 0` in place of the first one, and take steps away until only those are left that the crash needs. `wander 0` does no steps of its own, but keeps files safe as described below.

It is worth running many numbers:

```sh
for i in $(seq 50); do echo "wander 300 $i" > try.txt; NOICE_SCRIPT=try.txt ./app > said.txt 2>&1 || { echo "$i"; tail -3 said.txt; }; done
```

It never clicks something whose name begins with "Quit" or "Exit". With `wander` in the script, these functions of Noice do nothing, and those that can fail do so:

- `to_trash`, `delete_all`, `move_file`, `start_program` and `start_talk`
- `send_web` with anything but GET, HEAD and OPTIONS
- `save_text`, `save_pdf`, `save_painting`, `save_web` and `copy_file` outside of the folder that the app runs in
- `start_app`, `pause_apps`, `forbid` and `set_wallpaper`

Functions of Noira itself, such as `write_file` and `delete_file`, still work. So run it in an empty folder, and look first at what else the app could change.

## Seeing something move

One picture can't show whether an animation jumps, or whether a part covers another one on its way. `film` puts several moments into one picture, from the left to the right and then down:

```text
film out.png 8 40 click Folders
```

The clock of `noice.smooth`, `noice.every` and `noice.frame_seconds` waits while the pictures are made, so they are exactly 40 milliseconds apart on a slow computer too, and two runs give the same picture. What asks `clock()` itself goes on with the real time. Each picture is as large as the window, so a `size 480 320` before it keeps the whole small. It works in the first window only.

## Screen readers

The extra `noice_access` lets Orca, Narrator and NVDA read an app, with a file of its own next to the app. `libraries/noice_access/ACCESS.md` in Noice says how to get it, how to switch it on and what a program should name. Give a widget without a name of its own one with `noice.named(ui, "Note")` right after it. `show` and `describe` use that name too, so `click Note` works in a script.
