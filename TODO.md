# What is left to do

This is the state after v0.0.282. The first two parts come before anything new.

## Not tried yet

- On Windows, all tests pass, and the examples were used by scripts. No person has worked with v0.0.181 and later there yet: a real mouse, typing with Telex, songs on real speakers while the title bar is held, pictures between Noice and Paint or a browser, and Narrator.
- A real touch screen and a real pen.
- A window that begins at the right, with an input method or a real screen reader. Nobody who reads Arabic or Hebrew has looked at one yet.
- The helper for screen readers with a shortcut box. Its kind has the number 24, and `role_of` in `access/src/lib.rs` doesn't know it, so it is read as a group. It should be a button.

## Without SDL

The plan is that Noice talks to each system itself, and that SDL goes once nothing needs it. Windows comes first, then Linux and Mac.

On Windows, `NOICE_DIRECT=1` opens the window through Win32. Without that variable nothing changes. A window begins with the processor, in `plain.na` and `dots.na`, and Windows copies the picture onto the screen. When drawing takes the processor more than 3 ms in many frames, or a tenth of the time, the window moves to Vulkan, called through its C interface from `direct.na` and `vulkan.na`. Windows of `open_quick` never move, and neither does one without a card for Vulkan. `NOICE_DIRECT=vulkan` begins with the card, `NOICE_DIRECT=processor` never takes it, and `NOICE_DIRECT=move` is for tests and moves after the second frame. `NOICE_DIRECT_WAITS=chain` leaves the wait for the screen to the driver, to compare the two. `NOICE_DIRECT_SAYS=1` prints who draws, and why it isn't the card. `NOICE_DIRECT_PROCESSOR=1` also takes a Vulkan that runs on the processor, which is for tests.

It ran on an NVIDIA GeForce RTX 4070 Ti SUPER, where 18 of 20 examples look the same as with SDL and the other two change by themselves. Everything else was tried in Wine, with a Vulkan on the processor. Missing there:

- Windows with shaders open without SDL since v0.0.277, with Vulkan from the start. Windows' own compiler, `d3dcompiler_47.dll`, reads the shader, and `translate.na` turns what it makes into SPIR-V. `shader_test.na`, the examples and the viewer give the same pictures as with SDL, also on an NVIDIA GeForce RTX 4070 Ti SUPER. There, v0.0.277 took 2 to 10 times as long as SDL for many shapes. On an Intel UHD 770, v0.0.282 takes 0.39 ms for 80 shapes, as SDL does, and 0.77 ms for 5,000, where SDL takes 1.13. Shapes in a row that only differ in their place, size, turn, color and `which` go to the card in one draw when there are at least 16, with a second version of the shader. `NOICE_DIRECT_MANY=0` turns that off, and another number changes from how many on. Without a card for Vulkan, SDL opens such a window as before.
- Gamepads that Windows doesn't know as one of the Xbox, such as those of a PlayStation. The others work, but were only tried with a made-up one.
- Sound goes through XAudio2 since v0.0.276. Its test passed on a real PC too, but nobody has said yet whether it sounds clean there. Pictures and .wav files are read by Noice itself now, on every system, and other programs and the icon next to the clock go through Windows.
- Memory, files, folders, the time and languages go through Windows itself on Windows, in `system.na`, with or without `NOICE_DIRECT`. With it, `widgets`, `paint`, `notes` and `shader_test` call no function of SDL any more. Programs still need `SDL3.dll` next to them, because the way through SDL is in them too.
- When the graphics driver restarts, the processor draws from then on, and pictures from files and all letters come back. That was only tried with a made-up loss of the card in Wine.
- Noira can't give Windows a function to call. So a window stands still while its title bar is held or the menu of the title bar is open.
- With Vulkan, the new part of a window that jumps to a larger size was black for up to 0.05 s in 3 of 12 tries. It didn't happen again in the next 12.

## To decide

- Some names of functions could be more alike. Changing them breaks programs, so it's better done early.
- `noi add` can only fetch the helper for screen readers after its two archives are in a release called `access-0.1.0`. After that, its `library` lines belong in `noi.txt`.

## Known faults

- When the scaling goes from 100% to 200% and back on a small screen, the window ends up a little smaller.
- Each font that a program loads and frees leaves about 0.3 MB behind.
- Items without a tick have an empty box for one in the menu of the icon on some Linux desktops.
- A row in a table of a PDF loses the space between its cells when one of them is in Hebrew.
- Markdown: `![a](<a b.png>)` stays a link, a line with bold and Hebrew letters loses the bold, and a paragraph of 1 MB of open brackets takes seconds.
- On software Vulkan, about 20,000 `draw_shader` calls in a frame crash.
- In a window with shaders that SDL opens, a frame that shows a canvas, changes it and shows it again shows the new one in both places. The same goes for a painting. Without SDL, both are right.
- A suggestion box offers what is already typed.
- In a row, a size of -1 shares what is left, but in a grid and a column it is as large as what is in it.
- An app that saves an answer from a website can't show how far it is.
- `read_json` takes a few things that aren't JSON, such as a new line inside a text, `01` and `1.`.
- At 150% scaling, `timer.na` shows a scroll bar that it doesn't need.
- Without a graphics card and with an SDL before 3.4.22, a turned canvas with see-through parts is drawn wrong inside another canvas.
- With a graphics card on Windows, each new size of a window leaves about 70 KB behind.
- A press on a button is lost when a number in its row changes meanwhile into one that another row had at the press, such as in rows like "job 12%" that count up in every frame. Nothing wrong is pressed. `set_name` before each row avoids it.
- `start_program` on Windows adds no ".exe" to a name with a dot, such as "python3.12", and skips folders in the PATH that are written with "/". When the path of cmd.exe is spelled in another way, its line keeps the quotes of ordinary programs, and more than one text after "/c" isn't refused.
- When the first of several windows closes, the others don't begin to wait for the screen, so a program that animates one of them draws as many frames as it can.
- With OpenGL on Linux, `save_window` after `show` gives a black picture in the first frame after a new size.
- A window that moves to the GPU way makes smaller copies of its last picture that nobody needs, about 44 MB for a moment at 4K (read, `old_picture` in `onto.na`).

Found in the last reviews. Those with "read" were seen in the code and not tried:

- The - and + of a number box go to a multiple of the step: 10 goes to 6 and not to 7 or 9 with steps of 3.
- A number box shows the same for 0, 0.0001 and 0.0002.
- `rgb(256, 0, 0)` is partly see-through. Values above 255 should count as 255.
- The save dialog takes names that Windows keeps for devices, such as `con` and `nul.txt`. Models refuse them already, with `is_device`.
- The box for the folder in the file dialog doesn't understand `..`, and `.` leaves a folder without its path. Up at the top of a network share goes to `//server` (read).
- In about 10 of 3,000 random layouts, widgets in rows inside rows lie on top of each other.
- Mouse buttons stay down when the window loses the focus (read, `keys_left` in `window.na`).
- Gamepads that were opened are never closed (read, `window.na`).
- An .ogg with 7 or 8 channels plays on the wrong speakers, and a broken one can ask for up to 16 million code lengths before its size is checked (both read, `vorbis.na`).
- When the graphics card has no room for all of a mesh or a picture, the parts that it took stay there (read).
- `start_voice` and `hurry` don't notice when SDL refuses (read).
- `fill_window` with a size of 0 stops with "this divides by 0", and `end_clip` or `end_scroll` without their beginning with "this list is empty". Both need a mistake that says what is wrong.
- `load_mesh` takes half a triangle without a word (read).
- A pasted character 8 deletes letters.
- When every row of a list gets a new text in one frame, it counts as another list and jumps to its top.
- A double click on a word in quotes marks the closing quote too.
- `view.time = number(clock()) / 1000000.0` in `3D.md` gets jerky after days, because such a number is too large for small steps (read).

## Speed

Measured on Windows with v0.0.249, in ms for a frame, and what was found so far:

- A board with 1,000 notes, without a graphics card: 14.5, and Qt needs 10.1. The largest single part goes into mixing the letters into the picture, in `color_row` and `color_picked_row` in `rows.na`, and in the loops for small and turned letters. `sure_int` stands high in a profile only because loops without a call follow it.
- 300 buttons whose names change, with a card: 0.62, and Dear ImGui needs 0.28 to 0.42. Nearly all the difference is Noice's own work before the card, and a newer Noira didn't make it less. v0.0.263 to v0.0.268 took about 42% off that part on a cloud computer, and it hasn't been measured on Windows yet. What is left is spread over many small steps. Writing what Noice knows of a widget into fewer lists would save 2% at most.
- 300 buttons that stay the same, with a card, before drawing: 0.093 on a cloud computer, and 0.005 in one part of `start_still`, where Dear ImGui needs 0.061. With 2 of 20 rows changing in each frame, it is 0.056. It hasn't been measured on Windows yet. `start_still` could also keep parts with tabs, text boxes and pictures, and with lines and round shapes that the processor draws.
- A line with 10,000 points, without a card: 7.9, and Qt needs 2.4, but Qt drew it without smoothing. With smoothing, Qt needs about twice as long.
- Typing and long texts without a card got 4 to 10% slower between v0.0.244 and v0.0.249. The reason isn't known.
- Drawing 100,000 boxes in bands from top to bottom, without a card, saved 10 to 20% on a cloud computer and cost 14% on a desktop PC with a larger cache. So v0.0.256 took it out again.

## Wishes

- Recording from a microphone, and pictures from a camera.
- Real gradients in .svg pictures, and turning photos in .webp by what the camera noted.
- Glass, lights from the file, and lines and points in 3D models.
- Undo for the visibility and strength of layers in `photo.na`.
- Letters that the pixel font doesn't have, for Serbian and Kazakh.
