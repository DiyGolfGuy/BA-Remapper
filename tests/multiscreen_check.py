"""BA Remapper on a test PC with two screens at different Windows scales.

Test PC only (the Multi-screen test workflow). GSPro's stand-in
(tests/multiscreen/gspro-standin.ahk) runs on one screen in that screen's
real pixels, like the game; a copy of the program (any version's
BARemapper.ahk) runs the checks in tests/multiscreen/multi.ahk against it.
Prints every check; exits 1 when one failed.

  python tests/multiscreen_check.py --ahk <AutoHotkeyU64.exe>
      [--source <BARemapper.ahk>] [--name <label>] [--gspro main|other]
      [--pictures <folder>] [--checks fn,relief,recenter,scramble,scout,five]
"""
import argparse
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HERE = ROOT / "tests" / "multiscreen"


def isolate(source):
    """The program as the other runtime checks run it: its own data folder,
    no migration or startup repair, a test label instead of its warm-up."""
    s = source.replace('ConfigDir    := DocsRoot . "\\BA Custom Products\\Remapper"', 'ConfigDir    := A_ScriptDir . "\\data"')
    s = s.replace('TriggerFile  := A_Temp . "\\baremapper_show.tmp"', 'TriggerFile  := A_ScriptDir . "\\show.tmp"')
    s = s.replace("BARemapper_BACustomProducts_SingleInstance", "BARemapper_MultiScreen_" + str(int(time.time())))
    s = s.replace("\nMigrateLegacyFiles()\n", "\n; migration disabled in isolated test\n")
    s = s.replace("\nRefreshAutoStartPath()\n", "\n; startup repair disabled in isolated test\n")
    marker = "SetTimer, OcrWarmup, -3000\nReturn"
    assert marker in s, "the program's startup section has changed"
    return s.replace(marker, "SetTimer, MultiScreenSmoke, -50\nReturn", 1)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ahk", type=Path, required=True)
    ap.add_argument("--source", type=Path, default=ROOT / "BARemapper.ahk")
    ap.add_argument("--name", default="this branch")
    ap.add_argument("--gspro", default="other", choices=["main", "other"])
    ap.add_argument("--pictures", type=Path)
    ap.add_argument("--checks", default="", help="only these checks (default: all)")
    ap.add_argument("--size", default="", help="GSPro's window at most WxH (default: its screen)")
    ap.add_argument("--remapper-normal-user", action="store_true",
                    help="run BA Remapper as a normal user (runas /trustlevel) while GSPro's stand-in stays "
                         "as administrator, as on a PC where GSPro runs as administrator")
    ap.add_argument("--trace", type=int, default=0, help="print the last N lines of the program's ocr_trace.txt")
    a = ap.parse_args()
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")
    source = a.source.read_text(encoding="utf-8-sig")
    with tempfile.TemporaryDirectory(prefix="BA-Remapper-multi-") as d:
        work = Path(d)
        shutil.copytree(ROOT / "assets", work / "assets")
        script = work / "multi-test.ahk"
        script.write_text(isolate(source) + "\n" + (HERE / "multi.ahk").read_text(encoding="utf-8-sig"), encoding="utf-8-sig")
        standin = subprocess.Popen([str(a.ahk), str(HERE / "gspro-standin.ahk"), str(work), a.gspro, a.size])
        out = ""
        try:
            t0 = time.time()
            while not (work / "rect.txt").exists() and time.time() - t0 < 20:
                time.sleep(0.2)
            assert (work / "rect.txt").exists(), "GSPro's stand-in did not start"
            time.sleep(1)
            cmd = [str(a.ahk), "/ErrorStdOut", str(script), str(work), str(ROOT / "tests" / "fixtures" / "gspro"), a.checks]
            if a.remapper_normal_user:
                # A normal user's program (medium integrity) on this
                # administrator's test PC: started with this process's own
                # token at a lowered integrity level (scripts/multiscreen.ps1
                # medium). It returns at once; the result file says when the
                # program is done. Its work folder is opened to it first.
                subprocess.run(["icacls", str(work), "/setintegritylevel", "(OI)(CI)M", "/T", "/Q"], capture_output=True)
                line = " ".join(c for c in cmd[:1] + cmd[2:] if c)
                assert " " not in str(work) and " " not in str(ROOT) and " " not in str(a.ahk), "needs paths without spaces"
                r = subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File",
                                    str(ROOT / "scripts" / "multiscreen.ps1"), "medium", line, str(work)],
                                   capture_output=True, text=True)
                out = "started at medium integrity: " + (r.stdout + r.stderr).strip()
                t0 = time.time()
                while not (work / "multi-result.txt").exists() and time.time() - t0 < 300:
                    time.sleep(1)
                if not (work / "multi-result.txt").exists():
                    out += " (the program's test did not finish in 300 s)"
            else:
                try:
                    run = subprocess.run(cmd, capture_output=True, text=True, timeout=300)
                    out = run.stdout + run.stderr
                except subprocess.TimeoutExpired:
                    out = "the program's test timed out"
        finally:
            (work / "quit.txt").write_text("1")
            try:
                standin.wait(5)
            except subprocess.TimeoutExpired:
                standin.kill()
        checks = (work / "multi-checks.txt").read_text(encoding="utf-8", errors="replace") if (work / "multi-checks.txt").exists() else ""
        result = (work / "multi-result.txt").read_text() if (work / "multi-result.txt").exists() else "FAIL: no result (" + out.strip()[:400] + ")"
        for line in checks.splitlines():
            print(f"[{a.name}] {line}")
        print(f"[{a.name}] {result}")
        if out.strip():
            print(f"[{a.name}] program output: {out.strip()[:600]}")
        trace = work / "data" / "ocr_trace.txt"
        if a.trace and trace.exists():
            for line in trace.read_text(encoding="utf-8", errors="replace").splitlines()[-a.trace:]:
                print(f"[{a.name}] trace: {line[:400]}")
        if a.pictures:
            a.pictures.mkdir(parents=True, exist_ok=True)
            for pic in work.glob("desk-*.jpg"):
                shutil.copy2(pic, a.pictures / pic.name)
        return 0 if result.startswith("PASS") else 1


if __name__ == "__main__":
    sys.exit(main())
