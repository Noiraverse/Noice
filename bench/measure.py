"""Noice next to raylib, Dear ImGui and Qt on this PC.

    python measure.py [ROUNDS] [SECONDS] [WORDS...]

It needs Windows 10 or 11 and Python 3, installs nothing, changes no setting, and writes only into the folder `results` beside itself. Every
window opens on a desktop of its own that nobody sees, so the PC can be used, but anything else that works at the same time makes the times worse.

WORDS choose what is measured: names of programs such as `noice` and `imgui-dx11`, names of scenes such as `boxes`, `apps` for the small app
alone, and `scenes` for the scenes alone.
"""
import collections, csv, ctypes, os, platform, random, re, statistics, struct, subprocess, sys, time, zlib
from ctypes import wintypes

here = os.path.dirname(os.path.abspath(__file__))
out_dir = os.path.join(here, "results")
kernel, user = ctypes.WinDLL("kernel32", use_last_error=True), ctypes.WinDLL("user32", use_last_error=True)

rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 5
seconds = sys.argv[2] if len(sys.argv) > 2 else "0.5"
words = sys.argv[3:]
widgets = ["list", "table", "text", "type", "buttons", "few", "still", "form", "board"]
scenes = [("pictures", 10000), ("pictures", 100000), ("boxes", 10000), ("boxes", 100000), ("round", 2000), ("round", 20000), ("circles", 2000),
          ("circles", 20000), ("lines", 10000), ("letters", 10000), ("letters", 100000), ("mixed", 3000), ("boxtext", 2000), ("chart", 10000),
          ("list", 10000), ("table", 10000), ("table", 1000000), ("text", 10000), ("type", 10000), ("buttons", 300), ("few", 300), ("still", 300),
          ("form", 24), ("board", 1000)]
# name: program, environment, scenes that it can't do, the most things that it is tried with
programs = {
    "noice": ("noice.exe", {}, [], 10**9),
    "noice-card": ("noice.exe", {"NOICE_DIRECT": "vulkan"}, [], 10**9),
    "noice-processor": ("noice.exe", {"NOICE_DIRECT": "processor"}, [], 20000),
    "raylib": ("raylib.exe", {}, widgets, 10**9),
    "imgui-dx11": ("imgui.exe", {"IMGUI_WITH": "dx11"}, ["board"], 10**9),
    "imgui-gl": ("imgui.exe", {"IMGUI_WITH": "gl"}, ["board"], 10**9),
    "imgui-vk": ("imgui.exe", {"IMGUI_WITH": "vk"}, ["board"], 10**9),
    "qt": ("qt/qt.exe", {}, [], 20000),
    "qt-gl": ("qt/qt.exe", {"VERSUS_GL": "1"}, ["list", "table", "text", "type", "buttons", "few", "still", "form"], 20000),
}
apps = {
    "win32": ("app-win32.exe", {}),
    "noice": ("app-noice.exe", {}),
    "raylib": ("app-raylib.exe", {}),
    "imgui-dx11": ("app-imgui.exe", {"IMGUI_WITH": "dx11"}),
    "imgui-gl": ("app-imgui.exe", {"IMGUI_WITH": "gl"}),
    "imgui-vk": ("app-imgui.exe", {"IMGUI_WITH": "vk"}),
    "imgui-dx11-busy": ("app-imgui.exe", {"IMGUI_WITH": "dx11", "APP_BUSY": "1"}),
    "qt": ("qt/app-qt.exe", {}),
}
names = {s for s, _ in scenes}
wrong = [w for w in words if w not in programs and w not in apps and w not in names and w not in ("apps", "scenes")]
if wrong:
    sys.exit("unknown: " + ", ".join(wrong))
only = [w for w in words if w in programs or w in apps]
if only:
    programs = {n: p for n, p in programs.items() if n in only}
    apps = {n: p for n, p in apps.items() if n in only}
if any(w in names for w in words):
    scenes = [s for s in scenes if s[0] in words]
    apps = {}
if "apps" in words:
    scenes = []
if "scenes" in words:
    apps = {}


def on_own_desktop():
    """Starts this program again on a desktop that nobody sees. All that it starts from there opens there too."""
    class Start(ctypes.Structure):
        _fields_ = [("cb", wintypes.DWORD), ("a", wintypes.LPWSTR), ("desktop", wintypes.LPWSTR), ("title", wintypes.LPWSTR)] + [
            (n, wintypes.DWORD) for n in ("x", "y", "w", "h", "cw", "ch", "fill", "flags")] + [("show", wintypes.WORD), ("size", wintypes.WORD),
            ("more", ctypes.c_void_p), ("inn", wintypes.HANDLE), ("out", wintypes.HANDLE), ("err", wintypes.HANDLE)]

    class Process(ctypes.Structure):
        _fields_ = [("process", wintypes.HANDLE), ("thread", wintypes.HANDLE), ("a", wintypes.DWORD), ("b", wintypes.DWORD)]
    user.CreateDesktopW.argtypes = [wintypes.LPCWSTR, ctypes.c_void_p, ctypes.c_void_p, wintypes.DWORD, wintypes.DWORD, ctypes.c_void_p]
    user.CreateDesktopW.restype = wintypes.HANDLE
    if not user.CreateDesktopW("noice-bench", None, None, 0, 0x10000000, None):
        sys.exit("Windows gives no desktop for the windows")
    kernel.GetStdHandle.restype = wintypes.HANDLE
    start, made = Start(), Process()
    start.cb, start.desktop, start.flags = ctypes.sizeof(start), "winsta0\\noice-bench", 0x100
    start.inn, start.out, start.err = [kernel.GetStdHandle(n) for n in (-10 & 0xFFFFFFFF, -11 & 0xFFFFFFFF, -12 & 0xFFFFFFFF)]
    for h in (start.out, start.err):
        kernel.SetHandleInformation(wintypes.HANDLE(h), 1, 1)
    os.environ["NOICE_BENCH_DESKTOP"] = "1"
    line = ctypes.create_unicode_buffer(subprocess.list2cmdline([sys.executable, os.path.abspath(__file__)] + sys.argv[1:]))
    if not kernel.CreateProcessW(None, line, None, None, True, 0, None, None, ctypes.byref(start), ctypes.byref(made)):
        sys.exit(f"can't start again on the other desktop: {ctypes.get_last_error()}")
    kernel.WaitForSingleObject(wintypes.HANDLE(made.process), 0xFFFFFFFF)
    code = wintypes.DWORD()
    kernel.GetExitCodeProcess(wintypes.HANDLE(made.process), ctypes.byref(code))
    sys.exit(code.value)


class Memory(ctypes.Structure):
    _fields_ = [("cb", wintypes.DWORD), ("faults", wintypes.DWORD)] + [(n, ctypes.c_size_t) for n in (
        "peak", "now", "a", "b", "c", "d", "page", "peak_page", "private", "own", "shared")]


def memory_of(p):
    """What the process has: its own part of the memory in use, as in the Task Manager, and all it asked for, in MB."""
    m = Memory()
    m.cb = ctypes.sizeof(m)
    if not kernel.K32GetProcessMemoryInfo(wintypes.HANDLE(int(p._handle)), ctypes.byref(m), m.cb):
        # Before Windows 11, the last two aren't there.
        m.cb = 80
        kernel.K32GetProcessMemoryInfo(wintypes.HANDLE(int(p._handle)), ctypes.byref(m), m.cb)
    return m.own / 1e6, m.private / 1e6, m.peak / 1e6


def busy_ms(p):
    t = [ctypes.c_uint64() for _ in range(4)]
    kernel.GetProcessTimes(wintypes.HANDLE(int(p._handle)), *[ctypes.byref(x) for x in t])
    return (t[2].value + t[3].value) / 1e4


def cycles(p):
    """The steps of the processor that the process used. It counts what is too short for its time."""
    n = ctypes.c_uint64()
    kernel.QueryProcessCycleTime(wintypes.HANDLE(int(p._handle)), ctypes.byref(n))
    return n.value


def start(program, env, also=()):
    e = {k: v for k, v in os.environ.items() if not k.startswith(("NOICE_DIRECT", "VERSUS_", "IMGUI_", "APP_"))}
    e.update({"NOICE_QUIET": "1", "QT_ENABLE_HIGHDPI_SCALING": "0"} if also else {"NOICE_QUIET": "1"})
    e.update(env)
    return subprocess.Popen([os.path.join(here, *program.split("/")), *also], cwd=here, env=e, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            creationflags=0x08000000)


def run_scene(name, scene, count, more={}):
    program, env, _, _ = programs[name]
    p = start(program, {**env, **more}, (scene, str(count), "1280", "720", seconds))
    try:
        said = p.communicate(timeout=60)[0].decode(errors="replace")
    except subprocess.TimeoutExpired:
        p.kill()
        p.communicate()
        return None, "stopped after 60 seconds"
    line = re.search(rf"[\w-]+,{scene},{count},[^\r\n]*", said)
    if not line or "NOT PAINTED" in said:
        return None, " ".join(said.split())[-300:] or f"ended with {p.returncode}"
    c = line[0].split(",")
    if c[6] != "1280x720":
        return None, f"drew {c[6]} dots and not 1280x720"
    # The average is what counts: a driver that takes several frames at once and then waits has a median that is far too good.
    return (float(re.search(r",average ([\d.]+)", line[0])[1]), float(c[4]), int(c[5]), memory_of(p)[2], c[7], float(c[3])), line[0]


each_window = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)


def window_of(p):
    found = []

    def look(h, _):
        owner = wintypes.DWORD()
        user.GetWindowThreadProcessId(wintypes.HWND(h), ctypes.byref(owner))
        if owner.value == p.pid and user.IsWindowVisible(wintypes.HWND(h)):
            r = wintypes.RECT()
            user.GetClientRect(wintypes.HWND(h), ctypes.byref(r))
            found.append((r.right * r.bottom, h))
        return True
    user.EnumWindows(each_window(look), 0)
    return max(found)[1] if found and max(found)[0] > 10000 else None


user.PostMessageW.argtypes = [wintypes.HWND, wintypes.UINT, ctypes.c_size_t, ctypes.c_ssize_t]
user.FindWindowExW.argtypes = [wintypes.HWND, wintypes.HWND, wintypes.LPCWSTR, wintypes.LPCWSTR]
user.FindWindowExW.restype = wintypes.HWND


def run_app(name, letters=30):
    """Starts the small app, leaves it alone for 5 seconds, types some letters, and closes it."""
    p = start(*apps[name])
    end = time.time() + 20
    h = None
    while time.time() < end and p.poll() is None and not h:
        time.sleep(0.02)
        h = window_of(p)
    if not h:
        p.kill()
        return None, "no window. " + " ".join(p.communicate()[0].decode(errors="replace").split())[-200:]
    time.sleep(2)
    own, private, _ = memory_of(p)
    before, steps, since = busy_ms(p), cycles(p), time.perf_counter()
    time.sleep(5)
    spent = time.perf_counter() - since
    idle, idle_steps = (busy_ms(p) - before) / spent / 10, (cycles(p) - steps) / spent / 1e6
    box = user.FindWindowExW(h, None, "EDIT", None) or h
    pressed = []
    for _ in range(letters):
        # At any moment, so that the pace of the screen doesn't hide or add a delay.
        time.sleep(0.05 + random.random() * 0.06)
        pressed.append(time.perf_counter() * 1000)
        user.PostMessageW(box, 0x100, 0x41, 0x1E0001)
        user.PostMessageW(box, 0x101, 0x41, 0xC01E0001 - (1 << 32))
    time.sleep(0.3)
    user.PostMessageW(h, 0x10, 0, 0)
    try:
        said = p.communicate(timeout=10)[0].decode(errors="replace")
    except subprocess.TimeoutExpired:
        p.kill()
        return None, "doesn't close"
    first, typed = re.search(r"first ([\d.]+)", said), re.search(r"typed([ \d.]*)", said)
    if not first or not typed:
        return None, " ".join(said.split())[-200:]
    times = [float(t) for t in typed[1].split()]
    delays = [t - q for t, q in zip(times, pressed)] if len(times) == len(pressed) else []
    if any(d < 0 or d > 1000 for d in delays):
        delays = []
    return {"start ms": float(first[1]), "memory MB": own, "asked for MB": private, "idle %": idle, "idle Mcycles/s": idle_steps,
            "typing ms": statistics.median(delays) if delays else None, "typing 95% ms": sorted(delays)[int(len(delays) * 0.95)] if delays else None}, (
            "" if delays else f"{len(times)} of {len(pressed)} letters")


def size_of(name):
    """Everything that has to be next to the app, in MB. What Windows brings along doesn't count."""
    program = os.path.join(here, *apps[name][0].split("/"))
    if name != "qt":
        return os.path.getsize(program) / 1e6
    skip = ("qt.exe", "Qt6OpenGL.dll", "Qt6OpenGLWidgets.dll")
    return sum(os.path.getsize(os.path.join(d, f)) for d, _, files in os.walk(os.path.dirname(program)) for f in files if f not in skip) / 1e6


def read_png_or_bmp(file):
    """Width, height and the dots as red, green, blue. The file comes from one of the programs."""
    with open(file, "rb") as f:
        d = f.read()
    if d[:2] == b"BM":
        w, h = struct.unpack_from("<ii", d, 18)
        rows = [d[54 + y * w * 4:54 + (y + 1) * w * 4] for y in range(abs(h))]
        return w, abs(h), [bytes(x for i in range(0, w * 4, 4) for x in (r[i + 2], r[i + 1], r[i])) for r in rows]
    at, body = 8, b""
    while at < len(d):
        n, what = struct.unpack_from(">I4s", d, at)
        if what == b"IHDR":
            w, h, _, color = struct.unpack_from(">IIBB", d, at + 8)
        if what == b"IDAT":
            body += d[at + 8:at + 8 + n]
        at += n + 12
    each = 4 if color == 6 else 3
    data, rows, last = zlib.decompress(body), [], bytearray(w * each)
    for y in range(h):
        how, row = data[y * (w * each + 1)], bytearray(data[y * (w * each + 1) + 1:(y + 1) * (w * each + 1)])
        for i in range(len(row)):
            a, b, c = row[i - each] if i >= each else 0, last[i], last[i - each] if i >= each else 0
            if how == 4:
                q = a + b - c
                a = min((abs(q - a), 0, a), (abs(q - b), 1, b), (abs(q - c), 2, c))[2]
            row[i] = (row[i] + (0, a, b, (a + b) // 2, a)[how]) & 255
        rows.append(bytes(x for i in range(0, w * each, each) for x in row[i:i + 3]))
        last = row
    return w, h, rows


def look_at(name):
    """Whether the program draws at all: its own 40th picture has the right size, the right background and enough colors."""
    file = os.path.join(out_dir, f"look-{name}.{'png' if name.startswith('noice') else 'bmp'}")
    if os.path.exists(file):
        os.remove(file)
    scene = "mixed"
    got, said = run_scene(name, scene, 300, {"VERSUS_LOOK": file})
    if not os.path.exists(file):
        return f"{name}: FAILED, no picture. {said}"
    w, h, rows = read_png_or_bmp(file)
    if w == 0 or h == 0:
        return f"{name}: FAILED, an empty picture. {said}"
    colors = collections.Counter(bytes(r[i:i + 3]) for r in rows[::3] for i in range(0, w * 3, 3))
    back, often = colors.most_common(1)[0]
    fault = "" if (w, h) == (1280, 720) and len(colors) > 20 and often < 0.97 * w * h / 3 and max(abs(a - b) for a, b in zip(back, (30, 30, 40))) < 4 else " FAILED"
    return f"{name}: {w}x{h}, {len(colors)} colors, background {tuple(back)}, drawn by {got[4] if got else '?'}.{fault}"


def machine():
    ask = ["powershell", "-NoProfile", "-Command", "(Get-CimInstance Win32_Processor).Name; Get-CimInstance Win32_VideoController | "
           "ForEach-Object { $_.Name + ', driver ' + $_.DriverVersion + ', ' + $_.CurrentRefreshRate + ' Hz' }; "
           "'other work: ' + (Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter \"Name='_Total'\").PercentProcessorTime + '% of the processor'"]
    said = subprocess.run(ask, capture_output=True, text=True, creationflags=0x08000000).stdout.strip()
    return f"{time.strftime('%Y-%m-%d %H:%M')}\n{platform.platform()}\n{said}"


def middle(values):
    there = [v for v in values if v is not None]
    return statistics.median(there) if there else None


def show(v):
    return "-" if v is None else f"{v:.3f}" if v < 10 else f"{v:.1f}"


def table(title, columns, lines):
    print(f"\n{title:24}" + "".join(f"{c:>17}" for c in columns))
    for line in lines:
        print(f"{line[0]:24}" + "".join(f"{show(v):>17}" for v in line[1:]), flush=True)


def main():
    os.makedirs(out_dir, exist_ok=True)
    user.SetProcessDpiAwarenessContext(ctypes.c_void_p(-4))
    began = time.time()
    info = [machine()]
    if scenes:
        info += [look_at(name) for name in programs]
    print("\n".join(info), flush=True)
    with open(os.path.join(out_dir, "machine.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(info) + "\n")
    failed = {line.split(":")[0] for line in info if " FAILED" in line}

    if apps:
        found = collections.defaultdict(list)
        with open(os.path.join(out_dir, "app-runs.csv"), "w", newline="", encoding="utf-8") as f:
            log = csv.writer(f)
            # The first round only brings the files into the memory, and doesn't count.
            for r in range(rounds + 1):
                for name in (list(apps) if r % 2 else list(apps)[::-1]):
                    got, said = run_app(name)
                    log.writerow([r, name, got, said])
                    f.flush()
                    if said:
                        print(f"{name}: {said}", flush=True)
                    if got and r > 0:
                        found[name].append(got)
        kinds = ["start ms", "memory MB", "asked for MB", "idle %", "idle Mcycles/s", "typing ms", "typing 95% ms"]
        lines = [["size MB"] + [size_of(n) for n in apps]] + [[k] + [middle([g[k] for g in found[n]]) for n in apps] for k in kinds]
        table("small app", list(apps), lines)
        with open(os.path.join(out_dir, "apps.csv"), "w", newline="", encoding="utf-8") as f:
            csv.writer(f).writerows([["", *apps]] + lines)

    if scenes:
        found, problems = collections.defaultdict(list), {}
        with open(os.path.join(out_dir, "runs.csv"), "w", newline="", encoding="utf-8") as f:
            log = csv.writer(f)
            log.writerow("round scene count program ms p99 frames peak_mb drawn_by median said".split())
            for r in range(rounds):
                order = list(programs) if r % 2 == 0 else list(programs)[::-1]
                for scene, count in scenes:
                    for name in order:
                        _, _, cannot, most = programs[name]
                        if scene in cannot or count > most and scene != "table" or (scene, count, name) in problems:
                            continue
                        got, said = run_scene(name, scene, count)
                        log.writerow([r, scene, count, name, *(got or [""] * 6), said])
                        f.flush()
                        if got:
                            found[scene, count, name].append(got)
                        else:
                            problems[scene, count, name] = said
                            print(f"{name} {scene} {count}: {said}", flush=True)
                print(f"round {r + 1} of {rounds} done after {(time.time() - began) / 60:.1f} minutes", flush=True)
        lines = [[f"{s} {c}"] + [middle([g[0] for g in found.get((s, c, n), [])]) if n not in failed else None for n in programs] for s, c in scenes]
        table("ms for a frame", list(programs), lines)
        with open(os.path.join(out_dir, "scenes.csv"), "w", newline="", encoding="utf-8") as f:
            out = csv.writer(f)
            out.writerow("scene count program ms lowest highest median p99 peak_mb drawn_by runs".split())
            for (s, c, n), v in sorted(found.items(), key=lambda x: (scenes.index(x[0][:2]), list(programs).index(x[0][2]))):
                ms = [x[0] for x in v]
                out.writerow([s, c, n, middle(ms), min(ms), max(ms), middle([x[5] for x in v]), middle([x[1] for x in v]), middle([x[3] for x in v]), v[0][4], len(v)])
    print(f"\ndone after {(time.time() - began) / 60:.1f} minutes")


if "NOICE_BENCH_DESKTOP" not in os.environ:
    on_own_desktop()
main()
