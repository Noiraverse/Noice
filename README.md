# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/kynthesis/Noira) and inspired by Qt. Designed for less code, fast drawing and the same look on every system.

**Status:** planned. Nothing works yet, and there is nothing to install. Noira programs can't call outside libraries so far, and Noice needs that to open a window.

## What it will look like

A program will ask for each button and slider in every frame, and get the answer right away. The names can still change:

```
if button(ui, "PLAY")
  start_level(game)
volume = slider(ui, "VOLUME", volume, 0.0, 1.0)
```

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
3. Text and input, then the button, the slider and the list.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/kynthesis/Noice/blob/main/LICENSE)
