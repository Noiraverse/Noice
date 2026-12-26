# A mouse and a keyboard for tests on Linux. It needs a desktop that takes both from programs, such as sway, and `xkbcli` for the
# layout of the keyboard:
#   python3 tools/hand.py de "move 100 50" "click" "down 42" "key 35" "up 42" "wheel 1" "wait 0.2"
# The places are in points of a screen with SCREEN=1000x700, and the keys have the numbers of Linux.
import array, os, socket, struct, subprocess, sys, tempfile, time

width, height = (int(n) for n in os.environ.get("SCREEN", "1000x700").split("x"))
desk = socket.socket(socket.AF_UNIX)
desk.connect(os.path.join(os.environ["XDG_RUNTIME_DIR"], os.environ["WAYLAND_DISPLAY"]))


def ints(*all):
    return struct.pack(f"<{len(all)}I", *(n & 0xFFFFFFFF for n in all))


def word(what):
    all = what.encode() + b"\0"
    return ints(len(all)) + all + b"\0" * (-len(all) % 4)


def ask(thing, what, more=b"", file=None):
    message = ints(thing, (8 + len(more)) << 16 | what) + more
    if file is None:
        desk.sendall(message)
    else:
        desk.sendmsg([message], [(socket.SOL_SOCKET, socket.SCM_RIGHTS, array.array("i", [file]))])


def parts_of_desktop():
    # 2 becomes the list, and 3 the answer that comes after it.
    ask(1, 1, ints(2))
    ask(1, 0, ints(3))
    out, heard = {}, b""
    while True:
        heard += desk.recv(65536)
        while len(heard) >= 8 and len(heard) >= struct.unpack("<I", heard[4:8])[0] >> 16:
            thing, size = struct.unpack("<II", heard[:8])
            body, heard = heard[8:size >> 16], heard[size >> 16:]
            if thing == 3:
                return out
            if thing == 2 and size & 65535 == 0:
                name, count = struct.unpack("<II", body[:8])
                out[body[8:7 + count].decode()] = name


parts = parts_of_desktop()
for thing, kind in ((4, "wl_seat"), (5, "zwlr_virtual_pointer_manager_v1"), (6, "zwp_virtual_keyboard_manager_v1")):
    ask(2, 0, ints(parts[kind]) + word(kind) + ints(1, thing))
mouse, keys = 7, 8
ask(5, 0, ints(4, mouse))
ask(6, 0, ints(4, keys))
layout = subprocess.check_output(["xkbcli", "compile-keymap", "--layout", sys.argv[1]]) + b"\0"
with tempfile.TemporaryFile() as file:
    file.write(layout)
    file.flush()
    ask(keys, 0, ints(1, len(layout)), file.fileno())

begun = time.time()
held = 0
# Shift, Ctrl, Alt, the right Alt key and the Windows key.
holds = {42: 1, 54: 1, 29: 4, 97: 4, 56: 8, 100: 128, 125: 64}


def now():
    return int((time.time() - begun) * 1000)


def press(key, down):
    global held
    ask(keys, 1, ints(now(), key, down))
    if key in holds:
        held = held | holds[key] if down else held & ~holds[key]
        ask(keys, 2, ints(held, 0, 0, 0))


time.sleep(0.2)
for step in sys.argv[2:]:
    what, *more = step.split()
    if what == "move":
        ask(mouse, 1, ints(now(), int(float(more[0]) * 10), int(float(more[1]) * 10), width * 10, height * 10))
        ask(mouse, 4)
    elif what == "click":
        for down in (1, 0):
            ask(mouse, 2, ints(now(), 272, down))
            ask(mouse, 4)
            time.sleep(0.03)
    elif what in ("hold", "release"):
        ask(mouse, 2, ints(now(), 272, int(what == "hold")))
        ask(mouse, 4)
    elif what == "wheel":
        ask(mouse, 7, ints(now(), 0, int(more[0]) * 15 * 256, int(more[0])))
        ask(mouse, 4)
    elif what == "caps":
        ask(keys, 2, ints(held, 0, 2 if more[0] == "on" else 0, 0))
    elif what in ("key", "down", "up"):
        if what != "up":
            press(int(more[0]), 1)
        if what != "down":
            press(int(more[0]), 0)
    elif what == "wait":
        time.sleep(float(more[0]))
    else:
        sys.exit(f"nobody knows {step}")
    time.sleep(0.03)
time.sleep(0.2)
