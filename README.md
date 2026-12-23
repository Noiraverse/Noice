<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/logo/noice_logo.png" alt="Noice logo: a cream cat sitting in a grey selection box, with a mouse pointer at its corner" width="320"></p>

# Noice

An open-source, AI-first graphics and GUI framework for games and apps, made for [Noira](https://github.com/Noiraverse/Noira) and inspired by Qt. Designed for less code, fast drawing and the same look on every system.

**Status:** early, and there is nothing to install. The widgets below work and have tests. They draw into a window through SDL3, on Windows and Linux. Macs are paused. The first real program is [NoirEngine's project manager](https://github.com/Noiraverse/NoirEngine/tree/main/manager). It also draws with shaders, in 2D and 3D. Noice needs Noira 0.2.22 or later.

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

`begin` takes what the mouse and the keys did. After `finish`, `ui.boxes` and `ui.colors` say what to draw. `noice.open_window` opens a window, `noice.next_input` fills in the first and `noice.draw_boxes` draws the second. Programs with Noice need SDL 3.4 or later. On Windows, put `SDL3.dll` from [SDL 3.4.22](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) next to them. On Linux and Macs, `libSDL3.so.0` or `libSDL3.dylib` can be next to them too, or where the system keeps its libraries. On Ubuntu 26.04, `sudo apt install libsdl3-0` installs it. Ubuntu 24.04 has no package for it, so build SDL 3.4.22 [from its source](https://wiki.libsdl.org/SDL3/README-linux) there and put `libSDL3.so.0` next to the program. When a program on Linux stops with `error while loading shared libraries: libSDL3.so.0`, this file is missing.

[main.na](https://github.com/Noiraverse/Noice/blob/main/main.na) is this menu in a window. The library is the folder `libraries/noice`, and the names in its `noice.na` are the ones that programs can use.

## Widgets

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/widgets.png" alt="Four windows with widgets: an open dropdown, a question with two buttons, a text box with a selected word, and a list that scrolls" width="640"></p>

These have the look of the project manager, with a pixel font that has Vietnamese letters. [widgets.na](https://github.com/Noiraverse/Noice/blob/main/widgets.na) shows all of them in one window. Each works with the mouse and with the keys.

| Name | What it is |
|---|---|
| `pixel_button` | A button, with or without an icon |
| `pixel_check` | A box that can be ticked |
| `pixel_choice`, `pixel_dropdown` | One of several items, as a list or as a button that opens one |
| `pixel_tabs` | A row of pages |
| `pixel_slider`, `pixel_number` | A number, on a line or with - and + |
| `pixel_edit`, `pixel_area` | A text box with one line, or with several |
| `pixel_progress` | How far something is |
| `pixel_ask` | A question over everything else. `start_dialog` makes a dialog with widgets of your own |
| `tip` | A hint for the last widget, when the mouse stays on it |
| `start_scroll`, `end_scroll` | A part of the window that scrolls |

Text boxes can select with the mouse or with Shift. Ctrl+A, C, X and V work as in other programs, Ctrl+Z takes back a change, and Ctrl+Y brings it again.

`input.key` is the name of the key that was pressed, so a shortcut is `if input.key == "S" and input.ctrl`. `noice.is_held(input, "W")` is true for as long as a key is down. `input` also has the right and middle buttons of the mouse, double clicks, and the sticks of a gamepad.

`noice.set_title`, `noice.set_full` and `noice.set_pointer` change the window's title, make it cover the screen and change the mouse pointer. `noice.copy_text` and `noice.copied_text` use the clipboard, and `noice.open_link` opens a page in the browser.

## Shapes and smooth letters

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/drawing.png" alt="A window with smooth letters, three circles that show through each other, a ring, two lines, a round box with a picture, and widgets" width="640"></p>

[drawing.na](https://github.com/Noiraverse/Noice/blob/main/drawing.na) is this window. Shapes go between `begin` and `finish` too, and are drawn in the order in which they were added:

```
noice.circle(ui, 88.0, 112.0, 28.0, noice.faded(rose, 0.7))
noice.arc(ui, 168.0, 122.0, 34.0, 0.0, 3.14, 8.0, blue)
noice.round_box(ui, 404.0, 90.0, 60.0, 60.0, 10.0, noice.raised())
```

There are also `line`, `lines_through`, `bend`, `polygon`, `circle_line`, `round_frame` and `blend_box`, which goes from one color to another. `picture` draws a picture, and `picture_part` can turn it, tint it or take only a part of it. `faded` lets what is behind a color show through, and `mixed` gives a color between two others. `save_window` saves what was drawn as a PNG.

`noice.smooth_letters(window, "font.ttf", 13.0, "")` gives letters from a .ttf file. All widgets take them in place of `pixel_letters`. `noice.system_font()` finds a font that comes with the system. Most .otf files don't work, and neither do scripts such as Arabic and Hindi, whose letters change with those next to them.

With `noice.fit_window`, everything has the size that the person chose in the settings of the system, and letters and shapes are sharp there. `noice.fill_window` is for pixel art: it makes everything larger by a whole number.

## Shaders

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/shaders.png" alt="The shader app: a shaded blue ring in 3D, and under it a box that says: Line 15: undeclared identifier 'light'" width="640"></p>

A shader is a small program that the graphics card runs for each dot of the window. [shaders.na](https://github.com/Noiraverse/Noice/blob/main/shaders.na) is an app for trying them out. It draws a file that you edit in any editor and reads it again each time you save. When the file has a mistake, the app names the line and keeps the last picture that worked. To build it, put `SDL3.dll` into `build`:

```
noira build shaders.na --window --out build/shaders.exe
build/shaders.exe samples/waves.hlsl
```

You can also drop a file on the window. The left and right arrows open the other files in its folder. In 3D, drag with the mouse to turn the camera, and use the wheel to move it closer or away.

Shaders are written in HLSL. This one fills the window:

```hlsl
float4 ps(Dot p) : SV_Target
{
  return float4(p.position.xy / size, 0.5 + 0.5 * sin(time), 1);
}
```

| Name | What it is |
|---|---|
| `time` | Seconds since the file was opened |
| `size` | Width and height of the window in dots |
| `mouse`, `down` | Where the mouse is, in dots from the top left, and 1 while its button is down |
| `p.position.xy` | The dot that `ps` gives a color to |
| `p.at` | The same place from 0 to 1, or the place on a picture in 3D |
| `picture0` to `picture3`, `smooth` | Up to 4 pictures, as in `picture0.Sample(smooth, p.at)` |
| `eye`, `camera` | Where the camera is, and the matrix that turns a place in space into one on the screen |
| `which` | The number of the mesh, from 0 |
| `p.color` | The color of the mesh, which is white unless the program gives one |
| `p.copy` | The number of the copy, from 0, when a program draws many copies of a mesh at once |
| `numbers` | 8 numbers from the program, as in `numbers[0].x`. The app fills them from sliders and buttons |

With a function `vs` too, the shader draws meshes in 3D. `vs` gets each corner as a `Corner c`, can move `c.place`, and ends with `return seen(c);`. [samples/light.hlsl](https://github.com/Noiraverse/Noice/blob/main/samples/light.hlsl) is a short one.

Lines like these at the start tell the app which pictures and meshes to use, from the folder of the shader:

```hlsl
// picture: bricks.png
// mesh: floor.obj 0 -1 0
// mesh: ball 0.9 -0.4 0.6 0.6
// mesh: tree.obj 1.9 -1 -1.6 0.8 40
```

Pictures are PNG or BMP files. A mesh is `cube`, `ball`, `ring` or an `.obj` file, which most programs for 3D can write. The numbers are its x, y and z, its size, and how many degrees it is turned. You can leave out those at the end. This is [samples/scene.hlsl](https://github.com/Noiraverse/Noice/blob/main/samples/scene.hlsl), with five meshes:

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/shader_scene.png" alt="The shader app with a scene: two trees, a yellow ball and a blue ring on a floor of bricks" width="640"></p>

Sliders and buttons change the shader while it runs. They also go at the start of the file, up to 8 of them:

```hlsl
// slider: speed 0.6 0 3
// button: checks 1
```

`speed` is now a number in the shader. It starts at 0.6 and goes from 0 to 3. `checks` is 0 or 1. When you save the file, they stay where you put them. This is [samples/tunnel.hlsl](https://github.com/Noiraverse/Noice/blob/main/samples/tunnel.hlsl):

<p align="center"><img src="https://raw.githubusercontent.com/Noiraverse/Noice/main/assets/shader_sliders.png" alt="The shader app with a checkered tunnel in blue and purple, and on it four sliders and a button" width="640"></p>

In a program of your own, `noice.open_shader_window` opens the window. `noice.load_shader`, `noice.load_mesh` and `noice.load_shader_picture` put things on the graphics card, and `noice.obj_corners` reads an `.obj` file. In each frame, call `noice.draw_shader` for each mesh, between `noice.start_shaders` and `noice.finish_shaders`. Buttons and text go on top as in any other window, and `noice.pixel_slider` is the slider of the app. What the person sets goes to the shader through `view.numbers`. `noice.hurry` draws as many frames as the computer can, for measuring. With `window.kept = true`, a test can call `noice.look` and then read the colors of the frame through SDL3.

To draw one mesh hundreds of times, give all the places, sizes and colors to `noice.load_copies` and call `noice.draw_copies` once. That is much faster than `noice.draw_shader` for each. `noice.move_copies` gives them new places, before `noice.start_shaders`. [shader_test.na](https://github.com/Noiraverse/Noice/blob/main/shader_test.na) uses all of it.

Windows resets the graphics card when a shader keeps it busy for too long. `window.lost` is true then, and `noice.restart_card` starts again. The app does that by itself and says so.

On Windows, shaders need a graphics card with Direct3D 12. The compiler for them is a part of Windows, so programs need no file for it. On Linux, they need a driver with Vulkan and the program `glslc`, which compiles the same shaders. On Ubuntu, `sudo apt install glslc mesa-vulkan-drivers` installs both. Without a graphics card, the processor draws them, which is slow. Programs without shaders need neither. The edges of meshes are smoothed, with 4 samples for each dot. A program that draws no meshes can turn that off with `window.smooth = false`, before it loads a shader. The materials in `.obj` files don't count.

## The first version

It will have what the menus of [NoirEngine](https://github.com/Noiraverse/NoirEngine) use today:

- a window
- colored boxes, pictures and text
- the mouse, the keyboard and gamepads
- the widgets above, which also work without a mouse

It works on Windows and Linux with Intel and AMD processors. On Linux, it is tested with Ubuntu 26.04 in WSL and with Ubuntu 24.04 in the cloud. The processor draws the shaders in both, so nobody has tried a graphics card there yet. Macs are paused: their code is still here, and version 0.0.16 passed its tests there, but nobody tests newer versions for now. In WSL, SDL3 can't turn on typing, so Noice works out the letters from the keys. That leaves out input methods such as Telex. Anything else waits until a game or an app needs it.

## Tests

With [Noira](https://github.com/Noiraverse/Noira) 0.2.22 or later, and SDL3 in `build` or in your system:

```
noira build tests.na --out build/tests.exe
```

Then run `build/tests.exe`. `noira test tests.na` runs the tests of the newer widgets, the `.obj` reader and the shapes. `window_test.na` does the same in a real window, and `shader_test.na` tests the shaders there.

## Sponsor

If you want to see Noice happen, you can [sponsor its development on GitHub](https://github.com/sponsors/kynthesis).

## License

[Apache 2.0](https://github.com/Noiraverse/Noice/blob/main/LICENSE). The letters in `libraries/noice/letters.txt` come from [Ark Pixel](https://github.com/TakWolf/ark-pixel-font), under the [SIL Open Font License](https://github.com/Noiraverse/Noice/blob/main/libraries/noice/letters-license.txt).
