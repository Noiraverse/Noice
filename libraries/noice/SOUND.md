# Sound

Sounds are .wav, .mp3 and .flac files, .ogg files with Vorbis in them, or numbers from -1 to 1 with 44,100 of them for each second. Many can play at once. Without a speaker, nothing is heard and nothing goes wrong. `load_sound` unpacks all of a file, which is right for short sounds. Load them before the loop:

```
let speaker = noice.open_speaker()
let ring = noice.load_sound("ring.ogg") else noice.Sound()
let waves: [number] = []
for i in 0..4410
  push(waves, sin(number(i) * 0.06))
let beep = noice.make_sound(waves)
let music = noice.repeat_sound(speaker, ring, 0.5)
```

And whenever something happens:

```
noice.play_sound(speaker, beep, 1.0)
noice.pause_sound(speaker, music, true)
noice.pause_sound(speaker, music, false)
noice.set_volume(speaker, music, 0.2)
noice.set_pitch(speaker, music, 1.5)
noice.set_loudness(speaker, app.volume)
if not noice.is_playing(speaker, music)
  music = noice.repeat_sound(speaker, ring, 0.5)
noice.stop_sound(speaker, music)
```

`noice.free_sound(speaker, beep)` frees one sound, and `noice.close_speaker(speaker)` ends them all.

On Linux, sound goes to PulseAudio or PipeWire, and without one of them there is no speaker. Noice mixes there while the program runs, up to 3 seconds ahead. So sounds go on while a program is busy for a moment, but not when it does something for longer than that without `next_frame`. A program without a window gets 10 seconds, and `is_playing` goes on with it.

On a Mac, Noice mixes ahead in the same way and gives the sound to macOS. After 10 seconds without a sound, it gives the speaker back, so that the Mac can go to sleep. The first sound after that starts a moment later.

## Music

For a song or anything else that is long, `play_music` takes the file itself. It starts at once, because the song is unpacked while it plays, and a song of 90 minutes needs about 30 MB of memory:

```
let song = noice.play_music(speaker, "song.ogg", 0.5) else 0
```

The number works with `pause_sound`, `set_volume`, `is_playing` and the others above, and `repeat_music` plays it again and again. `next_frame` unpacks up to a minute ahead, so the music goes on while a program is busy or somebody holds its window. The file is only read at the start, so nothing happens when somebody deletes it.

This bar shows where the song is, and a person can drag it. It works for short sounds, too:

```
let at = noice.sound_place(speaker, song)
let to = noice.slider(ui, "Place", at, 0.0, noice.sound_length(speaker, song))
if to != at
  noice.set_sound_place(speaker, song, to)
ui.soon = 100
```

`read_tags` reads the title and the length of a song without loading it, so a list of thousands of songs opens quickly. What a file doesn't say stays "" or 0:

```
let tags = noice.read_tags("song.ogg") else noice.Tags()
if tags.title == ""
  tags.title = "song.ogg"
noice.label(ui, f"{tags.title} by {tags.artist}, {int(tags.seconds)} seconds", 1.0)
```

These texts come from whoever made the file, so don't use them as the name of a file.

## Sound that comes in pieces

A film, a call or a radio station has no file to load. For these, open a stream and hand over what is there, each piece as 16-bit numbers. Pictures can follow the sound, because `frames_heard` says how far it is:

```
# A tenth of a second with two channels, from wherever the sound comes.
let piece = bytes(4800 * 4)
let stream = noice.open_stream(speaker, 48000, 2)
noice.feed_stream(speaker, stream, piece, 4800)
noice.hold_stream(speaker, stream, false)
let now = number(noice.frames_heard(stream)) / 48000.0
```

Keep some tenths of a second in it, which `frames_waiting` tells. When it runs empty, it is silent until the next piece. Without a speaker, `frames_heard` stays at 0, so a program that shows pictures needs the clock then.

An .mp3 file from the internet can go into a stream while it still comes. `frame_size` says where each of its frames ends, and `unpack_frame` gives the numbers for `feed_stream`.
