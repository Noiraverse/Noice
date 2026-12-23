<p align="center"><img src="https://raw.githubusercontent.com/kynthesis/Noice/main/assets/logo/noice_logo.png" alt="Noice logo: a cream cat sitting in a grey selection box, with a mouse pointer at its corner" width="320"></p>

# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/kynthesis/Noira) and inspired by Qt. Designed for less code, fast drawing and the same look on every system.

**Status:** planned. Noice can't open a window or draw yet, and there is nothing to install. Noira programs can't call outside libraries so far, and Noice needs that for both. What exists is the logic of the button, the slider and the list, with tests.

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

`begin` takes what the mouse and the keys did. After `finish`, `ui.boxes` and `ui.colors` say what to draw. Nothing draws them yet.

## The first version

It will have what the menus of [NoirEngine](https://github.com/kynthesis/NoirEngine) use today:

- a window
- colored boxes, pictures and text
- the mouse, the keyboard and gamepads
- a button, a slider and a list, which also work without a mouse

Windows comes first, then Linux and Macs. Anything else waits until a game or an app needs it.

## What's next

1. Noira learns to call outside libraries.
2. Noice opens a window and draws a triangle.
3. The mouse, the keyboard and gamepads work the widgets in that window.

## Tests

With [Noira](https://github.com/kynthesis/Noira) 0.1.19:

```
noira build source/tests.na --out build/tests.exe
```

Then run `build/tests.exe`.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/kynthesis/Noice/blob/main/LICENSE)
