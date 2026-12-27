# Noice next to raylib, Dear ImGui and Qt

This measures how long Noice and three others take for the same work on the same PC, and what a small app costs: its size, its start, its memory, what it does while nobody uses it, and how long a typed letter takes to get into the window.

## Run it

You need Windows 10 or 11, Git Bash, Python 3 and [Noira](https://github.com/Noiraverse/noira) 0.3.157 or later. Nothing gets installed. Sit at the PC or stay connected to it: with a closed remote desktop, Windows has no screen, and raylib doesn't open a window.

```sh
bench/build.sh path/to/noira.exe
python build/bench/measure.py
```

The first line gets the rivals and a compiler from their own pages, checks them, and builds everything into `build/bench`. The second takes about 40 minutes. Its windows open on a desktop of their own that nobody sees. Leave the PC alone meanwhile, because other work makes the times worse. `python build/bench/measure.py 1 0.2 boxes noice imgui-dx11` is a quick look at one scene in two programs.

The numbers end up in `build/bench/results`: `scenes.csv` and `apps.csv` have the medians of all rounds, and `runs.csv` and `app-runs.csv` every single run.

## Who takes part

| Program | Version | How it draws |
|---|---|---|
| `noice` | this folder's | as every Noice app does: with the processor, and with the graphics card once there is much to draw |
| `noice-card`, `noice-processor` | the same | only the one or the other |
| `raylib` | 6.2, its own build | OpenGL |
| `imgui-dx11`, `imgui-gl`, `imgui-vk` | 1.93.1 | Direct3D 11, OpenGL and Vulkan, with its own backends |
| `qt` | 6.12.1, Widgets, from MSYS2 | with the processor, as Qt Widgets usually do |
| `qt-gl` | the same | OpenGL, for the drawing scenes |

All C++ is built with GCC and `-O2`. Nothing waits for the screen in the scenes, and flip and tearing are on for Direct3D 11.

## The scenes

Every window has 1280 by 720 real dots. Places, colors, texts and counts are the same in all programs. Letters are DejaVu Sans, 16 dots large in Noice and Qt. Dear ImGui and raylib count the height of a line instead, so they get 18.625 and 19 for letters of that size. raylib takes only whole numbers, which makes its letters 2% larger. A number is the average time from the start of one frame to the start of the next, after a second of warming up, and then the median of all rounds. `scenes.csv` also has the median and the slowest 1% of the frames.

- Drawing: `pictures` of 32 by 32 dots, `boxes` of 12 by 12, `round` boxes of 48 by 24, `circles`, `lines` 2 dots thick, `letters` in lines of 40 that change in each frame, `mixed` with pictures, boxes and texts in turn, `boxtext` with a text on each box, and `chart`, one line through 10,000 points.
- Widgets: `list` and `table` scroll by three rows a frame, `text` scrolls through 10,000 lines, `type` adds a letter to them, `buttons` are 300 whose names all change, `few` changes only those in 2 of 20 rows, `still` changes none, and `form` has 24 rows of a button, a text box and a slider. `board` is 1,000 notes with arrows, for Noice and Qt only.

## Where it isn't quite fair

- raylib has no widgets. Its round shapes and lines have hard edges, where the others smooth them. In the small app, it only draws what looks like widgets.
- Widgets look different everywhere, so a list shows a few rows more in one program than in another. Buttons have more in them in Qt.
- `chart` is not smoothed in raylib and Qt.
- In `few` and `still`, Noice uses `start_still`, which skips the parts of a window that did not change. An app has to ask for that.
- The small app of Dear ImGui waits until something happens. Its examples don't do that, and draw all the time. `imgui-dx11-busy` is that usual way.
- Qt's size is that of all its files from MSYS2. Half of it is ICU, which the builds from Qt's own page leave to Windows.
- For start and typing, the clock stops when a program hands its picture to Windows. What the screen needs after that isn't measured.
- Qt Quick, GTK and frameworks in Rust or C# don't take part.
