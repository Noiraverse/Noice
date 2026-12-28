# Windows and frames

[The usual loop](#the-usual-loop) · [what the person did](#what-the-person-did) · [fingers](#fingers) · [things that move](#things-that-move) · [a loop of your own](#a-loop-of-your-own) · [the window](#the-window) · [sizes](#sizes) · [several windows](#several-windows) · [on a phone](#on-a-phone)

## The usual loop

`next_frame` waits up to `window.wait` milliseconds, which is 500 unless the program sets it. A frame that looks like the one before isn't drawn again, so a program that waits hardly uses the processor. For other letters, set `ui.font` before the loop. `window.input` can be empty before the first frame, so Noira wants a check:

```
let did = window.input
if did
  if noice.is_held(did, "Left")
    app.x -= 2.0
```

Colors, pictures, shapes and models can be drawn in this loop too.

When the window is too small for everything in it, the page scrolls. When someone sets another scale in the settings of the system, the window grows with it as far as the screen allows.

A small program, such as a list of tasks or a form, can use `noice.open_quick` instead of `noice.open_app`. The processor draws it then, and it starts several times faster and takes about a tenth of the memory, because the graphics card isn't started. Everything looks the same. Keep `open_app` for large windows in which much moves.

On a computer without a graphics card, `open_app` and `open_window` use the processor by themselves. It draws only what changed since the last frame. To see that on a computer with a card, start the app with the environment variable `NOICE_DIRECT=processor`.

A window begins with the processor in any case, so that it opens quickly. When drawing takes much of the processor's time for a while, such as in a large window with many shapes that move, the graphics card takes over, through Vulkan. The window does that by itself, once, and pictures and canvases keep their numbers. `noice.start_with_card(window)` before the first frame says that there will be a lot to draw, and then the card draws from the start. `NOICE_DIRECT=vulkan` starts with the card, and `NOICE_DIRECT_SAYS=1` prints who draws, and why it isn't the card. A window of `open_quick` always stays with the processor.

A frame that looks like the last one isn't drawn at all. `noice.save_window` before `show` saves the frame in every way.

## What the person did

`ui` has the most common of these, and `window.input` or the `noice.Input` of your own loop has all of them. Most are only true for one frame:

| In `ui` | In an `Input` | What it is |
|---|---|---|
| `mouse_x`, `mouse_y` | `x`, `y`, `outside` | Where the mouse is, and whether it left the window |
| `trail` | `trail` | Every place where the mouse was since the last frame, as x, y, x, y and so on |
| `click`, `down` | `click`, `down`, `let_go` | The left button was pressed, is down, and came up |
| `right_click`, `right_down`, `middle_click`, `middle_down` | The same | The other buttons |
| `clicks` | `clicks` | 2 for a double click |
| `wheel`, `wheel_x` | `wheel`, `wheel_x` | How far the wheel turned, above 0 when away from the person, and to the right |
| `key`, `ctrl`, `shift`, `alt` | `key`, `again`, `ctrl`, `shift`, `alt` | The key that was pressed, such as `"S"`, `"F5"`, `"Return"`, `"Delete"` or `"Pad X"`, and whether holding it did that. The key Enter is `"Return"` |
| `escape` | `escape` | Escape was pressed |
| `typed` | `typed` | The letters that were typed |
| `w`, `h`, `scale` | `w`, `h`, `scale` | The size that the window draws in, and how many dots of the screen one of its dots is |
| | `turn_x`, `turn_y` | How far the mouse moved to the right and down while `noice.hold_mouse` holds it |
| | `stick_x`, `stick_y`, `look_x`, `look_y` | The left and the right stick of a gamepad, from -1 to 1. Below 0 is left and up |
| | `pull_left`, `pull_right` | Its triggers, from 0 to 1 |

`noice.is_held` takes the same names as `key`, and `"Up"`, `"Space"`, `"Left Shift"`, `"Left Ctrl"`, `"Pad A"`, `"Pad Start"` and `"Pad Up"`, among others.

## Fingers

On a touch screen, widgets work with fingers without a change to the program. A finger that comes down only waits, and what it does then decides:

| The finger | What happens |
|---|---|
| Taps | A click where it was, when it comes up. Sliding off a button first leaves the button alone |
| Rests on a text box or a text that can be selected | It selects the word, or leaves what is selected already |
| Moves over something that scrolls | It scrolls, and rolls on when the finger leaves it moving. A tap stops that |
| Stays for half a second | The menu of `context` opens, or the tip of `hint` comes. Neither presses the widget |
| Stays for half a second and moves then | What can be dragged goes along: rows with `movable` or `drags_next`, cells and text that get marked, and drawings in a list |
| Moves on a slider, a divider, a scroll bar or a drawing | It works like the mouse with its left button down, right away. A slider in a list only moves sideways, because up and down scroll the list |

With two fingers a person moves a board and comes closer to it, or to the camera of `turn_view`. One finger does there what the left button does. Everywhere else, each finger taps for itself, so two thumbs can type.

`ui.over` is -1 while no finger is on the screen, so don't put anything that people need under the mouse only. `input.finger` is true when the mouse is a finger. A pen works like a mouse. For a widget that scrolls by itself, add `ui.slide_x` and `ui.slide_y` to its place: that is how far the finger moved, in the dots of `ui`. `ui.pinch` is how much two fingers spread since the last frame, such as 1.1 for a tenth more.

In a loop of your own without a `Ui`, such as in a game, the first finger is the mouse and its button from the start.

A script has no fingers.

## Things that move

`every` is true in the first frame and then once in so many seconds, and the window waits for just that long. A program that measures something once a second needs almost no processor time this way:

```
if noice.every(window, 1.0)
  push(app.heat, 21.5)
```

For what moves by itself, `noice.frame_seconds(window)` gives the seconds since the last frame. This ball flies as fast on every computer. `ui.soon = 1` asks for the next frame right away:

```
use noice

fn main()
  let window = noice.open_app("Ball", 400, 200)
  let ui = noice.Ui()
  let x = 0.0
  while noice.next_frame(window, ui, [])
    x += 120.0 * noice.frame_seconds(window)
    if x > 400.0
      x = -20.0
    noice.circle(ui, x, 100.0, 10.0, ui.front)
    ui.soon = 1
```

It is 0 in the first frame and never more than 0.1, so nothing jumps when the program had to wait. To measure how long something took, use `clock()`.

A part of a window that opens, closes or changes looks calmer when it doesn't jump. `noice.smooth` gives a number on its way to a new value, here in 0.2 seconds, and asks for the frames in between by itself:

```
use noice

fn main()
  let window = noice.open_app("Folders", 500, 300)
  let ui = noice.Ui()
  let open = true
  let wanted = 160.0
  while noice.next_frame(window, ui, [-1.0, 0.0])
    if noice.button(ui, "Folders")
      open = not open
    if open
      wanted = 160.0
    else
      wanted = 0.0
    let wide = noice.smooth(ui, "folders", wanted, 0.2)
    let parts = [0.0]
    if wide >= 1.0
      parts = [wide, 0.0]
    noice.start_row(ui, parts)
    if wide >= 1.0
      noice.start_list(ui)
      for name in ["Mail", "Drafts", "Sent"]
        noice.item(ui, name, false)
      noice.end_list(ui)
    noice.words(ui, "The text takes the room that is left.", ui.front)
    noice.end_row(ui)
```

A part that is 0.0 wide takes the rest of the row, so the closed one is left out. The first time, the value is there right away, so nothing moves when the window opens. Each value has a name of its own, and in a list `set_name` tells the rows apart. For a color, use it as the way between two: `noice.mixed(ui.raised, ui.main, noice.smooth(ui, "on", 1.0, 0.15))`.

### Less motion

Things that move make some people dizzy or sick, so Windows, macOS and Linux desktops have a switch for less motion. `smooth` follows it and gives the new value at once. For what moves in another way, such as with `frame_seconds`, ask `noice.moves_less(ui)` first and show the end of the animation right away.

An app with a switch of its own sets `ui.motion` to `"less"` or `"full"`, which goes before what the system says. On Android, that is the only way for now. To see it in a script, use the step `motion less`.

## A loop of your own

`open_app` and `next_frame` are enough for most programs. A loop of your own is for several windows, and for games that decide themselves when to draw:

```
use noice

fn main()
  let window = noice.open_window("My app", 640, 400, noice.resizable)
  let font = noice.system_letters(window, 13.0)
  let ui = noice.Ui()
  ui.font = font
  let input = noice.Input(x=-1.0, y=-1.0)
  let clicks = 0
  while noice.next_input(window, input, 200)
    noice.fit_window(window, 640, 400)
    noice.begin(ui, input)
    if noice.pixel_button(ui, font, f"Clicked {clicks} times", noice.Look(main=true), 20.0, 20.0, 200.0)
      clicks += 1
    noice.finish(ui)
    noice.clear(window, noice.night())
    noice.draw_boxes(window, ui)
    noice.show(window)
  noice.close_window(window)
```

Each frame that is drawn needs `noice.show`, or the memory of the program grows. `noice.resizable` lets the person change the size of the window, and 0 keeps it fixed.

`next_input` waits up to 200 milliseconds for something to happen, so the program does nothing while nobody uses it. After a click or a key, the next call doesn't wait, because the frame after it often looks different. `window.busy` is false once nothing happened for that long, which is a good moment to save. A game that always moves passes 0.

In a loop of your own, a layout can need a second try, because it only knows at its end how much room everything needs. It needs `ui.font`, `start_layout(ui, noice.page(ui, 10.0), [])` and `end_layout(ui)`. `is_settled` says whether to show this one:

```
noice.finish(ui)
if noice.is_settled(window, ui)
  noice.clear(window, ui.back)
  noice.draw_boxes(window, ui)
  noice.show(window)
```

## The window

`save_window` comes after `draw_boxes` and before `show`:

```
noice.set_title(window, "My app: " + app.name)
noice.set_icon(window, "cat.png") else problem
  print(problem.message)
noice.set_smallest(window, 400, 240)
noice.set_full(window, app.full)
noice.set_pointer(window, ui.pointer)
app.notes = noice.copied_text()
if window.dropped != ""
  open_file(window.dropped)
noice.save_window(window, "picture.png") else problem
  print(problem.message)
```

When a file or a folder is dropped on the window, its name is in `window.dropped` for one frame, and `ui.mouse_x` and `ui.mouse_y` are where it was dropped. Several files come one after the other, each in a frame of its own. `window.drops` is true while the person still holds them over the window, which is a good moment to show where they can go.

In a game, the mouse can turn the camera. `noice.hold_mouse` hides it then and keeps it in the window. Call it for each frame, and with `false` when the person presses Escape. While another window is in front, it lets go and gives `false`:

```
let did = window.input
if noice.hold_mouse(window, app.plays) and did
  app.x += did.turn_x * 0.1
```

## An icon next to the clock

A program that goes on without its window, such as a timer or a chat, has an icon next to the clock. A click on it opens a menu:

```
use noice

fn main()
  let window = noice.open_app("Timer", 300, 120)
  let ui = noice.Ui()
  window.asks = true
  while noice.next_frame(window, ui, [])
    noice.label(ui, "Runs until you choose Quit", 1.0)
    let chosen = noice.tray_menu(window, "icon.png", "Timer", ["Open", "-", "Quit"])
    if chosen == 0
      noice.show_window(window)
    if window.closes and not noice.hide_window(window) or chosen == 2
      window.quits = true
```

Call `tray_menu` in every frame. It gives the number of the item that was chosen, counted from 0 with the lines `-` among them, or -1. The items, the picture and the tip can change at any time. A menu is made of texts only, so an item that turns something on and off changes its name, such as "Sound off" and "Sound on".

`hide_window` is false when there is no icon, and the program should end then, as above. That happens on Linux when the bar of the desktop knows no such icons. KDE and most bars do, and GNOME needs the extension AppIndicator for it. An app that has another way back, such as being started a second time, can call `hide_anyway(window)` then. The program goes on in small steps of up to half a second while its window is hidden, so `noice.every` works as before. When a program hides its window in the first frame, after `tray_menu`, the window doesn't show up before `noice.show_window`, for example when the program starts with the computer.

## Panels and other parts of a desktop

On Linux and Windows, a program can be a part of the desktop itself. `open_strip` opens a window without a title bar that sticks to the edges of the screen:

```
use noice

fn main()
  let opened = noice.open_strip("panel", noice.Strip(edges="bottom left right", h=48, keeps=48))
  if opened
    let ui = noice.Ui()
    while noice.next_frame(opened, ui, [])
      noice.button(ui, "Menu")
  else
    print("This desktop has no panels")
```

`edges` are the sides that it touches. Between two sides across from each other, a width or a height of 0 fills all the room. `keeps` is how much room other windows leave free for it, and -1 lets it go below what other panels keep, which a wallpaper wants. `margin` is a gap to the edges. `level` is `"background"`, `"bottom"`, `"top"` or `"overlay"`, from below all windows to above everything. `keys` is `"none"`, `"asked"` for a window that gets the keyboard when someone clicks it, or `"all"` for one that takes it right away, such as a launcher.

With several screens, `screen` in `noice.Strip` is the name of the one that the window goes to, and the desktop chooses when it is empty. `noice.screens(window)` lists them, with their names, places and sizes. When a screen is plugged in or out, the next frame comes at once, so a program can compare the list with the one before. A panel closes with its screen, and `open_strip` gives none when no screen has that name.

`noice.open_lock("Lock")` locks the desktop and gives a window that fills a screen, such as for `noice.password`. The other screens show the color `ui.back` of the window. It gives none when the desktop doesn't know this or another program has locked it already. Only `noice.unlock(window)` unlocks the desktop again. When the program closes the window or crashes, it stays locked, and a program has to lock and unlock it once more.

A panel often has a connection of its own to the desktop or to another program. `noice.also_wait(window, socket)`, once before the loop, lets the next frame come as soon as there is something to read from it, so the program doesn't have to look again and again. It wants the number that the system has for the socket or the file. Read all of it in that frame, or the frames after it don't wait. On Windows, it wants the handle of an event or a process in place of that. Call `noice.stop_waiting(window, socket)` before you close it, and when the other side is gone.

When the desktop itself ends, `next_frame` and `next_input` end like for a closed window. A program that asks first whether to save has two seconds to save by itself, and then it ends.

The desktop shows through any window on Linux whose `ui.back` is faded, or the color for `clear` in a loop of your own. With nothing left of that color, only what the program draws is there, such as a panel with round corners:

```
ui.back = noice.faded(ui.back, 0.0)
noice.round_box(ui, 0.0, 0.0, number(window.w), number(window.h), 12.0, noice.faded(ui.panel, 0.9))
```

The processor draws such a window twice to find out how much shows, so a large one takes more time.

`change_strip` changes all of that later. The desktop finds its own settings for the window by the title. labwc, Sway, Hyprland and KDE have such windows. GNOME doesn't, and `open_strip` gives back none there.

On Windows, the screens are called `DISPLAY1`, `DISPLAY2` and so on, and `noice.screens` gives their places and sizes in dots and not in points. It has a new screen at once, but nothing wakes the program for it, so look again now and then. With `keeps`, Windows leaves the room free next to its own taskbar, and gives it back when the window closes. A strip with the level `"top"` goes below a window that fills the screen, such as a film, and `"overlay"` stays above it. The desktop shows through where `ui.back` is faded, and a click on a place with nothing in it goes to the window below. The processor always draws strips there, and nothing blurs what is behind them.

A program can draw the title bar itself, for example to put tabs or a search box there. `noice.own_bar` takes the bar of the system away and says how much room the buttons of the window need at the left and at the right:

```
let room = noice.own_bar(window, ui, 40.0)
let first = noice.place(ui, room[0] + 8.0, 6.0, 120.0, 34.0)
if noice.pressed(ui, first)
  app.name = "First"
noice.draw_text(ui, "First", room[0] + 20.0, 14.0, 1.0, ui.front)
noice.bar_buttons(window, ui)
noice.start_place(ui, 20.0, 60.0, 300.0, 0.0, [])
noice.words(ui, app.name, ui.front)
noice.end_place(ui)
```

Call it in each frame, before the widgets in the bar. 40 is how high the bar is. It starts at the top of the window, and everything else in the program has to begin below it. Where the mouse hits no widget there, dragging moves the window, a double click maximizes it, and on Windows and Linux a right click opens the menu of the system. The window keeps its shadow and the edges to pull.

`noice.bar_buttons` draws the buttons that minimize, maximize and close. For other ones, `noice.bar_button(window, ui, "maximize", left, top, w, h)` does the work of one and draws nothing. It gives `"over"` while the mouse is over it, `"down"` while it is pressed, and `""` otherwise. Windows 11 shows its layouts for windows at the button that maximizes. A Mac draws its own three buttons at the left, so nothing comes from Noice there. When the window covers the whole screen, no buttons are needed and the room is 0. Fingers press what is in the bar, but they don't move the window yet.

The desktop can shine through a window, blurred, as in the sidebar of many new apps:

```
let solid = ui.back
if noice.blur_behind(window, "blur")
  ui.back = noice.faded(solid, 0.6)
```

`"blur"` shows everything behind the window, and `"wallpaper"` only the colors of the wallpaper, which changes less while windows move. Windows calls them Acrylic and Mica. `""` ends it. The answer is false where the system can't do it, and then the window should stay solid, because text would be hard to read on a sharp picture. Windows needs version 11 with the update 22H2, and on Linux it works in KDE and other desktops that offer it to programs. Macs have it too.

What is drawn on `ui.back` covers it as always, so a page can stay solid beside a sidebar that lets the desktop through. On Windows, the processor draws such a window and draws it twice to find out how much shows. So `blur_behind` gives false in a window that the card draws already, such as one with shaders.

A web page, a video player or something else that draws by itself can have a part of the window. `noice.lend_place` is for the library that brings it. The library opens a window of the system inside of `window.handle` and moves it in each frame to the place that it gets back, in dots of the screen:

```
let at = noice.lend_place(window, noice.next_place(ui, 0.0, 0.0))
```

Noice doesn't draw over that part, and what is there lies above everything in the window, also above menus and dialogs. `noice.above(ui)` says where those are, so the library can cut these places out of its window. The keyboard goes to the part that was clicked last, and `noice.take_back_keys(window)` takes it back. A function that Windows calls can ask for the next frame with `noice.wake_window(window.handle)`. All of this only works on Windows so far, and elsewhere the list is empty. [Nofu](https://github.com/kynthesis/Nofu) shows web pages this way.

## Sizes

A window of `open_window` starts with 2 dots of the screen for each of its own, and with more where the person set a larger scale. With `noice.fit_window`, everything has the size that the person chose in the settings of the system, and letters and shapes are sharp there. `noice.set_smallest(window, 400, 240)`, once before the loop, keeps the person from making such a window too small for its widgets. `noice.fill_window` is for pixel art: it makes everything larger by a whole number.

## Long work

All of a program happens in one row, so the window stands still while something takes long. Do a few milliseconds of it in each frame, and keep how far it is. `window.wait = 0` lets the next frame come right away, and this doesn't make the work slower:

```
use noice

record Search files:[text] at=0 found:[text]

fn work(search: Search)
  let until = clock() + 8000
  while search.at < length(search.files) and clock() < until
    let what = read_file(search.files[search.at]) else ""
    if contains(what, "noice")
      push(search.found, search.files[search.at])
    search.at += 1

fn main()
  let window = noice.open_app("Find", 480, 320)
  let ui = noice.Ui()
  let search = Search(files=["one.txt", "two.txt"])
  while noice.next_frame(window, ui, [])
    work(search)
    let busy = search.at < length(search.files)
    window.wait = 500
    if busy
      window.wait = 0
      noice.progress(ui, "Searching", number(search.at) / number(length(search.files)))
    noice.label(ui, f"{length(search.found)} files", 1.0)
    if busy and noice.button(ui, "Stop")
      search.at = length(search.files)
```

One step that takes long by itself, such as reading a file of a gigabyte, still stops the window for that time.

## Several windows

A program can have several windows. Each needs a `Ui`, letters and an `Input` of its own, and pictures belong to the window that they were loaded for. Before the loop:

```
let tools = noice.Window()
let tools_ui = noice.Ui()
tools_ui.font = noice.pixel_letters("")
let tools_input = noice.Input()
```

In each frame, `noice.next_input` for the first window waits for all of them, and `noice.other_input` says what happened in another one. It is false when that one isn't open or when the person closed it. A new window goes beside the first one, and a bit further when another one is there already. When the person closes the first one, `next_input` is false, as always:

```
if noice.button(ui, "Tools") and not noice.is_open(tools)
  tools = noice.open_window("Tools", 200, 160, noice.resizable)
if noice.other_input(window, tools, tools_input)
  noice.fit_window(tools, 200, 160)
  noice.begin(tools_ui, tools_input)
  noice.start_layout(tools_ui, noice.page(tools_ui, 16.0), [])
  if noice.button(tools_ui, "Add one")
    app.size += 1
  noice.end_layout(tools_ui)
  noice.finish(tools_ui)
  noice.clear(tools, tools_ui.back)
  noice.draw_boxes(tools, tools_ui)
  noice.show(tools)
else if noice.is_open(tools)
  noice.close_window(tools)
```

Things that move, `noice.every(tools, 1.0)` and `noice.frame_seconds(tools)` work in each window. A window that looks the same as before isn't drawn again, so several of them cost little while nobody uses them. All of them take turns in one program, so when one needs long for its frame, the others wait for it.

## On a phone

On Android, a program has one window, which fills the screen between the bar with the clock and the buttons of the phone. These say more about it, and do nothing on other systems:

- `window.behind_bars = true`, before the first `next_frame`, gives the window the whole screen. `window.edges` then says how much of it is under the bars, on the left, at the top, on the right and at the bottom, in the dots of the `Ui`. A picture can go behind them, and buttons should stay out of there.
- The button for going back closes an open menu or dialog, and otherwise leaves the app, which goes on where it was when the person comes back. While `window.takes_back` is true, it is the key "Escape" for the program instead. Set it while the program shows something that going back should close.
- `window.went_home` is true for one frame when the program is the home screen and the person goes there while it is already open. `window.was_home` says whether it was in front already, so the person pressed Home there and didn't come from another app.

A home screen shows the other apps. `app.txt` next to the program needs the line `home` for that, as [Noira's docs](https://github.com/kynthesis/Noira/blob/main/FEATURES.md#apps-for-android) say, and Noira 0.3.29 or newer:

```
for one in noice.apps()
  if noice.button(ui, one.name)
    noice.start_app(one.id)
```

`window.changed_apps` has the packages of apps that came, went, changed or were paused since the last frame, such as "com.android.chrome". Call `noice.apps()` again then. It needs Noira 0.3.138 or newer.

`noice.app_icon(window, one.id, 192)` gives the icon as a `Painting`. Get each one once and not in every frame, because Android takes a few milliseconds for it. `noice.whole_app_icon` leaves out the shape that the phone cuts icons into, so that your program can give all of them one of its own, and needs Noira 0.3.133 or newer. `noice.start_app_from(window, one.id, x, y, w, h, "grow")` lets the app grow out of a part of the window, such as that icon. "reveal" uncovers it from there, and "still" has no animation. It needs Noira 0.3.55 or newer, and some phones show an animation of their own instead.

`noice.icon_places(window, ids, places)` tells the phone where the icons are, with 4 numbers for each app: left, top, width and height. Some phones then let an app shrink into its icon when the person swipes up to go home. Call it once at the start, and again when icons move. It needs Noira 0.3.60 or newer.

The wallpaper of the phone shows through the window when `app.txt` has the line `wallpaper` and `ui.back` is faded, or the color for `clear` in a loop of your own. `ui.back = noice.faded(ui.back, 0.0)` leaves all of it to see. When the processor draws the window, it does so twice to find out how much shows.

`noice.set_wallpaper(painting, "home")` makes a `Painting` the wallpaper, "locked" does it for the locked screen, and "both" for the two. Only call it when the person asks for it. It needs the line `sets_wallpaper`, and the program waits until Android has the picture, which can take a second. Both need Noira 0.3.63 or newer.

A home screen can show the widgets of other apps too. `app.txt` needs the line `shows_widgets` for that, and it needs Noira 0.3.100 or newer. `noice.phone_widget_kinds(window)` lists them, and `noice.add_phone_widget(window, kind.id)` adds one. Android can ask the person whether that is fine, and the widget can have settings, so the answer comes later:

```
if window.new_phone_widget > 0
  push(numbers, window.new_phone_widget)
```

Save the numbers, because they stay the same. In each frame, `noice.phone_widget_picture(window, number, w, h)` gives a picture for `noice.picture`, or 0 until there is one. Android draws a widget into it only when something changes. While a finger moves something else, and for a moment after that, a new picture waits, so that no frame is late. `noice.touch_phone_widget` hands a finger over to the widget, and the program decides which ones are meant for it. Widgets have no shadows, and moving parts in them aren't as smooth as on a home screen made for Android.

An app that needs a part in Java can talk to it. [Noira's docs](https://github.com/kynthesis/Noira/blob/main/FEATURES.md#apps-for-android) say how to put both into one app, with Noira 0.3.99 or newer. `noice.ask_java("open 12")` sends a question and waits for the answer, which is `bytes`. Without such a part, the answer is empty. What the Java part says by itself is in `window.java_says` for one frame:

```
for line in window.java_says
  print(line)
```

Java can also lend the program a picture that is in the memory of the graphics card, such as one of the screen of another app. With `HardwareBuffer` pictures, nothing is copied, so even large ones don't hold up a frame. `lend(buffer)` gives a number there, and `noice.lent_picture(window, number)` a `Painting` for it, once for each number. Noira closes the buffer in Java once the program has it. Without Vulkan or on old phones it gives `none`, and Java has to send the dots in an answer. It needs Noira 0.3.111 or newer, and an activity of its own that extends `noira.Phone`.

An app can also control the whole phone, for a mode that leaves only a few apps. `app.txt` needs the line `owner` for that, and someone with a computer has to make the app the owner of the phone once, as [Noira's docs](https://github.com/kynthesis/Noira/blob/main/FEATURES.md#apps-for-android) say. `noice.owns_phone()` is true from then on. It needs Noira 0.3.64 or newer.

```
let ids: [text] = []
for one in noice.apps()
  push(ids, copy(one.id))
let refused = noice.pause_apps(ids, true)
noice.forbid("no_install_apps", true)
```

Nobody can open a paused app until `noice.pause_apps(ids, false)`. Android doesn't pause some, such as the one for calls, and these come back in `refused`. `paused` in `noice.apps()` says which ones are, also to a home screen that isn't the owner. `noice.forbid` takes the words of Android's [UserManager](https://developer.android.com/reference/android/os/UserManager), such as "no_config_date_time". The phone doesn't let anyone remove its owner, so give the person a button that lets all apps go on, allows everything again and calls `noice.leave_phone()`. Without it, only a reset of the phone helps.

Android talks about an organization and its rules in these places. `noice.owner_says("This phone is in the quiet mode", "Paused until tomorrow at 7")` puts your own words on the locked screen and into the message about a paused app, and it needs Noira 0.3.70 or newer. Some phones keep the words of Android on the locked screen, such as those with a plain Android 17.

`noice.open_notifications()` opens the notifications, and needs only the line `opens_notifications` in `app.txt`. `noice.lock_phone()` locks the phone, from Android 9 on. It needs the line `locks_phone`, and the person has to allow it in the settings for accessibility, because Android has no other way that still lets a finger or a face open the phone. So ask for it only when the person wants to use it:

```
if noice.may_lock_phone()
  noice.lock_phone()
else
  noice.ask_to_lock_phone()
```

The settings then show a list, in which the person taps the name of the app. When the app came as a file and not from a store or `adb`, Android 13 and newer may refuse that at first. The person then has to open the page of the app in the settings, tap the three dots and choose "Allow restricted settings". Both need Noira 0.3.66 or newer.

A home screen can draw the bar with the clock and the battery itself. `window.own_bar = true` hides Android's bar while the app is in front, and a person can still pull it in from the top. `noice.phone_switches(window)` says what to show in it, and how the phone's switches are set. It needs the line `switches_phone` in `app.txt` and Noira 0.3.145 or newer:

```
let phone = noice.phone_switches(window)
if phone
  print(f"{phone.battery} %")
```

`noice.switch_phone("torch", 1.0)` turns on the light, and "sound" and "volume" work right away too. "brightness" and "turns" need the person's permission, which they give on the page that `noice.open_phone_settings("change")` opens. Android lets no app switch Wi-Fi, Bluetooth, airplane mode or the battery saver, so open their pages instead, such as `noice.open_phone_settings("internet")`. Notification icons aren't available this way, because Android gives those only to an app that may read every notification.

With Noira 0.3.48 or newer, an app runs at the highest rate that the phone allows, often 120 pictures a second. The phone can choose a lower one, and `noice.screen_rate(window)` says which it is now. A frame begins when the screen starts a new picture, and only then are the fingers read. `noice.frame_seconds(window)` goes by the pictures of the screen too, so what moves by it doesn't jitter.

A phone reads the finger at other moments than the ones when it shows a picture. So the place of a finger that moves is where it was 5 milliseconds before the frame, and what follows it goes in even steps. A finger that comes down or goes up is at its real place.
