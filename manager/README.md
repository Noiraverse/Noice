# NoirEngine's project manager

This program shows your NoirEngine games in a window. It lists them with a picture, a folder and a date, and it can make, import, run and remove them. Removing takes a game off the list and leaves its files alone.

It is the first real program made with Noice. It moves to NoirEngine once a Noira that can build it is released.

## Building it on Windows

1. Build [Noira](https://github.com/kynthesis/Noira) 0.1.24 or later. The one you can download is older and can't call SDL3.
2. Get `SDL3.dll` from [SDL 3.4.22](https://github.com/libsdl-org/SDL/releases/tag/release-3.4.22) and put it in `build/manager/`.
3. Run `sh manager/build.sh path/to/noira.exe`, and then `build/manager/projects.exe`.

New needs NoirEngine 0.0.197 or later, because it makes games with their rules in Noira.

## Tests

`tests.exe FOLDER/` tests the list without a window. `check.exe FOLDER/ GAMES NOIR` works the whole program in a hidden window, with clicks and keys that go through SDL3. The first lines of both files say what they need.

## What to know

- A game stays open when you close this window. If you close it while a game written in Rust is still being built, the build stops too.
- When a game written in Rust crashes, this program doesn't notice. It only knows about games that end by themselves.
- Noira doesn't give memory back yet. Each frame keeps about 10 KB, so the program only draws when something happens.
- A game written in Rust may have no picture until you run it from here once.
- There is no search, no sorting and no cursor inside a text box yet. You type and delete at the end.
