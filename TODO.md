# What is left to do

This is the state after v0.0.189. The first two parts come before anything new.

## Not tried yet

- On Windows, v0.0.101 and everything after it. The steps are in the CHECK.md that comes with the bundle. The most important ones are programs beside the app (`runner.na`), websites (`asks.na`), the icon next to the clock, pictures on the clipboard, and music while the window is being moved.
- On a real graphics card, the same versions. Linux only had a software one.
- A real touch screen and a real pen.
- The helper for screen readers with a shortcut box. Its kind has the number 24, and `role_of` in `access/src/lib.rs` doesn't know it, so it is read as a group. It should be a button.

## To decide

- Some names of functions could be more alike. Changing them breaks programs, so it's better done early.
- `noi add` can only fetch the helper for screen readers after its two archives are in a release called `access-0.1.0`. After that, its `library` lines belong in `noi.txt`.

## Known faults

- The kind "PNG" that some Windows programs put on the clipboard isn't read.
- When the scaling goes from 100% to 200% and back on a small screen, the window ends up a little smaller.
- Each font that a program loads and frees leaves about 0.3 MB behind.
- Items without a tick have an empty box for one in the menu of the icon on some Linux desktops.
- A row in a table of a PDF loses the space between its cells when one of them is in Hebrew.
- Markdown: `![a](<a b.png>)` stays a link, a line with bold and Hebrew letters loses the bold, and a paragraph of 1 MB of open brackets takes seconds.
- On software Vulkan, about 20,000 `draw_shader` calls in a frame crash.
- A suggestion box offers what is already typed.
- In a row, a size of -1 shares what is left, but in a grid and a column it is as large as what is in it.
- An app that saves an answer from a website can't show how far it is.

## Wishes

- Windows that begin at the right, for Arabic and Hebrew.
- Recording from a microphone, and pictures from a camera.
- Real gradients in .svg pictures, and turning photos in .webp by what the camera noted.
- Glass, lights from the file, and lines and points in 3D models.
- Undo for the visibility and strength of layers in `photo.na`.
- Letters that the pixel font doesn't have, for Serbian and Kazakh.
