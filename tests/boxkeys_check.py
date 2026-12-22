"""The box's keys, as real keystrokes, through BA Remapper to GSPro.

Test PC only.  GSPro's stand-in (tests/multiscreen/gspro-standin.ahk) shows
Bruce's screenshot of GSPro's SCOUT bar; a copy of the program (any version's
BARemapper.ahk) runs as on a bay, with its own hotkeys and timers; this
script is the box: it presses keys and compares what GSPro got, and when.

  python tests/boxkeys_check.py --ahk <AutoHotkeyU64.exe>
      [--source <BARemapper.ahk>] [--name <label>] [--no-if] [--trace N]
"""
import argparse
import ctypes
import shutil
import statistics
import subprocess
import sys
import tempfile
import threading
import time
from ctypes import wintypes
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests"))
from multiscreen_check import isolate  # noqa: E402

user32 = ctypes.WinDLL("user32", use_last_error=True)
kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)


class KEYBDINPUT(ctypes.Structure):
    _fields_ = [("wVk", wintypes.WORD), ("wScan", wintypes.WORD), ("dwFlags", wintypes.DWORD),
                ("time", wintypes.DWORD), ("dwExtraInfo", ctypes.c_size_t)]


class _U(ctypes.Union):
    _fields_ = [("ki", KEYBDINPUT), ("pad", ctypes.c_ubyte * 32)]


class INPUT(ctypes.Structure):
    _fields_ = [("type", wintypes.DWORD), ("u", _U)]


VK = {"Left": 0x25, "Up": 0x26, "Right": 0x27, "Down": 0x28, "Pause": 0x13, "Win": 0x5B}
freq = ctypes.c_int64()
kernel32.QueryPerformanceFrequency(ctypes.byref(freq))


def now():
    c = ctypes.c_int64()
    kernel32.QueryPerformanceCounter(ctypes.byref(c))
    return c.value * 1000 / freq.value


def vk(k):
    return VK.get(k) or ord(k.upper())


def events(*evs):
    """evs: (key, up).  One SendInput call: they come in one instant."""
    arr = (INPUT * len(evs))()
    for i, (k, up) in enumerate(evs):
        v = vk(k)
        arr[i].type = 1
        arr[i].u.ki = KEYBDINPUT(v, user32.MapVirtualKeyW(v, 0), (2 if up else 0) | (1 if k in VK and k != "Pause" else 0), 0, 0)
    user32.SendInput(len(evs), arr, ctypes.sizeof(INPUT))


def bg(*evs):
    """As a box: nobody waits until Windows has dealt with the key."""
    threading.Thread(target=events, args=evs, daemon=True).start()


def tap(k, hold=0.07):
    t = now()
    bg((k, False))
    time.sleep(hold)
    bg((k, True))
    return t


def hold(k, secs, first=0.5, every=0.033):
    """A held key as Windows repeats it."""
    t0 = time.perf_counter()
    bg((k, False))
    nxt = t0 + first
    while time.perf_counter() - t0 < secs:
        if time.perf_counter() >= nxt:
            bg((k, False))
            nxt += every
        time.sleep(0.002)
    bg((k, True))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ahk", type=Path, required=True)
    ap.add_argument("--source", type=Path, default=ROOT / "BARemapper.ahk")
    ap.add_argument("--name", default="this branch")
    ap.add_argument("--no-if", action="store_true", help="the box hotkeys without #If (a try-out)")
    ap.add_argument("--trace", type=int, default=0)
    a = ap.parse_args()
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")
    say = lambda t: print(f"[{a.name}] {t}", flush=True)
    src = isolate(a.source.read_text(encoding="utf-8-sig"))
    if a.no_if:
        assert src.count("\n#If (RemapActive)\n") == 1
        src = src.replace("\n#If (RemapActive)\n", "\n#If\n")
    with tempfile.TemporaryDirectory(prefix="BA-Remapper-box-", ignore_cleanup_errors=True) as d:
        work = Path(d)
        shutil.copytree(ROOT / "assets", work / "assets")
        script = work / "box-test.ahk"
        script.write_text(src + "\n" + (ROOT / "tests/boxkeys/boxkeys.ahk").read_text(encoding="utf-8-sig"), encoding="utf-8-sig")
        standin = subprocess.Popen([str(a.ahk), str(ROOT / "tests/multiscreen/gspro-standin.ahk"), str(work), "main"])
        app = None
        try:
            t0 = time.time()
            while not (work / "rect.txt").exists() and time.time() - t0 < 20:
                time.sleep(0.2)
            time.sleep(1)
            app = subprocess.Popen([str(a.ahk), "/ErrorStdOut", str(script), str(work)])
            fix = ROOT / "tests/fixtures/gspro"

            def state():
                for _ in range(20):
                    try:
                        s = (work / "state.txt").read_text().split(",")
                        if len(s) == 4:
                            return [int(x) for x in s]
                    except (OSError, ValueError):
                        pass
                    time.sleep(0.02)
                return [-1] * 4

            def got(t):
                """What GSPro got since t: [(kind, value, ms)]."""
                out = []
                f = work / "times.txt"
                for ln in (f.read_text().splitlines() if f.exists() else []):
                    k, v, ms = ln.split(",")
                    if float(ms) >= t:
                        out.append((k, int(v), float(ms) - t))
                return out

            def text(evs, most=14):
                return " ".join(f"{k}{v}@{ms:.0f}" for k, v, ms in evs[:most]) + (" ..." if len(evs) > most else "")

            def picture(name, idx, want, secs=20):
                (work / "picture.txt").write_text(str(fix / name))
                t = time.time()
                while time.time() - t < secs and state()[idx] != want:
                    time.sleep(0.1)
                return state()

            time.sleep(4)
            say(f"SCOUT bar shown; the program: [SCOUT, relief list, sheet, GSPro in front] = {picture('scout-fairway.jpg', 0, 1)}")
            time.sleep(1.5)

            JOBS = [("Putt = GO TO PIN", "u", 87), ("Club Up = ZOOM IN", "i", "w"), ("Club Down = ZOOM OUT", "k", "w"),
                    ("Tee Left = TURN LEFT", "c", 81), ("Tee Right = TURN RIGHT", "v", 69), ("Aim Left", "Left", 37), ("Aim Right", "Right", 39)]

            def score(label, k, want, times, evs_of):
                right = own = nothing = 0
                late, holds = [], []
                for t, evs in evs_of:
                    ok = [e for e in evs if (e[0] == "w" if want == "w" else e[0] == "d" and e[1] == want)]
                    raw = [e for e in evs if e[0] == "d" and e[1] == vk(k)] if want != vk(k) else []
                    if ok:
                        right += 1
                        late.append(ok[0][2])
                        up = [e[2] for e in evs if e[0] == "u" and e[1] == want and e[2] >= ok[0][2]]
                        if up:
                            holds.append(up[0] - ok[0][2])
                    if raw:
                        own += 1
                    if not ok and not raw:
                        nothing += 1
                say(f"{label}: {len(evs_of)} presses -> right {right}, the button's plain key {own}, nothing {nothing}"
                    + (f"; reached GSPro after {statistics.median(late):.0f} ms (worst {max(late):.0f})" if late else "")
                    + (f"; key held {statistics.median(holds):.0f} ms" if holds else ""))

            say("--- normal taps: 70 ms, one every 0.45 s")
            for label, k, want in JOBS:
                r = []
                for _ in range(10):
                    t = tap(k)
                    time.sleep(0.38)
                    r.append((t, got(t)))
                score(label, k, want, None, r)
            say(f"state {state()}")

            say("--- quick taps: 50 ms, eight a second, 24 of them")
            for label, k, want in JOBS[1:4]:
                t = now()
                for _ in range(24):
                    tap(k, 0.05)
                    time.sleep(0.075)
                time.sleep(1.2)
                e = got(t)
                n = len([x for x in e if (x[0] == "w" if want == "w" else x[0] == "d" and x[1] == want)])
                raw = len([x for x in e if x[0] == "d" and x[1] == vk(k)])
                last = max([x[2] for x in e], default=0)
                say(f"{label}: 24 quick taps -> GSPro got {n} right, {raw} plain; the last one {last - 24 * 125 + 75:.0f} ms after the last tap")
            say(f"state {state()}")

            say("--- held for 1.5 s, as Windows repeats a held key")
            for label, k, want in JOBS[1:]:
                t = now()
                hold(k, 1.5)
                time.sleep(0.8)
                e = got(t)
                if want == "w":
                    say(f"{label}: held -> {len([x for x in e if x[0] == 'w'])} wheel step(s)")
                else:
                    down, total, n = None, 0, 0
                    for x in e:
                        if x[0] == "d" and x[1] == want and down is None:
                            down, n = x[2], n + 1
                        elif x[0] == "u" and x[1] == want and down is not None:
                            total, down = total + x[2] - down, None
                    say(f"{label}: held -> GSPro saw the key down {total:.0f} ms of 1500, in {n} press(es)")
            say(f"state {state()}")

            say("--- presses in ONE instant (down and up together), one every 0.7 s")
            alive = True
            for rnd in range(1, 5):
                r = []
                for _ in range(8):
                    t = now()
                    bg(("u", False), ("u", True))
                    time.sleep(0.7)
                    r.append((t, got(t)))
                score(f"instant Putt, round {rnd}", "u", 87, None, r)
                say(f"   the last one: {text(r[-1][1])}")
                r2 = []
                for _ in range(3):
                    t = tap("c")
                    time.sleep(0.5)
                    r2.append((t, got(t)))
                score(f"   then normal Tee Left taps (does the program still get the box's keys?)", "c", 81, None, r2)
                say(f"   {text(r2[-1][1])}; state {state()}")

            say("--- two keys in one instant (Putt + Pause), eight times")
            r = []
            for _ in range(8):
                t = now()
                bg(("u", False), ("u", True), ("Pause", False), ("Pause", True))
                time.sleep(0.8)
                r.append((t, got(t)))
            score("instant Putt + Pause", "u", 87, None, r)
            say(f"   the last one: {text(r[-1][1])}")
            r2 = []
            for _ in range(4):
                t = tap("u")
                time.sleep(0.5)
                r2.append((t, got(t)))
            score("   then normal Putt taps", "u", 87, None, r2)
            say(f"   {text(r2[-1][1])}; state {state()}")
        finally:
            (work / "quit.txt").write_text("1")
            (work / "quit-app.txt").write_text("1")
            for p in (app, standin):
                if p:
                    try:
                        p.wait(6)
                    except subprocess.TimeoutExpired:
                        p.kill()
        trace = work / "data" / "ocr_trace.txt"
        if a.trace and trace.exists():
            for line in trace.read_text(encoding="utf-8", errors="replace").splitlines()[-a.trace:]:
                say("trace: " + line[:260])
    return 0


if __name__ == "__main__":
    sys.exit(main())
