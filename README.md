<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/logo/noice_logo.png" alt="Noice logo: a cream cat sitting in a grey selection box, with a mouse pointer at its corner" width="320"></p>

# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/Noiraverse/Noira) and inspired by Qt. Designed for less code and fast drawing.

**Status:** early, and names can still change. Everything here works on Windows and has tests there. Windows on Linux are new and still miss a lot, as [Systems](#systems) says. Macs are newer still: windows open there and Metal draws them. The first real program is [NoirEngine's project manager](https://github.com/Noiraverse/NoirEngine/tree/main/manager). Noice needs Noira 0.3.59 or later.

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

Every frame, the program asks for each widget and gets the answer right away. Noice finds the places, waits while nobody does anything, and draws everything itself.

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

## Systems

Noice runs on Windows 10 and 11 with Intel and AMD processors. It opens its windows through Win32 and draws them with the processor or, when there is much to draw, with the graphics card through Vulkan. A program needs no other file next to it. Shaders and 3D models need a graphics card with Vulkan, which its driver brings along.

On Linux, Noice opens windows too since v0.1.14. It speaks to the desktop itself through Wayland, so a program needs no library besides the usual one of C (glibc, version 2.34 from 2021 or newer), and a font. The mouse, the keyboard with its layout, screens with any scale and several windows work. Copy and paste and input methods, such as those for Vietnamese, work, and files can be dropped on a window. Noice draws the title bar itself on desktops that leave it to the program, such as GNOME. Windows with shaders and 3D draw through Vulkan, and shaders that a program brings as text in HLSL need the library shaderc. Sound goes to PulseAudio or PipeWire, and Noice needs no library for that either. Other programs start, `ask_web` asks websites, and gamepads work. Messages of the system, the icon next to the clock and the choice between light and dark go over D-Bus. Fingers work as on Windows, but nobody tried them on a real touch screen yet. X11 isn't planned.

On Android, a program is an app with one window that fills the screen, and `noira build app.na --for android` makes the file to install. The graphics card draws it through Vulkan, or the processor where that doesn't work. On a GT 8 Pro, a list scrolled at the 90 pictures a second of its screen and took 7% of one processor core that way, and 85% with the processor alone. Taps, scrolling, turning the phone and typing with its keyboard work, tried on a realme GT 8 Pro. Text can be copied to and from other apps, with Android's own menu when a finger is held on a text box, which needs Noira 0.3.28. Sound needs Noira 0.3.31. The checks of `sound_test.na` passed on that phone, except for one about a very short sound that was left out because a program without a window begins too slowly for it, and Android counted no gaps in a steady tone. Pictures and sounds that the program loads go into the app with lines such as `files sounds` in `app.txt`, from Noira 0.3.34 on. Nobody tried shaders and 3D there yet. While the app isn't on the screen, the program rests and is silent.

**Macs** with Apple's own processors have windows, mouse, keyboard, input methods, the clipboard and the trash, and Metal draws the boxes, letters, pictures and 3D models. Sounds and music play too. Shaders in HLSL and SPIR-V work without anything else, because Noice turns them into Metal's language itself, and so do passes of a program's own. The tests cover less there than on the other systems. Gamepads were not tried there with a real one yet.

## Tests

With [Noira](https://github.com/Noiraverse/Noira) 0.3.160 or later, which has no release yet, so [build it yourself](https://github.com/Noiraverse/Noira#readme):

```sh
noira build tests.na --out build/tests.exe
```

Then run `build/tests.exe`. `noira test tests.na` runs the tests of the newer widgets, the `.obj` reader and the shapes. `sound_test.na` plays sounds. `window_test.na` does the same in a real window, `linux_test.na` tries windows on Linux, and `shader_test.na` tests the shaders there. `paths_test.na` tries deleting, moving and copying in a folder that it makes itself, and the trash too with the word `trash` behind its name. `docs_test.na` makes programs of all examples in the docs and compares the list of functions with the code, so that both stay right.

## What isn't written in Noira

Noice is written in Noira. These parts aren't:

- The shaders for 3D models and those that a program brings as a text are HLSL, a language for programs on the graphics card. The ones for boxes, letters, lines and pictures are in Noira, in `boxes.na`. Files that end in `.metal` are the same shaders in Metal's language, the only one that macOS takes. SPIRV-Cross made them, and `tools/metal.sh` is the shell script for that.
- `access` is a small helper for screen readers in Rust, because it uses the library AccessKit.
- `bench/rivals` has the same small apps in C++, to compare Noice with Dear ImGui, Qt, raylib and Win32.
- Some tools are Python from before: `bench/measure.py`, the ones in `access`, and `pixels.py`, `worm.py`, `hand.py` and `desk.py` in `tools`. No program needs them, and new tools are in Noira.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/Noiraverse/Noice/blob/main/LICENSE) with the [LLVM exception](https://github.com/Noiraverse/Noice/blob/main/EXCEPTION.txt), so our own code in your app asks nothing of you. Noice also contains the letters of [Ark Pixel](https://github.com/TakWolf/ark-pixel-font) and data from Unicode, and [NOTICES.txt](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/NOTICES.txt) names everything that comes from others, with the licenses. Those licenses still count, so put that file next to your app when you give it to someone. Your own code can have any license.

A changed version needs a name of its own, and [NAMES.md](https://github.com/Noiraverse/Noice/blob/main/NAMES.md) says how you can use ours.
