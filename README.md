<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/logo/noice_logo.png" alt="Noice logo: a cream cat sitting in a grey selection box, with a mouse pointer at its corner" width="320"></p>

# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/Noiraverse/Noira) and inspired by Qt. Designed for less code, fast drawing and the same look on every system.

**Status:** early, and there is nothing to install. The button, the slider, the list and the text box work and have tests. They draw into a window through SDL3, on Windows. Linux and Macs are paused. The first real program is [NoirEngine's project manager](https://github.com/Noiraverse/NoirEngine/tree/main/manager). Noice needs Noira 0.1.53 or later, and programs that use it begin with `noira 2`.

## What it looks like

A program asks for each widget in every frame and gets the answer right away. The names can still change:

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

`begin` takes what the mouse and the keys did. After `finish`, `ui.boxes` and `ui.colors` say what to draw. `noice.open_window` opens a window, `noice.next_input` fills in the first and `noice.draw_boxes` draws the second. Programs with Noice need SDL 3.4 or later. On Windows, put `SDL3.dll` from [SDL 3.4.22](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) next to them. On Linux and Macs, `libSDL3.so.0` or `libSDL3.dylib` can be next to them too, or where the system keeps its libraries.

[main.na](https://github.com/Noiraverse/Noice/blob/main/main.na) is this menu in a window. The library is the folder `libraries/noice`, and the names in its `noice.na` are the ones that programs can use.

`noice.pixel_button` and `noice.pixel_edit` have the look of the project manager, with a pixel font that has Vietnamese letters.

## The first version

It will have what the menus of [NoirEngine](https://github.com/Noiraverse/NoirEngine) use today:

- a window
- colored boxes, pictures and text
- the mouse, the keyboard and gamepads
- a button, a slider and a list, which also work without a mouse
- a text box, for the project manager

It works on Windows with Intel and AMD processors. Linux and Macs are paused: their code is still here, and version 0.0.16 passed its tests on both, but nobody tests newer versions there for now. In WSL, SDL3 can't turn on typing, so Noice works out the letters from the keys. That leaves out input methods such as Telex. Anything else waits until a game or an app needs it.

## Tests

With [Noira](https://github.com/Noiraverse/Noira) 0.1.53 or later, and SDL3 in `build` or in your system:

```
noira build tests.na --out build/tests.exe
```

Then run `build/tests.exe`. `window_test.na` does the same in a real window.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/Noiraverse/Noice/blob/main/LICENSE). The letters in `libraries/noice/letters.txt` come from [Ark Pixel](https://github.com/TakWolf/ark-pixel-font), under the [SIL Open Font License](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/letters-license.txt).
