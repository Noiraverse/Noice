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
  let window = noice.open_window("Tasks", 420, 360, 32)
  noice.set_smallest(window, 300, 200)
  let ui = noice.Ui()
  ui.font = noice.pixel_letters("")
  let input = noice.Input(x=-1.0, y=-1.0)
  let app = App()
  load(app)
  while noice.next_input(window, input, 500)
    noice.fit_window(window, 420, 360)
    noice.begin(ui, input)
    page(ui, app)
    noice.finish(ui)
    noice.clear(window, ui.back)
    noice.draw_boxes(window, ui)
    noice.show(window)
    noice.set_pointer(window, ui.pointer)
  noice.close_window(window)

fn page(ui: noice.Ui, app: App)
  # From top to bottom: a row, a list that gets the room that is left, and a line of text.
  noice.start_layout(ui, noice.page(ui, 10.0), [26.0, 0.0, 16.0])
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
  noice.end_layout(ui)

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
  write_file("tasks.txt", out) else problem
    app.said = problem.message
```

[`noi add noice`](https://github.com/Noiraverse/Noi) puts Noice into a project. Without Noi, put the folder `libraries/noice` next to the program. This builds the app without a console window:

```
noira build tasks.na --window --out tasks.exe
```

- **Every frame, the program asks for each widget and gets the answer right away.** `begin` takes what the mouse and the keys did, and `finish` ends the frame. A widget that changes something gives back the new value.
- **A layout finds the places.** The list at its end says how high each part is, or how wide in a row. Parts with 0 share what is left, and with `[]` everything gets the size that it needs.
- **`next_input` waits** up to 500 milliseconds for something to happen, so the program does nothing while nobody uses it. A game that always moves passes 0.
- **`ui.back`, `ui.front` and `ui.quiet`** are colors of the theme, and `noice.rgb(220, 60, 60)` makes others.
- **A shortcut** is `if input.ctrl and input.key == "S" and ui.modal < 0`. The last part keeps it quiet while a dialog is open.

## What there is

[FUNCTIONS.md](https://github.com/Noiraverse/Noice/blob/main/FUNCTIONS.md) has an example for each of these. Read the sections that your program needs. All names start with `noice.`, as in `noice.button`.

| For | Names |
|---|---|
| Layouts | `start_layout`, `page`, `start_row`, `start_column`, `start_list`, `skip`, `next_place` |
| Widgets in a layout | `button`, `main_button`, `label`, `words`, `words_right`, `edit`, `area`, `check`, `choice`, `dropdown`, `slider`, `number_box`, `progress`, `tabs`, `item`, `fold`, `table`, `color_box`, `line_chart`, `bar_chart`, `menu`, `context`, `hint` |
| Dialogs | `ask`, `start_dialog`, `ask_open`, `ask_save`, `ask_folder` |
| Widgets at places of your own | `pixel_button`, `pixel_edit` and so on, `start_scroll`, and `place` for a widget that you draw yourself |
| Keys, names and steps | `focus_next`, `entered`, `set_name`, `step_next`, `is_held` |
| Text and shapes | `write`, `wrapped`, `width_of`, `box`, `round_box`, `line`, `lines_through`, `bend`, `polygon`, `circle`, `arc`, `start_clip`, `smooth_letters` |
| Pictures | `load_picture` for PNG, JPEG and BMP files, `picture`, `new_canvas` to draw into, `new_painting` to set dots |
| Sound | `open_speaker`, `load_sound`, `make_sound`, `play_sound`, `repeat_sound` |
| The window | `open_window`, `fit_window`, `fill_window`, `set_title`, `set_icon`, `set_full`, `set_pointer`, `save_window`, `copy_text`, `open_link`, and `other_input` for a second window |
| Themes | `dark_theme`, `light_theme`, `system_is_light`, `set_theme` |
| Shaders and 3D | `open_shader_window`, `load_shader`, `load_mesh`, `read_model`, `start_shaders`, `start_part`, `draw_shader`, `draw_copies` |

## Examples

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/files.png" alt="A window with an open File menu, a list that folds open, and a table of books" width="640"></p>

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/paint.png" alt="A paint program with a color picker, a brush, and three circles and a line on white" width="640"></p>

- [notes.na](https://github.com/Noiraverse/Noice/blob/main/notes.na) finds, writes and saves notes.
- [paint.na](https://github.com/Noiraverse/Noice/blob/main/paint.na) is a paint program with colors, undo and files.
- [files.na](https://github.com/Noiraverse/Noice/blob/main/files.na) has menus, a table, a list that folds open, sounds and file dialogs.
- [widgets.na](https://github.com/Noiraverse/Noice/blob/main/widgets.na) shows widgets at places of their own, and [drawing.na](https://github.com/Noiraverse/Noice/blob/main/drawing.na) shapes and smooth letters.
- [main.na](https://github.com/Noiraverse/Noice/blob/main/main.na) is the menu of a game.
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

Then run `build/tests.exe`. `noira test tests.na` runs the tests of the newer widgets, the `.obj` reader and the shapes. `sound_test.na` plays sounds, and with `SDL_AUDIO_DRIVER=dummy` nobody hears them. `window_test.na` does the same in a real window, and `shader_test.na` tests the shaders there.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/Noiraverse/Noice/blob/main/LICENSE). The letters in `libraries/noice/letters.txt` come from [Ark Pixel](https://github.com/TakWolf/ark-pixel-font), under the [SIL Open Font License](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/letters-license.txt).
