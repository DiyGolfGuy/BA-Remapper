"""The box's keys, as real keystrokes, through BA Remapper to GSPro.

Test PC only.  GSPro's stand-in (tests/multiscreen/gspro-standin.ahk) shows
Bruce's screenshot of GSPro's SCOUT bar; a copy of the program (any version's
BARemapper.ahk) runs as on a bay, with its own hotkeys and timers; this
script is the box: it presses keys and compares what GSPro got, and when.

  python tests/boxkeys_check.py --ahk <AutoHotkeyU64.exe>
      [--source <BARemapper.ahk>] [--name <label>] [--gspro main|other]
      [--must-fail] [--trace N]

Why real keystrokes (2026-12-22): the other tests call HandleBoxKeyDown and
then HandleBoxKeyUp, one after the other.  On a bay the button comes up
WHILE the press is being worked on - and from v5.3.0 to v5.4.2 the program
then lost every second tap of a screen job.  No test saw it.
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
    ap.add_argument("--gspro", default="main", choices=["main", "other"])
    ap.add_argument("--must-fail", action="store_true",
                    help="an older build with the lost taps: the run is good when the checks catch it")
    ap.add_argument("--no-autopick", action="store_true", help="Scramble Auto-Pick off (its watcher reads GSPro every 2 s)")
    ap.add_argument("--trace", type=int, default=0)
    a = ap.parse_args()
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")
    fails = []

    def say(t):
        print(f"[{a.name}] {t}", flush=True)

    def check(ok, t):
        say(("PASS " if ok else "FAIL ") + t)
        if not ok:
            fails.append(t)

    src = isolate(a.source.read_text(encoding="utf-8-sig"))
    with tempfile.TemporaryDirectory(prefix="BA-Remapper-box-", ignore_cleanup_errors=True) as d:
        work = Path(d)
        shutil.copytree(ROOT / "assets", work / "assets")
        script = work / "box-test.ahk"
        script.write_text(src + "\n" + (ROOT / "tests/boxkeys/boxkeys.ahk").read_text(encoding="utf-8-sig"), encoding="utf-8-sig")
        standin = subprocess.Popen([str(a.ahk), str(ROOT / "tests/multiscreen/gspro-standin.ahk"), str(work), a.gspro])
        app = None
        try:
            t0 = time.time()
            while not (work / "rect.txt").exists() and time.time() - t0 < 20:
                time.sleep(0.2)
            time.sleep(1)
            app = subprocess.Popen([str(a.ahk), "/ErrorStdOut", str(script), str(work)] + ([] if a.no_autopick else ["autopick"]))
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

            JOBS = [("Putt = GO TO PIN", "u", 87), ("Club Up = ZOOM IN", "i", "w"), ("Club Down = ZOOM OUT", "k", "w"),
                    ("Tee Left = TURN LEFT", "c", 81), ("Tee Right = TURN RIGHT", "v", 69), ("Aim Left", "Left", 37), ("Aim Right", "Right", 39)]

            def is_right(e, want):
                return e[0] == "w" if want == "w" else e[0] == "d" and (e[1] in want if isinstance(want, tuple) else e[1] == want)

            def around(wall, t, secs=1.1):
                """A press that gave GSPro nothing in its time: what the program noted, and what GSPro got, round it."""
                f = work / "data" / "ocr_trace.txt"
                day = wall - (time.localtime(wall).tm_hour * 3600 + time.localtime(wall).tm_min * 60 + time.localtime(wall).tm_sec + wall % 1)
                for ln in (f.read_text(encoding="utf-8", errors="replace").splitlines() if f.exists() else []):
                    try:
                        h, m, sec = ln[:12].split(":")
                        at = day + int(h) * 3600 + int(m) * 60 + float(sec) - wall
                    except ValueError:
                        continue
                    if -0.6 < at < secs:
                        say(f"      program {at * 1000:+.0f} ms: {ln[14:200]}")
                say(f"      GSPro: {text([e for e in got(t - 500) if e[2] < 500 + secs * 1000])} (500 = the press)")

            def taps(label, k, want, n=10, press=0.07, every=0.45, instant=False):
                """n presses: every one must give GSPro its job, none its plain key, and hold it long enough to be seen."""
                right = own = nothing = 0
                late, holds, odd = [], [], []
                t0 = now()
                for _ in range(n):
                    wall = time.time()
                    if instant:
                        t = now()
                        bg((k, False), (k, True))
                    else:
                        t = tap(k, press)
                    time.sleep(max(0.05, every - (0 if instant else press)))
                    evs = got(t)
                    ok = [e for e in evs if is_right(e, want)]
                    raw = [e for e in evs if e[0] == "d" and e[1] == vk(k) and not is_right(e, want)]
                    right += bool(ok)
                    own += bool(raw)
                    nothing += not ok and not raw
                    if not ok:
                        odd.append((wall, t))
                    if ok:
                        late.append(ok[0][2])
                        up = [e[2] for e in evs if e[0] == "u" and e[1] == ok[0][1] and e[2] >= ok[0][2]]
                        if up and want != "w":
                            holds.append(up[0] - ok[0][2])
                time.sleep(0.4)
                # a press can reach GSPro after the next one was made (this
                # test PC draws and reads without a graphics card): it counts
                # when it did come
                total = len([e for e in got(t0) if is_right(e, want)])
                good = right >= n - 1 and total == n and own == 0 and (not holds or min(holds) >= 45 or label.startswith("in the round"))
                check(good, f"{label}: {n} presses -> right {right}, the button's plain key {own}, nothing {nothing}; GSPro got {total} in all"
                      + (f"; reached GSPro after {statistics.median(late):.0f} ms (worst {max(late):.0f})" if late else "")
                      + (f"; key held {statistics.median(holds):.0f} ms (shortest {min(holds):.0f})" if holds else ""))
                for wall, t in odd[:2] if not a.must_fail else []:
                    around(wall, t)
                return right

            time.sleep(4)
            st = picture("scout-fairway.jpg", 0, 1)
            check(st[0] == 1 and st[3] == 1, f"SCOUT bar shown; the program: [SCOUT, relief list, sheet, GSPro in front] = {st}")
            time.sleep(1.5)

            say("--- SCOUT, normal taps: 70 ms, one every 0.45 s")
            for label, k, want in JOBS:
                taps(label, k, want)

            say("--- SCOUT, quick taps: 50 ms, eight a second, 24 of them")
            for label, k, want in JOBS[1:]:
                t = now()
                for _ in range(24):
                    tap(k, 0.05)
                    time.sleep(0.075)
                time.sleep(1.2)
                e = got(t)
                n = len([x for x in e if is_right(x, want)])
                raw = len([x for x in e if x[0] == "d" and x[1] == vk(k) and not is_right(x, want)])
                check(22 <= n <= 24 and raw == 0, f"{label}: 24 quick taps -> GSPro got {n} (want 24, 22 at least), plain key {raw}")

            say("--- SCOUT, a button held for 1.5 s, as Windows repeats a held key")
            for label, k, want in JOBS[1:]:
                t = now()
                hold(k, 1.5)
                time.sleep(0.8)
                e = got(t)
                if want == "w":
                    n = len([x for x in e if x[0] == "w"])
                    late = [x[2] for x in e if x[0] == "w" and x[2] > 1500 + 150]
                    check(12 <= n <= 24 and not late, f"{label}: held -> {n} wheel steps (want 12 to 24), {len(late)} after the button was let go")
                else:
                    down, total, n = None, 0, 0
                    for x in e:
                        if x[0] == "d" and x[1] == want and down is None:
                            down, n = x[2], n + 1
                        elif x[0] == "u" and x[1] == want and down is not None:
                            total, down = total + x[2] - down, None
                    check(n == 1 and down is None and 1350 <= total <= 1650,
                          f"{label}: held -> GSPro saw the key down {total:.0f} ms of 1500, in {n} press(es)" + (", and it never came up" if down is not None else ""))

            say("--- SCOUT, Go To Pin in between the others, as a player does it")
            seq = [("c", 81), ("u", 87), ("i", "w"), ("u", 87), ("v", 69), ("u", 87), ("k", "w"), ("u", 87)] * 3
            miss = []
            for n, (k, want) in enumerate(seq):
                t = tap(k)
                time.sleep(0.24)
                if not [e for e in got(t) if is_right(e, want)]:
                    miss.append(f"{n + 1}:{k}")
            check(not miss, f"turn, pin, zoom, pin ... 24 taps, one every 0.31 s: missed [{' '.join(miss)}]")
            t = now()
            th = threading.Thread(target=hold, args=("c", 1.6), daemon=True)
            th.start()
            time.sleep(0.8)
            t2 = tap("u")
            th.join()
            time.sleep(0.5)
            e = got(t)
            pin = [x for x in e if x[0] == "d" and x[1] == 87]
            q = [x[2] for x in e if x[0] == "u" and x[1] == 81]
            check(len(pin) == 1 and len(q) == 1 and q[0] >= 1400, f"Go To Pin tapped while Turn Left is held: pin {len(pin)} time(s), the turn went on until {q[0] if q else -1:.0f} ms (held 1600)")

            say("--- SCOUT, down and up in one instant")
            taps("instant Putt", "u", 87, 8, every=0.7, instant=True)
            taps("instant Tee Left", "c", 81, 8, every=0.7, instant=True)

            say("--- SCOUT, how long a press waits: 60 Turn taps, one every 0.4 s and a bit")
            late = []
            for n in range(60):
                t = tap("v")
                time.sleep(0.33 + 0.013 * (n % 7))
                e = [x[2] for x in got(t) if x[0] == "d" and x[1] == 69]
                late.append(e[0] if e else 999)
            slow = sorted(x for x in late if x > 200)
            check(len(slow) <= 2, f"60 taps: reached GSPro after {statistics.median(late):.0f} ms, {len(slow)} later than 200 ms ({' '.join(f'{x:.0f}' for x in slow)}; 999 = not before the next tap)")

            say("--- SCOUT, taps that pile up while the program answers nothing for 0.6 s: nothing stays held")
            for label, k, want in (JOBS[1], JOBS[3], JOBS[5]):
                worst, stuck, n = 0, 0, 0
                for _ in range(4):
                    t = now()
                    (work / "busy.txt").write_text("1")
                    time.sleep(0.16)
                    for _ in range(3):
                        tap(k, 0.05)
                        time.sleep(0.08)
                    time.sleep(2.2)
                    e = got(t)
                    n += len([x for x in e if is_right(x, want)])
                    if want == "w":
                        stuck += len([x for x in e if x[2] > 1700])
                    else:
                        mine = [x for x in e if x[1] == want]
                        stuck += (not mine or mine[-1][0] != "u" or mine[-1][2] > 1700)
                check(stuck == 0 and 4 <= n <= 14, f"{label}: 4 times 3 piled-up taps -> {n} press(es) or steps, still going long after: {stuck} (want 0)")

            say("--- SCOUT, a button whose release never arrives: its key comes up by itself")
            for label, k, want in (JOBS[1], JOBS[3]):
                t = now()
                bg((k, False))
                time.sleep(3.0)
                e = got(t)
                mine = [x for x in e if is_right(x, "w") or x[1] == want]
                last = mine[-1][2] if mine else -1
                check(bool(mine) and last < 1700 and (want == "w" or mine[-1][0] == "u"), f"{label}: the last of it {last:.0f} ms after the press (want under 1700, a turn's key up)")
                bg((k, True))
                time.sleep(1.0)

            say("--- SCOUT closes while a button is held: its key comes up")
            t = now()
            threading.Thread(target=hold, args=("c", 4.0), daemon=True).start()
            time.sleep(1.0)
            (work / "picture.txt").write_text(str(fix / "relief-ob-red-nolist.jpg"))
            t1 = now() - t
            time.sleep(4.5)
            e = got(t)
            ups = [x[2] for x in e if x[0] == "u" and x[1] == 81]
            raw = [x for x in e if x[0] == "d" and x[1] == 67]
            check(bool(ups) and ups[-1] - t1 < 2500 and not raw, f"the turn key came up {ups[-1] - t1 if ups else -1:.0f} ms after the bar went (want under 2500); the button's plain key {len(raw)} times (want 0); the program {state()}")

            say("--- in the round (no list, no SCOUT): the box as printed")
            time.sleep(1)
            for label, k in (("Tee Left", "c"), ("Putt", "u"), ("Aim Left", "Left")):
                taps("in the round, " + label, k, vk(k))

            say("--- GSPro's relief list (water, 4 choices)")
            st = picture("relief-water-mulligan.jpg", 1, 1)
            check(st[1] == 1, f"relief list shown; the program: {st}")
            time.sleep(1.5)
            taps("relief list, Aim Left = NEXT", "Left", (49, 50, 51, 52))
            taps("relief list, Aim Left = NEXT, quicker", "Left", (49, 50, 51, 52), every=0.3)
            taps("relief list, Tee Left = REHIT (3, Enter)", "c", 51, 4, every=2.6)
            taps("relief list, Aim Right = ENTER", "Right", 13, 4, every=2.6)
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
    if a.must_fail:
        lost = [f for f in fails if "nothing 5" in f or "nothing 4" in f or "nothing 6" in f]
        say(f"{'GOOD' if lost else 'NOT GOOD'}: this older build must lose taps here; checks that caught it: {len(lost)} (failed in all: {len(fails)})")
        return 0 if lost else 1
    say(f"RESULT: {'PASS - every check passed' if not fails else 'FAIL - ' + str(len(fails)) + ' check(s) failed'}")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
