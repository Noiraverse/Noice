# Drawing, and places of your own

<p align="center"><img src="https://raw.githubusercontent.com/kynthesis/Noice/main/assets/drawing.png" alt="A window with smooth letters, three circles that show through each other, a ring, two lines, a round box with a picture, and widgets" width="640"></p>

[Widgets at places of your own](#widgets-at-places-of-your-own) · [text and shapes](#text-and-shapes) · [boards that move](#boards-that-move) · [a widget that you draw](#a-widget-that-you-draw) · [pictures](#pictures) · [photos](#photos) · [paintings](#paintings) · [canvases](#canvases) · [when the graphics card starts again](#when-the-graphics-card-starts-again)

[drawing.na](https://github.com/kynthesis/Noice/blob/main/drawing.na) is the window above, and [widgets.na](https://github.com/kynthesis/Noice/blob/main/widgets.na) has widgets at places of their own.

## Widgets at places of your own

Most widgets have a second form that begins with `pixel_`. It takes a font, such as `ui.font`, and a place. Every place and size is a number with a point, from the top left. A widget gives its value back, so the program keeps it and hands it over again in the next frame. The three numbers at the end are left, top and width. Only `pixel_check`, `pixel_tabs` and `pixel_menu` work out their own width.

```
app.name = noice.pixel_edit(ui, font, app.name, 20.0, 60.0, 200.0)
app.notes = noice.pixel_area(ui, font, app.notes, 20.0, 90.0, 200.0, 100.0)
app.sound = noice.pixel_check(ui, font, "Sound", app.sound, 20.0, 200.0)
noice.tip(ui, font, "Turns all sounds on or off")
app.page = noice.pixel_tabs(ui, font, ["One", "Two"], app.page, 240.0, 20.0)
app.size = noice.pixel_choice(ui, font, ["Small", "Large"], app.size, 240.0, 60.0, 160.0)
app.color = noice.pixel_dropdown(ui, font, ["Red", "Green", "Blue"], app.color, 240.0, 110.0, 160.0)
app.volume = noice.pixel_slider(ui, font, "Volume", app.volume, 0.0, 1.0, 240.0, 140.0, 160.0)
app.lives = noice.pixel_number(ui, font, "Lives", app.lives, 0.0, 9.0, 1.0, 240.0, 170.0, 160.0)
noice.pixel_progress(ui, font, "Loading", 0.4, 240.0, 200.0, 160.0)
if noice.pixel_menu(ui, font, "Help", ["Website"], 0.0, 0.0) == 0
  noice.open_link("https://github.com/kynthesis/Noice")
if noice.pixel_context(ui, font, ["Copy"], 20.0, 90.0, 200.0, 100.0) == 0
  noice.copy_text(app.notes)
```

`noice.Look(icon=1)` puts a shape of your own in front of a button's name, and `noice.Look(off=true)` turns the button off. `pixel_edit` has no name in it, so write one into it while it is empty. `focus_next` gives the keys to a text box that just appeared:

```
if app.adds
  noice.focus_next(ui)
  app.adds = false
app.search = noice.pixel_edit(ui, font, app.search, 20.0, 60.0, 200.0)
if app.search == ""
  noice.write(ui, font, "Search", 32.0, 66.0, 1.0, noice.slate())
```

For a text box that looks like your own, draw what is around it and put `bare_edit` inside. It is only the text, its hint and the cursor, in the middle of the height that you give it. `has_keys` says whether the last widget has the keys:

```
let edge = ui.rim
if app.typing
  edge = ui.main
noice.round_box(ui, 20.0, 60.0, 260.0, 40.0, 20.0, edge)
noice.round_box(ui, 21.0, 61.0, 258.0, 38.0, 19.0, ui.panel)
app.search = noice.bare_edit(ui, font, app.search, "Search or type an address", 38.0, 60.0, 224.0, 40.0)
app.typing = noice.has_keys(ui)
```

A part of your own can also use every key, such as a terminal or a map. Call `has_all_keys` right after `place`. While the part has the keys, Tab, Enter and the arrows don't go to other widgets:

```
noice.place(ui, 20.0, 120.0, 260.0, 100.0)
if noice.has_all_keys(ui)
  app.notes += ui.typed
  if ui.key == "Tab" and ui.ctrl
    # Goes on to the next widget.
    ui.next = 1
```

A part that scrolls, a question and a dialog of your own. Dialogs come after all other widgets:

```
app.offset = noice.start_scroll(ui, app.offset, 20.0, 40.0, 200.0, 100.0, 20.0 * 26.0)
for i in 0..20
  noice.pixel_button(ui, font, f"Item {i}", noice.Look(), 20.0, 40.0 - app.offset + number(i) * 26.0, 190.0)
noice.end_scroll(ui)

if app.asks
  let answer = noice.pixel_ask(ui, font, "Delete it?", "It can't be brought back.", ["Delete", "Cancel"])
  if answer >= 0
    app.asks = false
if app.names_it
  let at = noice.start_dialog(ui, font, "A new name", 240.0, 110.0)
  app.name = noice.pixel_edit(ui, font, app.name, at[0], at[1], 208.0)
  if noice.pixel_button(ui, font, "Done", noice.Look(main=true), at[0], at[1] + 36.0, 80.0) or ui.escape
    app.names_it = false
```

In an app with `next_frame`, `start_place` is simpler. Every widget works in it, from the top to the bottom, and it can be over a drawing or in another layout:

```
noice.start_place(ui, 20.0, 60.0, 200.0, 0.0, [])
app.name = noice.edit(ui, app.name, "Name")
app.sound = noice.check(ui, "Sound", app.sound)
noice.end_place(ui)
```

## Text and shapes

They are drawn in the order in which the program calls them. The numbers of a color go from 0 to 255. The number after a text's left is the top of its line:

```
let red = noice.rgb(220, 60, 60)
noice.write(ui, font, "Hello", 20.0, 110.0, 1.0, noice.cream())
noice.write(ui, font, noice.start_of(font, app.notes, 100.0), 20.0, 130.0, 1.0, noice.slate())
let right = 300.0 - noice.width_of(font, "Right")
noice.write(ui, font, "Right", right, 110.0, 1.0, noice.cream())
for i, row in noice.wrapped(font, app.notes, 200.0)
  noice.write(ui, font, row, 20.0, 160.0 + number(i) * 16.0, 1.0, noice.cream())
noice.box(ui, 10.0, 10.0, 50.0, 20.0, red)
noice.frame(ui, 10.0, 40.0, 50.0, 20.0, noice.edge(), noice.panel())
noice.blend_box(ui, 10.0, 70.0, 50.0, 20.0, red, noice.night())
noice.round_box(ui, 70.0, 10.0, 50.0, 20.0, 6.0, noice.faded(red, 0.5))
noice.round_frame(ui, 70.0, 40.0, 50.0, 20.0, 6.0, 2.0, red)
noice.shadow(ui, 70.0, 74.0, 50.0, 20.0, 6.0, 12.0, noice.faded(0, 0.4))
noice.round_box(ui, 70.0, 70.0, 50.0, 20.0, 6.0, noice.panel())
noice.line(ui, 130.0, 10.0, 180.0, 60.0, 2.0, red)
noice.lines_through(ui, [130.0, 60.0, 150.0, 20.0, 180.0, 40.0], false, 2.0, red)
noice.bend(ui, [130.0, 80.0, 150.0, 40.0, 160.0, 120.0, 180.0, 80.0], 2.0, red)
noice.polygon(ui, [200.0, 60.0, 220.0, 20.0, 240.0, 60.0], noice.mixed(red, noice.cream(), 0.5))
noice.circle(ui, 270.0, 40.0, 20.0, red)
noice.circle_line(ui, 320.0, 40.0, 20.0, 3.0, red)
noice.arc(ui, 370.0, 40.0, 20.0, 0.0, 180.0, 3.0, red)
noice.start_clip(ui, 400.0, 20.0, 40.0, 40.0)
noice.circle(ui, 400.0, 20.0, 40.0, red)
noice.end_clip(ui)
noice.start_top(ui)
noice.box(ui, 0.0, 380.0, 640.0, 20.0, noice.panel())
noice.end_top(ui)
```

What is between `start_top` and `end_top` is drawn over everything else.

`noice.shadow` is the soft shadow of a round box, and comes before the box. The numbers are the place and size of the box, its radius, and how far the soft edge reaches out, as in CSS. Move it down a little for light from above, as here. What it looks like is worked out only once, so many boxes can have one, and it can move in every frame.

`noice.end_of` keeps the end of a text that is too long, which says more for a path. Shapes of your own in `pixel_letters` have numbers from 1 to 31, and `noice.shape(ui, font, 1, 20.0, 20.0, 2.0, noice.cream())` draws one.

## Boards that move

A map, a diagram or the level of a game is larger than its window. Between `start_board` and `end_board`, everything is drawn at places on the board, and `ui.mouse_x`, `ui.mouse_y` and `ui.trail` are places on it too. The wheel comes closer to what is under the mouse, and the middle button moves the board. On a touch screen, two fingers do both. While the board has the keys, the arrows, `+` and `-` do the same, and Tab goes on to the next widget. Letters and edges stay sharp, and widgets work on it at any size:

```
let board = noice.Board()
noice.fit_board(board, [0.0, 0.0, 800.0, 600.0])
while noice.next_frame(window, ui, [0.0])
  let at = noice.next_place(ui, 0.0, 0.0)
  noice.start_board(ui, board, at[0], at[1], at[2], at[3])
  if ui.click and ui.over == board.me
    board.drags = true
  noice.round_box(ui, 100.0, 100.0, 160.0, 80.0, 6.0, ui.raised)
  noice.start_place(ui, 110.0, 110.0, 140.0, 0.0, [])
  noice.words(ui, f"{ui.mouse_x} and {ui.mouse_y}", ui.front)
  noice.end_place(ui)
  noice.end_board(ui, board)
```

`ui.over == board.me` is true where no widget is, and `drags` lets the left button move the board until it comes up. `board.x` and `board.y` are the place at the top left, and `board.zoom` is between `least` and `most`, which are 0.1 and 10. A game that follows its hero sets them itself, with `moves=false`. `fit_board` makes nothing larger than it is. Keep a `Board` in a variable of its own and not in another record.

[diagram.na](https://github.com/kynthesis/Noice/blob/main/diagram.na) is an editor for boxes and arrows with it.

## A widget that you draw

A drawing area is a widget too. `noice.place` makes one, and `ui.over` says whether the mouse is on it, but not while a menu or a dialog covers it. Set something of your own to true at the click, and keep it until the button comes up, so the mouse can leave the area while it drags:

```
let me = noice.place(ui, 420.0, 240.0, 200.0, 100.0)
noice.box(ui, 420.0, 240.0, 200.0, 100.0, ui.panel)
if ui.over == me
  ui.pointer = noice.Pointer.cross
if ui.click and ui.over == me
  app.drags = true
if app.drags
  app.at = ui.mouse_x - 420.0
  app.drags = ui.down
noice.box(ui, 420.0 + clamp(app.at, 0.0, 196.0), 240.0, 4.0, 100.0, ui.main)
```

Scripts and screen readers call it by the first text that is drawn in it. `noice.named(ui, "Volume")` right after `place` gives it another name.

`noice.pressed(ui, me)` is true for a click on it, and for Enter while it has the keys, which is when `ui.focus == me`. It is true when the button goes down. For something that opens with a click and moves when it is dragged, wait until the button comes up, and see whether the mouse moved:

```
let card = noice.place(ui, 20.0 + app.at, 20.0, 80.0, 40.0)
noice.box(ui, 20.0 + app.at, 20.0, 80.0, 40.0, ui.main)
if ui.click and ui.over == card
  app.drags = true
  app.from = ui.mouse_x - app.at
  app.moved = false
if app.drags
  if abs(ui.mouse_x - app.from - app.at) > 3.0
    app.moved = true
  if app.moved
    app.at = ui.mouse_x - app.from
  app.drags = ui.down
  if not app.drags and not app.moved
    app.said = "Open"
```

`ui.pointer` is what the mouse looks like in this frame: `arrow`, `text`, `wait`, `cross`, `hand`, `move`, `refused`, or `wide` and `high` for an edge that moves from left to right and from top to bottom. While you drag something in a list or a `start_scroll`, call `noice.pull_next(ui)` right before that, so that it goes on by itself when the mouse is at its upper or lower edge.

## Pictures

Load a picture once, before the loop. Nothing is drawn for a picture that is 0:

```
let cat = noice.load_picture(window, "cat.png", 64, 64) else 0
```

```
noice.picture(ui, cat, 20.0, 20.0, 64.0, 64.0)
noice.picture_part(ui, cat, [0.0, 0.0, 0.5, 0.5], 100.0, 20.0, 64.0, 64.0, 90.0, noice.faded(noice.cream(), 0.5))
noice.round_picture(ui, cat, [0.0, 0.0, 1.0, 1.0], 180.0, 20.0, 64.0, 64.0, 32.0, noice.cream())
```

The last one has round corners of 32 dots, which makes it a circle here.

`noice.draw_picture(window, cat, 20.0, 20.0, 64.0, 64.0)` draws it right away, over what `draw_boxes` drew before.

A program that shows one picture after another frees each with `noice.forget_picture(window, cat)`.

`noice.picture_size("cat.png")` gives the width and the height of a picture without loading it, and a photo from a camera that was held upright is upright there too:

```
let size = noice.picture_size("cat.png") else [0, 0]
app.said = f"{size[0]} by {size[1]} dots"
```

A .gif or .webp with several frames moves by itself while it is drawn, as often as its file says, and stands still when nothing draws it. In `photo`, previews and paintings it is its first frame. Nothing else is different, so `cat.gif` would move in the example above. One with more than 4 million dots, such as 2048 by 2048, only shows its first frame, and one that is slow to read stops after a few, so that the app stays quick.

A .svg file has shapes and no dots, so load it in the size in which you draw it, times `window.scale`. Not every one is square: `noice.picture_size` says how wide and how high it wants to be, to keep its form. A file that would take many seconds to draw, as somebody can make on purpose, ends with a message. Changes of color work, and so do photos that are written into the file. Texts, filters, masks and dashed lines are left out. For icons beside a text, `noice.icon` is [shorter](WIDGETS.md#icons).

`load_picture` is fast for small pictures of large .jpg files too, because it reads them at a half, a quarter or an eighth of their size.

A picture that is drawn smaller than it is keeps its thin lines, because Noice makes copies at a half, a quarter and so on of its size when it needs them. Together they take a third of its memory. This is so for `load_picture`, paintings, previews and photos, but not for canvases and not in windows for shaders. Drawn larger, pictures keep their hard edges.

## Photos

`preview` loads a file while the program goes on, a few milliseconds in each frame, and draws it as large as fits into its place. It is true once the photo is there. For a file that can't be read, it draws a crossed frame and is true too. Only photos that can be seen are loaded, and those that nobody saw for the longest time are freed when all of them need more than 64 MB. So this can be a folder with thousands of photos, in a layout:

```
noice.start_list(ui)
for row in 0..(length(photos) + 3) // 4
  let at = noice.next_place(ui, 0.0, 100.0)
  for i in row * 4..min(row * 4 + 4, length(photos))
    if not noice.preview(window, ui, photos[i], at[0] + number(i - row * 4) * 140.0, at[1], 130.0, 100.0)
      noice.frame(ui, at[0] + number(i - row * 4) * 140.0, at[1], 130.0, 100.0, ui.edge, ui.panel)
noice.end_list(ui)
```

`noice.forget_previews(window)` frees them all, and also shows files that changed since. Call it before `restart_card`. Large PNG files still load in one piece.

While the size of a preview changes, for example because the person makes the window larger, it shows its last picture stretched until the new one is there.

A viewer needs all dots of a photo, for coming closer. `photo` loads them without stopping the program, which takes about half a second for a photo of 12 million dots. It is 0 until then, so a preview can stand in its place, and -1 when the file can't be read. Ask for the next photo too, and it is there when the person wants it:

```
let at = noice.next_place(ui, 0.0, 0.0)
let whole = noice.photo(window, ui, photos[app.page])
if whole > 0
  noice.picture(ui, whole, at[0], at[1], at[2], at[3])
else
  noice.preview(window, ui, photos[app.page], at[0], at[1], at[2], at[3])
if app.page + 1 < length(photos)
  noice.photo(window, ui, photos[app.page + 1])
```

This fills the whole place. `noice.picture_size` says how wide and how high the photo is, to keep its form. Call `photo` in every frame for each one that should stay. The others are freed. A photo of 12 million dots takes 48 MB, and 64 MB once it was drawn smaller than it is.

## Paintings

A painting is a picture whose dots the program sets itself, such as the image of a paint program. This makes one before the loop, with 64 by 64 dots. `noice.load_painting(window, "cat.png")` makes one from a file:

```
let art = noice.new_painting(window, 64, 64)
```

After the dots changed, call `noice.update_painting` once. The mouse can move several times between two frames, and `ui.trail` has all of these places as x, y, x, y and so on, so fast lines stay round:

```
if ui.down and length(ui.trail) > 0
  for i in 0..length(ui.trail) // 2
    noice.set_dot(art, int(ui.trail[i * 2]) - 20, int(ui.trail[i * 2 + 1]) - 20, noice.cream())
  noice.update_painting(window, art)
noice.picture(ui, art.picture, 20.0, 20.0, 64.0, 64.0)
if noice.dot_at(art, 0, 0) == noice.cream()
  noice.save_painting(art, "art.png") else problem
    print(problem.message)
```

When a brush changes a little of a large painting, `noice.update_part(window, art, left, top, w, h)` shows only that part. In a photo of 12 million dots, that is about 20 times as fast. `noice.fill_painting(art, noice.rgb(255, 255, 255))` gives all dots one color.

`set_dot` and `dot_at` are quick enough for a brush. For all dots of a photo, such as making it lighter, go through `art.dots` instead, which has 4 bytes for each: red, green, blue and alpha, from 0 to 255. The dot at `x` and `y` begins at byte `(y * art.w + x) * 4`, and `get_byte(art.dots, at)` gives its red. `cut` and `put` in [photo.na](https://github.com/kynthesis/Noice/blob/main/photo.na) keep a part of a picture for "Undo".

`noice.free_painting(window, art)` frees it. Pictures can have up to 67 million dots, such as 8192 by 8192, and larger ones are a mistake before they take any memory. For more, set `window.most_dots` before loading them, and set it lower in a program that shows files from strangers: 67 million dots take up to 1.2 GB while they are read. `save_painting` and `save_window` write a new file first, so the old one stays whole when something goes wrong. For lines and circles, a canvas is easier.

## Canvases

A canvas is a picture that the program draws itself. Use one for an effect, for a painting, or for something that takes long to draw and rarely changes. Make it once. This one keeps what is in it, because of the -1. A color there, such as `noice.night()`, fills it first:

```
let canvas = noice.new_canvas(window, 200, 100)
```

```
let brush = noice.Ui()
noice.begin(brush, noice.Input())
noice.circle(brush, input.x, input.y, 4.0, noice.cream())
noice.finish(brush)
noice.start_canvas(window, canvas, noice.View(), -1)
noice.draw_boxes(window, brush)
noice.finish_canvas(window)
noice.picture(ui, canvas.picture, 0.0, 0.0, 200.0, 100.0)
noice.save_canvas(window, canvas, "painting.png") else problem
  print(problem.message)
```

A canvas has to be filled before `draw_boxes` puts it on the window. `noice.free_canvas(window, canvas)` frees it.

## When the graphics card starts again

A new driver, for example, resets the graphics card while a program runs, and everything on it is gone. Letters and the pictures of `load_picture` come back by themselves. Canvases are empty after that, so a program that fills one only once has to do it again. `window.was_reset` is true for the one frame after it:

```
if window.was_reset
  noice.start_canvas(window, canvas, noice.View(), noice.night())
  noice.finish_canvas(window)
  noice.update_painting(window, art)
```
