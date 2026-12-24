<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/logo/noice_logo.png" alt="Noice logo: a cream cat sitting in a grey selection box, with a mouse pointer at its corner" width="320"></p>

# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/Noiraverse/Noira) and inspired by Qt. Designed for less code, fast drawing and the same look on every system.

**Status:** early, and names can still change. Everything here works and has tests, on Windows and Linux. The first real program is [NoirEngine's project manager](https://github.com/Noiraverse/NoirEngine/tree/main/manager). Noice needs Noira 0.2.22 or later.

## A small app

```
use noice

fn main()
  let window = noice.open_app("Counter", 300, 120)
  let ui = noice.Ui()
  let clicks = 0
  while noice.next_frame(window, ui, [])
    noice.label(ui, f"Clicked {clicks} times", 1.0)
    if noice.main_button(ui, "Click me")
      clicks += 1
```

Every frame, the program asks for each widget and gets the answer right away. Noice finds the places, waits while nobody does anything, and draws the same on every system.

[`noi add noice`](https://github.com/Noiraverse/Noi) puts Noice into a project, with its docs in `libraries/noice`. Without Noi, put that folder next to the program. This builds the app without a console window:

```sh
noira build counter.na --window --out counter.exe
```

## Docs

**[Begin with FUNCTIONS.md](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/FUNCTIONS.md).** It has a whole app, what to know before you write one, and every function in one line. It also shows how an AI tries its own app: a script clicks, types and prints what is on the screen, without a change to the app. The details are in files of their own:

- [Widgets](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/WIDGETS.md): layouts, more than 30 widgets, dialogs, dates, Markdown, dragging, keys and themes
- [Texts](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/TEXT.md): editors with undo, "Find" and colors for programs, and letters for nearly every language
- [Tables](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/TABLES.md): tables with a million rows, trees and charts
- [Files](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/FILES.md), [windows](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/WINDOWS.md) and [sound](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/SOUND.md)
- [Drawing](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/DRAWING.md): shapes, pictures, photos and painting
- [3D](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/3D.md): models from Blender that move, and shaders of your own
- [Scripts](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/SCRIPTS.md): trying a program without a person, and tests
- [Screen readers](https://github.com/Noiraverse/Noice/blob/main/libraries/noice_access/ACCESS.md): an extra that lets Orca, Narrator and NVDA read an app

## Examples

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/editor.png" alt="An editor with two tabs and a Python program in colors, with line numbers" width="640"></p>

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/files.png" alt="A window with an open File menu, a list that folds open, and a table of books" width="640"></p>

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/diagram.png" alt="A diagram of five boxes with arrows between them" width="640"></p>

- [notes.na](https://github.com/Noiraverse/Noice/blob/main/notes.na) finds, writes and saves notes.
- [editor.na](https://github.com/Noiraverse/Noice/blob/main/editor.na) edits texts and programs in tabs, with colors, find and replace.
- [writer.na](https://github.com/Noiraverse/Noice/blob/main/writer.na) writes Markdown, with the finished page beside it, panels that can be moved, and PDF.
- [invoices.na](https://github.com/Noiraverse/Noice/blob/main/invoices.na) writes invoices with items that add up to the cent, customers it knows from earlier ones, and a PDF for each.
- [week.na](https://github.com/Noiraverse/Noice/blob/main/week.na) is a calendar for the week, where the mouse makes, moves and stretches events.
- [runner.na](https://github.com/Noiraverse/Noice/blob/main/runner.na) runs commands such as builds and tests, and shows what they say while they work.
- [asks.na](https://github.com/Noiraverse/Noice/blob/main/asks.na) tries out web services, and shows their answers as a tree.
- [paint.na](https://github.com/Noiraverse/Noice/blob/main/paint.na) is a paint program with colors, undo and files.
- [photo.na](https://github.com/Noiraverse/Noice/blob/main/photo.na) is a photo tool with layers, brushes, selecting, moving and undo.
- [diagram.na](https://github.com/Noiraverse/Noice/blob/main/diagram.na) is an editor for diagrams, on a page that moves and comes closer.
- [cells.na](https://github.com/Noiraverse/Noice/blob/main/cells.na) is a small spreadsheet, the last of the [7GUIs](https://7guis.github.io/7guis/tasks). The others are [counter.na](https://github.com/Noiraverse/Noice/blob/main/counter.na), [temperature.na](https://github.com/Noiraverse/Noice/blob/main/temperature.na), [flights.na](https://github.com/Noiraverse/Noice/blob/main/flights.na), [timer.na](https://github.com/Noiraverse/Noice/blob/main/timer.na), [names.na](https://github.com/Noiraverse/Noice/blob/main/names.na) and [circles.na](https://github.com/Noiraverse/Noice/blob/main/circles.na). They have 11 to 127 lines of code.
- [files.na](https://github.com/Noiraverse/Noice/blob/main/files.na) has menus, a table, a list that folds open, sounds and file dialogs.
- [widgets.na](https://github.com/Noiraverse/Noice/blob/main/widgets.na) shows widgets at places of their own, and [drawing.na](https://github.com/Noiraverse/Noice/blob/main/drawing.na) shapes and smooth letters.
- [main.na](https://github.com/Noiraverse/Noice/blob/main/main.na) is the menu of a game.
- [viewer.na](https://github.com/Noiraverse/Noice/blob/main/viewer.na) shows a 3D model from all sides.
- [shaders.na](https://github.com/Noiraverse/Noice/blob/main/shaders.na) runs shaders while you write them.

## SDL3

Programs with Noice need SDL 3.4 or later. On Windows, put `SDL3.dll` from [SDL 3.4.22](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) next to them. On Linux and Macs, `libSDL3.so.0` or `libSDL3.dylib` can be next to them too, or where the system keeps its libraries. On Ubuntu 26.04, `sudo apt install libsdl3-0` installs it. Ubuntu 24.04 has no package for it, so build SDL 3.4.22 [from its source](https://wiki.libsdl.org/SDL3/README-linux) there and put `libSDL3.so.0` next to the program. When a program on Linux stops with `error while loading shared libraries: libSDL3.so.0`, this file is missing.

## Systems

It works on Windows and Linux with Intel and AMD processors. On Linux, it is tested with Ubuntu 26.04 in WSL and in the cloud, where the processor draws, and its speed was measured with an NVIDIA GTX 1660 Ti. Macs are paused: their code is still here, and version 0.0.16 passed its tests there, but nobody tests newer versions for now. In WSL, SDL3 can't turn on typing, so Noice works out the letters from the keys. That leaves out input methods such as Telex.

## Tests

With [Noira](https://github.com/Noiraverse/Noira) 0.2.22 or later, and SDL3 in `build` or in your system:

```sh
noira build tests.na --out build/tests.exe
```

Then run `build/tests.exe`. `noira test tests.na` runs the tests of the newer widgets, the `.obj` reader and the shapes. `sound_test.na` plays sounds, and with `SDL_AUDIO_DRIVER=dummy` nobody hears them. `window_test.na` does the same in a real window, and `shader_test.na` tests the shaders there. `paths_test.na` tries deleting, moving and copying in a folder that it makes itself, and the trash too with the word `trash` behind its name. `docs_test.na` makes programs of all examples in the docs and compares the list of functions with the code, so that both stay right.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/Noiraverse/Noice/blob/main/LICENSE). Noice contains the letters of [Ark Pixel](https://github.com/TakWolf/ark-pixel-font) and data from Unicode, and [NOTICES.txt](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/NOTICES.txt) names everything that comes from others, with the licenses. When you give your app to someone, put that file and SDL3 next to it. Your own code can have any license.
