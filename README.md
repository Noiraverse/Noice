<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/logo/noice_logo.png" alt="Noice logo: a cream cat sitting in a grey selection box, with a mouse pointer at its corner" width="320"></p>

# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/Noiraverse/Noira) and inspired by Qt. Designed for less code, fast drawing and the same look on every system.

**Status:** early, and names can still change. Everything here works and has tests, on Windows and Linux. The first real program is [NoirEngine's project manager](https://github.com/Noiraverse/NoirEngine/tree/main/manager). Noice needs Noira 0.2.22 or later.

## A small app

This is a whole program: a list of tasks that saves itself. Most apps have this form.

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
  while noice.next_frame(window, ui, [26.0, 0.0, 16.0])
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

[`noi add noice`](https://github.com/Noiraverse/Noi) puts Noice into a project. Without Noi, put the folder `libraries/noice` next to the program. This builds the app without a console window:

```
noira build tasks.na --window --out tasks.exe
```

- **Every frame, the program asks for each widget and gets the answer right away.** `next_frame` shows the last frame and waits for the next one, until the person closes the window. A widget that changes something gives back the new value.
- **A layout finds the places.** The list at its end says how high each part is, or how wide in a row. Parts with 0 share what is left, and with `[]` everything gets the size that it needs.
- **`window.wait` is 500**: for so many milliseconds, a frame waits for something to happen, so the program does nothing while nobody uses it. When something moves by itself, set `ui.soon = 1` in each frame and move it by `speed * noice.frame_seconds(window)`. For a clock or a chart that changes once a second, `if noice.every(window, 1.0)` wakes the program just then. `window.quits = true` ends the loop.
- **`ui.back`, `ui.front` and `ui.quiet`** are colors of the theme, and `noice.rgb(220, 60, 60)` makes others.
- **A shortcut** is `if ui.ctrl and ui.key == "S" and ui.modal < 0`. The last part keeps it quiet while a dialog is open. When a widget used a key, `ui.key` is empty, so Enter on a button doesn't reach the program too. That is why shortcuts are checked after the widgets.

## What there is

[FUNCTIONS.md](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/FUNCTIONS.md) has an example for each of these. `noi add noice` puts it next to the library, in `libraries/noice`. Read the sections that your program needs. All names start with `noice.`, as in `noice.button`.

| For | Names |
|---|---|
| The frame | `open_app`, `open_quick` for small programs that start fast, `next_frame`. For a loop of your own: `open_window`, `next_input`, `fit_window`, `begin`, `finish`, `clear`, `draw_boxes`, `show` |
| Layouts | `start_layout`, `page`, `start_row`, `start_column`, `start_list` for a part that scrolls, `stay_next` for one that stays at its end, `start_group` for a box with a name, `divider` for a line that the person can drag, `skip`, `next_place` |
| Moving things | `movable`, `moves_next` for tabs and tables, `move_into`, `moved`, `after_move` |
| Widgets in a layout | `button`, `main_button`, `label`, `words`, `words_right`, `rich` for text with headings, links, lists and tables in Markdown, `edit`, `password`, `date` with a calendar, `time`, `area`, `reader` for a long text that stays as it is, `check`, `choice`, `dropdown`, `slider`, `number_box`, `progress`, `tabs`, `item`, `fold`, `tree` for folders in folders, `table`, `start_rows` for a table with very many rows, `color_box`, `chart`, `line_chart`, `bar_chart`, `menu`, `context`, `hint` |
| Dialogs | `ask`, `start_form`, `start_dialog`, `ask_open`, `ask_save`, `ask_folder` |
| Widgets at places of your own | `pixel_button`, `pixel_edit` and so on, `start_scroll`, and `place` for a widget that you draw yourself |
| Keys, names and states | `focus_next`, `entered`, `mark_next` and `mark_in` for "Find", `history_next` and `rename_history` for undo in each text, `type_tabs`, `code` and `read_code` for programs and logs, `set_name`, `step_next`, `start_off` to turn widgets off, `wrong_next` to mark a text box in red, `is_held` |
| Text and shapes | `draw_text`, `text_width`, `format_number`, `format_int`, `format_size`, `write`, `wrapped`, `width_of`, `box`, `round_box`, `line`, `lines_through`, `bend`, `polygon`, `circle`, `arc`, `start_clip`, `smooth_letters`, `add_font` |
| Files and time | `save_text`, `file_time`, `now`, `moment_of` |
| Pictures | `load_picture` for PNG, JPEG and BMP files, `picture`, `preview` for folders of photos, `picture_size`, `new_canvas` to draw into, `new_painting` to set dots |
| Sound | `open_speaker`, `load_sound`, `make_sound`, `play_sound`, `repeat_sound` |
| The window | `fill_window`, `set_title`, `set_icon`, `set_full`, `set_pointer`, `save_window`, `copy_text`, `open_link`, `open_file`, `every` for something that happens once a second, and `other_input` for a second window |
| Themes | `dark_theme`, `light_theme`, `system_is_light`, `set_theme` |
| Trying a program without a person | `describe`, `act`, and `NOICE_SCRIPT` below |
| Shaders and 3D | `open_shader_window`, `load_model` and `draw_model` for .gltf, .glb and .obj files, `move_model` for those that walk or wave, `turn_view` for the mouse, `start_shaders`, `start_part`. For shaders of your own: `load_shader`, `load_mesh`, `read_model`, `draw_shader`, `draw_copies` |

## Try an app without looking at it

An AI that writes an app can also use it. Write what a person would do into a file:

```
show
click What is to do?
type Buy milk
click Add
expect 1 tasks, saved
save after.png
```

Then start the app with the name of that file in `NOICE_SCRIPT`. It needs no change for that, and no screen:

```
NOICE_SCRIPT=steps.txt ./tasks
```

`show` prints everything on the screen as text, and `save` makes a picture of it:

```
text box "What is to do?" at 10,10 314x26, has the keys
button "Add" at 330,10 80x26
```

The app ends after the last step, or with the exit code 1 when something isn't there. In PowerShell, `$env:NOICE_SCRIPT = "steps.txt"` comes first. [All steps](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/FUNCTIONS.md#trying-a-program), and how tests use them.

## Examples

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/files.png" alt="A window with an open File menu, a list that folds open, and a table of books" width="640"></p>

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/paint.png" alt="A paint program with a color picker, a brush, and three circles and a line on white" width="640"></p>

- [notes.na](https://github.com/Noiraverse/Noice/blob/main/notes.na) finds, writes and saves notes.
- [editor.na](https://github.com/Noiraverse/Noice/blob/main/editor.na) edits texts and programs in tabs, with colors, find and replace.
- [paint.na](https://github.com/Noiraverse/Noice/blob/main/paint.na) is a paint program with colors, undo and files.
- [cells.na](https://github.com/Noiraverse/Noice/blob/main/cells.na) is a small spreadsheet, the last of the [7GUIs](https://7guis.github.io/7guis/tasks). The others are [counter.na](https://github.com/Noiraverse/Noice/blob/main/counter.na), [temperature.na](https://github.com/Noiraverse/Noice/blob/main/temperature.na), [flights.na](https://github.com/Noiraverse/Noice/blob/main/flights.na), [timer.na](https://github.com/Noiraverse/Noice/blob/main/timer.na), [names.na](https://github.com/Noiraverse/Noice/blob/main/names.na) and [circles.na](https://github.com/Noiraverse/Noice/blob/main/circles.na). They have 11 to 127 lines of code.
- [files.na](https://github.com/Noiraverse/Noice/blob/main/files.na) has menus, a table, a list that folds open, sounds and file dialogs.
- [widgets.na](https://github.com/Noiraverse/Noice/blob/main/widgets.na) shows widgets at places of their own, and [drawing.na](https://github.com/Noiraverse/Noice/blob/main/drawing.na) shapes and smooth letters.
- [main.na](https://github.com/Noiraverse/Noice/blob/main/main.na) is the menu of a game.
- [viewer.na](https://github.com/Noiraverse/Noice/blob/main/viewer.na) shows a 3D model from all sides.
- [shaders.na](https://github.com/Noiraverse/Noice/blob/main/shaders.na) runs shaders while you write them.

## SDL3

Programs with Noice need SDL 3.4 or later. On Windows, put `SDL3.dll` from [SDL 3.4.22](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) next to them. On Linux and Macs, `libSDL3.so.0` or `libSDL3.dylib` can be next to them too, or where the system keeps its libraries. On Ubuntu 26.04, `sudo apt install libsdl3-0` installs it. Ubuntu 24.04 has no package for it, so build SDL 3.4.22 [from its source](https://wiki.libsdl.org/SDL3/README-linux) there and put `libSDL3.so.0` next to the program. When a program on Linux stops with `error while loading shared libraries: libSDL3.so.0`, this file is missing.

## Systems

It works on Windows and Linux with Intel and AMD processors. On Linux, it is tested with Ubuntu 26.04 in WSL and with Ubuntu 24.04 in the cloud. The processor draws the shaders in both, so nobody has tried a graphics card there yet. Macs are paused: their code is still here, and version 0.0.16 passed its tests there, but nobody tests newer versions for now. In WSL, SDL3 can't turn on typing, so Noice works out the letters from the keys. That leaves out input methods such as Telex.

## Tests

With [Noira](https://github.com/Noiraverse/Noira) 0.2.22 or later, and SDL3 in `build` or in your system:

```
noira build tests.na --out build/tests.exe
```

Then run `build/tests.exe`. `noira test tests.na` runs the tests of the newer widgets, the `.obj` reader and the shapes. `sound_test.na` plays sounds, and with `SDL_AUDIO_DRIVER=dummy` nobody hears them. `window_test.na` does the same in a real window, and `shader_test.na` tests the shaders there. `docs_test.na` makes programs of all examples in the docs, so that a build finds those that don't work any more.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/Noiraverse/Noice/blob/main/LICENSE). The letters in `libraries/noice/letters.txt` come from [Ark Pixel](https://github.com/TakWolf/ark-pixel-font), under the [SIL Open Font License](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/letters-license.txt).
