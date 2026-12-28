# What is left to do

This is the state after v0.1.5. The first two parts come before anything new.

## Not tried yet

- On Windows, all tests pass, and the examples were used by scripts. No person has worked with v0.0.181 and later there yet: a real mouse, typing with Telex, songs on real speakers while the title bar is held, pictures between Noice and Paint or a browser, and Narrator.
- A real touch screen and a real pen.
- A window that begins at the right, with an input method or a real screen reader. Nobody who reads Arabic or Hebrew has looked at one yet.
- The helper for screen readers with a shortcut box. Its kind has the number 24, and `role_of` in `access/src/lib.rs` doesn't know it, so it is read as a group. It should be a button.

## Android

`android.na` has the window, and `touch.na` and `fingers.na` do the rest, as on Linux. What is missing:

- A program with a fixed size, such as `widgets.na` with `fill_window`, gets very small when the phone is turned and the keyboard is open, because all of it has to fit above the keyboard. It should keep its size and move up instead. Programs with `next_frame` scroll.
- Pictures and files on the clipboard. Only text goes through.
- Shaders and 3D. The card draws through Vulkan, but shaders that a program brings as HLSL need shaderc, which phones don't have, and `start_window_plates` draws for the whole screen and not for the part of the window.
- A window that the processor began to draw can't move to the card, because Android gives a screen to only one of them. So `open_quick` stays with the processor.
- An app that is hidden is silent, so a music player can't go on there yet. A sound starts about 50 milliseconds after the program asks for it, and it could be sooner.
- A program that is in the background can be ended by Android at any time, and it hears nothing of that. So it should save when something changes.
- A second window of the same program doesn't open.

## Windows through Win32 and Vulkan

Noice needs no SDL any more. Linux has a part of its own below, and so do Macs.

A window begins with the processor, in `plain.na` and `dots.na`, and Windows copies the picture onto the screen. When drawing takes the processor more than 3 ms in many frames, or a tenth of the time, the window moves to Vulkan, called through its C interface from `direct.na` and `vulkan.na`. Windows of `open_quick` never move, and neither does one without a card for Vulkan. `NOICE_DIRECT=vulkan` begins with the card, `NOICE_DIRECT=processor` never takes it, and `NOICE_DIRECT=move` is for tests and moves after the second frame. `NOICE_DIRECT_WAITS=chain` leaves the wait for the screen to the driver, to compare the two. `NOICE_DIRECT_SAYS=1` prints who draws, and why it isn't the card. `NOICE_DIRECT_PROCESSOR=1` also takes a Vulkan that runs on the processor, which is for tests.

Windows with shaders use Vulkan from the start. Windows' own compiler, `d3dcompiler_47.dll`, reads the shader, and `translate.na` turns what it makes into SPIR-V. Without a card for Vulkan, such a window doesn't open. On an Intel UHD 770, v0.0.282 takes 0.39 ms for 80 shapes and 0.77 ms for 5,000. On an NVIDIA GeForce RTX 4070 Ti SUPER, v0.0.285 takes 0.16 ms for 80, 0.20 for 500, 0.68 for 5,000 and 2.26 for 20,000. The last version with SDL took 0.19, 0.38, 2.39 and 8.99 there. The viewer shows its first picture after 0.34 s. Shapes in a row that only differ in their place, size, turn, color and `which` go to the card in one draw when there are at least 16, with a second version of the shader. `NOICE_DIRECT_MANY=0` turns that off, and another number changes from how many on. Without it, 5,000 take 1.52 ms on the RTX.

What is missing:

- Gamepads that Windows doesn't know as one of the Xbox, such as those of a PlayStation. The others work, but were only tried with a made-up one.
- Sound goes through XAudio2 since v0.0.276. Its test passed on a real PC too, but nobody has said yet whether it sounds clean there.
- When the graphics driver restarts, the processor draws from then on, and pictures from files and all letters come back. That was only tried with a made-up loss of the card in Wine.
- On Windows, a window still stands still while the menu of its title bar is open, and a second window of a program while its title bar is held. The first one goes on since v0.1.134.
- With Vulkan, the new part of a window that jumps to a larger size was black for up to 0.05 s in 3 of 12 tries. It didn't happen again in the next 12.
- At 150%, a small copy of a picture and the edges of a slanted line look a little different after a window moves to the card. It is hardly visible. `window_test.na part moves` with `NOICE_DIRECT=move` shows it, also in Wine.
- Passes of a program's own, from v0.1.1, passed their test on an Intel UHD 770 and an RTX 4070 Ti SUPER, and Vulkan's validation layer found no mistake. No card from AMD has drawn them yet.
- All tests on the RTX ran on a hidden desktop. The speed of a window on the shown screen was not measured.
- For Macs: `inverse` of a matrix in the shaders of a stage. Metal has no function for it, so `spirv.na` would have to write one.
- For Macs: where a file is while somebody drags it over a window. macOS tells the window about it by calling functions of the program, which Noira can't give it.

## Windows on Linux

`wayland.na` speaks to the desktop through its socket, without a library for it, and `keymap.na` reads the layout of the keyboard. Where the desktop leaves them to the program, as GNOME does, `bar.na` draws the title bar and the edges, and `arrows.na` the arrow of the mouse. `NOICE_BAR=own` asks for both anywhere. `copies.na` copies and pastes texts and pictures, and takes files that are dropped. The processor draws, and the picture goes over in shared memory. Each window has a connection of its own. `stuck.na` opens windows that stick to the edges of the screen, which was tried in sway and labwc. In labwc 0.7.1, a panel with `keys="asked"` doesn't get the keyboard from a click while another window has it. A window that only a script sees needs no desktop at all. `linux_test.na` works a window in sway with the mouse and the keyboard of `tools/hand.py`. It was only tried in the cloud so far, in sway, Weston and Mutter, the window manager of GNOME, without a screen, and never on a real one.

What is missing, in the order in which it should come:

- Pasting with the middle button of the mouse, and moving something out of a window into another program.
- The Compose key. Input methods work through `methods.na`, which was tried with Unikey in fcitx5 on sway, but not with ibus on GNOME, and no test on GitHub does it.
- Input methods that change a text that is already there, because Noice doesn't tell them what is around the cursor.
- In the title bar that Noice draws, letters have no kerning, and a title in Arabic or Hebrew isn't turned around.
- Pens. Fingers work through `touch.na`, but only `tools/touch.na` tried them, which stands between sway and the program, and never a real screen.
- Handing the pictures of the card to the desktop as a dma-buf. Vulkan draws through `card.na`, but each picture is copied into the memory of the processor first. So a window only moves to the card with `NOICE_DIRECT=move`, and those for shaders always use it. It was only tried with a Vulkan that runs on the processor, never on a real card.
- Shaders that a program brings as text need the library shaderc on Linux. The shaders of Noice itself and those that are SPIR-V work without it.
- A window that `show_window` brings back while it can be seen doesn't come in front of the others, because Wayland wants to know from the desktop first that it may.
- `bus.na` speaks to the desktop over D-Bus. The icon next to the clock was tried with Waybar and messages with mako, but neither with KDE or GNOME. Nobody tried light or dark with a real desktop, only with `tools/desk.py`.
- `layouts.na` makes a whole keyboard layout from the files of XKB. All 590 layouts and variants of xkeyboard-config 2.41 came out as xkbcommon makes them. It takes one layout at a time, no options such as another place for Ctrl, and keys that only count for the next key, such as a Level 3 latch, do nothing yet.
- Sound was only recorded from PulseAudio and PipeWire in the cloud, where 60 changes of the loudness made no crack, and never heard from a real speaker. `mixer.na` mixes while the program runs, up to 3 seconds ahead with a window and 10 seconds without one. A program that does something else for longer than that is silent until it goes on. It needs a sound server, because without one only one program at a time can play on most sound cards.
- `sticks.na` reads gamepads from /dev/input. It was only tried with made-up ones, whose answers looked like those of the driver, and never with a real one. The person needs the right to read them, which most desktops give to whoever sits there.
- Fonts are only found in the usual folders of the large distributions.

The records for Linux make every program for Windows about 3 KB larger with Noira 0.3.14. From 0.3.18 on, Noira leaves the code for them out.

## To decide

- Some names of functions could be more alike. Changing them breaks programs, so it's better done early.
- `noi add` can only fetch the helper for screen readers after its two archives are in a release called `access-0.1.0`. After that, its `library` lines belong in `noi.txt`.

## Known faults

- When the scaling goes from 100% to 200% and back on a small screen, the window ends up a little smaller.
- Each font that a program loads and frees leaves about 0.3 MB behind.
- A row in a table of a PDF loses the space between its cells when one of them is in Hebrew.
- Markdown: `![a](<a b.png>)` stays a link, a line with bold and Hebrew letters loses the bold, and a paragraph of 1 MB of open brackets takes seconds.
- On software Vulkan, about 20,000 `draw_shader` calls in a frame crash.
- A suggestion box offers what is already typed.
- In a row, a size of -1 shares what is left, but in a grid and a column it is as large as what is in it.
- An app that saves an answer from a website can't show how far it is.
- `read_json` takes a few things that aren't JSON, such as a new line inside a text, `01` and `1.`.
- At 150% scaling, `timer.na` shows a scroll bar that it doesn't need.
- With a graphics card on Windows, each new size of a window leaves about 70 KB behind.
- A press on a button is lost when a number in its row changes meanwhile into one that another row had at the press, such as in rows like "job 12%" that count up in every frame. Nothing wrong is pressed. `set_name` before each row avoids it.
- `start_program` on Windows adds no ".exe" to a name with a dot, such as "python3.12", and skips folders in the PATH that are written with "/". When the path of cmd.exe is spelled in another way, its line keeps the quotes of ordinary programs, and more than one text after "/c" isn't refused.
- When the first of several windows closes, the others don't begin to wait for the screen, so a program that animates one of them draws as many frames as it can.

Found in the last reviews. Those with "read" were seen in the code and not tried:

- The - and + of a number box go to a multiple of the step: 10 goes to 6 and not to 7 or 9 with steps of 3.
- A number box shows the same for 0, 0.0001 and 0.0002.
- `rgb(256, 0, 0)` is partly see-through. Values above 255 should count as 255.
- The save dialog takes names that Windows keeps for devices, such as `con` and `nul.txt`. Models refuse them already, with `is_device`.
- The box for the folder in the file dialog doesn't understand `..`, and `.` leaves a folder without its path. Up at the top of a network share goes to `//server` (read).
- In about 10 of 3,000 random layouts, widgets in rows inside rows lie on top of each other.
- Mouse buttons stay down when the window loses the focus (read, `keys_left` in `window.na`).
- `macpads.na` was never tried with a real gamepad.
- Gamepads that were opened are never closed (read, `window.na`).
- An .ogg with 7 or 8 channels plays on the wrong speakers, and a broken one can ask for up to 16 million code lengths before its size is checked (both read, `vorbis.na`).
- When the graphics card has no room for all of a mesh or a picture, the parts that it took stay there (read).
- `fill_window` with a size of 0 stops with "this divides by 0", and `end_clip` or `end_scroll` without their beginning with "this list is empty". Both need a mistake that says what is wrong.
- `load_mesh` takes half a triangle without a word (read).
- A pasted character 8 deletes letters.
- When every row of a list gets a new text in one frame, it counts as another list and jumps to its top.
- A double click on a word in quotes marks the closing quote too.
- `view.time = number(clock()) / 1000000.0` in `3D.md` gets jerky after days, because such a number is too large for small steps (read).

## Speed

Measured on Windows with v0.0.249, in ms for a frame, and what was found so far:

- A board with 1,000 notes, without a graphics card: 14.5, and Qt needs 10.1. The largest single part goes into mixing the letters into the picture, in `color_row` and `color_picked_row` in `rows.na`, and in the loops for small and turned letters. `sure_int` stands high in a profile only because loops without a call follow it.
- 300 buttons whose names change, with a card: 0.62, and Dear ImGui needs 0.28 to 0.42. With v0.0.285 on the RTX it is 0.33, as much as Dear ImGui. Nearly all the difference is Noice's own work before the card, and a newer Noira didn't make it less. v0.0.263 to v0.0.268 took about 42% off that part on a cloud computer, and it hasn't been measured on Windows yet. What is left is spread over many small steps. Writing what Noice knows of a widget into fewer lists would save 2% at most.
- 300 buttons that stay the same, with a card, before drawing: 0.093 on a cloud computer, and 0.005 in one part of `start_still`, where Dear ImGui needs 0.061. With 2 of 20 rows changing in each frame, it is 0.056. It hasn't been measured on Windows yet. `start_still` could also keep parts with tabs, text boxes and pictures, and with lines and round shapes that the processor draws.
- A line with 10,000 points, without a card: 7.9, and Qt needs 2.4, but Qt drew it without smoothing. With smoothing, Qt needs about twice as long.
- Typing and long texts without a card got 4 to 10% slower between v0.0.244 and v0.0.249. The reason isn't known.
- Drawing 100,000 boxes in bands from top to bottom, without a card, saved 10 to 20% on a cloud computer and cost 14% on a desktop PC with a larger cache. So v0.0.256 took it out again.

## Wishes

- Recording from a microphone, and pictures from a camera.
- Turning photos in .webp by what the camera noted.
- Glass, lights from the file, and lines and points in 3D models.
- Undo for the visibility and strength of layers in `photo.na`.
- Letters that the pixel font doesn't have, for Serbian and Kazakh.

## Known mistakes

- On Linux, a program without a window that opens the speaker and plays its first sound more than a second later loses parts of it. PulseAudio takes at most 10.9 seconds ahead of what it plays, and Noice sends up to 10 seconds ahead of its own clock, which runs while the server still waits for the first sound. `sound_test.na` shows it with `sleep(1500000)` in front of the first sound.
