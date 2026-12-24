# Sound

Sounds are .wav files, .ogg files with Vorbis in them, or numbers from -1 to 1 with 44,100 of them for each second. Many can play at once. Without a speaker, nothing is heard and nothing goes wrong. An .ogg file is unpacked when it is loaded, and 3 minutes of music take about half a second, so load it before the loop:

```
let speaker = noice.open_speaker()
let song = noice.load_sound("song.ogg") else noice.Sound()
let waves: [number] = []
for i in 0..4410
  push(waves, sin(number(i) * 0.06))
let beep = noice.make_sound(waves)
let music = noice.repeat_sound(speaker, song, 0.5)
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
  music = noice.repeat_sound(speaker, song, 0.5)
noice.stop_sound(speaker, music)
```

`noice.free_sound(speaker, beep)` frees one sound, and `noice.close_speaker(speaker)` ends them all.
