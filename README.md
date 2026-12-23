<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/logo/noice_logo.png" alt="Noice logo: a cream cat sitting in a grey selection box, with a mouse pointer at its corner" width="320"></p>

# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/Noiraverse/Noira) and inspired by Qt. Designed for less code, fast drawing and the same look on every system.

**Status:** early, and there is nothing to install. The button, the slider, the list and the text box work and have tests. They draw into a window through SDL3, on Windows so far. The first real program is [NoirEngine's project manager](https://github.com/Noiraverse/NoirEngine/tree/main/manager). The window needs [Noira 0.1.24](https://github.com/Noiraverse/Noira/releases/tag/compiler-v0.1.24) or later.

## What it looks like

A program asks for each widget in every frame and gets the answer right away. The names can still change:

```
begin(ui, input)
ui.x = 160.0
ui.y = 20.0
if button(ui, "PLAY")
  start_level(game)
volume = slider(ui, "VOLUME", volume, 0.0, 1.0)
level = choice(ui, ["EASY", "NORMAL", "HARD"], level)
finish(ui)
```

`begin` takes what the mouse and the keys did. After `finish`, `ui.boxes` and `ui.colors` say what to draw. `source/window.na` opens a window, fills in the first and draws the second. It needs `SDL3.dll` from [SDL 3.4.22](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) next to your program.

[examples/menu.na](https://github.com/Noiraverse/Noice/blob/main/examples/menu.na) is this menu in a window. `sh examples/build.sh path/to/noira.exe` builds it into `build/examples`.

`source/pixel.na` has the look of the project manager: a pixel font with Vietnamese letters, blocky buttons and text boxes. Programs that want another look can leave it out.

## The first version

It will have what the menus of [NoirEngine](https://github.com/Noiraverse/NoirEngine) use today:

- a window
- colored boxes, pictures and text
- the mouse, the keyboard and gamepads
- a button, a slider and a list, which also work without a mouse
- a text box, for the project manager

Windows comes first, then Linux and Macs. Anything else waits until a game or an app needs it.

## What's next

1. The project manager gets search and sorting, and text boxes get a cursor that can move.
2. The window works on Linux and Macs, when Noira can call libraries there.

## Tests

With [Noira](https://github.com/Noiraverse/Noira) 0.1.19 or later:

```
noira build source/tests.na --out build/tests.exe
```

Then run `build/tests.exe`.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/Noiraverse/Noice/blob/main/LICENSE). The letters in `source/letters.txt` come from [Ark Pixel](https://github.com/TakWolf/ark-pixel-font), under the [SIL Open Font License](https://github.com/Noiraverse/Noice/blob/main/source/letters-license.txt).
