# Trial: NoirEngine's project manager

This program shows your NoirEngine games in a window. It lists them with a picture, a folder and a date, and it can make, import, run and remove them. Removing takes a game off the list and leaves its files alone.

**You can't build it with a released Noira yet.** Noira can't call SDL3, so this folder uses a changed Noira 0.1.19. When Noira can call libraries, `shim.na` and the patch go away, `window.na` moves to `source/`, and the program moves to NoirEngine.

| File | Works with the released Noira |
|---|---|
| `manager.na`: the list, the pages and starting games | yes |
| `tests.na`: its tests | yes |
| `art.txt`: the logo, the cat and the icons, made by `tools/pixels.py` | yes |
| `window.na`, `shim.na`: the window, through SDL3 | no |
| `desk.na`, `projects.na`: the program | no |
| `check.na`: works the program in a hidden window | no |

## Building it on Windows

1. Apply `noira-0.1.19-trial.patch` to the source of Noira 0.1.19 and build that with Noira. Put the result in `build/trialc.exe`.
2. Get `SDL3.dll` from [SDL 3.4.22](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) and put it in `build/manager/`.
3. Run `bash trial/build.sh`, and then `build/manager/projects.exe`.

New needs NoirEngine 0.0.197 or later, because it makes games with their rules in Noira.

## What to know

- Closing the window also closes a game that was started from it.
- Noira doesn't give memory back yet. Each frame keeps about 10 KB, so the program only draws when something happens.
- A game written in Rust may have no picture until you run it from here once.
- There is no search, no sorting and no cursor inside a text box yet. You type and delete at the end.
