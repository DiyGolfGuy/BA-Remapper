"""Regression checks; Windows runtime tests use a temporary copy and data directory.

python tests/verify_remapper.py --baseline path/to/v5.0.9.ahk
python tests/verify_remapper.py --ahk path/to/AutoHotkeyU64.exe
"""
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BASE = "a5f762113cc2645a385277b4e4941453c8527b63"


def annotate(level, title, text):
    """On GitHub Actions, also surface text as a check annotation."""
    if os.environ.get("GITHUB_ACTIONS") != "true":
        return
    chunks, cur = [], ""
    for line in text.replace("\r", "").split("\n"):
        if len(cur) + len(line) > 3000 and cur:
            chunks.append(cur)
            cur = ""
        cur += line[:2900] + "\n"
    if cur.strip():
        chunks.append(cur)
    for n, chunk in enumerate(chunks[:8]):
        body = chunk.replace("%", "%25").replace("\n", "%0A")
        print(f"::{level} title={title}{' (' + str(n + 1) + ')' if len(chunks) > 1 else ''}::{body}")


def function(source, name):
    match = re.search(r"(?ms)^" + re.escape(name) + r"\([^\n]*\) \{\n.*?^\}", source)
    assert match, f"Missing function: {name}"
    return match.group()


def static_checks(source, baseline):
    # Compare the production algorithms to the known working release.
    # v5.3.0 (Bruce, 2026-11-27): GSPro 4 only - the older relief menu's
    # reading (RunOcrAction, ResolveOcrTarget, FindMenuLattice, FindObPair,
    # LearnSpots, SpotFastResolve, SpotSlot2Confirm, SaveSpots, LoadSpots,
    # DpiRepeatClick) and Reset Smart Click Spots were removed on purpose.
    for gone in ["RunOcrAction(", "FindMenuLattice(", "LearnSpots(", "SpotFastResolve(", "ResetSmartSpots"]:
        assert gone not in source.replace(";    before (RunOcrAction unchanged).", ""), f"Removed GSPro 3 code still present: {gone}"
    # v5.3.0 (Bruce, 2026-11-27: "how does the software know what gspro
    # is? all the time every time"): GsproWinRect leaves out look-alike
    # titles (a browser tab, Discord, a folder, a note); nothing else in
    # it changed.
    look_alike = ("        ; v5.3.0: another program can carry the word too (a GSPro\n"
                  "        ; video in a browser, the GSPro Discord, a folder): not the game.\n"
                  "        if (GsproLookAlike(id))\n            continue\n")
    assert function(source, "GsproWinRect").count(look_alike) == 1, "GsproWinRect skips look-alike titles"
    assert function(source, "GsproWinRect").replace(look_alike, "") == function(baseline, "GsproWinRect"), "Unexpected core change: GsproWinRect"
    assert 'if (pn = "GSPro.exe")\n        return false' in function(source, "GsproLookAlike"), "GSPro.exe itself is never a look-alike"
    unchanged = [
        "DpiClickAt",
        "ClientRectByTitle", "ScrambleDecide", "ScrambleSendPick",
        "ScrambleVoteLeader", "ScrambleCountRead",
        "ScrambleVoteSummary", "ScrambleKeepRead",
        "SetAutoStart", "EnsureStartupApproved", "RefreshAutoStartPath",
        "ScanWinClient", "ScanScreen", "OcrRegion", "ocr_words",
    ]
    for name in unchanged:
        assert function(source, name) == function(baseline, name), f"Unexpected core change: {name}"
    # A label (or hotkey) above the end of the auto-execute section would
    # be run, or end startup, before the window and timers exist.
    auto_end = source.index("SetTimer, OcrWarmup, -3000\nReturn")
    early = re.findall(r"(?m)^([A-Za-z_][A-Za-z0-9_]*:|[^;\s][^\n]*::)\s*$", source[:auto_end])
    assert not early, f"Labels or hotkeys before the end of startup: {early}"
    print("PASS: no labels or hotkeys interrupt the startup section")
    for start, end in [
        ("TrayOcrDump:", "KeyTestShow:"),
        ("ScrambleWork:", "OnOpenFolder:"),
        (";  BOX KEY HOTKEYS", ";  HELP WINDOW"),
        ("ExitLabel:", "; ============================================================================"),
    ]:
        # Section comments may surround a block; compare the complete original block.
        old = baseline[baseline.index(start):baseline.index(end, baseline.index(start))]
        if start == "ScrambleWork:":
            # v5.1.2 adds just one recovery call; countdown, cancellation,
            # voting, cooldown, and sending logic must remain untouched.
            old = old.replace('    scrUses := FindAllLinesExact(scrScan, "use")',
                              '    scrScan := ScrambleRecoverCards(scrScan)\n    scrUses := ScrambleButtons(scrScan)', 1)
        # v5.1.5: GSPro renamed the card button USE -> Select; the one
        # card-button lookup in each preserved block accepts both words.
        old = old.replace('        dUses := FindAllLinesExact(dScan, "use")', '        dUses := ScrambleButtons(dScan)', 1)
        # The highlight only observes reads and hides before sending. Strip
        # the explicitly tagged visual hooks, then require the original
        # watcher/cancel/deadline/send code, including its branch structure.
        preserved = source.replace('        if (ScrambleCardsStillUp()) { ; preview only',
                                   '        if (ScrambleCardsStillUp())')
        preserved = "\n".join(line for line in preserved.split("\n") if not line.endswith('; preview only'))
        assert old in preserved, f"Unexpected change to preserved section: {start}"
    # v5.1.5: the still-up check counts USE or Select words; nothing else changed.
    expected_still_up = function(baseline, "ScrambleCardsStillUp").replace(
        '    ; Count USE words, not lines: in a strip this small the reader\n    ; may join two buttons on one baseline into "USE USE".',
        '    ; Count USE/Select words, not lines: in a strip this small the\n    ; reader may join two buttons on one baseline into "USE USE".', 1
    ).replace('            if (A_LoopField = "use")', '            if (ScrambleIsButtonWord(A_LoopField))', 1)
    assert function(source, "ScrambleCardsStillUp") == expected_still_up, "Unexpected change: ScrambleCardsStillUp"
    assert 'return (w = "use" || w = "select")' in function(source, "ScrambleIsButtonWord"), "Card button words are exactly USE and Select"
    assert not re.search(r'FindAllLinesExact\(\w+, "use"\)', source), "Every card-button lookup accepts USE and Select"
    for name in ["ScrambleResetReads", "OcrLockTake"]:
        current = function(source, name)
        current = current.replace('global OcrBusy, OcrBusySince, ScramblePreviewExcluded, CdVisible, ScrambleFrameVisible',
                                  'global OcrBusy, OcrBusySince')
        current = "\n".join(line for line in current.split("\n") if not line.endswith('; preview only'))
        assert current == function(baseline, name), f"Unexpected non-visual change: {name}"
    # v5.1.1 changed the two distance parsers on purpose: typographic
    # quote marks are normalized first, because the Unicode 64-bit build
    # receives them as real Unicode characters (the 32-bit ANSI build got
    # cp1252 bytes 145-148). v5.1.2 also sends both letter-recovery paths
    # through the same distance guard instead of bypassing it.
    expected_parser = function(baseline, "ScrambleParseDistance").replace(
        "t := ScrambleStripMarks(text)", "t := ScrambleStripMarks(ScrambleNormQuotes(text))", 1
    ).replace("return fm1 * 12 + fm2", "return ScrambleFtIn(fm1, fm2)")
    assert function(source, "ScrambleParseDistance") == expected_parser, "Unexpected distance-parser change"
    assert "0x201D" in function(source, "ScrambleNormQuotes"), "Curly inch mark normalized"
    # FeetInches also changed on purpose (real Windows OCR read 29' 7" as
    # "291 71'"): only a tick after TWO numbers is a misread inch mark.
    # A single feet-only number such as 100' keeps its actual feet mark.
    feet = function(source, "FeetInches")
    assert "t := ScrambleNormQuotes(raw)" in feet and feet.count("ScrambleFtIn(") == 4 and "* 12 +" not in feet, "FeetInches routes every result through ScrambleFtIn"
    # Exercise the actual production regex, without a second parser
    # implementation. These patterns have the same syntax in PCRE/Python.
    pattern = re.search(r'RegExMatch\(t, "([^"\n]+)"\)\)\n\s*t := RegExReplace', feet)
    assert pattern, "Missing trailing-tick classification pattern"
    for reading, inch_tick in [("100'", False), ("111'", False), ("199'", False),
                               ("28'", False), ("100 '", False), ("291 71'", True),
                               ("141 7'", True), ("29' 7'", False)]:
        assert bool(re.search(pattern[1], reading)) == inch_tick, f"Wrong trailing-tick interpretation: {reading}"
    print("PASS: 8 production trailing-tick regex cases preserve feet-only readings")
    assert "ft > 199" in function(source, "ScrambleFtIn"), "Oversized green distance refused"
    assert 'ScrambleRecoverCards(scrScan)' in source, "Scramble watcher uses the card recovery path"
    assert 'SendMode, Input' in source  # Primary-key and scramble output mode preserved.
    assert 'if (FnIsDown)\n            return' in function(source, "HandleBoxKeyDown")
    assert 'SetKeyDelay, 15, 60' in function(source, "SendSecondaryKey")
    assert 'SendEvent, %keys%' in function(source, "SendSecondaryKey")
    assert 'gOnCleanup,' not in source
    print(f"PASS: {len(unchanged) + 1} core functions, diagnostics, hotkeys and exit preserved; preview hooks do not change voting, deadlines, cancellation or shot-key delivery")


SINK = r'''
#NoEnv
#SingleInstance Off
SetBatchLines, -1
events := A_Args[1]
Gui, Sink:New, +HwndSinkHwnd, GSPro BA Remapper regression target
Gui, Sink:Add, Edit, x10 y10 w800 h500 vSinkEdit
Gui, Sink:Show, w840 h540
OnMessage(0x100, "RecordKey")
OnMessage(0x101, "RecordKey")
OnMessage(0x104, "RecordKey")
OnMessage(0x105, "RecordKey")
return
RecordKey(wParam, lParam, msg, hwnd) {
    global events
    FileAppend, % A_TickCount . "," . msg . "," . wParam . "`n", %events%
}
SinkGuiClose:
ExitApp
'''


SMOKE = r'''
UiSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    SetTimer, OcrWarmup, Off
    SetTimer, ScreenWatchTick, Off
    ScreenWatchOn := false
    try {
        Assert(LaunchHow = "show" && RemapActive, "Opened with /show turns mapping on")
        Assert(DllCall("IsWindowVisible", "Ptr", MainHwnd), "Opened with /show shows the window")
        ; v5.4.2: each screen's real pixels (per-monitor aware, v2) for
        ; the thread that does the screen work and for its windows.
        ; (The 5.4.2 functions are called by name here, so this test code
        ; also loads with an older build: the multi-screen rig runs the
        ; relief checks on 5.4.1, where they must fail.)
        dpiThread := DllCall("GetAwarenessFromDpiAwarenessContext", "Ptr", DllCall("GetThreadDpiAwarenessContext", "Ptr"), "Int")
        dpiWin := DllCall("GetAwarenessFromDpiAwarenessContext", "Ptr", DllCall("GetWindowDpiAwarenessContext", "Ptr", MainHwnd, "Ptr"), "Int")
        FileRead, llText, % ConfigDir . "\launch_log.txt"
        scrNote := Func("ScreensNote").Call()
        Assert(DpiPerMonitor && dpiThread = 2 && dpiWin = 2 && InStr(llText, "pixels: each screen's own") && InStr(llText, "screens: 1: ") && InStr(scrNote, "(main)") && RegExMatch(scrNote, "at \d+%"), "The program works in each screen's real pixels (thread " . dpiThread . ", main window " . dpiWin . "); the launch log names the screens and their scale [" . scrNote . "]")
        FileAppend, % "NOTE: screens on this test PC: " . scrNote . " (A_ScreenDPI " . A_ScreenDPI . ")`n", % A_ScriptDir . "\checks.txt"
        ; v5.4.2: the scale of a point (for support): the main screen's
        ; middle as Windows says it; a point off every screen takes the
        ; nearest screen's
        midScale := Func("ScreenScaleAt").Call(A_ScreenWidth // 2, A_ScreenHeight // 2)
        farScale := Func("ScreenScaleAt").Call(-100000, -100000)
        Assert(midScale = Round(A_ScreenDPI * 100 / 96) && InStr(scrNote, "at " . midScale . "% (main)") && farScale = midScale, "The Windows scale of a point: the main screen's middle " . midScale . "% (A_ScreenDPI " . A_ScreenDPI . "), off every screen " . farScale . "%")
        ; v5.4.2: the trace names GSPro's window once per place and size
        wnFile := ConfigDir . "\ocr_trace.txt"
        wnAt := SafeFileSize(wnFile)
        wnWin := {found: true, hwnd: MainHwnd, x: 11, y: 22, w: 640, h: 360}
        Func("WatchNoteGame").Call(wnWin)
        Func("WatchNoteGame").Call(wnWin)
        Func("WatchNoteGame").Call({found: true, hwnd: MainHwnd, x: 11, y: 22, w: 800, h: 450})
        wnNew := ""
        if (FileExist(wnFile)) {
            FileRead, wnAll, %wnFile%
            wnNew := SubStr(wnAll, wnAt + 1)
        }
        StrReplace(wnNew, "screen watch: GSPro is", "", wnCount)
        Assert(wnCount = 2 && InStr(wnNew, "picture 640x360 at 11,22 on a screen at " . midScale . "%") && InStr(wnNew, "picture 800x450 at 11,22") && InStr(wnNew, "screens: 1: "), "The trace names GSPro's window once per place and size, with its screen's scale (" . wnCount . " lines; FN jobs that read the screen in this profile: " . AnyOcrSecondary() . ") [" . SubStr(StrReplace(wnNew, "`n", " | "), 1, 600) . "]")
        ToggleRemap()   ; the UI checks below start from mapping off, as before
        Assert(!RemapActive, "Mapping button turns mapping off")
        ScrambleAutoPick := true
        UpdateMainStatus()
        GuiControlGet, shown, Main:, ScrambleStatusText
        Assert(InStr(shown, "ON"), "Independent Auto-Pick status")
        ToggleRemap()
        ToggleRemap()
        Assert(ScrambleAutoPick, "Mapping toggle does not turn Auto-Pick off")
        ScrambleAutoPick := false
        UpdateMainStatus()
        CaptureWindow(MainHwnd, "main")

        ActiveProfile := "Basic Secondary"
        LoadProfile(ActiveProfile)
        RefreshProfileDropdown()
        Gosub, ShowBuilder
        GuiControlGet, editable, Builder:Enabled, FnChoice
        Assert(!editable, "Preset FN selector is read only")
        GuiControlGet, editable, Builder:Enabled, BtnLeft
        Assert(!editable, "Preset buttons are visibly read only")
        CaptureWindow(BuilderHwnd, "builder-preset")
        startupBefore := StartupProfile
        FileRead, presetBefore, % ProfilesDir . "\Basic Secondary.ini"
        SetTimer, FillCopyName, 100
        Gosub, OnCopyProfile
        Assert(ActiveProfile = "Regression Copy", "Copy becomes current profile")
        Assert(StartupProfile = startupBefore, "Copy leaves startup profile unchanged")
        Assert(FnButtonId = "resetaim" && SecValue["clubup"] = "b" && SecValue["clubdown"] = "b", "Copy retains hotkeys and FN")
        Assert(SecType["left"] = "ocr" && SecValue["left"] = "NextOption", "Copy retains Smart Clicks")
        FileRead, presetAfter, % ProfilesDir . "\Basic Secondary.ini"
        Assert(presetBefore = presetAfter, "Preset file remains untouched")
        GuiControlGet, editable, Builder:Enabled, FnChoice
        Assert(editable, "Copied profile enables editing")
        ; ---- v5.4.1: screen layouts in the Builder ----
        GuiControl, Builder:ChooseString, BuilderScreenChoice, SCOUT (Shot Cam)
        Gosub, OnBuilderScreen
        GuiControlGet, scL1, Builder:, SecTeeleft
        GuiControlGet, scL2, Builder:, SecHeatmap
        GuiControlGet, scL3, Builder:, SecShotcam
        GuiControlGet, basicOn, Builder:Enabled, BuilderScreenBasic
        Assert(BuilderScreen = "scout" && scL1 = "TURN LEFT" && scL2 = "CANCEL" && scL3 = "AIM HERE" && !basicOn && !ScreenCustom("scout"), "The Builder shows the Basic SCOUT layout [" . BuilderScreen . "|" . scL1 . "|" . scL2 . "|" . scL3 . "|" . basicOn . "]")
        ; the Screen Guide came up beside it with the real SCOUT picture
        GuiControlGet, sgText, ScrGuide:, ScrGuideText
        sgShown := ScrGuideHwnd && DllCall("IsWindowVisible", "Ptr", ScrGuideHwnd)
        Assert(sgShown && FileExist(ScreenPicPath("scout")) && FileExist(ScreenPicPath("relief")) && FileExist(ScreenPicPath("scramble")) && InStr(sgText, "press Shot Cam (J)") && InStr(sgText, "Tee Left: Turn Left") && InStr(sgText, "Heat Map: Cancel") && InStr(sgText, "Basic layout"), "Choosing SCOUT in the Builder shows the Screen Guide: the SCOUT picture, when it comes up, its buttons now: " . SubStr(sgText, 1, 400))
        GuiControlGet, sgPic, ScrGuide:Pos, ScrGuidePic
        GuiControlGet, sgBtn, ScrGuide:Pos, ScrGuideCloseBtn
        Assert(sgPicW > 300 && Abs(sgPicW / sgPicH - 1.6) < 0.05 && sgPicY + sgPicH <= sgBtnY, "The Screen Guide's picture keeps its place and shape [" . sgPicW . "x" . sgPicH . " at y" . sgPicY . ", buttons at y" . sgBtnY . "]")
        WinGetPos, gX, gY, gW, gH, ahk_id %ScrGuideHwnd%
        WinGetPos, bX, bY, bW, bH, ahk_id %BuilderHwnd%
        SysGet, wa, MonitorWorkArea
        sgRoom := (bX + bW + 6 + gW <= waRight)
        Assert(gX >= waLeft - 10 && gY >= waTop - 10 && gX + gW <= waRight + 10 && gY + gH <= waBottom + 10 && (!sgRoom || gX >= bX + bW), "The Screen Guide is on the screen, beside the Builder when there is room [guide " . gX . "," . gY . " " . gW . "x" . gH . ", Builder " . bX . "," . bY . " " . bW . "x" . bH . ", work area " . waLeft . "-" . waRight . " x " . waTop . "-" . waBottom . ", room " . sgRoom . "]")
        CaptureWindow(ScrGuideHwnd, "screen-guide-scout")
        okSet := ScreenJobSet("scout", "heatmap", "Clubs") && ScreenJobSet("scout", "flyover", "none") && !ScreenJobSet("scout", "putt", "RunAnything") && !ScreenJobSet("scout", "mulligan", "Grid")
        GuiControlGet, scL2, Builder:, SecHeatmap
        GuiControlGet, scL4, Builder:, SecFlyover
        GuiControlGet, basicOn, Builder:Enabled, BuilderScreenBasic
        IniRead, savedHm, % ProfilesDir . "\Regression Copy.ini", Scout, heatmap, x
        IniRead, savedPt, % ProfilesDir . "\Regression Copy.ini", Scout, putt, x
        Assert(okSet && ScreenCustom("scout") && scL2 = "CLUBS" && scL4 = "NOTHING" && basicOn && savedHm = "Clubs" && savedPt = "GoToPin", "A job picked in the Builder makes SCOUT this profile's own layout, starting from the Basic one, and is saved; unknown jobs and the Mulligan button are refused [" . scL2 . "|" . scL4 . "|" . savedHm . "|" . savedPt . "]")
        CaptureWindow(BuilderHwnd, "builder-scout")
        LoadProfile("Regression Copy")
        Assert(ScreenJob("scout", "heatmap") = "Clubs" && ScreenJob("scout", "flyover") = "none" && ScreenJob("scout", "teeleft") = "TurnLeft" && !ScreenCustom("relief"), "The saved SCOUT layout loads back with the profile")
        Assert(ScreenJobSet("scramble", "putt", "Card1") && ScreenJobSet("scramble", "resetaim", "own") && ScreenJob("scramble", "putt") = "Card1" && ScreenCardHint() = "Putt 1, Tee Left 2, Tee Right 3, Shot Cam 4", "Scramble layout: card 1 on Putt, Reset Aim keeps its own key (" . ScreenCardHint() . ")")
        ScreenJobSet("scramble", "right", "own")
        chk := ""
        for i, n in ProfileCheck()
            chk .= n . " | "
        Assert(InStr(chk, "Scramble cards: no button takes the picked card") && !InStr(chk, "no button picks card"), "The layout check notes a scramble layout that cannot take a card: " . chk)
        Assert(ScreenJobSet("relief", "clubup", "ReliefMulligan") && ScreenJob("relief", "clubup") = "ReliefMulligan" && ScreenJob("relief", "right") = "DropRehit" && ScreenJob("relief", "teeleft") = "Rehit", "Relief layout: starts from the FN Smart Clicks; Mulligan added on Club Up")
        GuiControl, Builder:ChooseString, BuilderScreenChoice, Relief list (water / OB)
        Gosub, OnBuilderScreen
        GuiControlGet, rlL1, Builder:, SecClubup
        GuiControlGet, rlL2, Builder:, SecTeeleft
        Assert(rlL1 = "MULLIGAN" && rlL2 = "REHIT + ENTER", "The Builder shows the relief layout [" . rlL1 . "|" . rlL2 . "]")
        CaptureWindow(BuilderHwnd, "builder-relief")
        for i, scr in ["scout", "scramble", "relief"] {
            GuiControl, Builder:ChooseString, BuilderScreenChoice, % ScreenTitle(scr)
            Gosub, OnBuilderScreen
            Gosub, OnBuilderScreenBasic
        }
        IniRead, gone, % ProfilesDir . "\Regression Copy.ini", Scout
        Assert(!ScreenCustom("scout") && !ScreenCustom("scramble") && !ScreenCustom("relief") && gone = "", "Use Basic Layout takes each screen back to the Basic layout and out of the file")
        GuiControlGet, sgText, ScrGuide:, ScrGuideText
        Assert(InStr(sgText, "after each shot of a scramble") || InStr(sgText, "lands in water"), "The Screen Guide follows the Builder's screen: " . SubStr(sgText, 1, 120))
        GuiControl, Builder:Choose, BuilderScreenChoice, 1
        Gosub, OnBuilderScreen
        GuiControlGet, plL, Builder:, SecClubup
        Assert(BuilderScreen = "play" && plL = "CLEAR VIEW" && !ScrGuideHwnd, "Back on Play the Builder shows the FN jobs again and the Screen Guide closes [" . plL . "]")
        ; the main window's Screen Guide button, on the relief list
        ScrGuideScreen := "relief"
        Gosub, ShowScreenGuide
        GuiControlGet, sgText, ScrGuide:, ScrGuideText
        Assert(ScrGuideHwnd && InStr(sgText, "lands in water") && InStr(sgText, "Tee Left: Rehit + Enter") && InStr(sgText, "Mulligan: Mulligan + Enter"), "The main window's Screen Guide shows the relief list and its buttons: " . SubStr(sgText, 1, 400))
        GuiControlGet, sgPic, ScrGuide:Pos, ScrGuidePic
        GuiControlGet, sgBtn, ScrGuide:Pos, ScrGuideCloseBtn
        Assert(sgPicW > 300 && Abs(sgPicW / sgPicH - 1.6) < 0.05 && sgPicY + sgPicH <= sgBtnY, "The relief picture keeps the guide's place and shape [" . sgPicW . "x" . sgPicH . " at y" . sgPicY . ", buttons at y" . sgBtnY . "]")
        CaptureWindow(ScrGuideHwnd, "screen-guide-relief")
        noFnWas := ReliefNoFn
        GuiControl, Main:, ReliefNoFnCheck, 0
        Gosub, OnReliefNoFnToggle
        GuiControlGet, sgOff, ScrGuide:, ScrGuideText
        GuiControl, Main:, ReliefNoFnCheck, % noFnWas ? 1 : 0
        Gosub, OnReliefNoFnToggle
        GuiControlGet, sgOn, ScrGuide:, ScrGuideText
        Assert(InStr(sgOff, "NOT IN USE NOW") && (!noFnWas || InStr(sgOn, "No FN needed")) && ReliefNoFn = noFnWas, "The Screen Guide says when 'buttons work without FN' is off, and follows the checkbox back")
        Gosub, ScrGuideClose

        ; ---- v5.4.1: own labels (Bruce: "add new labels to each button") ----
        Assert(LabelClean("  My   Grid  ") = "My Grid" && LabelClean("ABCDEFGHIJKLMNOPQRSTUVWXYZ") = "ABCDEFGHIJKLMNOPQ" && LabelClean("Tab`there`n") = "Tabhere" && LabelSet("play", "mulligan", "X") = "" && LabelSet("nowhere", "putt", "X") = "", "Labels: plain text, 17 letters at most; not for Mulligan or an unknown screen")
        ; the FN job's label, from the button dialog
        ConfigButton("teeright", "TEE RIGHT", "V")
        GuiControl, Cfg:, CfgLabel, My  Grid
        Gosub, CfgOK
        IniRead, svLab, % ProfilesDir . "\Regression Copy.ini", Labels, play_teeright, x
        GuiControlGet, ltr, Builder:, SecTeeright
        Assert(LabelGet("play", "teeright") = "My Grid" && YellowSecName("teeright") = "My Grid" && ltr = "My Grid" && svLab = "My Grid" && SecType["teeright"] = "key" && SecValue["teeright"] = "g", "An FN job's own label shows in the Builder and on the sheet and is saved; the key sent stays G [" . LabelGet("play", "teeright") . "|" . ltr . "|" . svLab . "|" . SecValue["teeright"] . "]")
        ConfigButton("teeright", "TEE RIGHT", "V")
        GuiControlGet, lbBox, Cfg:, CfgLabel
        GuiControl, Cfg:, CfgLabel,
        Gosub, CfgOK
        IniRead, svLab, % ProfilesDir . "\Regression Copy.ini", Labels, play_teeright, gone
        Assert(lbBox = "My Grid" && LabelGet("play", "teeright") = "" && YellowSecName("teeright") = "GREEN GRID" && svLab = "gone", "The dialog shows the label; emptied, the automatic name is back and the label is out of the file [" . lbBox . "|" . svLab . "]")
        ; a screen job's label, from the Builder
        GuiControl, Builder:ChooseString, BuilderScreenChoice, SCOUT (Shot Cam)
        Gosub, OnBuilderScreen
        okLab := ScreenLabelSet("scout", "heatmap", "Back out")
        GuiControlGet, slb, Builder:, SecHeatmap
        GuiControlGet, sgText, ScrGuide:, ScrGuideText
        GuiControlGet, basicOn, Builder:Enabled, BuilderScreenBasic
        shLab := ""
        for i, m in CheatScoutLabels(CheatModel())
            shLab .= (m.id = "heatmap" || m.id = "putt") ? m.id . "=" . m.text . " " : ""
        IniRead, svLab, % ProfilesDir . "\Regression Copy.ini", Labels, scout_heatmap, x
        Assert(okLab && slb = "Back out" && InStr(sgText, "Heat Map: Cancel (Esc) - label Back out") && InStr(shLab, "heatmap=Back out ") && InStr(shLab, "putt=GO TO PIN ") && basicOn && !ScreenCustom("scout") && svLab = "Back out", "A SCOUT job's own label shows in the Builder, the Screen Guide and on the sheet, without changing the Basic layout; Use Basic Layout can take it off [" . slb . "|" . shLab . "|" . basicOn . "]")
        CaptureWindow(BuilderHwnd, "builder-scout-label")
        Assert(ScreenJobSet("scout", "heatmap", "Clubs") && LabelGet("scout", "heatmap") = "" && ScreenJobSet("scout", "flyover", "none") && !ScreenLabelSet("scout", "flyover", "X") && !ScreenLabelSet("play", "putt", "X"), "A new job takes the old job's label off; no label for a button that does nothing there, or through the screen menu for Play")
        Assert(ScreenLabelSet("scout", "putt", "Pin") && ScreenLabelSet("scramble", "teeleft", "Al's ball") && BuilderScreenLabel("scramble", "teeleft") = "Al's ball", "Labels on SCOUT and the scramble cards")
        Gosub, OnBuilderScreenBasic
        Assert(!ScreenCustom("scout") && LabelGet("scout", "putt") = "" && LabelGet("scramble", "teeleft") = "Al's ball", "Use Basic Layout takes the screen's labels off too, only that screen's")
        ScreenLabelSet("scramble", "teeleft", "")
        GuiControl, Builder:Choose, BuilderScreenChoice, 1
        Gosub, OnBuilderScreen
        IniRead, labSec, % ProfilesDir . "\Regression Copy.ini", Labels
        Assert(labSec = "" || labSec = "ERROR", "No labels left: no [Labels] section in the profile [" . labSec . "]")

        ConfigButton("left", "AIM LEFT", "Left Arrow")
        GuiControlGet, enabled, Cfg:Enabled, CfgKeyChoice
        Assert(!enabled, "Inactive key dropdown disabled")
        SelectConfigType("key")
        GuiControl, Cfg:ChooseString, CfgKeyChoice, B - Camera Clip / Clear View
        UpdateConfigPreview()
        GuiControlGet, keySelected, Cfg:, CfgTypeKey
        GuiControlGet, ocrSelected, Cfg:, CfgTypeOcr
        GuiControlGet, ocrEnabled, Cfg:Enabled, CfgOcrChoice
        Assert(keySelected && !ocrSelected && !ocrEnabled, "Action types are mutually exclusive")
        GuiControlGet, preview, Cfg:, CfgPreview
        Assert(InStr(preview, "Reset Aim") && InStr(preview, "AIM LEFT") && InStr(preview, "Clear View"), "Readable action preview")
        CaptureWindow(CfgHwnd, "action-preview")
        Gosub, CfgCancel
        Assert(SecType["left"] = "ocr", "Cancel retains previous action")
        ConfigButton("left", "AIM LEFT", "Left Arrow")
        SelectConfigType("key")
        GuiControl, Cfg:ChooseString, CfgKeyChoice, B - Camera Clip / Clear View
        Gosub, CfgOK
        Assert(SecType["left"] = "key" && SecValue["left"] = "b", "Save applies chosen hotkey")
        IniRead, saved, % ProfilesDir . "\Regression Copy.ini", Profile, left_Value
        Assert(saved = "b", "Saved hotkey persists to disk")
        SetTimer, CloseFnNotice, 100
        ConfigButton("resetaim", "RESET AIM", "A")
        Assert(ConfiguringProfile = "", "FN modifier has no unusable secondary editor")

        WinMove, ahk_id %BuilderHwnd%, , , , 520, 340
        UpdateSettingsScroll(BuilderHwnd)
        VarSetCapacity(si, 28, 0)
        NumPut(28, si, 0, "UInt"), NumPut(0x17, si, 4, "UInt")
        DllCall("GetScrollInfo", "Ptr", BuilderHwnd, "Int", 1, "Ptr", &si)
        Assert(NumGet(si, 12, "Int") > NumGet(si, 16, "UInt"), "Small Builder has vertical scrolling")
        SettingsScroll(7, 0, 0x115, BuilderHwnd)
        DllCall("GetScrollInfo", "Ptr", BuilderHwnd, "Int", 1, "Ptr", &si)
        Assert(NumGet(si, 20, "Int") > 0, "Scrollbar reaches lower controls")
        CaptureWindow(BuilderHwnd, "builder-scrolled")
        WinMove, ahk_id %MainHwnd%, , 50000, 50000
        KeepWindowOnScreen(MainHwnd)
        WinGetPos, mx, my, mw, mh, ahk_id %MainHwnd%
        SettingsWorkArea(wl, wt, wr, wb, mx, my)
        Assert(mx >= wl && my >= wt && mx + mw <= wr && my + mh <= wb, "Offscreen window recovered")

        Gosub, ShowFactoryReset
        GuiControlGet, backup, Factory:, FactoryBackup
        Assert(backup = 1, "Factory backup defaults on")
        Gosub, FactoryCancel
        Assert(FileExist(ConfigFile), "Cancelling factory reset preserves settings")

        ; A second process records real Windows key messages independently.
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptDir%\sink.ahk" "%A_ScriptDir%\events.txt", , , sinkPid
        WinWait, GSPro BA Remapper regression target, , 10
        Assert(!ErrorLevel, "Key target started")
        LoadProfile("Basic Secondary")
        TurnMappingOn()      ; (v5.4.1: the Mulligan hotkey follows the mapping)
        Loop, 2 {
            SwapIK := A_Index = 2
            HandleBoxKeyDown("a")
            HandleBoxKeyDown("i")
            HandleBoxKeyUp("i")
            HandleBoxKeyDown("a") ; OS repeat after secondary
            Assert(FnUsedAsModifier, "Repeated FN down retains used flag")
            HandleBoxKeyDown("k")
            HandleBoxKeyUp("k")
            HandleBoxKeyUp("a")
        }
        ; v5.4.1 (Bruce): FN + Heat Map = Club Throw (Shift+C), FN + Tee
        ; Right = Green Grid (G) - each a normal press, between the
        ; F11 / F12 markers (checked in Python: one C under Shift
        ; and one G, each held 40 ms or more; no Y, V or A of the box).
        SwapIK := false
        Assert(SecType["heatmap"] = "key" && SecValue["heatmap"] = "+c" && SecType["teeright"] = "key" && SecValue["teeright"] = "g" && SecValue["clubup"] = "b" && SecValue["clubdown"] = "b", "Basic Secondary: Club Throw on Heat Map, Green Grid on Tee Right, Clear View still on both club buttons")
        Assert(YellowSecName("heatmap") = "CLUB THROW" && YellowSecName("teeright") = "GREEN GRID" && SecondaryLongName("heatmap") = "Club Throw (Shift+C)" && KeyValid("+c"), "The sheet prints CLUB THROW and GREEN GRID (" . YellowSecName("heatmap") . " / " . YellowSecName("teeright") . " / " . SecondaryLongName("heatmap") . ")")
        SendSecondaryKey("{F11}")
        HandleBoxKeyDown("a")
        HandleBoxKeyDown("y")
        HandleBoxKeyUp("y")
        HandleBoxKeyDown("v")
        HandleBoxKeyUp("v")
        HandleBoxKeyUp("a")
        SendSecondaryKey("{F12}")
        Assert(!FnIsDown, "FN released without stale state")
        Assert(SendSecondaryKey("{Right}"), "Arrow hotkey sent")
        Assert(SendSecondaryKey("^m"), "Compound Ctrl+M hotkey sent")
        ; GSPro 4 relief panel (v5.1.6): with the panel read, the box's
        ; Smart Click buttons press GSPro's own keys.  The choices sit
        ; off screen, so no highlighted card is read (sel 0).
        Critical, On
        fakeOpts := [{x: -900, y: -900, w: 180, h: 32, text: "LATERAL DROP"}, {x: -900, y: -750, w: 120, h: 32, text: "FLAG LINE"}, {x: -900, y: -600, w: 70, h: 32, text: "REHIT"}]
        ReliefLast := {found: true, header: true, opts: fakeOpts, at: A_TickCount}
        HandleBoxKeyDown("a")
        HandleBoxKeyDown("Left")   ; FN + Aim Left = Next Option -> "2"
        HandleBoxKeyUp("a")
        Assert(IsObject(ReliefLast) && ReliefExpectSel = 2, "Next Option on the GSPro 4 panel sent choice 2")
        ReliefLast.at := A_TickCount
        HandleBoxKeyDown("a")
        HandleBoxKeyDown("c")      ; FN + Tee Left = OB Rehit -> "3", Enter
        HandleBoxKeyUp("a")
        Critical, Off
        Assert(IsObject(ReliefLast) && ReliefLast.used && ReliefLastAct = "Rehit", "OB Rehit on the GSPro 4 panel sent Rehit's number and Enter, and its read is marked used (the next press reads anew)")
        ; ---- v5.2.0 custom layouts ----
        ; A profile can only ever press keys.
        Assert(KeyValid("b") && KeyValid("^m") && KeyValid("{Enter}") && KeyValid("^+{F7}") && KeyValid("-") && KeyValid("=") && KeyValid("{Numpad1}"), "Plain keys and combos are valid")
        Assert(!KeyValid("{Click 10 10}") && !KeyValid("#r") && !KeyValid("{Raw}x") && !KeyValid("abc") && !KeyValid("{LWin}") && !KeyValid("") && !KeyValid("^^^^a"), "Clicks, Win key, raw text and strings are refused")
        Assert(HotkeyToSend("^+E") = "^+e" && HotkeyToSend("F7") = "{F7}" && HotkeyToSend("Numpad1") = "{Numpad1}" && HotkeyToSend("#r") = "" && HotkeyToSend("") = "", "Custom key box converts to keys")
        Assert(SendToHotkey("^+{F7}") = "^+F7" && KeyDisplayName("^+e") = "Ctrl+Shift+E" && KeyDisplayName("{F7}") = "F7" && KeyShortName("b") = "B", "Custom keys show readable names")
        sq := SeqParse("150:4|{F2}")
        Assert(IsObject(sq) && sq.pause = 150 && sq.keys.MaxIndex() = 2 && !IsObject(SeqParse("150:a|b|c|d|e")) && !IsObject(SeqParse("5:a")) && !IsObject(SeqParse("150:{Click}")), "Key sequences: 1-4 checked keys, sane pause")
        Assert(SecondaryValid("ocr", "ReliefChoice2") && !SecondaryValid("ocr", "RunAnything") && SecondaryValid("seq", "200:2|{Enter}") && !SecondaryValid("key", "{Click}"), "Saved FN functions are checked")
        ; A key sequence and a custom tap key reach the key target.
        SecType["heatmap"] := "seq", SecValue["heatmap"] := "150:4|{F2}"
        ProfPrimary["teeright"] := "x"
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        HandleBoxKeyDown("a")
        HandleBoxKeyDown("y")      ; FN + Heat Map = key sequence 4, F2
        HandleBoxKeyUp("a")
        HandleBoxKeyDown("v")      ; tap Tee Right = custom tap X
        HandleBoxKeyUp("v")
        Assert(BoxTapKey("teeright") = "x" && BoxTapKey("teeleft") = "c", "A custom tap key replaces only that button's tap")
        ; FN cheat sheet: a copy of the box at the bottom left of GSPro while FN is held.
        ShowFnCheat := true
        CheatSizePct := 60
        model := CheatModel()
        byId := {}
        for i, m in model
            byId[m.id] := m
        Assert(byId.clubup.yellow = "CLEAR VIEW" && byId.teeleft.yellow = "OB REHIT" && byId.up.yellow = "MOVE FORWARD" && byId.heatmap.yellow = "4>F2" && byId.resetaim.fn && byId.putt.yellow = "" && model.MaxIndex() = 14, "Cheat sheet prints every button with its yellow function")
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        HandleBoxKeyDown("a")
        Sleep, 1100
        cheatShown := CheatVisible && CheatHwnd && DllCall("IsWindowVisible", "Ptr", CheatHwnd)
        Assert(cheatShown, "Holding FN over GSPro shows the control-box cheat sheet")
        gw := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
        WinGetPos, chx, chy, chw, chh, ahk_id %CheatHwnd%
        Assert(chx >= gw.x && chx <= gw.x + 60 && chy + chh <= gw.y + gw.h + 1 && chy + chh >= gw.y + gw.h - 60 && chw >= 300, "Cheat sheet sits at the bottom left of GSPro: " . chx . "," . chy . " " . chw . "x" . chh . " in " . gw.x . "," . gw.y . " " . gw.w . "x" . gw.h)
        Assert(Abs(chw - Round(Min(gw.w * 0.6, gw.w - 40, (gw.h - 40) * 940 / 710))) <= 2, "Cheat sheet is the chosen size (60% of GSPro): " . chw . " of " . gw.w)
        px := CheatPixels(CheatHwnd, "fn")
        Assert(px.yellow >= 40 && px.button >= 300 && px.fnyellow >= 10, "Cheat sheet draws the box picture's cream buttons, a yellow ring round FN and yellow print (yellow " . px.yellow . ", button " . px.button . ", FN " . px.fnyellow . ")")
        Assert(InStr(CheatShownText, "HOLD FN + BUTTON") && InStr(CheatShownText, "clubup=CLEAR VIEW") && InStr(CheatShownText, "resetaim=FN - HOLD") && !InStr(CheatShownText, "(plain)") && FileExist(BoxPicPath), "The sheet is the box picture with the FN print: " . CheatShownText)
        WinGet, cheatEx, ExStyle, ahk_id %CheatHwnd%
        Assert((cheatEx & 0x08000020) = 0x08000020, "Cheat sheet is click-through and never takes focus")
        ; The B fix (FN + Club Down = Clear View) with the sheet up:
        ; B still reaches GSPro as a real held key, GSPro keeps focus.
        HandleBoxKeyDown("k")
        HandleBoxKeyUp("k")
        Assert(WinActive("GSPro BA Remapper regression target") && CheatVisible, "FN + Club Down sends Clear View (B) to GSPro with the cheat sheet showing; GSPro keeps focus")
        HandleBoxKeyDown("o")      ; FN + Flyover: nothing assigned, FN counts as used
        HandleBoxKeyUp("a")
        Sleep, 150
        Assert(!CheatVisible && !(CheatHwnd && DllCall("IsWindow", "Ptr", CheatHwnd) && DllCall("IsWindowVisible", "Ptr", CheatHwnd)), "Releasing FN hides the cheat sheet")
        ShowFnCheat := false
        HandleBoxKeyDown("a")
        Sleep, 700
        Assert(!CheatVisible, "Cheat sheet stays off when switched off")
        HandleBoxKeyDown("o")
        HandleBoxKeyUp("a")
        ShowFnCheat := true
        Assert(!CheatSizeValid(19) && !CheatSizeValid(81) && !CheatSizeValid("abc") && CheatSizeValid(20) && CheatSizeValid(80) && CheatPosValid(0) && CheatPosValid(1000) && !CheatPosValid(1001) && !CheatPosValid("-5"), "Saved size 20-80 and spot 0-1000 are checked")
        ; A saved spot in the top right puts the sheet there.
        CheatPosX := 1000, CheatPosY := 0
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        HandleBoxKeyDown("a")
        Sleep, 800
        g0 := CheatGeom(gw)
        WinGetPos, tx, ty, tw, th, ahk_id %CheatHwnd%
        Assert(CheatVisible && Abs(tx + tw - (gw.x + gw.w - g0.pad)) <= 2 && Abs(ty - (gw.y + g0.pad)) <= 2, "A saved top-right spot shows the sheet top right: " . tx . "," . ty . " " . tw . " in " . gw.x . "," . gw.y . " " . gw.w)
        HandleBoxKeyDown("o")
        HandleBoxKeyUp("a")
        Sleep, 100
        CheatPosX := 0, CheatPosY := 1000
        ; Size and Place: the sheet live over GSPro, a size slider,
        ; drag with the mouse, Lock it in saves both.
        Gosub, OnCheatAdjust
        Sleep, 250
        Assert(CheatAdjusting && CheatVisible && WinExist("ahk_id " . CheatAdjHwnd), "Size and Place shows the sheet and its controls")
        WinGet, adjEx, ExStyle, ahk_id %CheatHwnd%
        Assert(!(adjEx & 0x20) && (adjEx & 0x08000000), "The sheet being placed takes the mouse but never focus")
        GuiControl, CheatAdj:, CheatAdjSize, 50
        Gosub, CheatAdjSizeMove
        Sleep, 300
        WinGetPos, ax, ay, aw, ah, ahk_id %CheatHwnd%
        Assert(Abs(aw - Round(Min(Max(gw.w * 0.5, 300), gw.w - 40, (gw.h - 40) * 940 / 710))) <= 2 && CheatSizePct = 50, "The size slider resizes the sheet live: " . aw)
        ; FN held while placing neither replaces nor hides it.
        HandleBoxKeyDown("a")
        Sleep, 600
        HandleBoxKeyDown("o")
        HandleBoxKeyUp("a")
        WinGet, adjEx2, ExStyle, ahk_id %CheatHwnd%
        Assert(CheatAdjusting && CheatVisible && !(adjEx2 & 0x20), "FN during Size and Place leaves the sheet being placed")
        CoordMode, Mouse, Screen
        dsx := ax + aw // 2, dsy := ay + ah // 2
        MouseMove, %dsx%, %dsy%, 0
        Sleep, 80
        Click, Down
        Sleep, 80
        Loop, 6 {
            mvx := dsx + A_Index * 25, mvy := dsy - A_Index * 16
            MouseMove, %mvx%, %mvy%, 0
            Sleep, 50
        }
        Click, Up
        Sleep, 150
        WinGetPos, bx, by, , , ahk_id %CheatHwnd%
        Assert(bx >= ax + 120 && by <= ay - 70, "Dragging with the mouse moves the sheet: " . ax . "," . ay . " -> " . bx . "," . by)
        dragX := CheatPosX, dragY := CheatPosY
        Assert(dragX > 0 && dragY < 1000, "The dragged spot is noted: " . dragX . " / " . dragY)
        SaveSettings()   ; any other setting saved while placing
        IniRead, duringLock, %ConfigFile%, App, FnCheatSize, 0
        Assert(duringLock = CheatAdjOrig.size && duringLock != CheatSizePct, "Nothing is saved until Lock it in: " . duringLock)
        Gosub, CheatAdjLock
        IniRead, lockSize, %ConfigFile%, App, FnCheatSize, 0
        IniRead, lockX, %ConfigFile%, App, FnCheatX, -1
        IniRead, lockY, %ConfigFile%, App, FnCheatY, -1
        Assert(!CheatAdjusting && !CheatVisible && !WinExist("ahk_id " . CheatAdjHwnd) && lockSize = 50 && lockX = dragX && lockY = dragY, "Lock it in saves the size and spot: " . lockSize . " " . lockX . " " . lockY)
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        HandleBoxKeyDown("a")
        Sleep, 800
        WinGetPos, lx, ly, lw, , ahk_id %CheatHwnd%
        Assert(CheatVisible && Abs(lx - bx) <= 2 && Abs(ly - by) <= 2 && Abs(lw - aw) <= 2, "Holding FN shows the sheet at the locked size and spot: " . lx . "," . ly . " " . lw)
        HandleBoxKeyDown("o")
        HandleBoxKeyUp("a")
        Sleep, 100
        ; Cancel puts back what was locked in.
        Gosub, OnCheatAdjust
        Sleep, 150
        GuiControl, CheatAdj:, CheatAdjSize, 25
        Gosub, CheatAdjSizeMove
        Gosub, CheatAdjReset
        Gosub, CheatAdjCancel
        Assert(CheatSizePct = 50 && CheatPosX = dragX && CheatPosY = dragY && !CheatAdjusting && !CheatVisible, "Cancel keeps the locked size and spot")
        CheatSizePct := 35, CheatPosX := 0, CheatPosY := 1000
        ; ---- v5.2.1: the sheet follows GSPro 4's relief list ----
        ; Labels from the plan each press would run, for the choice
        ; highlighted now (ReliefExpectSel stands in for the blue card).
        fakeRel := {found: true, at: A_TickCount, opts: [{text: "LATERAL DROP", x: 5, y: 5, w: 80, h: 20}, {text: "FLAG LINE", x: 5, y: 40, w: 80, h: 20}, {text: "REHIT", x: 5, y: 75, w: 80, h: 20}]}
        ReliefLast := fakeRel, ReliefExpectSel := 2, ReliefExpectTick := A_TickCount
        yl := {}
        for i, m in CheatModel()
            yl[m.id] := m.yellow
        Assert(yl.right = "ENTER: FLAG LINE" && yl.left = "NEXT: 3 REHIT" && yl.up = "CLOSER (F)" && yl.down = "FURTHER BACK (B)" && yl.teeleft = "REHIT + ENTER" && yl.clubup = YellowKeyName("b") && yl.clubdown = YellowKeyName("b") && yl.mulligan = "", "Relief list, Flag Line picked: ENTER: FLAG LINE, NEXT: 3 REHIT, Closer / Further Back on the arrows, Clear View stays Clear View: " . yl.right . " / " . yl.left . " / " . yl.up . " / " . yl.clubup)
        ReliefExpectSel := 1, ReliefExpectTick := A_TickCount
        yl := {}
        for i, m in CheatModel()
            yl[m.id] := m.yellow
        Assert(yl.right = "ENTER: LATERAL" && yl.left = "NEXT: 2 FLAG LINE" && yl.up = "" && yl.down = "" && yl.clubup = YellowKeyName("b"), "Relief list, Lateral Drop picked: no Closer / Further Back: " . yl.right . " / " . yl.left . " / [" . yl.up . "]")
        ReliefLast := {found: true, at: A_TickCount, opts: [{text: "REHIT", x: 5, y: 5, w: 80, h: 20}, {text: "MULLIGAN", x: 5, y: 40, w: 80, h: 20}]}
        ReliefExpectSel := 1, ReliefExpectTick := A_TickCount
        yl := {}
        for i, m in CheatModel()
            yl[m.id] := m.yellow
        Assert(yl.mulligan = "MULLIGAN + ENTER" && yl.left = "NEXT: 2 MULLIGAN" && yl.right = "ENTER: REHIT" && yl.up = "", "OB with mulligans on: Mulligan button MULLIGAN + ENTER, NEXT: 2 MULLIGAN, ENTER: REHIT")
        ReliefLast := "", ReliefExpectSel := 0
        yl := {}
        for i, m in CheatModel()
            yl[m.id] := m.yellow
        Assert(yl.right = YellowOcrName("DropRehit") && yl.mulligan = "", "Without the relief list the printed names are back")
        ; The sheet on screen follows the highlighted choice (no screen
        ; reads: the OCR lock is held so FN-down reads stand aside).
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        OcrBusy := true, OcrBusySince := A_TickCount
        ReliefLast := fakeRel, ReliefExpectSel := 2
        SetTimer, KeepReliefExpect, 100
        Gosub, KeepReliefExpect
        HandleBoxKeyDown("a")
        Sleep, 750
        cheatText := CheatShownText
        Assert(CheatVisible && InStr(cheatText, "ENTER: FLAG LINE") && InStr(cheatText, "up=CLOSER") && InStr(cheatText, "2 FLAG LINE PICKED") && InStr(cheatText, "HOLD FN"), "Held FN on the relief list: the sheet shows the Flag Line labels: " . cheatText)
        ReliefExpectSel := 1
        Sleep, 800
        cheatText := CheatShownText
        Assert(CheatVisible && InStr(cheatText, "ENTER: LATERAL") && !InStr(cheatText, "CLOSER") && InStr(cheatText, "1 LATERAL PICKED"), "Picking another choice redraws the sheet for it: " . cheatText)
        SetTimer, KeepReliefExpect, Off
        ReliefLast := "", ReliefExpectSel := 0
        Sleep, 800
        cheatText := CheatShownText
        Assert(CheatVisible && !InStr(cheatText, "RELIEF LIST") && !InStr(cheatText, "ENTER:"), "The list closing puts the printed names back: " . cheatText)
        HandleBoxKeyDown("o")
        HandleBoxKeyUp("a")
        OcrBusy := false
        Sleep, 100
        ; ---- v5.3.0: the screen watch's sheets (no screen reads here) ----
        ; Relief list confirmed by the watch: relief buttons need no FN,
        ; Clear View stays on FN (grey), FN prints as FN.
        fakeRel.at := A_TickCount   ; a fresh read (the sheet uses reads under 4 s old)
        ReliefLast := fakeRel, ReliefExpectSel := 2, ReliefExpectTick := A_TickCount
        ReliefWatchUp := true, ReliefNoFn := true
        wl := {}
        for i, l in CheatSheetLabels(CheatModel(), CheatReliefState())
            wl[l.id] := l
        Assert(wl.right.text = "ENTER: FLAG LINE" && wl.up.text = "CLOSER" && wl.down.text = "FURTHER BACK" && wl.clubup.text = "" && wl.resetaim.text = "" && !wl.resetaim.fn && wl.teeleft.text = "REHIT + ENTER", "Relief list without FN: only the relief jobs (no Clear View, no FN ring) [" . wl.right.text . "|" . wl.up.text . "|" . wl.clubup.text . "|" . wl.resetaim.text . "]")
        ReliefWatchUp := false, ReliefLast := ""
        nl := {}
        for i, l in CheatSheetLabels(CheatModel(), CheatReliefState())
            nl[l.id] := l
        Assert(nl.clubup.text = "CLEAR VIEW" && nl.resetaim.text = "FN - HOLD" && nl.resetaim.fn && nl.right.text = "" && nl.left.text = "" && nl.teeleft.text = "", "FN held in play: Clear View and FN only, no relief jobs [" . nl.clubup.text . "|" . nl.right.text . "]")
        ReliefLast := fakeRel, ReliefWatchUp := true
        Assert(ReliefNoFnAction("DropRehit") && ReliefNoFnAction("ReliefZoomIn") && !ReliefNoFnAction(""), "Relief jobs are the ones that switch")
        ReliefWatchUp := false, ReliefLast := "", ReliefExpectSel := 0
        ; Scramble cards (Auto-Pick off, as the screen watch reads them):
        ; the bottom row picks, AIM right takes, the sheet says so.
        ScrambleAutoPick := false
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        sinkWin := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
        cardUses := [{x: sinkWin.x + 200, y: sinkWin.y + 400, w: 40, h: 16}, {x: sinkWin.x + 500, y: sinkWin.y + 400, w: 40, h: 16}]
        ScrambleBoxCards := {uses: cardUses, n: 2, hwnd: sinkWin.hwnd, auto: false, id: "b1"}
        ; no cards on this test window: a press reads the strip, finds no
        ; button word, and the button keeps its own job (C reaches GSPro? no:
        ; checked with a harmless key below); then mark them proven
        ScrambleBoxOkId := "", OcrBusy := false
        Assert(!ScrambleBoxConfirm(ScrambleBoxCards) && ScrambleBoxCards = "", "Cards known by colour only are checked by a small read at the press: none there, the buttons keep their own jobs")
        ScrambleBoxRetry := 0
        ScrambleBoxCards := {uses: cardUses, n: 2, hwnd: sinkWin.hwnd, auto: false, id: "b1"}
        ScrambleBoxOkId := "b1", ScrambleBoxOkTick := A_TickCount + 600000
        Assert(IsObject(ScrambleBoxCardsNow()) && ScrambleBoxPickNow(ScrambleBoxCards) = 0, "Scramble cards known, nothing picked yet")
        HandleBoxKeyDown("c")      ; Tee Left = card 2 (clicks the name, no V/C key)
        HandleBoxKeyUp("c")
        Assert(ScrambleBoxPickNow(ScrambleBoxCards) = 2, "Tee Left picks card 2")
        HandleBoxKeyDown("v")      ; Tee Right = card 3: not on a 2-card screen
        HandleBoxKeyUp("v")
        Assert(ScrambleBoxPickNow(ScrambleBoxCards) = 2, "Card 3 on a 2-card screen changes nothing")
        CheatDraw()
        cheatText := CheatShownText
        Assert(CheatVisible && InStr(cheatText, "SCRAMBLE:  CARD 2 PICKED") && InStr(cheatText, "resetaim=CARD 1|") && InStr(cheatText, "teeleft=CARD 2") && InStr(cheatText, "teeright=|") && InStr(cheatText, "right=TAKE CARD 2") && InStr(cheatText, "NO FN NEEDED") && InStr(cheatText, "clubup=|") && InStr(cheatText, "heatmap=|"), "Scramble sheet: cards along the bottom row, TAKE CARD 2 on AIM right: " . cheatText)
        WinGetPos, scx, scy, scw, , ahk_id %CheatHwnd%
        sg := CheatGeom(sinkWin)
        Assert(Abs(scx + scw - (sinkWin.x + sinkWin.w - sg.pad)) <= 2 && Abs(scy - (sinkWin.y + sg.pad)) <= 2 && CheatPosX = 0 && CheatPosY = 1000, "On the scramble cards the sheet sits top right (its saved spot is bottom left): " . scx . "," . scy)
        px := CheatPixels(CheatHwnd, "scramble")
        CheatHide()
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        HandleBoxKeyDown("a")      ; FN tapped alone = card 1 (no A key)
        HandleBoxKeyUp("a")
        Assert(ScrambleBoxPickNow(ScrambleBoxCards) = 1, "Reset Aim tapped picks card 1")
        SendSecondaryKey("{F6}")    ; markers: F6 / F7 (F10 would open the window menu)
        HandleBoxKeyDown("Right")  ; AIM right takes card 1: the key 1, no arrow
        HandleBoxKeyUp("Right")
        SendSecondaryKey("{F7}")
        Assert(ScrambleBoxCards = "" && ScrambleBoxPick = 0, "AIM right took the card; the screen is done")
        ; Learned cards: the saved form is checked; the name is the top
        ; text line on the card (a lone digit is the card's number badge).
        lp := ScrambleParsePattern("1609|40000,73000,12882203;45000,73000,12882203;60000,73000,4210752;65000,73000,4210752")
        Assert(IsObject(lp) && lp.pts.MaxIndex() = 4 && lp.palette.MaxIndex() = 2 && !IsObject(ScrambleParsePattern("abc")) && !IsObject(ScrambleParsePattern("1609|1,2")) && !IsObject(ScrambleParsePattern("1609|200000,1,1;1,1,1;1,1,1;1,1,1")), "Learned scramble spots: saved form checked")
        nmUses := [{x: 300, y: 600, w: 40, h: 16}, {x: 600, y: 600, w: 40, h: 16}]
        nmLines := [{text: "1", x: 250, y: 450, w: 10, h: 18}, {text: "AL", x: 300, y: 470, w: 40, h: 30}, {text: "210", x: 300, y: 515, w: 45, h: 28}, {text: "ROUGH 2ND", x: 270, y: 560, w: 110, h: 16}, {text: "BOB", x: 595, y: 470, w: 50, h: 30}, {text: "196 yds", x: 330, y: 300, w: 60, h: 16}]
        nm := ScrambleNameFromLines(nmLines, nmUses, 1)
        nm2 := ScrambleNameFromLines(nmLines, nmUses, 2)
        Assert(IsObject(nm) && nm[1] = 320 && nm[2] = 485 && IsObject(nm2) && nm2[1] = 620 && !IsObject(ScrambleNameFromLines("", nmUses, 1)), "Card name spot from the read: AL at 320,485, BOB at 620,485 (badge and scene text skipped)")
        ; Auto-Pick on: the box card wins the vote at zero.
        ScrambleAutoPick := true, ScrambleArmedTick := A_TickCount, ScrambleCoolDown := false, ScrambleMissTicks := 0
        ScrambleLastUses := [{x: sinkWin.x + 100, y: sinkWin.y + 400, w: 40, h: 16}, {x: sinkWin.x + 300, y: sinkWin.y + 400, w: 40, h: 16}, {x: sinkWin.x + 500, y: sinkWin.y + 400, w: 40, h: 16}]
        ScrambleLastHwnd := sinkWin.hwnd
        ScrambleReadsN := {3: 4}, ScrambleVotes := {"3-1": 4}, ScrambleVoteLast := "3-1"
        Assert(ScrambleVoteLeader() = 1, "Auto-Pick's own choice is card 1")
        HandleBoxKeyDown("v")      ; Tee Right = card 3
        HandleBoxKeyUp("v")
        Assert(ScrambleVoteLeader() = 3 && ScrambleBoxPickNow(ScrambleBoxCardsNow()) = 3, "Card 3 picked on the box is the one Auto-Pick takes at zero")
        ScrambleAutoPick := false, ScrambleArmedTick := 0, ScrambleLastUses := "", ScrambleResetReads()
        ScrambleBoxPick := 0
        ; ---- v5.2.1 Mulligan button ----
        ; The box's Ctrl+M reaches GSPro (v5.4.0: as a normal press of
        ; this program's own; the sink logs it between F8 and F9); with
        ; no relief list nothing follows it.
        SendSecondaryKey("{F8}")
        mulBefore := MulliganPressTick
        SendLevel, 1
        SendEvent, ^m
        SendLevel, 0
        Sleep, 1200
        Assert(MulliganPressTick > mulBefore, "The box's Ctrl+M is watched while GSPro is in front")
        SendSecondaryKey("{F9}")
        ; ---- v5.4.0: the Mulligan button's press ----
        ; Bruce's bay, 2026-11-30: with the Remapper running the box's
        ; Mulligan button had to be held or hit many times, also in
        ; play; Ctrl+M on a keyboard worked at once; with the Remapper
        ; closed GSPro took the button more often, not always.  His box
        ; sends Ctrl and M in the same instant.  His ruling: the
        ; Remapper takes that key and gives GSPro a normal press.
        ; (1) Another process sends what such a box sends - Ctrl down,
        ; M down, M up, Ctrl up in ONE SendInput call, nothing between
        ; them, and not AutoHotkey's Send, so this program takes it for
        ; a real key - four times.  GSPro's stand-in must see four M
        ; presses, each held 40 ms or more, each with Ctrl down.
        FileAppend, % "#NoEnv`nSetBatchLines, -1`nSleep, 900`nsz := (A_PtrSize = 8) ? 40 : 28`nko := (A_PtrSize = 8) ? 8 : 4`nVarSetCapacity(inp, sz * 4, 0)`nfor i, k in [[0x11, 0], [0x4D, 0], [0x4D, 2], [0x11, 2]]`n{`nNumPut(1, inp, (i - 1) * sz, ""UInt"")`nNumPut(k[1], inp, (i - 1) * sz + ko, ""UShort"")`nNumPut(k[2], inp, (i - 1) * sz + ko + 4, ""UInt"")`n}`nLoop, 4`n{`nDllCall(""SendInput"", ""UInt"", 4, ""Ptr"", &inp, ""Int"", sz)`nSleep, 500`n}`nExitApp`n", %A_ScriptDir%\tap2.ahk
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        SendSecondaryKey("{F6}")
        mulBefore := MulliganPressTick
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptDir%\tap2.ahk", , , tapPid
        Sleep, 3600
        SendSecondaryKey("{F2}")
        Sleep, 200
        tp := TapParse(A_ScriptDir . "\events.txt")
        FileAppend, % "NOTE: four Ctrl+M presses with no time between their keys (as Bruce's box sends them): GSPro's stand-in saw M held [" . tp.list . "] ms (" . tp.n . " presses, " . tp.bare . " without Ctrl; Ctrl down [" . tp.lead . "] ms before M); the relief follow-up ran: " . (MulliganPressTick > mulBefore) . "`n", % A_ScriptDir . "\checks.txt"
        Assert(tp.n = 4 && tp.min >= 40 && tp.bare = 0, "Four instant Ctrl+M presses (all four key events at once, as the box sends them) reach GSPro as four normal presses: M held [" . tp.list . "] ms, " . tp.n . " presses, " . tp.bare . " without Ctrl")
        Assert(MulliganPressTick > mulBefore, "... and the relief list's follow-up is looked for")
        ; (2) Four 60 ms taps while this program is busy in pieces of
        ; 150 ms (as it is while it copies the screen; it answers
        ; Windows between the pieces): four normal presses again -
        ; late by a piece at most, none lost, none doubled.
        FileAppend, % "#NoEnv`nSetBatchLines, -1`nSleep, 900`nSendLevel, 1`nSetKeyDelay, -1, -1`nLoop, 4`n{`nSendEvent, {Ctrl down}{m down}`nSleep, 60`nSendEvent, {m up}{Ctrl up}`nSleep, 440`n}`nExitApp`n", %A_ScriptDir%\tap.ahk
        WinActivate, GSPro BA Remapper regression target
        WinWaitActive, GSPro BA Remapper regression target, , 2
        SendSecondaryKey("{F6}")
        mulBefore := MulliganPressTick
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptDir%\tap.ahk", , , tapPid
        Sleep, 250
        Loop, 26 {
            DllCall("Sleep", "UInt", 150)       ; busy: nothing is answered
            Sleep, -1                           ; ... then Windows gets its answers
        }
        Sleep, 700
        SendSecondaryKey("{F2}")
        Sleep, 200
        tp := TapParse(A_ScriptDir . "\events.txt")
        FileAppend, % "NOTE: four 60 ms Ctrl+M taps while the program was busy in 150 ms pieces: GSPro's stand-in saw M held [" . tp.list . "] ms (" . tp.n . " presses, " . tp.bare . " without Ctrl; Ctrl down [" . tp.lead . "] ms before M); the relief follow-up ran: " . (MulliganPressTick > mulBefore) . "`n", % A_ScriptDir . "\checks.txt"
        Assert(tp.n = 4 && tp.min >= 40 && tp.bare = 0, "Four 60 ms Ctrl+M taps while the program is busy reach GSPro as four normal presses: M held [" . tp.list . "] ms, " . tp.n . " presses, " . tp.bare . " without Ctrl")
        Assert(MulliganPressTick > mulBefore, "... and the relief list's follow-up is looked for")
        ; (3) A box that sends its Ctrl+M over and over while the button
        ; is held: eight instant ones 40 ms apart are ONE press for GSPro.
        FileAppend, % "#NoEnv`nSetBatchLines, -1`nSleep, 900`nsz := (A_PtrSize = 8) ? 40 : 28`nko := (A_PtrSize = 8) ? 8 : 4`nVarSetCapacity(inp, sz * 4, 0)`nfor i, k in [[0x11, 0], [0x4D, 0], [0x4D, 2], [0x11, 2]]`n{`nNumPut(1, inp, (i - 1) * sz, ""UInt"")`nNumPut(k[1], inp, (i - 1) * sz + ko, ""UShort"")`nNumPut(k[2], inp, (i - 1) * sz + ko + 4, ""UInt"")`n}`nLoop, 8`n{`nDllCall(""SendInput"", ""UInt"", 4, ""Ptr"", &inp, ""Int"", sz)`nSleep, 40`n}`nExitApp`n", %A_ScriptDir%\tap3.ahk
        Sleep, 400
        SendSecondaryKey("{F6}")
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptDir%\tap3.ahk", , , tapPid
        Sleep, 2200
        SendSecondaryKey("{F2}")
        Sleep, 200
        tp := TapParse(A_ScriptDir . "\events.txt")
        Assert(tp.n = 1 && tp.min >= 40 && tp.bare = 0, "A burst of eight instant Ctrl+M 40 ms apart (a box repeating while its button is held) is one normal press for GSPro, sent when the burst is over: M held [" . tp.list . "] ms, " . tp.n . " presses, " . tp.bare . " without Ctrl, Ctrl down [" . tp.lead . "] ms before M")
        ; (4) The same slower than the 60 ms this program waits for the
        ; burst to end: six instant ones 75 ms apart.  The second one
        ; lets go of Ctrl while this program's own Ctrl is down ahead of
        ; its M; the M must still not go down without Ctrl.
        FileAppend, % "#NoEnv`nSetBatchLines, -1`nSleep, 900`nsz := (A_PtrSize = 8) ? 40 : 28`nko := (A_PtrSize = 8) ? 8 : 4`nVarSetCapacity(inp, sz * 4, 0)`nfor i, k in [[0x11, 0], [0x4D, 0], [0x4D, 2], [0x11, 2]]`n{`nNumPut(1, inp, (i - 1) * sz, ""UInt"")`nNumPut(k[1], inp, (i - 1) * sz + ko, ""UShort"")`nNumPut(k[2], inp, (i - 1) * sz + ko + 4, ""UInt"")`n}`nLoop, 6`n{`nDllCall(""SendInput"", ""UInt"", 4, ""Ptr"", &inp, ""Int"", sz)`nSleep, 75`n}`nExitApp`n", %A_ScriptDir%\tap4.ahk
        Sleep, 400
        SendSecondaryKey("{F6}")
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptDir%\tap4.ahk", , , tapPid
        Sleep, 2600
        SendSecondaryKey("{F2}")
        Sleep, 200
        tp := TapParse(A_ScriptDir . "\events.txt")
        Assert(tp.n = 1 && tp.min >= 40 && tp.bare = 0, "A slower burst (six instant Ctrl+M 75 ms apart) is one normal press too, its M never without Ctrl: M held [" . tp.list . "] ms, " . tp.n . " presses, " . tp.bare . " without Ctrl, Ctrl down [" . tp.lead . "] ms before M")
        ; (5) v5.4.1: Button Mapping OFF gives Ctrl+M back to the keyboard.
        ; One instant Ctrl+M from another process between F13 and F14:
        ; GSPro's stand-in gets it as it was sent (M held a few ms, not
        ; this program's 60 ms) - checked in Python.
        Sleep, 400
        Assert(RemapActive, "Mapping is ON before the mapping-OFF Ctrl+M test")
        ToggleRemap()
        SendSecondaryKey("{F13}")
        FileAppend, % "#NoEnv`nSetBatchLines, -1`nSleep, 600`nsz := (A_PtrSize = 8) ? 40 : 28`nko := (A_PtrSize = 8) ? 8 : 4`nVarSetCapacity(inp, sz * 4, 0)`nfor i, k in [[0x11, 0], [0x4D, 0], [0x4D, 2], [0x11, 2]]`n{`nNumPut(1, inp, (i - 1) * sz, ""UInt"")`nNumPut(k[1], inp, (i - 1) * sz + ko, ""UShort"")`nNumPut(k[2], inp, (i - 1) * sz + ko + 4, ""UInt"")`n}`nDllCall(""SendInput"", ""UInt"", 4, ""Ptr"", &inp, ""Int"", sz)`nExitApp`n", %A_ScriptDir%\tap5.ahk
        mulBefore := MulliganPressTick
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptDir%\tap5.ahk", , , tapPid
        Sleep, 1500
        SendSecondaryKey("{F14}")
        offOk := !RemapActive && MulliganPressTick = mulBefore
        ToggleRemap()
        Assert(offOk && RemapActive, "Mapping OFF: the Mulligan hotkey is off and no follow-up is looked for; mapping back ON")
        ; (6) A custom tap key with Ctrl in it (Ctrl+M on Putt) goes out
        ; as a normal press, not in one instant.
        ProfPrimary["putt"] := "^m"
        Sleep, 400
        SendSecondaryKey("{F6}")
        HandleBoxKeyDown("u")
        HandleBoxKeyUp("u")
        Sleep, 300
        SendSecondaryKey("{F2}")
        Sleep, 200
        ProfPrimary.Delete("putt")
        tp := TapParse(A_ScriptDir . "\events.txt")
        Assert(tp.n = 1 && tp.min >= 40 && tp.bare = 0, "A custom tap key with Ctrl in it (Ctrl+M on Putt) reaches GSPro as a normal press: M held [" . tp.list . "] ms, Ctrl down [" . tp.lead . "] ms before it, " . tp.n . " presses, " . tp.bare . " without Ctrl")
        ; (7) Bruce (2026-11-30): his box sends the Windows key with Shot
        ; Cam and Pause after Putt's U.  With mapping ON both are
        ; swallowed (LWin / RWin / Pause hotkeys, there since the first
        ; version), and the box's keys must still reach this program's
        ; own handling.  Custom taps here (Shot Cam F19, Putt F20, Reset
        ; Aim F17; FN + Club Down F18) show on GSPro's stand-in whether
        ; this program handled a key; a J, U, A or K there went past it.
        ; Real keystrokes from another process, each after a marker:
        ;   F21 J down and up at once     F22 J held 60 ms
        ;   F23 Win held round a 60 ms J  F24 U, Pause at once (Putt)
        ;   F15 FN tapped (80 ms)         F16 FN held, Club Down 60 ms
        keep7 := {cdT: SecType["clubdown"], cdV: SecValue["clubdown"]}
        for i, b7 in ["shotcam", "putt", "resetaim"]
            keep7[b7] := ProfPrimary.HasKey(b7) ? ProfPrimary[b7] : ""
        ProfPrimary["shotcam"] := "{F19}", ProfPrimary["putt"] := "{F20}", ProfPrimary["resetaim"] := "{F17}"
        SecType["clubdown"] := "key", SecValue["clubdown"] := "{F18}"
        FileAppend, % "#NoEnv`nSetBatchLines, -1`nSleep, 900`nKeys([[0x84, 0], [0x84, 2]])`nSleep, 50`nKeys([[0x4A, 0], [0x4A, 2]])`nSleep, 700`nKeys([[0x85, 0], [0x85, 2]])`nSleep, 50`nKeys([[0x4A, 0]])`nSleep, 60`nKeys([[0x4A, 2]])`nSleep, 700`nKeys([[0x86, 0], [0x86, 2]])`nSleep, 50`nKeys([[0x5B, 1]])`nSleep, 30`nKeys([[0x4A, 0]])`nSleep, 60`nKeys([[0x4A, 2]])`nSleep, 30`nKeys([[0x5B, 3]])`nSleep, 700`nKeys([[0x87, 0], [0x87, 2]])`nSleep, 50`nKeys([[0x55, 0], [0x55, 2], [0x13, 0], [0x13, 2]])`nSleep, 700`nKeys([[0x7E, 0], [0x7E, 2]])`nSleep, 50`nKeys([[0x41, 0]])`nSleep, 80`nKeys([[0x41, 2]])`nSleep, 700`nKeys([[0x7F, 0], [0x7F, 2]])`nSleep, 50`nKeys([[0x41, 0]])`nSleep, 50`nKeys([[0x4B, 0]])`nSleep, 60`nKeys([[0x4B, 2]])`nSleep, 80`nKeys([[0x41, 2]])`nExitApp`nKeys(list) {`nsz := (A_PtrSize = 8) ? 40 : 28`nko := (A_PtrSize = 8) ? 8 : 4`nVarSetCapacity(inp, sz * list.Length(), 0)`nfor i, k in list`n{`nNumPut(1, inp, (i - 1) * sz, ""UInt"")`nNumPut(k[1], inp, (i - 1) * sz + ko, ""UShort"")`nNumPut(k[2], inp, (i - 1) * sz + ko + 4, ""UInt"")`n}`nDllCall(""SendInput"", ""UInt"", list.Length(), ""Ptr"", &inp, ""Int"", sz)`n}`n", %A_ScriptDir%\tap7.ahk
        Sleep, 400
        FileGetSize, trace7At, % ConfigDir . "\ocr_trace.txt"
        SendSecondaryKey("{F6}")
        f6Note := "F6 sent at " . A_Hour . ":" . A_Min . ":" . A_Sec . "." . A_MSec
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptDir%\tap7.ahk", , , tapPid
        Sleep, 6800
        fnStuck := FnIsDown
        SendSecondaryKey("{F2}")
        Sleep, 200
        SecType["clubdown"] := keep7.cdT, SecValue["clubdown"] := keep7.cdV
        for i, b7 in ["shotcam", "putt", "resetaim"] {
            if (keep7[b7] = "")
                ProfPrimary.Delete(b7)
            else
                ProfPrimary[b7] := keep7[b7]
        }
        FnIsDown := false, FnUsedAsModifier := false, FnLastDownTime := 0
        kc := KeyDownCounts(A_ScriptDir . "\events.txt")
        kcText := "F19 " . kc[130] . ", F20 " . kc[131] . ", F17 " . kc[128] . ", F18 " . kc[129] . ", J " . kc[74] . ", U " . kc[85] . ", A " . kc[65] . ", K " . kc[75] . ", Win " . (kc[91] + kc[92]) . ", Pause " . kc[19] . ", FN stuck " . fnStuck
        FileAppend, % "NOTE: the box's keys as real keystrokes (F21 J at once, F22 J 60 ms, F23 Win round J, F24 U Pause at once, F15 FN tap, F16 FN + Club Down): GSPro's stand-in got key-downs " . kcText . " - in order (ms after F6): " . KeyEventList(A_ScriptDir . "\events.txt") . "`n", % A_ScriptDir . "\checks.txt"
        FileRead, trace7, % ConfigDir . "\ocr_trace.txt"
        FileAppend, % "NOTE: " . f6Note . "; the trace since: " . StrReplace(SubStr(trace7, trace7At + 1, 2500), "`n", " | ") . "`n", % A_ScriptDir . "\checks.txt"
        Assert(kc[130] = 3 && kc[131] = 1 && kc[128] = 1 && kc[129] = 1 && !kc[74] && !kc[85] && !kc[65] && !kc[75] && !kc[91] && !kc[92] && !kc[19] && !fnStuck, "The box's keys as real keystrokes, with the Windows key on Shot Cam and Pause after Putt: every press handled here once, nothing of the box's own gets past, FN not left down (" . kcText . ")")
        ; Recenter's click: the middle of its button.  The reader's box
        ; as it came back on Bruce's screenshot (one line under the word,
        ; 1498,2041 162 x 45) on a button painted from 1984 to 2078: the
        ; click goes to 2031.  No button's edges around the word (one
        ; paint everywhere; paint that changes every few lines): the
        ; box's own middle, as before.
        rp1 := ReliefRecenterPoint({x: 1498, y: 2041, w: 162, h: 45}, Func("RecenterTestPix").Bind(1984, 2078))
        rp2 := ReliefRecenterPoint({x: 1498, y: 2041, w: 162, h: 45}, Func("RecenterTestPix").Bind(0, 99999))
        rp3 := ReliefRecenterPoint({x: 1498, y: 2041, w: 162, h: 45}, Func("RecenterTestPix").Bind(2055, 2070))
        Assert(rp1[1] = 1579 && rp1[2] = 2031 && rp2[2] = 2063 && rp3[2] = 2063, "Recenter is clicked in the middle of its button when the reader's box stands a line too low; without a button's edges, in the box's middle (" . rp1[1] . "," . rp1[2] . " / " . rp2[2] . " / " . rp3[2] . ")")
        Assert(MulliganFollowKeys("").MaxIndex() = "" && MulliganFollowKeys({found: false, opts: []}).MaxIndex() = "" && ReliefKeysText(MulliganFollowKeys({found: true, opts: [{text: "REHIT"}, {text: "MULLIGAN"}]})) = "2 {Enter}" && MulliganFollowKeys({found: true, opts: [{text: "LATERAL DROP"}, {text: "FLAG LINE"}, {text: "REHIT"}]}).MaxIndex() = "", "Mulligan's number and Enter only when Mulligan is a choice")
        ; v5.2.2: a title is the leading capital words of its line, so
        ; GSPro's callout or a map label on the same row (one OCR line)
        ; no longer hides it; off-column titles are dropped.
        Assert(ReliefTitleText("4 MULLIGAN NO STROKE No stroke, re") = "MULLIGAN" && ReliefTitleText("MULLIGAN NO STROKE From your last spot · 475 yd to pin") = "MULLIGAN"
            && ReliefTitleText("3 REHIT +1 From your l") = "REHIT" && ReliefTitleText("1 LATERAL DROP +1") = "LATERAL DROP" && ReliefTitleText("FLAG LINE") = "FLAG LINE"
            && ReliefTitleText("Rough · 472 yd to pin") = "" && ReliefTitleText("RELIEF OPTIONS") = "" && ReliefTitleText("No stroke, replay the shot") = "" && ReliefTitleText("NO STROKE") = "", "Relief titles: leading capital words only")
        water := [{text: "RELIEF OPTIONS", x: 55, y: 300, w: 230, h: 24}
            , {text: "1 LATERAL DROP +1", x: 80, y: 380, w: 650, h: 40}, {text: "Rough · 160 yd to pin", x: 157, y: 430, w: 270, h: 30}
            , {text: "2 FLAG LINE +1", x: 80, y: 530, w: 650, h: 40}, {text: "Rough · 163 yd to pin", x: 157, y: 580, w: 270, h: 30}
            , {text: "3 REHIT +1", x: 80, y: 680, w: 650, h: 40}, {text: "From your last spot · 163 yd to pin", x: 157, y: 730, w: 420, h: 30}
            , {text: "MULLIGAN", x: 900, y: 740, w: 128, h: 40}, {text: "From your last spot · 475 yd to pin", x: 870, y: 790, w: 158, h: 30}
            , {text: "4 MULLIGAN NO STROKE No stroke, re", x: 80, y: 830, w: 948, h: 40}, {text: "Replay the shot, it doesn't count", x: 157, y: 880, w: 380, h: 30}]
        wrel := ReliefParse(water)
        Assert(ReliefNote(wrel) = "4 choices: 1 LATERAL DROP, 2 FLAG LINE, 3 REHIT, 4 MULLIGAN" && ReliefKeysText(MulliganFollowKeys(wrel)) = "4 {Enter}", "Water with the Mulligan callout on card 4's row and beside the panel: 4 choices, Mulligan = 4 Enter (" . ReliefNote(wrel) . ")")
        ob := [{text: "YOUR OPTIONS", x: 55, y: 300, w: 200, h: 24}
            , {text: "1 REHIT +1", x: 80, y: 380, w: 650, h: 40}, {text: "From your last spot · 200 yd to pin", x: 157, y: 430, w: 420, h: 30}
            , {text: "MULLIGAN", x: 900, y: 382, w: 128, h: 40}, {text: "From your last spot · 200 yd to pin", x: 870, y: 432, w: 158, h: 30}]
        orel := ReliefParse(ob)
        Assert(ReliefNote(orel) = "1 choices: 1 REHIT" && !MulliganFollowKeys(orel).MaxIndex(), "OB with a callout title on Rehit's row: the panel column wins, no Mulligan (" . ReliefNote(orel) . ")")
        ; Bruce's trace (2026-11-30): a five-choice list, PLAY IT AS IT
        ; LIES second.  Every job goes by the choice's name, wherever
        ; its number is; Next Option goes round all five.
        five := [{text: "RELIEF OPTIONS", x: 55, y: 300, w: 230, h: 24}
            , {text: "1 LATERAL DROP +1", x: 80, y: 380, w: 650, h: 40}, {text: "Rough · 160 yd to pin", x: 157, y: 430, w: 270, h: 30}
            , {text: "PLAY IT AS IT LIES", x: 157, y: 530, w: 400, h: 40}, {text: "Penalty area · 150 yd to pin", x: 157, y: 580, w: 330, h: 30}
            , {text: "FLAG LINE +1", x: 157, y: 680, w: 573, h: 40}, {text: "Rough · 163 yd to pin", x: 157, y: 730, w: 270, h: 30}
            , {text: "REHIT +1", x: 157, y: 830, w: 573, h: 40}, {text: "From your last spot · 163 yd to pin", x: 157, y: 880, w: 420, h: 30}
            , {text: "MULLIGAN NO STROKE", x: 157, y: 980, w: 573, h: 40}, {text: "Replay the shot, it doesn't count", x: 157, y: 1030, w: 380, h: 30}]
        frel := ReliefParse(five)
        Assert(ReliefNote(frel) = "5 choices: 1 LATERAL DROP, 2 PLAY IT AS IT LIES, 3 FLAG LINE, 4 REHIT, 5 MULLIGAN" && ReliefKeysText(ReliefPlan("Rehit", frel, 1).keys) = "4 {Enter}" && ReliefKeysText(ReliefPlan("ReliefFlagLine", frel, 1).keys) = "3 {Enter}"
            && ReliefKeysText(ReliefPlan("ReliefMulligan", frel, 1).keys) = "5 {Enter}" && ReliefKeysText(MulliganFollowKeys(frel, 2)) = "5 {Enter}" && ReliefKeysText(MulliganFollowKeys(frel, 5)) = "{Enter}"
            && ReliefKeysText(ReliefPlan("NextOption", frel, 4).keys) = "5" && ReliefKeysText(ReliefPlan("NextOption", frel, 5).keys) = "1" && ReliefKeysText(ReliefPlan("MoveForward", frel, 3).keys) = "f" && ReliefKeysText(ReliefPlan("MoveForward", frel, 2).keys) = ""
            && YellowReliefLabel("NextOption", frel, 1) = "NEXT: 2 PLAY IT AS IT LIES" && YellowReliefLabel("DropRehit", frel, 2) = "ENTER: PLAY IT AS IT LIES"
            , "Five choices with PLAY IT AS IT LIES (Bruce's trace): Rehit = 4 Enter, Flag Line = 3 Enter, Mulligan = 5 Enter, Next Option goes round, B / F only on Flag Line (" . ReliefNote(frel) . ")")
        ; A title read in part.  The Windows reader on Bruce's penalty
        ; area screenshot shrunk to 1280 x 796 (2026-11-30, as it came
        ; back): "DROP" for LATERAL DROP, right of its detail line.
        ; v5.4.0 before this: 3 choices, Flag Line first, Rehit = 2.
        part := [{text: "RELIEF OPTIONS", x: 18, y: 111, w: 86, h: 9}, {text: "DROP", x: 98, y: 141, w: 26, h: 13}, {text: "+1", x: 253, y: 151, w: 11, h: 7}, {text: "Rough · 75 yd to pin", x: 56, y: 160, w: 94, h: 10}
            , {text: "FLAG LINE", x: 55, y: 197, w: 46, h: 13}, {text: "+1", x: 253, y: 207, w: 10, h: 7}, {text: "Rough · 95 yd to pin", x: 56, y: 216, w: 94, h: 10}
            , {text: "REHIT", x: 55, y: 253, w: 27, h: 13}, {text: "From your last spot ·", x: 56, y: 272, w: 94, h: 10}, {text: "MULLIGAN", x: 55, y: 308, w: 49, h: 13}
            , {text: "74 yd to pin", x: 156, y: 272, w: 53, h: 11}, {text: "NO STROK", x: 216, y: 318, w: 42, h: 8}, {text: "Replay the shot, it doesn't count", x: 56, y: 328, w: 145, h: 11}]
        prel := ReliefParse(part)
        Assert(ReliefNote(prel) = "4 choices: 1 LATERAL DROP, 2 FLAG LINE, 3 REHIT, 4 MULLIGAN" && prel.opts[1].x = 56 && ReliefKeysText(ReliefPlan("Rehit", prel, 2).keys) = "3 {Enter}" && ReliefKeysText(ReliefPlan("ReliefLateral", prel, 2).keys) = "1 {Enter}" && ReliefKeysText(MulliganFollowKeys(prel, 2)) = "4 {Enter}"
            , "LATERAL DROP read as DROP (1280 x 796, the reader's own lines): still choice 1 by its whole name, Rehit stays 3, Mulligan 4 (" . ReliefNote(prel) . ")")
        ; ... the same title read in two pieces (the second, right of
        ; the title's place, is no choice by itself): one choice with
        ; its whole name, not mended twice; a lone DROP beside the list
        ; (a callout with its own detail line) is not a choice.
        part[2] := {text: "LATERAL", x: 55, y: 141, w: 40, h: 13}
        part.InsertAt(3, {text: "DROP", x: 98, y: 141, w: 26, h: 13})
        prel2 := ReliefParse(part)
        part.Push({text: "DROP", x: 330, y: 225, w: 26, h: 13}, {text: "Rough · 75 yd to pin · 1.0 yd uphill", x: 300, y: 244, w: 180, h: 10})
        prel3 := ReliefParse(part)
        Assert(ReliefNote(prel2) = "4 choices: 1 LATERAL DROP, 2 FLAG LINE, 3 REHIT, 4 MULLIGAN" && ReliefNote(prel3) = ReliefNote(prel2) && ReliefTailName("LINE") = "FLAG LINE" && ReliefTailName("ZONE") = "DROP ZONE" && ReliefTailName("REHIT") = "" && ReliefTailName("LATERAL DROP") = ""
            , "A title read in two pieces is one choice with its whole name; a callout's DROP beside the list is no choice (" . ReliefNote(prel2) . " / " . ReliefNote(prel3) . ")")
        ; Bruce's log (2026-11-24): on water the highlighted Mulligan card
        ; was not read.  Its white-on-blue number starts the line ~1.6
        ; title heights left of the title column; the grey numbers of
        ; the other cards are not read.  v5.2.1 dropped it as off-column.
        hl := [{text: "RELIEF OPTIONS", x: 55, y: 300, w: 230, h: 24}
            , {text: "LATERAL DROP +1", x: 157, y: 380, w: 573, h: 40}, {text: "Rough · 472 yd to pin", x: 157, y: 430, w: 270, h: 30}
            , {text: "FLAG LINE +1", x: 157, y: 530, w: 573, h: 40}, {text: "Rough · 475 yd to pin", x: 157, y: 580, w: 270, h: 30}
            , {text: "REHIT +1", x: 157, y: 680, w: 573, h: 40}, {text: "From your last spot · 475 yd to pin", x: 157, y: 730, w: 420, h: 30}
            , {text: "4 MULLIGAN NO STROKE", x: 92, y: 830, w: 638, h: 42}, {text: "Replay the shot, it doesn't count", x: 157, y: 880, w: 380, h: 30}]
        hrel := ReliefParse(hl)
        Assert(ReliefNote(hrel) = "4 choices: 1 LATERAL DROP, 2 FLAG LINE, 3 REHIT, 4 MULLIGAN" && ReliefKeysText(MulliganFollowKeys(hrel, 4)) = "{Enter}", "Highlighted Mulligan with its number read on its line: still choice 4, Enter takes it (" . ReliefNote(hrel) . ")")
        ; ... and with its detail line lost: the card one spacing below
        ; the last one is the next choice.
        hl.RemoveAt(9)
        hrel := ReliefParse(hl)
        Assert(ReliefNote(hrel) = "4 choices: 1 LATERAL DROP, 2 FLAG LINE, 3 REHIT, 4 MULLIGAN", "Mulligan card without its detail line: still choice 4 (" . ReliefNote(hrel) . ")")
        ; A map label under the panel and off the column is no choice.
        lbl := [{text: "RELIEF OPTIONS", x: 55, y: 300, w: 230, h: 24}
            , {text: "REHIT +1", x: 157, y: 380, w: 573, h: 40}, {text: "From your last spot · 200 yd to pin", x: 157, y: 430, w: 420, h: 30}
            , {text: "MULLIGAN NO STROKE", x: 157, y: 530, w: 573, h: 40}, {text: "Replay the shot, it doesn't count", x: 157, y: 580, w: 380, h: 30}
            , {text: "3 REHIT", x: 330, y: 680, w: 140, h: 36}]
        lrel := ReliefParse(lbl)
        Assert(ReliefNote(lrel) = "2 choices: 1 REHIT, 2 MULLIGAN", "A map label under the panel is not read as a choice (" . ReliefNote(lrel) . ")")
        ; v5.3.0: the box presses a choice by its number, so a choice the
        ; reader missed in the middle of the list keeps its place.
        g1 := {found: true, header: true, opts: [{x: 157, y: 380, w: 300, h: 34, ax: 157, text: "LATERAL DROP"}, {x: 157, y: 676, w: 200, h: 34, ax: 157, text: "REHIT"}]}
        ng := ReliefFillGaps(g1, 2131)
        Assert(ng = 1 && ReliefNote(g1) = "3 choices: 1 LATERAL DROP, 2 (not read), 3 REHIT" && ReliefKeysText(ReliefPlan("Rehit", g1, 0).keys) = "3 {Enter}", "Choices 1 and 3 read, the middle one missed: it keeps its place and Rehit stays 3 (" . ng . ": " . ReliefNote(g1) . " / " . ReliefKeysText(ReliefPlan("Rehit", g1, 0).keys) . ")")
        g2 := {found: true, header: true, opts: [{x: 157, y: 380, w: 300, h: 34, ax: 157, text: "REHIT"}, {x: 157, y: 528, w: 200, h: 34, ax: 157, text: "MULLIGAN"}]}
        ng := ReliefFillGaps(g2, 2131)
        Assert(ng = 0 && ReliefNote(g2) = "2 choices: 1 REHIT, 2 MULLIGAN", "Two choices one step apart: nothing is added (" . ng . ": " . ReliefNote(g2) . ")")
        g3 := {found: true, header: true, opts: [{x: 157, y: 380, w: 300, h: 34, ax: 157, text: "LATERAL DROP"}, {x: 157, y: 528, w: 200, h: 34, ax: 157, text: "FLAG LINE"}, {x: 157, y: 824, w: 200, h: 34, ax: 157, text: "MULLIGAN"}]}
        ng := ReliefFillGaps(g3, 2131)
        Assert(ng = 1 && ReliefNote(g3) = "4 choices: 1 LATERAL DROP, 2 FLAG LINE, 3 (not read), 4 MULLIGAN" && ReliefKeysText(ReliefPlan("ReliefMulligan", g3, 0).keys) = "4 {Enter}", "Choices 1, 2 and 4 read: the third keeps its place and Mulligan stays 4 (" . ng . ": " . ReliefNote(g3) . ")")
        g4 := {found: true, header: true, opts: [{x: 157, y: 380, w: 300, h: 34, ax: 157, text: "REHIT"}, {x: 157, y: 1280, w: 200, h: 34, ax: 157, text: "MULLIGAN"}]}
        ng := ReliefFillGaps(g4, 2131)
        Assert(ng = 0 && g4.opts.MaxIndex() = 2, "Two titles far apart are not a list with holes: nothing is added (" . ng . ": " . ReliefNote(g4) . ")")
        g5 := {found: true, header: true, opts: [{x: 58, y: 142, w: 110, h: 13, ax: 58, text: "LATERAL DROP"}, {x: 58, y: 252, w: 60, h: 13, ax: 58, text: "REHIT"}]}
        ng := ReliefFillGaps(g5, 796)
        Assert(ng = 1 && ReliefNote(g5) = "3 choices: 1 LATERAL DROP, 2 (not read), 3 REHIT", "The same on a 1280 x 796 picture (" . ng . ": " . ReliefNote(g5) . ")")
        ToggleRemap()        ; mapping OFF the way the button / Ctrl+F12 does it
        SendSecondaryKey("{F13}")     ; (v5.4.1: the key is the keyboard's own - checked in Python)
        mulBefore := MulliganPressTick
        SendLevel, 1
        SendEvent, ^m
        SendLevel, 0
        Sleep, 150
        mapOff := !RemapActive
        SendSecondaryKey("{F14}")
        ToggleRemap()
        Assert(mapOff && RemapActive && MulliganPressTick = mulBefore, "Mapping OFF: Ctrl+M is not watched")
        Gui, Main:Show
        WinActivate, ahk_id %MainHwnd%
        WinWaitActive, ahk_id %MainHwnd%, , 2
        mulBefore := MulliganPressTick
        SendLevel, 1
        SendEvent, ^m
        SendLevel, 0
        Sleep, 150
        Assert(MulliganPressTick = mulBefore, "Ctrl+M in the Remapper's own window is not watched")
        ; v5.2.2: GSPro open but another program in front (GSPro can
        ; take Ctrl+M unfocused) - watched; nothing more without a list.
        Run, notepad.exe, %A_WinDir%   ; not the test folder: it must not hold that open
        WinWait, ahk_exe notepad.exe, , 10
        WinActivate, ahk_exe notepad.exe
        WinWaitActive, ahk_exe notepad.exe, , 3
        Sleep, 400      ; a new press: 0.3 s or more after the last Ctrl+M
        mulBefore := MulliganPressTick
        SendLevel, 1
        SendEvent, ^m
        SendLevel, 0
        Sleep, 900
        Assert(MulliganPressTick > mulBefore && WinActive("GSPro BA Remapper regression target"), "Ctrl+M with GSPro open behind another program goes to GSPro (brought to the front); nothing more without the relief list")
        ; v5.3.0: a plain box tap with another program in front: GSPro
        ; comes to the front first and the key lands there (U alone
        ; between the F3 / F4 markers in the key target's log).
        SendSecondaryKey("{F3}")
        WinActivate, ahk_exe notepad.exe
        WinWaitActive, ahk_exe notepad.exe, , 3
        awayFront := WinActive("ahk_exe notepad.exe") ? true : false
        HandleBoxKeyDown("u")      ; tap Putt with Notepad in front
        HandleBoxKeyUp("u")
        Sleep, 250
        Assert(awayFront && WinActive("GSPro BA Remapper regression target"), "A box tap with another program in front brings GSPro to the front first (Notepad was in front: " . awayFront . ")")
        SendSecondaryKey("{F4}")
        WinKill, ahk_exe notepad.exe   ; Ctrl+M typed a line break: no save prompt
        WinWaitClose, ahk_exe notepad.exe, , 5
        ; v5.3.0 ("how does the software know what gspro is? all the time
        ; every time"): another program's window with GSPro in its title is
        ; not the game.  A note named "GSPro notes" in Notepad, maximized
        ; (bigger than the game window) and in front: the game is still the
        ; GSPro window, and a box tap goes there (U alone between F4 / F5).
        FileAppend, a look-alike window title`n, %A_ScriptDir%\GSPro notes.txt
        Run, notepad.exe "%A_ScriptDir%\GSPro notes.txt", %A_WinDir%
        WinWait, GSPro notes ahk_exe notepad.exe, , 10
        likeHwnd := WinExist("GSPro notes ahk_exe notepad.exe")
        WinMaximize, ahk_id %likeHwnd%
        WinActivate, ahk_id %likeHwnd%
        WinWaitActive, ahk_id %likeHwnd%, , 3
        WinGetTitle, likeTitle, ahk_id %likeHwnd%
        sinkHwnd := WinExist("GSPro BA Remapper regression target")
        likeGame := GsproWinRect(GSProWinNeedle, GSProWinExclude)
        WinGetPos, , , likeW, likeH, ahk_id %likeHwnd%
        Assert(likeHwnd && InStr(likeTitle, "GSPro") && GsproLookAlike(likeHwnd) && !GsproIsGame(likeHwnd) && GsproIsGame(sinkHwnd) && !GsproLookAlike(sinkHwnd), "A Notepad window titled '" . likeTitle . "' (" . likeW . " x " . likeH . ") is a look-alike, not the game " . WinNote(likeHwnd, false))
        Assert(WinActive("ahk_id " . likeHwnd) && !GsproIsFront() && likeGame.found && likeGame.hwnd = sinkHwnd && likeW * likeH > likeGame.w * likeGame.h, "With the bigger look-alike in front, the game is still the GSPro window (found: " . likeGame.title . ")")
        HandleBoxKeyDown("u")      ; tap Putt with the look-alike in front
        HandleBoxKeyUp("u")
        Sleep, 250
        Assert(WinActive("ahk_id " . sinkHwnd), "A box tap with a look-alike 'GSPro' window in front goes to the real GSPro window")
        SendSecondaryKey("{F5}")
        WinKill, ahk_id %likeHwnd%
        WinWaitClose, ahk_id %likeHwnd%, , 5
        ; Builder test mode: box presses show what they do, nothing is sent.
        Gosub, ShowBuilder
        GuiControl, Builder:, BuilderTest, 1
        BuilderTestMode := true
        WinActivate, ahk_id %BuilderHwnd%
        WinWaitActive, ahk_id %BuilderHwnd%, , 2
        HandleBoxKeyDown("a")
        HandleBoxKeyDown("i")
        GuiControlGet, testStatus, Builder:, BuilderStatus
        Assert(InStr(testStatus, "FN + Club Up") && InStr(testStatus, "Clear View") && InStr(testStatus, "nothing sent"), "Builder test mode shows FN + Club Up: " . testStatus)
        HandleBoxKeyUp("i")
        HandleBoxKeyUp("a")
        HandleBoxKeyDown("v")
        GuiControlGet, testStatus, Builder:, BuilderStatus
        Assert(InStr(testStatus, "Tee Right") && InStr(testStatus, "custom tap"), "Builder test mode shows the custom tap: " . testStatus)
        HandleBoxKeyUp("v")
        HandleBoxKeyDown("a")
        HandleBoxKeyUp("a")
        GuiControlGet, testStatus, Builder:, BuilderStatus
        Assert(InStr(testStatus, "Reset Aim tapped alone"), "Builder test mode shows FN tapped alone: " . testStatus)
        BuilderTestMode := false
        Gosub, BuilderClose
        ; Typing in the app's own text box gets the plain box keys.
        Gui, PassTest:New, +AlwaysOnTop +HwndPassHwnd, Pass-through test
        Gui, PassTest:Add, Edit, w200 vPassEdit
        Gui, PassTest:Show, w240 h80
        WinActivate, ahk_id %PassHwnd%
        WinWaitActive, ahk_id %PassHwnd%, , 2
        ControlFocus, Edit1, ahk_id %PassHwnd%
        HandleBoxKeyDown("y")
        HandleBoxKeyUp("y")
        HandleBoxKeyDown("k")
        HandleBoxKeyUp("k")
        Sleep, 150
        GuiControlGet, passText, PassTest:, PassEdit
        Gui, PassTest:Destroy
        Assert(passText = "yk", "Typing in the app's own text box gets the plain box keys: " . passText)
        ; Layout check
        ResetProfile()
        SecType["shotcam"] := "click", SecX["shotcam"] := 0, SecY["shotcam"] := 0
        ProfPrimary["teeright"] := "c"
        joined := ""
        for i, n in ProfileCheck()
            joined .= n . "|"
        Assert(InStr(joined, "Shot Cam: Taught Screen Click has no position") && InStr(joined, "Tee Left and Tee Right both tap C"), "Layout check finds an empty screen click and a doubled tap: " . joined)
        ; Export / Import: a round trip keeps everything; a hostile file only keeps plain keys.
        ResetProfile()
        FnButtonId := "shotcam"
        SecType["clubup"] := "key", SecValue["clubup"] := "^+{F7}"
        SecType["left"] := "ocr", SecValue["left"] := "ReliefChoice2"
        SecType["heatmap"] := "seq", SecValue["heatmap"] := "300:2|{Enter}"
        SecType["putt"] := "click", SecX["putt"] := 640, SecY["putt"] := 360
        ProfPrimary["teeright"] := "x"
        SaveProfile("Export Source")
        ProfileList.Push("Export Source")
        expFile := A_ScriptDir . "\layout-test.baprofile"
        Assert(ExportProfile("Export Source", expFile), "Profile exported to a .baprofile file")
        imp := ImportProfileFile(expFile)
        Assert(imp.name = "Export Source (imported)", "Import picks a free name: " . imp.name)
        LoadProfile(imp.name)
        Assert(FnButtonId = "shotcam" && SecValue["clubup"] = "^+{F7}" && SecValue["left"] = "ReliefChoice2" && SecValue["heatmap"] = "300:2|{Enter}" && SecX["putt"] = 640 && ProfPrimary["teeright"] = "x" && imp.notes.MaxIndex() = 1, "Import keeps every function and notes the screen click from another PC")
        hostile := A_ScriptDir . "\hostile.baprofile"
        if (FileExist(hostile))
            FileDelete, %hostile%
        FileAppend, % "[BA Remapper]`nName=Basic Secondary`n[Profile]`nFnButtonId=mulligan`nheatmap_Type=key`nheatmap_Value={Click 100 100}`nputt_Type=seq`nputt_Value=100:{LWin}`nflyover_Type=ocr`nflyover_Value=RunAnything`nclubup_Type=key`nclubup_Value=#r`nteeleft_Primary={Raw}abc`nclubdown_Type=key`nclubdown_Value=b`n", %hostile%
        imp2 := ImportProfileFile(hostile)
        Assert(imp2.name = "Basic Secondary (imported)" && imp2.notes.MaxIndex() >= 6, "Hostile import renamed off the preset and every unsafe entry noted: " . imp2.name . " " . imp2.notes.MaxIndex())
        LoadProfile(imp2.name)
        okHostile := (FnButtonId = "resetaim") && !SecType.HasKey("heatmap") && !SecType.HasKey("putt") && !SecType.HasKey("flyover") && !SecType.HasKey("clubup") && !ProfPrimary.HasKey("teeleft") && SecValue["clubdown"] = "b"
        Assert(okHostile, "Hostile import keeps only the plain key")
        ; v5.4.1: screen layouts in an import are checked the same way
        scrImp := A_ScriptDir . "\screens.baprofile"
        if FileExist(scrImp)
            FileDelete, %scrImp%
        FileAppend, % "[BA Remapper]`nName=Screens Test`n[Profile]`nFnButtonId=resetaim`n[Scout]`nputt=Grid`nheatmap=RunAnything`nevil=Grid`nflyover={Click 1 1}`nteeleft=none`n[Scramble]`nputt=Card1`nright=Take`n[Labels]`nscout_putt=My Pin`nscout_evil=X`nfoo=bar`nplay_heatmap=ABCDEFGHIJKLMNOPQRSTUVWXYZ`nplay_mulligan=X`n", %scrImp%
        imp3 := ImportProfileFile(scrImp)
        nb := 0
        for i, n in imp3.notes
            nb += InStr(n, "SCOUT") ? 1 : 0
        LoadProfile(imp3.name)
        okScr := ScreenCustom("scout") && ScreenJob("scout", "putt") = "Grid" && ScreenJob("scout", "heatmap") = "own" && ScreenJob("scout", "flyover") = "own" && ScreenJob("scout", "teeleft") = "none"
            && ScreenCustom("scramble") && ScreenJob("scramble", "putt") = "Card1" && ScreenJob("scramble", "resetaim") = "own" && !ScreenCustom("relief") && nb = 3
        Assert(okScr, "Imported screen layouts keep only known buttons and jobs (" . nb . " SCOUT lines left out: " . imp3.notes.MaxIndex() . " notes)")
        nl := 0
        for i, n in imp3.notes
            nl += InStr(n, "Labels") ? 1 : 0
        Assert(LabelGet("scout", "putt") = "My Pin" && LabelGet("play", "heatmap") = "ABCDEFGHIJKLMNOPQ" && LabelGet("play", "mulligan") = "" && nl = 3, "Imported labels: plain text, 17 letters, known buttons only (" . nl . " lines left out)")
        ; Export carries the screen layouts and the labels (5.4.0's
        ; export left screen sections out - there were none then)
        expFile := A_ScriptDir . "\screens-export.baprofile"
        if FileExist(expFile)
            FileDelete, %expFile%
        expOk := ExportProfile(imp3.name, expFile)
        IniRead, exScout, %expFile%, Scout, putt, x
        IniRead, exScr, %expFile%, Scramble, putt, x
        IniRead, exLab, %expFile%, Labels, scout_putt, x
        Assert(expOk && exScout = "Grid" && exScr = "Card1" && exLab = "My Pin", "Export carries the screen layouts and the labels [" . exScout . "|" . exScr . "|" . exLab . "]")
        LoadProfile("Basic Secondary")
        Assert(!ScreenCustom("scout") && ScreenJob("scout", "putt") = "GoToPin", "Basic Secondary always has the Basic layouts")
        LoadProfile("Basic Secondary")
        if (RemapActive)
            ToggleRemap()
        Sleep, 300
        Process, Close, %sinkPid%
        ActiveProfile := "Regression Copy"
        StartupProfile := "Basic Secondary"
        SaveSettings()
        FileAppend, % "PASS: UI, profile, reset, scrollbar and FN runtime checks`n", % A_ScriptDir . "\result.txt"
        Gosub, DoFullExit
    } catch failure {
        Process, Close, %sinkPid%
        FileAppend, % "FAIL: " . failure.Message . " (line " . failure.Line . ")`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
Return

; Repeats until the dialog is up: on a slow runner the InputBox can
; take longer than one tick to appear (main run 44010896827 hung).
KeepReliefExpect:
    ReliefExpectTick := A_TickCount
    if (IsObject(ReliefLast))
        ReliefLast.at := A_TickCount
Return

FillCopyName:
    if (!WinExist("Customize a Copy"))
        Return
    SetTimer, FillCopyName, Off
    ControlSetText, Edit1, Regression Copy, Customize a Copy
    ControlClick, Button1, Customize a Copy
Return

CloseFnNotice:
    if (!WinExist("FN Button"))
        Return
    SetTimer, CloseFnNotice, Off
    ControlClick, Button1, FN Button
Return

; Capture the cheat sheet from the screen and count its grey button,
; yellow print and yellow FN-button pixels.  Its capture exclusion is
; lifted for the capture, the way CapturePreview does it.
CheatPixels(hwnd, name := "") {
    WinGetPos, wx, wy, w, h, ahk_id %hwnd%
    DllCall("SetWindowDisplayAffinity", "Ptr", hwnd, "UInt", 0)
    DllCall("dwmapi\DwmFlush")
    Sleep, 150
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    mdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    bmp := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", w, "Int", h, "Ptr")
    old := DllCall("SelectObject", "Ptr", mdc, "Ptr", bmp, "Ptr")
    DllCall("BitBlt", "Ptr", mdc, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", scr, "Int", wx, "Int", wy, "UInt", 0x40CC0020)
    DllCall("SetWindowDisplayAffinity", "Ptr", hwnd, "UInt", 0x11)
    out := {yellow: 0, button: 0, fnyellow: 0}
    y := 0
    while (y < h) {
        x := 0
        while (x < w) {
            c := DllCall("GetPixel", "Ptr", mdc, "Int", x, "Int", y, "UInt")
            r := c & 0xFF, g := (c >> 8) & 0xFF, b := (c >> 16) & 0xFF
            if (r > 215 && g > 165 && b < 90) {
                out.yellow += 1
                if (x < w * 0.25 && y > h * 0.72)
                    out.fnyellow += 1
            }
            if (r > 200 && g > 190 && b > 165 && r >= b && r - b < 50)
                out.button += 1
            x += 3
        }
        y += 3
    }
    if (name != "") {
        ; the sheet as drawn, for the verification artifacts
        VarSetCapacity(bi, 40, 0)
        NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int"), NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
        VarSetCapacity(px, w * h * 4, 0)
        DllCall("SelectObject", "Ptr", mdc, "Ptr", old, "Ptr")
        DllCall("GetDIBits", "Ptr", mdc, "Ptr", bmp, "UInt", 0, "UInt", h, "Ptr", &px, "Ptr", &bi, "UInt", 0)
        SaveDibBmp(A_ScriptDir . "\cheat-" . name . ".bmp", &px, w, h)
    } else {
        DllCall("SelectObject", "Ptr", mdc, "Ptr", old, "Ptr")
    }
    DllCall("DeleteObject", "Ptr", bmp)
    DllCall("DeleteDC", "Ptr", mdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    return out
}

; A button's flat paint from row y0 to row y1, another paint outside.
RecenterTestPix(y0, y1, x, y) {
    return (y >= y0 && y <= y1) ? 0x3B291E : 0x2A170F
}

; The Ctrl+M presses GSPro's stand-in saw between the last F6 marker
; and the F2 after it: {n, min, list (ms each M was held), bare (M
; presses without Ctrl down), lead (ms Ctrl was down before each M)}.
; Key-down counts by key code between the last F6 and the next F2 of
; GSPro's stand-in.
KeyDownCounts(file) {
    FileRead, kdEvents, %file%
    c := {}, on := false
    Loop, Parse, kdEvents, `n, `r
    {
        ev := StrSplit(A_LoopField, ",")
        if (ev.Length() < 3)
            continue
        dn := (ev[2] = 256 || ev[2] = 260)
        if (ev[3] = 117 && dn)
            c := {}, on := true
        else if (ev[3] = 113)
            on := false
        else if (on && dn)
            c[ev[3] + 0] := (c.HasKey(ev[3] + 0) ? c[ev[3] + 0] : 0) + 1
    }
    return c
}

; Every key event between the last F6 and the next F2, in order:
; "F19+ 12" = F19 down 12 ms after F6 ("-" up, "s" a system key).
KeyEventList(file) {
    static names := {128: "F17", 129: "F18", 130: "F19", 131: "F20", 132: "F21", 133: "F22", 134: "F23", 135: "F24", 126: "F15", 127: "F16", 65: "A", 75: "K", 74: "J", 85: "U", 91: "LWin", 92: "RWin", 19: "Pause", 17: "Ctrl", 162: "LCtrl", 163: "RCtrl", 255: "vkFF", 232: "vkE8"}
    FileRead, klEvents, %file%
    out := "", on := false, t0 := 0
    Loop, Parse, klEvents, `n, `r
    {
        ev := StrSplit(A_LoopField, ",")
        if (ev.Length() < 3)
            continue
        dn := (ev[2] = 256 || ev[2] = 260)
        if (ev[3] = 117 && dn) {
            out := "", on := true, t0 := ev[1]
            continue
        }
        if (ev[3] = 113) {
            on := false
            continue
        }
        if (!on)
            continue
        k := ev[3] + 0
        out .= (names.HasKey(k) ? names[k] : "vk" . k) . (dn ? "+" : "-") . ((ev[2] = 260 || ev[2] = 261) ? "s" : "") . " " . (ev[1] - t0) . ", "
    }
    return out
}

TapParse(file) {
    FileRead, tapEvents, %file%
    res := {n: 0, min: 9999, list: "", bare: 0, lead: ""}
    tapOn := false, mDown := 0, ctrl := false, ctrlAt := 0
    Loop, Parse, tapEvents, `n, `r
    {
        ev := StrSplit(A_LoopField, ",")
        if (ev.Length() < 3)
            continue
        dn := (ev[2] = 256 || ev[2] = 260), up := (ev[2] = 257 || ev[2] = 261)
        if (ev[3] = 117 && dn) {
            res := {n: 0, min: 9999, list: "", bare: 0, lead: ""}
            tapOn := true, mDown := 0
        } else if (ev[3] = 113) {
            tapOn := false
        } else if (ev[3] = 17) {
            if (dn && !ctrl)
                ctrlAt := ev[1]
            ctrl := dn ? true : (up ? false : ctrl)
        } else if (tapOn && ev[3] = 77 && dn && !mDown) {
            mDown := ev[1]
            if (!ctrl)
                res.bare += 1
            else
                res.lead .= (ev[1] - ctrlAt) . " "
        } else if (tapOn && ev[3] = 77 && up && mDown) {
            res.n += 1, res.list .= (ev[1] - mDown) . " ", res.min := Min(res.min, ev[1] - mDown), mDown := 0
        }
    }
    return res
}

Assert(ok, message) {
    if (!ok)
        throw Exception(message)
    FileAppend, % "PASS: " . message . "`n", % A_ScriptDir . "\checks.txt"
}

CaptureWindow(hwnd, name) {
    DllCall("RedrawWindow", "Ptr", hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185)
    Sleep, 100
    WinGetPos, , , w, h, ahk_id %hwnd%
    dc := DllCall("GetDC", "Ptr", 0, "Ptr")
    memory := DllCall("CreateCompatibleDC", "Ptr", dc, "Ptr")
    VarSetCapacity(info, 40, 0)
    NumPut(40, info, 0, "UInt"), NumPut(w, info, 4, "Int"), NumPut(-h, info, 8, "Int")
    NumPut(1, info, 12, "UShort"), NumPut(32, info, 14, "UShort")
    bitmap := DllCall("CreateDIBSection", "Ptr", dc, "Ptr", &info, "UInt", 0, "Ptr*", pixels, "Ptr", 0, "UInt", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", memory, "Ptr", bitmap, "Ptr")
    DllCall("PrintWindow", "Ptr", hwnd, "Ptr", memory, "UInt", 2)
    SaveDibBmp(A_ScriptDir . "\" . name . ".bmp", pixels, w, h)
    DllCall("SelectObject", "Ptr", memory, "Ptr", old)
    DllCall("DeleteObject", "Ptr", bitmap)
    DllCall("DeleteDC", "Ptr", memory)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", dc)
}
'''

PROGRAM = r'''
ProgramSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    try {
        Assert(RegExMatch(LaunchParent, "i)^python"), "Parent program read from Windows: " . LaunchParent)
        Assert(LaunchHow = "program" && !isStartupLaunch, "No argument from a program is a program launch")
        Assert(RemapActive, "Opened by a program turns mapping on")
        Assert(!DllCall("IsWindowVisible", "Ptr", MainHwnd), "Opened by a program stays in the tray")
        Assert(ActiveProfile = "Basic Secondary", "Opened by a program loads the startup profile")
        Assert(LaunchMode([], "explorer.exe") = "hand" && LaunchMode([], "EXPLORER.EXE") = "hand", "Desktop, Start menu or taskbar open shows the window")
        Assert(LaunchMode([], "BayLauncher.exe") = "program" && LaunchMode([], "") = "program", "BayLauncher or an unknown opener stays in the tray")
        Assert(LaunchMode(["/startup"], "explorer.exe") = "startup" && LaunchMode(["/show"], "BayLauncher.exe") = "show", "Arguments decide before the opener")
        ToggleRemap()
        Assert(!RemapActive, "Mapping turned off by hand")
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptFullPath%", , , againPid
        Process, WaitClose, %againPid%, 10
        Assert(!ErrorLevel, "Second program launch exits")
        Sleep, 1200
        Assert(RemapActive, "A program opening it again turns mapping back on")
        Assert(!DllCall("IsWindowVisible", "Ptr", MainHwnd), "A program opening it again does not pop the window up")
        Run, "%A_AhkPath%" /ErrorStdOut "%A_ScriptFullPath%" /show, , , showPid
        Process, WaitClose, %showPid%, 10
        Assert(!ErrorLevel, "Second /show launch exits")
        Sleep, 1200
        Assert(DllCall("IsWindowVisible", "Ptr", MainHwnd), "Opening it again with /show brings the window up")
        Assert(RemapActive, "Showing the window leaves mapping on")
        FileRead, launches, % ConfigDir . "\launch_log.txt"
        Assert(InStr(launches, "opened-by-program") && RegExMatch(launches, "i)from python") && RegExMatch(launches, "i)from AutoHotkey"), "Launch log names the opener")
        ActiveProfile := "Regression Copy"
        SaveSettings()
        FileAppend, % "PASS: program launch, reopen signals and launch log`n", % A_ScriptDir . "\result.txt"
        Gosub, DoFullExit
    } catch failure {
        FileAppend, % "FAIL: " . failure.Message . "`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
Return
'''

BOOT = r'''
BootSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    try {
        Assert(isStartupLaunch, "Startup argument recognized")
        Assert(RemapActive, "Windows startup turns mapping on")
        Assert(ActiveProfile = "Basic Secondary", "Startup loads the separate startup profile")
        Assert(!DllCall("IsWindowVisible", "Ptr", MainHwnd), "Startup stays hidden in tray")
        FileAppend, % "PASS: startup profile and hidden launch`n", % A_ScriptDir . "\result.txt"
        Gosub, DoFullExit
    } catch failure {
        FileAppend, % "FAIL: " . failure.Message . "`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
Return
'''

FACTORY = r'''
FactorySmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    FileAppend, factory test started`n, % A_ScriptDir . "\factory-checks.txt"
    Gosub, ShowFactoryReset
    SetTimer, AcceptFactoryNotice, 150
    FileAppend, factory dialog opened`n, % A_ScriptDir . "\factory-checks.txt"
    Gosub, FactoryConfirm
    ExitApp, 1
Return
AcceptFactoryNotice:
    WinGetTitle, noticeTitle, A
    WinGetText, noticeText, A
    if (noticeTitle != lastNoticeTitle)
        FileAppend, % "Active: " . noticeTitle . " | " . noticeText . "`n", % A_ScriptDir . "\factory-checks.txt"
    lastNoticeTitle := noticeTitle
    if (!factoryCaptured) {
        CaptureWindow(WinExist("A"), "factory-dialog")
        factoryCaptured := true
    }
    if WinExist("Backup Failed") {
        FileAppend, % "FAIL: backup dialog reported failure`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
    ; The two explicit confirmation/result dialogs have this exact
    ; title. The parent settings dialog starts with "BA Remapper".
    ControlClick, Button1, Factory Reset
Return
'''


SCRAMBLE = r'''
ScrambleSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    SetTimer, OcrWarmup, Off
    SetTimer, ScreenWatchTick, Off
    ScreenWatchOn := false
    fails := 0
    try {
        q := Chr(34)
        rs := Chr(0x2019), rd := Chr(0x201D), pr := Chr(0x2032), pd := Chr(0x2033)
        ; ---- single distance reads -> inches, in this exact build ----
        cases := [["28' 0" . q, 1, 336], ["29' 7" . q, 1, 355], ["141 7" . q, 1, 175], ["291 7" . q, 1, 355]
            , ["33110" . q, 1, 406], ["28' O" . q, 1, 336], ["9l 7u", 1, 115], ["0' 6" . q, 1, 6]
            , ["14" . rs . "7" . rd, 1, 175], ["141 7" . rd, 1, 175], ["33110" . rd, 1, 406], ["14" . pr . " 7" . pd, 1, 175]
            , ["291 71'", 1, 355], ["29' 71" . q, 1, 355], ["28'", 1, 336], ["5' 11" . q, 1, 71], ["33110", 1, -1], ["9' 74" . q, 1, -1]
            , ["189", 0, 6804], ["8", 0, 288], ["15", 0, 540], ["!4E", 0, -1], ["l 87", 0, 3132]]
        cases.Push(["100'", 1, 1200], ["111'", 1, 1332], ["199'", 1, 2388], ["100 '", 1, 1200])
        cases.Push(["100" . rs, 1, 1200], ["111" . pr, 1, 1332], ["100' 0" . q, 1, 1200])
        cases.Push(["291 71" . rs, 1, 355], ["8'", 0, 96], ["8", 1, 96], ["8", 0, 288])
        cases.Push(["200'", 1, -1], ["200l 7u", 1, -1], ["200l Ou", 1, -1], ["199l 7u", 1, 2395])
        for i, c in cases {
            got := ScrambleParseDistance(c[1], c[2])
            ScrambleNote((got = c[3]) ? "PASS" : "FAIL", "parse [" . c[1] . "] " . (c[2] ? "green" : "yards") . " -> " . got . " (want " . c[3] . ")")
            if (got != c[3])
                fails += 1
        }
        ; The recovery rectangle follows GSPro, including negative
        ; desktop origins, and never extends outside its client area.
        band := ScrambleCardBand({x: -1920, y: -400, w: 1920, h: 1080})
        bandOk := (band.x = -1920 && band.y = 86 && band.w = 1920 && band.h = 508)
        ScrambleNote(bandOk ? "PASS" : "FAIL", "card strip preserves negative monitor coordinates")
        if (!bandOk)
            fails += 1
        if (A_Args[1] = "ocr") {
            ; ---- real Windows OCR on rendered scramble cards ----
            sc := []
            sc.Push({name: "three cards first 150 / 98 / 121", want: 2, cards: [["JIM", "150", "ROUGH   2ND"], ["TOM", "98", "FAIRWAY   2ND"], ["SUE", "121", "FAIRWAY   2ND"]]})
            sc.Push({name: "putting green 28' 0 vs 29' 7", want: 1, cards: [["CARTER", "28' 0" . q, "GREEN   4TH"], ["AL", "29' 7" . q, "GREEN   4TH"]]})
            sc.Push({name: "green 14' 7 vs 9' 11", want: 2, cards: [["CARTER", "14' 7" . q, "GREEN   3RD"], ["AL", "9' 11" . q, "GREEN   3RD"]]})
            sc.Push({name: "around the green: lone 8 yds fringe vs 13 yds rough", want: 1, cards: [["CARTER", "8", "FRINGE   4TH"], ["AL", "13", "ROUGH   4TH"]]})
            sc.Push({name: "green 9' 2 beats fringe 3 yds", want: 2, cards: [["CARTER", "3", "FRINGE   4TH"], ["AL", "9' 2" . q, "GREEN   4TH"]]})
            sc.Push({name: "yards: fairway 2nd 179 beats tee 3rd 363", want: 2, cards: [["CARTER", "363", "TEE   3RD"], ["AL", "179", "FAIRWAY   2ND"]]})
            sc.Push({name: "three cards 212 / 87 / 143", want: 2, cards: [["AL", "212", "FAIRWAY   2ND"], ["ADY", "87", "FAIRWAY   2ND"], ["BOB", "143", "FAIRWAY   2ND"]]})
            sc.Push({name: "four cards 212 / 87 / 143 / 98", want: 2, cards: [["AL", "212", "FAIRWAY   2ND"], ["ADY", "87", "FAIRWAY   2ND"], ["BOB", "143", "ROUGH   2ND"], ["JIM", "98", "ROUGH   2ND"]], cw: 200, gap: 30})
            sc.Push({name: "green feet only 100 vs 99", want: 2, cards: [["AL", "100'", "GREEN   3RD"], ["BOB", "99'", "GREEN   3RD"]]})
            sc.Push({name: "fewest strokes beats green preference", want: 2, cards: [["AL", "1' 0" . q, "GREEN   3RD"], ["BOB", "100", "FAIRWAY   2ND"]]})
            ; GSPro's late-2026 update labels the card button "Select":
            ; every scenario again with that word.
            scCount := sc.MaxIndex()
            Loop, %scCount% {
                o := sc[A_Index]
                sc.Push({name: o.name . " [Select button]", want: o.want, cards: o.cards, cw: o.HasKey("cw") ? o.cw : 210, gap: o.HasKey("gap") ? o.gap : 50, word: "Select"})
            }
            for i, s in sc {
                ShowCards(s.cards, s.HasKey("cw") ? s.cw : 210, s.HasKey("gap") ? s.gap : 50, false, s.HasKey("word") ? s.word : "USE")
                ScrambleResetReads()
                seen := ""
                Loop, 3 {
                    scan := ScrambleRecoverCards(ScanWinClient(GSProWinNeedle, GSProWinExclude))
                    uses := ScrambleButtons(scan)
                    n := uses.MaxIndex()
                    lc := scan.lines.MaxIndex()
                    seen .= (seen = "" ? "" : ",") . (scan.found ? (lc = "" ? 0 : lc) . " lines/" . (n = "" ? 0 : n) . " USE in " . scan.win.title . " " . scan.win.w . "x" . scan.win.h . "@" . scan.win.x . "," . scan.win.y . (scan.win.hwnd = SmokeCardsHwnd ? "" : " (NOT the test window)") : "no GSPro window")
                    w := (n >= 2) ? ScrambleDecide(scan, uses, "", true) : 0
                    ScrambleCountRead(n, w)
                    Sleep, 150
                }
                pick := ScrambleVoteLeader()
                if ((lc = "" || lc = 0) && !InStr(s.name, "three cards")) {
                    ; Nothing read at all: is the window painted, and does a
                    ; smaller or enlarged read of one card see anything?
                    PixelGetColor, pc1, 240, 150, RGB
                    PixelGetColor, pc2, 240, 325, RGB
                    PixelGetColor, pc3, 50, 50, RGB
                    part := OcrRegion(135, 100, 210, 290)
                    big := OcrRegionScaled(135, 100, 210, 290, 2)
                    full := ScanScreen()
                    ScrambleNote("INFO", "0 lines: pixels card=" . pc1 . " use=" . pc2 . " bg=" . pc3 . "; one-card read " . Cnt(part.lines) . " lines [" . StrReplace(part.text, "`n", " / ") . "]; 2x read " . Cnt(big.lines) . " lines; whole screen " . Cnt(full.lines) . " lines [" . SubStr(StrReplace(full.text, "`n", " / "), 1, 300) . "]")
                }
                OcrDumpMiss("OCR scenario " . i . ": " . s.name, scan, "ocr_scenario_" . i . ".txt")
                CaptureWindow(SmokeCardsHwnd, "ocr_scenario_" . i)
                reads := ""
                lr := ScrambleLastRead
                if (IsObject(lr)) {
                    for k, cd in lr.cards
                        reads .= "  card " . k . ": " . cd.lie . " shot " . cd.shot . " dist " . cd.dist . " [" . cd.distRaw . "]"
                }
                ScrambleNote((pick = s.want) ? "PASS" : "FAIL", "OCR " . s.name . ": picked " . pick . " (want " . s.want . ", " . ScrambleVoteSummary() . "; reads saw " . seen . ")" . reads)
                if (pick != s.want)
                    fails += 1
            }
            ; ---- known Windows OCR behavior (2026-10-27, windows-latest) ----
            ; With 3 or 4 cards side by side, a read of the WHOLE window
            ; returned none of the card text (0 lines with no HUD; only the
            ; HUD lines with it), while a read of just the card strip, or of
            ; the window in halves/thirds/quarters, found every card.  Two
            ; cards read fine either way.  Not confirmed on a live GSPro
            ; screen.  Recorded here so a change in that behavior shows up.
            c4 := [["CARTER", "212", "FAIRWAY   2ND"], ["AL", "87", "FAIRWAY   2ND"], ["BOB", "143", "ROUGH   2ND"], ["JIM", "98", "ROUGH   2ND"]]
            exps := [["2 cards + HUD", [c4[1], c4[2]], 210, 50, true], ["3 cards + HUD", [c4[1], c4[2], c4[3]], 210, 50, true], ["4 cards + HUD", c4, 200, 30, true]]
            exps.Push(["3 cards + HUD, Select button", [c4[1], c4[2], c4[3]], 210, 50, true, "Select"], ["4 cards + HUD, Select button", c4, 200, 30, true, "Select"])
            for i, e in exps {
                ShowCards(e[2], e[3], e[4], e[5], e.HasKey(6) ? e[6] : "USE")
                ww := 1000, wh := 540
                scan := ScanWinClient(GSProWinNeedle, GSProWinExclude)
                r := e[1] . ": full " . Cnt(ScrambleButtons(scan))
                recovered := ScrambleRecoverCards(scan)
                actualN := Cnt(ScrambleButtons(recovered))
                ScrambleResetReads()
                actualPick := actualN >= 2 ? ScrambleDecide(recovered, ScrambleButtons(recovered), "", true) : 0
                ok := (actualN = e[2].MaxIndex() && actualPick = 2)
                ScrambleNote(ok ? "PASS" : "FAIL", e[1] . " recovery sees " . actualN . " cards and picks " . actualPick)
                if (!ok)
                    fails += 1
                big := OcrRegionScaled(0, 0, ww, wh, 2)
                r .= " | 2x " . Cnt(ScrambleButtons(big))
                band := OcrRegion(0, 150, ww, 250)
                r .= " | band " . Cnt(ScrambleButtons(band))
                r .= " | halves " . TileUses(0, 0, ww, wh, 2)
                r .= " | thirds " . TileUses(0, 0, ww, wh, 3)
                r .= " | quarters " . TileUses(0, 0, ww, wh, 4)
                r .= "   (USE found; " . e[2].MaxIndex() . " cards)"
                ScrambleNote("INFO", r)
            }
            ; No cards and a single USE are not a scramble trigger.
            ShowCards([])
            empty := ScrambleRecoverCards(ScanWinClient(GSProWinNeedle, GSProWinExclude))
            ok := (Cnt(ScrambleButtons(empty)) = 0)
            ScrambleNote(ok ? "PASS" : "FAIL", "no cards remains unarmed")
            if (!ok)
                fails += 1
            ShowCards([["AL", "212", "FAIRWAY   2ND"]])
            single := ScrambleRecoverCards(ScanWinClient(GSProWinNeedle, GSProWinExclude))
            ok := (Cnt(ScrambleButtons(single)) < 2)
            ScrambleNote(ok ? "PASS" : "FAIL", "one card remains unarmed")
            if (!ok)
                fails += 1
            ShowCards([["AL", "212", "FAIRWAY   2ND"]], 210, 50, false, "Select")
            single := ScrambleRecoverCards(ScanWinClient(GSProWinNeedle, GSProWinExclude))
            ok := (Cnt(ScrambleButtons(single)) < 2)
            ScrambleNote(ok ? "PASS" : "FAIL", "one Select card remains unarmed")
            if (!ok)
                fails += 1
            ; Words that are not the card button never count.
            wordsOk := ScrambleIsButtonWord("Select") && ScrambleIsButtonWord("SELECT .") && ScrambleIsButtonWord("USE")
                && !ScrambleIsButtonWord("Selected") && !ScrambleIsButtonWord("Select Course") && !ScrambleIsButtonWord("HOUSE")
            ScrambleNote(wordsOk ? "PASS" : "FAIL", "card button words: USE / Select only, letters-only match")
            if (!wordsOk)
                fails += 1
            Loop, 4 {
                Gui, SmokeUse%A_Index%:Destroy
                Gui, SmokeCard%A_Index%:Destroy
            }
            Gui, SmokeCards:Destroy
        } else {
            ScrambleNote("SKIP", "Windows OCR is not available on this runner - real-OCR card reads not run")
        }
        FileAppend, % (fails ? "FAIL: " . fails . " scramble checks failed" : "PASS: scramble parsing and card reads") . "`n", % A_ScriptDir . "\result.txt"
        ExitApp, % fails ? 1 : 0
    } catch failure {
        FileAppend, % "FAIL: " . failure.Message . " (line " . failure.Line . ")`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
Return

; USE buttons found reading the area in n side-by-side tiles that
; overlap by 70 px (a button on a seam is read by both; counted once).
TileUses(x, y, w, h, n) {
    seen := {}
    tw := w // n
    Loop, %n% {
        tx := x + (A_Index - 1) * tw - 70
        if (tx < x)
            tx := x
        o := OcrRegion(tx, y, tw + 140, h)
        for k, u in ScrambleButtons(o)
            seen[Round((u.x + u.w / 2) / 40)] := 1
    }
    c := 0
    for k, v in seen
        c += 1
    return c
}

Cnt(arr) {
    n := IsObject(arr) ? arr.MaxIndex() : ""
    return (n = "") ? 0 : n
}

ScrambleNote(status, msg) {
    FileAppend, % status . ": " . msg . "`n", % A_ScriptDir . "\scramble-checks.txt", UTF-8
}

; Scramble shot-select cards drawn the way GSPro lays them out:
; dark cards on green, NAME / big DISTANCE / LIE + SHOT /
; USE button, centered on each card, in GSPro's proportions from
; the 4K field dump (USE text height h: lie row 3.0h above USE, a
; 1.55h-tall distance 5.7h above, name 9.4h above).  Cards and
; buttons are child windows with their own colors (plain GDI).
; No grid lines: this checks the 64-bit read path and the parsing,
; not the putting-green noise the field logs already cover.
ShowCards(cards, cw := 210, gap := 50, hud := false, word := "USE") {
    global SmokeCardsHwnd
    Loop, 4 {
        Gui, SmokeUse%A_Index%:Destroy
        Gui, SmokeCard%A_Index%:Destroy
    }
    Gui, SmokeCards:Destroy
    Gui, SmokeCards:New, -Caption +AlwaysOnTop +ToolWindow -DPIScale +HwndSmokeCardsHwnd, GSPro
    Gui, SmokeCards:Color, 3C7A3C
    Gui, SmokeCards:Margin, 0, 0
    if (hud) {
        ; GSPro's HUD around the edges (course, hole, shot data)
        Gui, SmokeCards:Font, s12 cFFFFFF Bold, Arial
        Gui, SmokeCards:Add, Text, x20 y12 BackgroundTrans, Acorns Golf Links
        Gui, SmokeCards:Add, Text, x20 y34 BackgroundTrans, PAR 4   286 YDS
        Gui, SmokeCards:Add, Text, x860 y12 BackgroundTrans, CLUB SPEED
        Gui, SmokeCards:Add, Text, x860 y34 BackgroundTrans, CARRY (game)
        Gui, SmokeCards:Add, Text, x860 y56 BackgroundTrans, BALL SPEED
        Gui, SmokeCards:Add, Text, x20 y500 BackgroundTrans, 17.70 UP
        Gui, SmokeCards:Add, Text, x860 y500 BackgroundTrans, L Wedge
    }
    Gui, SmokeCards:Show, x0 y0 w1000 h540 NoActivate
    n := cards.MaxIndex()
    uw := cw - 100
    x0 := (1000 - (n * cw + (n - 1) * gap)) // 2
    for i, c in cards {
        cx := x0 + (i - 1) * (cw + gap)
        Gui, SmokeCard%i%:New, -Caption +ParentSmokeCards -DPIScale
        Gui, SmokeCard%i%:Color, 1B2233
        Gui, SmokeCard%i%:Margin, 0, 0
        Gui, SmokeCard%i%:Font, s15 cFFFFFF Bold, Arial
        Gui, SmokeCard%i%:Add, Text, x0 y100 w%cw% Center BackgroundTrans, % c[1]
        Gui, SmokeCard%i%:Font, s19 cFFFFFF Bold, Arial
        Gui, SmokeCard%i%:Add, Text, x0 y146 w%cw% Center BackgroundTrans, % c[2]
        Gui, SmokeCard%i%:Font, s13 cE8E8E8 Bold, Arial
        Gui, SmokeCard%i%:Add, Text, x0 y179 w%cw% Center BackgroundTrans, % c[3]
        Gui, SmokeCard%i%:Show, x%cx% y100 w%cw% h290 NoActivate
        Gui, SmokeUse%i%:New, -Caption +ParentSmokeCard%i% -DPIScale
        Gui, SmokeUse%i%:Color, 2F6FD0
        Gui, SmokeUse%i%:Margin, 0, 0
        Gui, SmokeUse%i%:Font, s13 cFFFFFF Bold, Arial
        Gui, SmokeUse%i%:Add, Text, x0 y10 w%uw% Center BackgroundTrans, % word
        ux := (cw - uw) // 2
        Gui, SmokeUse%i%:Show, x%ux% y205 w%uw% h42 NoActivate
    }
    WinWait, ahk_id %SmokeCardsHwnd%, , 3
    Sleep, 1200
}
'''


PREVIEW = r'''
PreviewSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    SetTimer, OcrWarmup, Off
    SetTimer, ScreenWatchTick, Off
    ScreenWatchOn := false
    try {
        ; Geometry uses physical coordinates at 1x/2x and negative
        ; desktop origins, for every card in 2/3/4-player groups.
        for a, n in [2, 3, 4] {
            for b, scale in [1, 2] {
                wr := {found: true, hwnd: 1, x: -2000, y: -500, w: 1000 * scale, h: 540 * scale}
                us := []
                Loop, %n%
                    us.Push({x: wr.x + (100 + (A_Index - 1) * 230) * scale, y: wr.y + 320 * scale, w: 32 * scale, h: 16 * scale})
                Loop, %n% {
                    chosen := A_Index
                    r := ScramblePreviewRect(us, chosen, wr)
                    Assert(IsObject(r) && r.x >= wr.x && r.y >= wr.y && r.x + r.w <= wr.x + wr.w && r.y + r.h <= wr.y + wr.h, "Frame stays in game at negative origin " . n . "/" . chosen . "/" . scale)
                    for k, u in us {
                        if (k != chosen)
                            Assert(u.x + u.w / 2 < r.x || u.x + u.w / 2 > r.x + r.w, "Frame excludes neighboring card " . n . "/" . chosen . "/" . k)
                    }
                }
            }
        }
        wr := {found: true, hwnd: 1, x: -2000, y: -500, w: 1000, h: 540}
        us := [{x: -1700, y: -180, w: 32, h: 16}, {x: -1400, y: -180, w: 32, h: 16}]
        examples := [{reason: "Fewest strokes", inches: 175, green: false, raw: "14" . Chr(0x2019) . "7" . Chr(0x201D), lie: "fringe", shot: 2, otherShot: 3, otherDist: 72}
            , {reason: "Green preferred", inches: 110, green: true, raw: "91 2" . Chr(34), lie: "green", shot: 4, otherShot: 4, otherDist: 108}]
        for i, ex in examples {
            ScrambleResetReads()
            ScrambleCountRead(2, 1)
            ScrambleLastRead := {n: 2, winner: 1, cards: [{dist: ex.inches, green: ex.green, distRaw: ex.raw, lie: ex.lie, shot: ex.shot}
                , {dist: ex.otherDist, green: false, distRaw: "3", lie: "fringe", shot: ex.otherShot}]}
            ScrambleRememberPreview({win: wr}, us)
            example := ScramblePreviewModel(wr)
            Assert(example.reason = ex.reason, "Preview explains actual ranking: " . ex.reason)
            wanted := (ex.inches // 12) . Chr(0x2032) . " " . Mod(ex.inches, 12) . Chr(0x2033)
            Assert(InStr(example.detail, wanted), "Preview normalizes explicit/green feet marks: " . wanted)
        }
        q := Chr(34)
        for scenario, n in [2, 4] {
            cards := [["CARTER", "28' 0" . q, "GREEN   4TH"], ["AL", "29' 7" . q, "GREEN   4TH"]]
            if (n = 4)
                cards := [["AL", "212", "FAIRWAY   2ND"], ["ADY", "87", "FAIRWAY   2ND"], ["BOB", "143", "ROUGH   2ND"], ["JIM", "98", "ROUGH   2ND"]]
            ShowCards(cards, n = 4 ? 200 : 210, n = 4 ? 30 : 50)
            WinActivate, ahk_id %SmokeCardsHwnd%
            WinWaitActive, ahk_id %SmokeCardsHwnd%, , 3
            ScrambleResetReads()
            scan := ScrambleRecoverCards(ScanWinClient(GSProWinNeedle, GSProWinExclude))
            uses := ScrambleButtons(scan)
            winner := ScrambleDecide(scan, uses, "", true)
            ScrambleCountRead(Cnt(uses), winner)
            ScrambleRememberPreview(scan, uses)
            ScrambleAutoPick := true
            ScrambleCountdown := true
            ScrambleArmedTick := A_TickCount
            ScrambleCoolDown := false
            ScrambleMissTicks := 0
            model := ScramblePreviewModel(scan.win)
            Assert(IsObject(model) && model.pick = (n = 4 ? 2 : 1), "Preview matches voted card in " . n . "-card real OCR scene")
            Assert(InStr(model.detail, n = 4 ? "87 yd" : "28" . Chr(0x2032) . " 0" . Chr(0x2033)), "Preview displays parsed units in " . n . "-card scene: " . model.detail)
            activeBefore := WinExist("A")
            Gosub, CdTick
            Assert(CdVisible && ScrambleFrameVisible, "Countdown and frame are shown for " . n . " cards")
            Assert(WinExist("A") = activeBefore, "Showing preview keeps GSPro focused")
            Assert(ScramblePreviewExcluded, "Windows confirms all preview windows excluded from capture")
            for i, h in ScramblePreviewWindows {
                WinGet, style, ExStyle, ahk_id %h%
                Assert((style & 0x08080020) = 0x08080020, "Overlay is layered, transparent and no-activate " . i)
            }
            ; The actual production reader must still see the cards, with
            ; all five overlays visible. No screenshot-only OCR substitute.
            again := ScrambleRecoverCards(ScanWinClient(GSProWinNeedle, GSProWinExclude))
            againUses := ScrambleButtons(again)
            againWinner := ScrambleDecide(again, againUses, "", true)
            Assert(Cnt(againUses) = n && againWinner = winner, "Visible preview does not contaminate real OCR for " . n . " cards")
            Assert(ScrambleCardsStillUpForTest(uses), "USE-strip confirmation still succeeds under preview")
            ; Temporarily remove display affinity solely to capture the
            ; user-visible composition as evidence, then restore it.
            CapturePreview(scan.win, "scramble-preview-" . n)
            OnMessage(0x201, "PreviewClick")
            PreviewClickRoot := 0
            u := uses[model.pick]
            DpiClickAt(u.x + u.w // 2, u.y + u.h // 2)
            Assert(PreviewClickRoot = SmokeCardsHwnd, "Click reaches original USE button under preview")
            PreviewClickRoot := 0
            DpiClickAt(model.rect.x + 1, model.rect.y + model.rect.h // 2)
            Assert(PreviewClickRoot = SmokeCardsHwnd, "Click passes through highlight border to GSPro")
            OnMessage(0x201, "")
            Assert(WinExist("A") = SmokeCardsHwnd, "Click-through preview leaves game focused")
            ; Vote leader is the real pick even when the latest read
            ; votes differently. Partial sets cannot misnumber a frame.
            ScrambleCountRead(n, winner)
            other := winner = 1 ? 2 : 1
            ScrambleCountRead(n, other)
            ScrambleLastRead.winner := other
            ScrambleRememberPreview(scan, uses)
            model2 := ScramblePreviewModel(scan.win)
            Assert(model2.pick = winner, "Highlight follows majority rather than latest vote")
            ScrambleCountRead(n, other)
            model2 := ScramblePreviewModel(scan.win)
            Assert(model2.pick = other, "Highlight updates with vote-leader tie breaker")
            saved := ScramblePreviewRead
            if (n = 4) {
                ScramblePreviewRead := {win: scan.win, uses: [uses[1], uses[2]], cards: saved.cards, n: 2, at: A_TickCount}
                Assert(!IsObject(ScramblePreviewModel(scan.win)), "Partial card read cannot highlight wrong shot number")
                ScramblePreviewRead := saved
            }
            ScrambleLastRead.winner := 0
            ScrambleRememberPreview(scan, uses)
            Gosub, CdTick
            Assert(CdVisible && !ScrambleFrameVisible, "Unreadable decision shows reading status without a chosen frame")
            ScramblePreviewRead := saved
            Gosub, CdTick
            Gui, Main:Show
            WinActivate, ahk_id %MainHwnd%
            WinWaitActive, ahk_id %MainHwnd%, , 3
            Gosub, CdTick
            Assert(!CdVisible && !ScrambleFrameVisible, "Preview hides when another app has focus")
            Gui, Main:Hide
            WinActivate, ahk_id %SmokeCardsHwnd%
            WinWaitActive, ahk_id %SmokeCardsHwnd%, , 3
            Gosub, CdTick
            WinMove, ahk_id %SmokeCardsHwnd%, , 40, 20
            Gosub, CdTick
            Assert(!ScrambleFrameVisible, "Moved game invalidates old highlight coordinates")
            WinMove, ahk_id %SmokeCardsHwnd%, , 0, 0
            ScramblePreviewRead.at := A_TickCount
            Gosub, CdTick
            Assert(ScrambleFrameVisible, "Highlight returns at verified game geometry")
            WinMinimize, ahk_id %SmokeCardsHwnd%
            Gosub, CdTick
            Assert(!CdVisible && !ScrambleFrameVisible, "Minimized GSPro hides preview")
            WinRestore, ahk_id %SmokeCardsHwnd%
            WinActivate, ahk_id %SmokeCardsHwnd%
            WinWaitActive, ahk_id %SmokeCardsHwnd%, , 3
            ScramblePreviewRead.at := A_TickCount
            Gosub, CdTick
            ScramblePreviewExcluded := false
            OcrLockTake()
            Assert(!CdVisible && !ScrambleFrameVisible, "Capture-exclusion fallback hides overlays before OCR")
            Gosub, CdTick
            Assert(!CdVisible, "Fallback cannot reappear during an OCR lock")
            OcrBusy := false
            ScramblePreviewExcluded := true
            ScramblePreviewRead.at := A_TickCount
            Gosub, CdTick
            Assert(CdVisible && ScrambleFrameVisible, "Preview resumes after fallback read")
            ScrambleCountdown := false
            Gosub, CdTick
            Assert(!CdVisible && !ScrambleFrameVisible, "Existing countdown preference hides all visual feedback")
            ScrambleCountdown := true
            ScrambleAutoPick := false
            Gosub, CdTick
            Assert(!CdVisible, "Auto-Pick off hides preview")
            ScrambleAutoPick := true
            ScrambleCoolDown := true
            Gosub, CdTick
            Assert(!CdVisible, "Sent or stood-down pick hides preview")
            ScrambleCoolDown := false
            ScrambleMissTicks := 1
            Gosub, CdTick
            Assert(!CdVisible, "First missing-card scan hides preview without changing cancellation rule")
            ScrambleMissTicks := 0
            ScramblePreviewRead.at := A_TickCount - 5000
            Gosub, CdTick
            Assert(!ScrambleFrameVisible, "Stale card geometry is never highlighted")
            ScramblePreviewRead.at := A_TickCount
            ScrambleArmedTick := A_TickCount - ScrambleDelaySec * 1000 - 9000
            Gosub, CdTick
            Assert(!CdVisible, "Stalled countdown clears visual feedback")
            ScrambleResetReads()
            Assert(!IsObject(ScramblePreviewRead) && !CdVisible && !ScrambleFrameVisible, "New card set clears previous highlight")
        }
        FileAppend, PASS: scramble preview geometry and Windows UI/OCR checks`n, % A_ScriptDir . "\result.txt"
        ExitApp, 0
    } catch failure {
        FileAppend, % "FAIL: " . failure.Message . " (line " . failure.Line . ")`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
Return

PreviewClick(wParam, lParam, msg, hwnd) {
    global PreviewClickRoot
    PreviewClickRoot := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
}

ScrambleCardsStillUpForTest(uses) {
    global ScrambleLastUses
    ScrambleLastUses := uses
    return ScrambleCardsStillUp()
}

CapturePreview(win, name) {
    global ScramblePreviewWindows
    for i, h in ScramblePreviewWindows
        DllCall("SetWindowDisplayAffinity", "Ptr", h, "UInt", 0)
    DllCall("dwmapi\DwmFlush")
    Sleep, 150
    dc := DllCall("GetDC", "Ptr", 0, "Ptr")
    memory := DllCall("CreateCompatibleDC", "Ptr", dc, "Ptr")
    VarSetCapacity(info, 40, 0)
    NumPut(40, info, 0, "UInt"), NumPut(win.w, info, 4, "Int"), NumPut(-win.h, info, 8, "Int")
    NumPut(1, info, 12, "UShort"), NumPut(32, info, 14, "UShort")
    bitmap := DllCall("CreateDIBSection", "Ptr", dc, "Ptr", &info, "UInt", 0, "Ptr*", pixels, "Ptr", 0, "UInt", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", memory, "Ptr", bitmap, "Ptr")
    DllCall("BitBlt", "Ptr", memory, "Int", 0, "Int", 0, "Int", win.w, "Int", win.h, "Ptr", dc, "Int", win.x, "Int", win.y, "UInt", 0x40CC0020)
    SaveDibBmp(A_ScriptDir . "\" . name . ".bmp", pixels, win.w, win.h)
    DllCall("SelectObject", "Ptr", memory, "Ptr", old)
    DllCall("DeleteObject", "Ptr", bitmap)
    DllCall("DeleteDC", "Ptr", memory)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", dc)
    for i, h in ScramblePreviewWindows
        DllCall("SetWindowDisplayAffinity", "Ptr", h, "UInt", 0x11)
}
'''


REALSHOT = r'''
RealShotSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    SetTimer, OcrWarmup, Off
    SetTimer, ScreenWatchTick, Off
    ScreenWatchOn := false
    fails := 0
    try {
        dir := A_Args[1]
        ; Bruce's own GSPro scramble screenshots (player names replaced),
        ; read at full resolution with the real Windows OCR through the
        ; same bitmap -> stream -> ocr_words path as a screen capture.
        ; [file, cards, expected pick, card top, card bottom] - the card
        ; edges were measured from the pixels (outer edge, incl. border).
        shots := [["gspro-2p.jpg", 2, 2, 1349, 1656], ["gspro-3p.jpg", 3, 3, 1337, 1644], ["gspro-4p.jpg", 4, 4, 1344, 1651]]
        ; The same screens with the button word repainted "Select", as
        ; GSPro shows it since its late-2026 update (see fixtures README).
        shots.Push(["gspro-2p-select.jpg", 2, 2, 1349, 1656], ["gspro-3p-select.jpg", 3, 3, 1337, 1644], ["gspro-4p-select.jpg", 4, 4, 1344, 1651])
        for i, s in shots {
            hbm := LoadPicture(dir . "\" . s[1])
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", hbm, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            w := NumGet(bm, 4, "Int"), h := NumGet(bm, 8, "Int")
            win := {found: true, x: 0, y: 0, w: w, h: h, hwnd: 0, title: "GSPro"}
            full := ShotOcr(hbm, 0, 0, w, h)
            fu := Cnt(ScrambleButtons(full))
            b := ScrambleCardBand(win)
            band := ShotOcr(hbm, b.x, b.y, b.w, b.h)
            bu := Cnt(ScrambleButtons(band))
            r := s[1] . " (" . w . "x" . h . "): full read " . fu . " USE, card strip y " . b.y . "-" . (b.y + b.h) . " " . bu . " USE"
            ok := (fu = s[2] && bu = s[2])
            ; the pick from the full read and from the strip alone
            for k, pair in [["full read", full], ["card strip", band]] {
                sc := {found: true, win: win, lines: pair[2].lines, text: pair[2].text}
                uses := ScrambleButtons(sc)
                ScrambleMemo := {}
                pick := (Cnt(uses) >= 2) ? ScrambleDecide(sc, uses, "", true) : 0
                cards := ""
                if (pick > 0 && IsObject(ScrambleLastRead)) {
                    for c, cd in ScrambleLastRead.cards
                        cards .= " [" . c . ": " . cd.lie . " " . cd.shot . " " . cd.distRaw . "]"
                }
                r .= "`n    " . pair[1] . ": pick " . pick . " (want " . s[3] . ")" . cards
                ok := ok && pick = s[3]
                if (k = 1) {
                    ; the highlight frame for every card, from the sorted USE boxes
                    for c, u in uses {
                        f := ScramblePreviewRect(uses, c, win)
                        cx := u.x + u.w / 2
                        fit := IsObject(f) && f.y >= s[4] - 30 && f.y <= s[4] + 12 && f.y + f.h >= s[5] - 12 && f.y + f.h <= s[5] + 30
                            && f.x >= cx - 150 && f.x <= cx - 118 && f.x + f.w >= cx + 118 && f.x + f.w <= cx + 150
                        r .= "`n      frame " . c . ": x " . (IsObject(f) ? f.x . "-" . (f.x + f.w) . " y " . f.y . "-" . (f.y + f.h) : "none") . " vs card y " . s[4] . "-" . s[5] . " center " . Round(cx) . (fit ? " fits" : " DOES NOT FIT")
                        ok := ok && fit
                    }
                }
            }
            ScrambleNote(ok ? "PASS" : "FAIL", r)
            if (!ok)
                fails += 1
            DllCall("DeleteObject", "Ptr", hbm)
        }
        FileAppend, % (fails ? "FAIL: " . fails . " real screenshots misread" : "PASS: real GSPro screenshots read, picked and framed") . "`n", % A_ScriptDir . "\result.txt"
        ExitApp, % fails ? 1 : 0
    } catch failure {
        FileAppend, % "FAIL: " . failure.Message . " (line " . failure.Line . ")`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
Return

; OCR a rectangle of a loaded picture exactly as OcrRegion does a
; screen rectangle: copy it to its own bitmap, stream, ocr_words.
ShotOcr(hbm, x, y, w, h) {
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    sdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old1 := DllCall("SelectObject", "Ptr", sdc, "Ptr", hbm, "Ptr")
    part := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", w, "Int", h, "Ptr")
    ddc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old2 := DllCall("SelectObject", "Ptr", ddc, "Ptr", part, "Ptr")
    DllCall("BitBlt", "Ptr", ddc, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", sdc, "Int", x, "Int", y, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", ddc, "Ptr", old2, "Ptr")
    DllCall("DeleteDC", "Ptr", ddc)
    DllCall("SelectObject", "Ptr", sdc, "Ptr", old1, "Ptr")
    DllCall("DeleteDC", "Ptr", sdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    stream := HBitmapToRandomAccessStream(part)
    DllCall("DeleteObject", "Ptr", part)
    res := ocr_words(stream)
    o := {lines: [], text: res.text}
    for k, ln in res.lines {
        ln.x += x
        ln.y += y
        o.lines.Push(ln)
    }
    return o
}
'''


RELIEF = r'''
ReliefShotSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    SetTimer, OcrWarmup, Off
    SetTimer, ScreenWatchTick, Off
    ScreenWatchOn := false
    fails := 0
    try {
        dir := A_Args[1]
        ; v5.4.2: the screens as the program sees them (each with its
        ; Windows scale), so a run at another scale shows it ran there.
        ; (Called by name: a build before 5.4.2 has no ScreensNote.)
        scrFn := Func("ScreensNote")
        ScrambleNote("NOTE", "screens as the program sees them: " . (scrFn ? scrFn.Call() : "(no ScreensNote in this build)") . " (A_ScreenDPI " . A_ScreenDPI . ")")
        ; Bruce's own GSPro 4 relief screenshots.  [file, choices top to
        ; bottom, highlighted, OB Rehit keys, Next Option keys, Move
        ; Forward keys, Move Back keys]; Drop Ball / Rehit is always Enter.
        shots := [["relief-water-lateral.jpg", "LATERAL DROP|FLAG LINE|REHIT", 1, "3 {Enter}", "2", "", "", 1572, 2036]
            , ["relief-water-flagline.jpg", "LATERAL DROP|FLAG LINE|REHIT", 2, "3 {Enter}", "3", "f", "b", 1569, 2034]
            , ["relief-ob-rehit.jpg", "REHIT", 1, "1 {Enter}", "", "", "", 1569, 2039]
            , ["relief-water-mulligan.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 1, "3 {Enter}", "2", "", "", 1572, 2036]
            , ["relief-water-mulligan-picked.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 4, "3 {Enter}", "1", "", "", 1572, 2036]
            , ["relief-water-mulligan-callout.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 4, "3 {Enter}", "1", "", "", 1572, 2036]
            , ["relief-water-mulligan-callout-row.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 4, "3 {Enter}", "1", "", "", 1572, 2036]
            ; Bruce's screenshots of 2026-11-30 (GSPro after its update,
            ; mulligans on; two courses).  A tenth field: read at four
            ; picture sizes.  Recenter 0, 0: the screen has no such button
            ; (the lie's preview: ALL OPTIONS / CONFIRM DROP).
            , ["relief-dropzone.jpg", "DROP ZONE|REHIT|MULLIGAN", 1, "2 {Enter}", "2", "", "", 1566, 2033, 1]
            , ["relief-dropzone-rehit.jpg", "DROP ZONE|REHIT|MULLIGAN", 2, "2 {Enter}", "3", "", "", 1566, 2035, 1]
            , ["relief-dropzone-mulligan.jpg", "DROP ZONE|REHIT|MULLIGAN", 3, "2 {Enter}", "1", "", "", 1568, 2031, 1]
            , ["relief-penalty-lateral.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 1, "3 {Enter}", "2", "", "", 1560, 2028, 1]
            , ["relief-penalty-flagline.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 2, "3 {Enter}", "3", "f", "b", 1562, 2031, 1]
            , ["relief-penalty-rehit.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 3, "3 {Enter}", "4", "", "", 1563, 2030, 1]
            , ["relief-penalty-mulligan.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 4, "3 {Enter}", "1", "", "", 1565, 2033, 1]
            , ["relief-preview-lateral.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 1, "3 {Enter}", "2", "", "", 0, 0, 1]
            , ["relief-preview-flagline.jpg", "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 2, "3 {Enter}", "3", "f", "b", 0, 0, 1]
            , ["relief-ob-mulligan.jpg", "REHIT|MULLIGAN", 1, "1 {Enter}", "2", "", "", 1568, 2033, 1]
            , ["relief-ob-red.jpg", "REHIT|MULLIGAN", 1, "1 {Enter}", "2", "", "", 1566, 2031, 1]
            ; v5.4.2: GSPro's five-choice list (penalty area, no penalty),
            ; built from Bruce's screenshots after a customer's photo
            ; (tests/multiscreen/make_five_choice.py); as highlighted when
            ; it comes up, and after the Mulligan button's Ctrl+M.
            ; Read also at 1152 wide (716 lines - GSPro on a 1280 x 720
            ; screen; a 10th field that is a list of widths): 5.4.1
            ; numbered this list one off on small pictures.  (1024 wide
            ; was tried too: 637 lines, smaller than GSPro is on any
            ; screen BA Remapper supports - 1280 x 720 and 1024 x 768 give
            ; 720 and 768 - and FLAG LINE was not read there at all.)
            , ["relief-nopenalty-five.jpg", "LATERAL DROP|PLAY IT AS IT LIES|FLAG LINE|REHIT|MULLIGAN", 2, "4 {Enter}", "3", "", "", 1562, 2031, [0, 2560, 1920, 1280, 1152]]
            , ["relief-nopenalty-five-mulligan.jpg", "LATERAL DROP|PLAY IT AS IT LIES|FLAG LINE|REHIT|MULLIGAN", 5, "4 {Enter}", "1", "", "", 1562, 2031, [0, 2560, 1920, 1280, 1152]]]
        ; v5.2.0 relief-list actions: [Choice 1, Choice 2, Choice 3, Lateral, Flag Line, Mulligan, Rotate L, Rotate R, Zoom In, Zoom Out, Recenter]
        more := {}
        more["relief-water-lateral.jpg"] := "1 {Enter}|2 {Enter}|3 {Enter}|1 {Enter}|2 {Enter}||q|e|@wheelup|@wheeldown|@recenter"
        more["relief-water-flagline.jpg"] := "1 {Enter}|2 {Enter}|3 {Enter}|1 {Enter}|2 {Enter}||q|e|@wheelup|@wheeldown|@recenter"
        more["relief-ob-rehit.jpg"] := "1 {Enter}||||||q|e|@wheelup|@wheeldown|@recenter"
        more["relief-water-mulligan.jpg"] := "1 {Enter}|2 {Enter}|3 {Enter}|1 {Enter}|2 {Enter}|4 {Enter}|q|e|@wheelup|@wheeldown|@recenter"
        more["relief-water-mulligan-picked.jpg"] := more["relief-water-mulligan.jpg"]
        more["relief-water-mulligan-callout.jpg"] := more["relief-water-mulligan.jpg"]
        more["relief-water-mulligan-callout-row.jpg"] := more["relief-water-mulligan.jpg"]
        for i, f in ["relief-dropzone.jpg", "relief-dropzone-rehit.jpg", "relief-dropzone-mulligan.jpg"]
            more[f] := "1 {Enter}|2 {Enter}|3 {Enter}|||3 {Enter}|q|e|@wheelup|@wheeldown|@recenter"
        for i, f in ["relief-penalty-lateral.jpg", "relief-penalty-flagline.jpg", "relief-penalty-rehit.jpg", "relief-penalty-mulligan.jpg", "relief-preview-lateral.jpg", "relief-preview-flagline.jpg"]
            more[f] := more["relief-water-mulligan.jpg"]
        more["relief-ob-mulligan.jpg"] := "1 {Enter}|2 {Enter}||||2 {Enter}|q|e|@wheelup|@wheeldown|@recenter"
        more["relief-ob-red.jpg"] := more["relief-ob-mulligan.jpg"]
        more["relief-nopenalty-five.jpg"] := "1 {Enter}|2 {Enter}|3 {Enter}|1 {Enter}|3 {Enter}|5 {Enter}|q|e|@wheelup|@wheeldown|@recenter"
        more["relief-nopenalty-five-mulligan.jpg"] := more["relief-nopenalty-five.jpg"]
        ; v5.2.1 cheat sheet labels [Drop Ball, Next Option, Move Forward, Move Back, OB Rehit] and the Mulligan button's follow-up
        labels := {}
        labels["relief-water-lateral.jpg"] := "ENTER: LATERAL|NEXT: 2 FLAG LINE|||REHIT + ENTER|mulligan:"
        labels["relief-water-flagline.jpg"] := "ENTER: FLAG LINE|NEXT: 3 REHIT|CLOSER (F)|FURTHER BACK (B)|REHIT + ENTER|mulligan:"
        labels["relief-ob-rehit.jpg"] := "ENTER: REHIT||||REHIT + ENTER|mulligan:"
        labels["relief-water-mulligan.jpg"] := "ENTER: LATERAL|NEXT: 2 FLAG LINE|||REHIT + ENTER|mulligan:4 {Enter}"
        labels["relief-water-mulligan-picked.jpg"] := "ENTER: MULLIGAN|NEXT: 1 LATERAL|||REHIT + ENTER|mulligan:{Enter}"
        labels["relief-water-mulligan-callout.jpg"] := labels["relief-water-mulligan-picked.jpg"]
        labels["relief-water-mulligan-callout-row.jpg"] := labels["relief-water-mulligan-picked.jpg"]
        labels["relief-dropzone.jpg"] := "ENTER: DROP ZONE|NEXT: 2 REHIT|||REHIT + ENTER|mulligan:3 {Enter}"
        labels["relief-dropzone-rehit.jpg"] := "ENTER: REHIT|NEXT: 3 MULLIGAN|||REHIT + ENTER|mulligan:3 {Enter}"
        labels["relief-dropzone-mulligan.jpg"] := "ENTER: MULLIGAN|NEXT: 1 DROP ZONE|||REHIT + ENTER|mulligan:{Enter}"
        labels["relief-penalty-lateral.jpg"] := "ENTER: LATERAL|NEXT: 2 FLAG LINE|||REHIT + ENTER|mulligan:4 {Enter}"
        labels["relief-penalty-flagline.jpg"] := "ENTER: FLAG LINE|NEXT: 3 REHIT|CLOSER (F)|FURTHER BACK (B)|REHIT + ENTER|mulligan:4 {Enter}"
        labels["relief-penalty-rehit.jpg"] := "ENTER: REHIT|NEXT: 4 MULLIGAN|||REHIT + ENTER|mulligan:4 {Enter}"
        labels["relief-penalty-mulligan.jpg"] := "ENTER: MULLIGAN|NEXT: 1 LATERAL|||REHIT + ENTER|mulligan:{Enter}"
        labels["relief-preview-lateral.jpg"] := labels["relief-penalty-lateral.jpg"]
        labels["relief-preview-flagline.jpg"] := labels["relief-penalty-flagline.jpg"]
        labels["relief-ob-mulligan.jpg"] := "ENTER: REHIT|NEXT: 2 MULLIGAN|||REHIT + ENTER|mulligan:2 {Enter}"
        labels["relief-ob-red.jpg"] := labels["relief-ob-mulligan.jpg"]
        labels["relief-nopenalty-five.jpg"] := "ENTER: PLAY IT AS IT LIES|NEXT: 3 FLAG LINE|||REHIT + ENTER|mulligan:5 {Enter}"
        labels["relief-nopenalty-five-mulligan.jpg"] := "ENTER: MULLIGAN|NEXT: 1 LATERAL|||REHIT + ENTER|mulligan:{Enter}"
        for i, s in shots {
            src := LoadPicture(dir . "\" . s[1])
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            W := NumGet(bm, 4, "Int"), H := NumGet(bm, 8, "Int")
            ; as captured, and shrunk to a 1920-wide window (a 1080p
            ; projector: the 2x read path); the 2026-11-30 screenshots
            ; also at 2560 wide (1600 lines) and 1280 wide (800 lines:
            ; the 3x read path).  At those two the names are compared
            ; the way the sheet prints them (a letter read wrong on a
            ; small picture does not change a known name).
            wantShort := ""
            for j, nm in StrSplit(s[2], "|")
                wantShort .= (j > 1 ? "|" : "") . ReliefShortName(nm)
            widths := s.MaxIndex() < 10 ? [W, 1920] : IsObject(s[10]) ? s[10] : [W, 2560, 1920, 1280]
            for k, tw in widths {
                tw := tw ? tw : W
                th := Round(H * tw / W)
                hbm := (tw = W) ? src : ShotScaled(src, W, H, tw, th)
                win := {found: true, x: 0, y: 0, w: tw, h: th, hwnd: 0}
                rel := ReliefRead(win, Func("ShotRead").Bind(hbm))
                sel := ReliefSelected(rel, Func("ShotPixel").Bind(hbm))
                ; (v5.4.2: a card the reader saw but could not read - a
                ; "(not read)" place kept so GSPro's numbers stay right -
                ; counts as the name wanted there on the two small sizes;
                ; the keys and the sheet below are still checked as they are.)
                names := "", gotShort := "", notRead := 0, wantList := StrSplit(wantShort, "|")
                for j, o in rel.opts {
                    names .= (j > 1 ? "|" : "") . o.text
                    gotShort .= (j > 1 ? "|" : "") . ((o.gap && wantList.HasKey(j)) ? wantList[j] : ReliefShortName(o.text))
                    notRead += o.gap ? 1 : 0
                }
                if (notRead)
                    ScrambleNote("NOTE", "  " . notRead . " card(s) seen but not read: " . names)
                if (tw != W && tw != 1920 && gotShort = wantShort)
                    names := s[2]
                plans := []
                for j, a in ["Rehit", "NextOption", "MoveForward", "MoveBack", "DropRehit"]
                    plans.Push(ReliefKeysText(ReliefPlan(a, rel, sel).keys))
                ok := rel.found && names = s[2] && sel = s[3] && plans[1] = s[4] && plans[2] = s[5] && plans[3] = s[6] && plans[4] = s[7] && plans[5] = "{Enter}"
                extra := ""
                for j, a in ["ReliefChoice1", "ReliefChoice2", "ReliefChoice3", "ReliefLateral", "ReliefFlagLine", "ReliefMulligan", "ReliefRotateLeft", "ReliefRotateRight", "ReliefZoomIn", "ReliefZoomOut", "ReliefRecenter"]
                    extra .= (j > 1 ? "|" : "") . ReliefKeysText(ReliefPlan(a, rel, sel).keys)
                ok := ok && extra = more[s[1]]
                lab := ""
                for j, a in ["DropRehit", "NextOption", "MoveForward", "MoveBack", "Rehit"]
                    lab .= YellowReliefLabel(a, rel, sel) . "|"
                lab .= "mulligan:" . ReliefKeysText(MulliganFollowKeys(rel, sel))
                ok := ok && lab = labels[s[1]]
                ScrambleNote(lab = labels[s[1]] ? "PASS" : "FAIL", "  sheet labels [" . lab . "]")
                rc := ReliefFindRecenter(win, Func("ShotRead").Bind(hbm))
                f := tw / W
                rp := IsObject(rc) ? ReliefRecenterPoint(rc, Func("ShotPixel").Bind(hbm)) : [0, 0]
                rcOk := s[8] ? (IsObject(rc) && Abs(rp[1] - s[8] * f) <= 60 * f + 4 && Abs(rp[2] - s[9] * f) <= 25 * f + 4) : !IsObject(rc)
                ok := ok && rcOk
                ScrambleNote(ok ? "PASS" : "FAIL", "  new actions [" . extra . "]; Recenter " . (IsObject(rc) ? "clicked at " . rp[1] . "," . rp[2] . " (the line's box " . rc.x . "," . rc.y . " " . rc.w . "x" . rc.h . ")" : "not found") . (s[8] ? " (want " . Round(s[8] * f) . "," . Round(s[9] * f) . ")" : " (want none: no such button on this screen)"))
                ScrambleNote(ok ? "PASS" : "FAIL", s[1] . " at " . tw . "x" . th . ": " . (rel.found ? ReliefNote(rel) : "no panel") . "; highlighted " . sel . " (want " . s[3] . "); OB Rehit [" . plans[1] . "] Next Option [" . plans[2] . "] Move Forward [" . plans[3] . "] Move Back [" . plans[4] . "] Drop Ball/Rehit [" . plans[5] . "]")
                if (!ok) {
                    fails += 1
                    ScrambleNote("FAIL", "  read: " . ReliefLinesText(rel))
                }
                if (hbm != src)
                    DllCall("DeleteObject", "Ptr", hbm)
            }
            DllCall("DeleteObject", "Ptr", src)
        }
        ; Screens without the panel are never taken for it.
        for i, f in ["gspro-2p.jpg", "gspro-4p-select.jpg"] {
            src := LoadPicture(dir . "\" . f)
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            W := NumGet(bm, 4, "Int"), H := NumGet(bm, 8, "Int")
            rel := ReliefRead({found: true, x: 0, y: 0, w: W, h: H, hwnd: 0}, Func("ShotRead").Bind(src))
            ok := !rel.found
            ScrambleNote(ok ? "PASS" : "FAIL", f . ": no relief panel (" . (rel.found ? ReliefNote(rel) : "none found") . ")")
            if (!ok)
                fails += 1
            DllCall("DeleteObject", "Ptr", src)
        }
        ; The older relief menu's words veto the panel; titles need their
        ; detail line; badges and a misread I are handled.
        lines := [{x: 100, y: 100, w: 120, h: 30, text: "REHIT"}, {x: 100, y: 140, w: 200, h: 20, text: "From your last spot"}]
        ok := ReliefParse(lines).found
        lone := ReliefParse([{x: 100, y: 100, w: 120, h: 30, text: "REHIT"}]).found
        lines.Push({x: 100, y: 200, w: 120, h: 20, text: "Move Forward"})
        ok := ok && !lone && !ReliefParse(lines).found
        ok := ok && ReliefTitleText("1 LATERAL DROP +1") = "LATERAL DROP" && ReliefTitleText("REHlT") = "REHlT" && ReliefTitleText("MULLIGAN NO STROKE") = "MULLIGAN"
            && ReliefTitleText("Rough") = "" && ReliefTitleText("From your last spot") = "" && ReliefTitleText("RELIEF OPTIONS") = "" && ReliefTitleText("160 yd") = ""
        ScrambleNote(ok ? "PASS" : "FAIL", "panel rules: old-menu words veto, title needs its detail line, badges stripped, I/l misread kept")
        if (!ok)
            fails += 1
        ; ---- v5.4.2: GSPro takes a choice by its number, so every choice
        ; keeps GSPro's number when the reader missed the TOP card (the
        ; five-choice list on small pictures).  Made-up reads, so each
        ; rule is checked every run whatever the OCR does: four titles
        ; read, 50 apart at x 100; the number circles as lines of their
        ; own; [what, circle digits on the four rows (0 = not read),
        ; anything read on the row above, places wanted, numbers read at
        ; the start of the titles instead].  (Called by name: a build
        ; before 5.4.2 has no ReliefNumberFromCircles - that is a FAIL.)
        nfc := Func("ReliefNumberFromCircles")
        if (!nfc) {
            fails += 1
            ScrambleNote("FAIL", "GSPro's numbers kept: this build has no ReliefNumberFromCircles")
        } else {
            for ci, cs in [["the top card's title missed, its circle and detail line read", [2, 3, 4, 5], 1, 1, 0]
                , ["circles that do not agree (2, 3, 5, 5)", [2, 3, 5, 5], 1, 0, 0]
                , ["nothing read on the row above (no place made up)", [2, 3, 4, 5], 0, 0, 0]
                , ["circles in the order read (1, 2, 3, 4): nothing missing", [1, 2, 3, 4], 1, 0, 0]
                , ["more than six choices (4, 5, 6, 7)", [4, 5, 6, 7], 1, 0, 0]
                , ["one circle read (3, on the second title)", [0, 3, 0, 0], 1, 1, 0]
                , ["no circles, the numbers read at the start of the titles", [0, 0, 0, 0], 1, 1, 1]] {
                nOpts := [], nLines := []
                for j, nm in ["PLAY IT AS IT LIES", "FLAG LINE", "REHIT", "MULLIGAN"] {
                    nOpts.Push({x: 100, y: 50 + 50 * j, w: 200, h: 20, text: nm, lead: false, ax: 100, num: cs[5] ? j + 1 : 0})
                    if (cs[2][j])
                        nLines.Push({x: 60, y: 53 + 50 * j, w: 12, h: 16, text: cs[2][j] . ""})
                    nLines.Push({x: 100, y: 75 + 50 * j, w: 220, h: 14, text: "Rough . 9" . j . " yd to pin"})
                }
                if (cs[3])
                    nLines.Push({x: 60, y: 53, w: 12, h: 16, text: "1"}, {x: 100, y: 75, w: 220, h: 14, text: "Rough . 75 yd to pin"})
                nRel := {found: true, opts: nOpts, gaps: 0}
                nk := nfc.Call(nRel, nLines)
                ok := (nk = cs[4]) && nRel.opts.MaxIndex() = 4 + cs[4] && nRel.gaps = cs[4]
                if (ok && cs[4])
                    ok := nRel.opts[1].gap && nRel.opts[1].y = 50 && nRel.opts[2].text = "PLAY IT AS IT LIES"
                        && ReliefKeysText(ReliefPlan("Rehit", nRel, 2).keys) = "4 {Enter}" && ReliefKeysText(MulliganFollowKeys(nRel, 2)) = "5 {Enter}"
                        && ReliefKeysText(ReliefPlan("NextOption", nRel, 2).keys) = "3" && YellowReliefLabel("DropRehit", nRel, 2) = "ENTER: PLAY IT AS IT LIES"
                nNames := ""
                for j, o in nRel.opts
                    nNames .= (j > 1 ? "|" : "") . o.text
                ScrambleNote(ok ? "PASS" : "FAIL", "GSPro's numbers kept, " . cs[1] . ": " . nk . " place(s) added (want " . cs[4] . ") [" . nNames . "]" . (cs[4] ? "; Rehit [" . ReliefKeysText(ReliefPlan("Rehit", nRel, 2).keys) . "] Mulligan [" . ReliefKeysText(MulliganFollowKeys(nRel, 2)) . "]" : ""))
                if (!ok)
                    fails += 1
            }
        }
        ; ---- v5.4.2: Rehit and Mulligan named by their detail lines
        ; (GSPro's fixed "From your last spot" / "Replay the shot, it
        ; doesn't count") when the title above was not read or is no
        ; known name; titles 50 apart at x 100, "~" = a place kept as
        ; "(not read)"; [what, the titles, detail lines as [row, words],
        ; the list wanted, how many named or added].
        nfd := Func("ReliefNamesFromDetails")
        if (!nfd) {
            fails += 1
            ScrambleNote("FAIL", "Rehit and Mulligan by their detail lines: this build has no ReliefNamesFromDetails")
        } else {
            for ci, cs in [["REHIT's title not read, its detail line read", ["LATERAL DROP", "FLAG LINE", "~", "MULLIGAN"], [[3, "From your last spot . 74 yd to pin"]], "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 1]
                , ["MULLIGAN read as UUIIIGAN", ["REHIT", "UUIIIGAN"], [[2, "Replay the shot, it doesn't count"]], "REHIT|MULLIGAN", 1]
                , ["a known title is never changed", ["LATERAL DROP", "FLAG LINE"], [[2, "From your last spot . 74 yd to pin"]], "LATERAL DROP|FLAG LINE", 0]
                , ["a name already on the list is not given twice", ["REHIT", "~", "MULLIGAN"], [[2, "From your last spot . 74 yd to pin"]], "REHIT|(not read)|MULLIGAN", 0]
                , ["MULLIGAN's title not read at the bottom: added one card below", ["LATERAL DROP", "FLAG LINE", "REHIT"], [[4, "Replay the shot, it doesn't count"]], "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN", 1]
                , ["a detail line two cards below the last adds nothing", ["LATERAL DROP", "FLAG LINE", "REHIT"], [[5, "Replay the shot, it doesn't count"]], "LATERAL DROP|FLAG LINE|REHIT", 0]
                , ["six choices already: nothing added", ["LATERAL DROP", "PLAY IT AS IT LIES", "FLAG LINE", "DROP ZONE", "REHIT", "~"], [[7, "Replay the shot, it doesn't count"]], "LATERAL DROP|PLAY IT AS IT LIES|FLAG LINE|DROP ZONE|REHIT|(not read)", 0]] {
                dOpts := [], dGaps := 0, dLines := []
                for j, nm in cs[2] {
                    dOpts.Push({x: 100, y: 50 + 50 * j, w: 200, h: 20, text: nm = "~" ? "(not read)" : nm, lead: false, ax: 100, num: 0, gap: nm = "~"})
                    dGaps += (nm = "~") ? 1 : 0
                }
                for j, dl in cs[3]
                    dLines.Push({x: 100, y: 75 + 50 * dl[1], w: 220, h: 14, text: dl[2]})
                dRel := {found: true, opts: dOpts, gaps: dGaps}
                dn := nfd.Call(dRel, dLines)
                dNames := "", dLeft := 0
                for j, o in dRel.opts
                    dNames .= (j > 1 ? "|" : "") . o.text, dLeft += o.gap ? 1 : 0
                ok := dn = cs[5] && dNames = cs[4] && dRel.gaps = dLeft
                ScrambleNote(ok ? "PASS" : "FAIL", "Rehit and Mulligan by their detail lines, " . cs[1] . ": [" . dNames . "] (want [" . cs[4] . "]), " . dn . " named or added (want " . cs[5] . "); Rehit [" . ReliefKeysText(ReliefPlan("Rehit", dRel, 0).keys) . "] Mulligan [" . ReliefKeysText(MulliganFollowKeys(dRel)) . "]")
                if (!ok)
                    fails += 1
            }
        }
        ; v5.4.2: the number at the start of a title is kept; a detail
        ; line with the picked card's circle read into its start ("V
        ; Rough ...") may begin up to 3.5 title heights left of the
        ; title, a plain detail line that far left still does not count.
        rpN := ReliefParse([{x: 100, y: 100, w: 300, h: 30, text: "2 PLAY IT AS IT LIES"}, {x: 100, y: 140, w: 220, h: 20, text: "Rough . 62 yd to pin"}])
        rpV := ReliefParse([{x: 100, y: 100, w: 240, h: 30, text: "LATERAL DROP"}, {x: 20, y: 140, w: 300, h: 20, text: "V Rough . 75 yd to pin"}])
        rpP := ReliefParse([{x: 100, y: 100, w: 240, h: 30, text: "LATERAL DROP"}, {x: 20, y: 140, w: 300, h: 20, text: "Rough . 75 yd to pin"}])
        ok := rpN.found && rpN.opts[1].text = "PLAY IT AS IT LIES" && rpN.opts[1].num = 2 && rpV.found && !rpP.found
        ScrambleNote(ok ? "PASS" : "FAIL", "titles: '2 PLAY IT AS IT LIES' keeps its number (" . (rpN.found ? rpN.opts[1].num : "not found") . "); a detail line with the circle read into it may start left of the title (" . (rpV.found ? "taken" : "NOT taken") . "), a plain one that far left may not (" . (rpP.found ? "TAKEN" : "not taken") . ")")
        if (!ok)
            fails += 1
        ; v5.4.2: PLAY IT AS IT LIES is printed by name, also when read
        ; as PLAY IT AS LIES on a small picture
        ok := ReliefShortName("PLAY IT AS IT LIES") = "PLAY IT AS IT LIES" && ReliefShortName("PLAY IT AS LIES") = "PLAY IT AS IT LIES" && ReliefShortName("lateral drop") = "LATERAL" && ReliefShortName("PLAY") = "PLAY"
        ScrambleNote(ok ? "PASS" : "FAIL", "names on the sheet: PLAY IT AS IT LIES (read whole or as PLAY IT AS LIES), LATERAL; a word that is no choice stays as read")
        if (!ok)
            fails += 1
        ; Mulligans on: OB shows 1 Rehit, 2 Mulligan.
        mul := {found: true, opts: [{text: "REHIT"}, {text: "MULLIGAN"}]}
        ok := ReliefKeysText(ReliefPlan("Rehit", mul, 2).keys) = "1 {Enter}" && ReliefKeysText(ReliefPlan("NextOption", mul, 1).keys) = "2"
            && ReliefKeysText(ReliefPlan("NextOption", mul, 2).keys) = "1" && ReliefKeysText(ReliefPlan("NextOption", mul, 0).keys) = "2"
            && ReliefKeysText(ReliefPlan("MoveForward", mul, 1).keys) = "" && ReliefKeysText(ReliefPlan("DropRehit", mul, 2).keys) = "{Enter}"
        ok := ok && ReliefKeysText(MulliganFollowKeys(mul)) = "2 {Enter}" && ReliefKeysText(MulliganFollowKeys(mul, 2)) = "{Enter}" && YellowReliefLabel("NextOption", mul, 1) = "NEXT: 2 MULLIGAN" && YellowReliefLabel("NextOption", mul, 2) = "NEXT: 1 REHIT"
            && YellowReliefLabel("DropRehit", mul, 2) = "ENTER: MULLIGAN" && YellowReliefLabel("MoveForward", mul, 1) = ""
        ScrambleNote(ok ? "PASS" : "FAIL", "OB with Mulligan: Rehit = 1 Enter, Next Option cycles 1-2, no Flag Line keys; Mulligan button = 2 Enter; labels NEXT: 2 MULLIGAN / ENTER: MULLIGAN")
        if (!ok)
            fails += 1
        ; ---- v5.3.0 screen watch ----
        ; The cheap looks on Bruce's screenshots, as captured and at 1920
        ; wide: the relief panel only on relief screens, the scramble
        ; cards only on scramble screens.
        for i, f in ["relief-water-lateral.jpg", "relief-water-flagline.jpg", "relief-ob-rehit.jpg", "relief-water-mulligan-picked.jpg", "gspro-2p.jpg", "gspro-3p.jpg", "gspro-4p-select.jpg"
            , "relief-dropzone.jpg", "relief-dropzone-rehit.jpg", "relief-dropzone-mulligan.jpg", "relief-penalty-lateral.jpg", "relief-penalty-flagline.jpg", "relief-penalty-rehit.jpg", "relief-penalty-mulligan.jpg", "relief-preview-lateral.jpg", "relief-preview-flagline.jpg", "relief-ob-mulligan.jpg"] {
            src := LoadPicture(dir . "\" . f)
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            W := NumGet(bm, 4, "Int"), H := NumGet(bm, 8, "Int")
            isRelief := InStr(f, "relief") ? 1 : 0
            ; (the 2026-11-30 screenshots also at 2560 and 1280 wide)
            for k, tw in (i > 7 ? [W, 2560, 1920, 1280] : [W, 1920]) {
                th := Round(H * tw / W)
                hbm := (tw = W) ? src : ShotScaled(src, W, H, tw, th)
                dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
                o := DllCall("SelectObject", "Ptr", dc, "Ptr", hbm, "Ptr")
                lwin := {found: true, x: 0, y: 0, w: tw, h: th}
                rl := ReliefLook(lwin, dc)
                sl := ScrambleBoxLook(lwin, dc) ? 1 : 0
                DllCall("SelectObject", "Ptr", dc, "Ptr", o, "Ptr")
                DllCall("DeleteDC", "Ptr", dc)
                ; The 2026-11-30 screenshots: the watch reads the corner on
                ; "any" (dark flat paint, whatever its colour); the panel's
                ; own colours ("up") depend on whether one sample row meets
                ; the panel's title band, which a few pixels decide - it
                ; is logged.  (After a read that saw no list, "up" lets the
                ; next read come at once instead of after 3 s.)
                seen := (i > 7) ? (rl.any ? 1 : 0) : (rl.up ? 1 : 0)
                ok := (seen = isRelief) && (sl = 1 - isRelief)
                ScrambleNote(ok ? "PASS" : "FAIL", "screen watch look, " . f . " at " . tw . "x" . th . ": relief panel " . (seen ? "seen" : "not seen") . " (panel " . Round(rl.panel * 100) . "%, cards " . Round((rl.card + rl.blue) * 100) . "%, dark flat " . Round(rl.flat * 100) . "%, by its colours " . (rl.up ? 1 : 0) . "), scramble cards " . (sl ? "seen" : "not seen"))
                if (!ok)
                    fails += 1
                if (hbm != src)
                    DllCall("DeleteObject", "Ptr", hbm)
            }
            DllCall("DeleteObject", "Ptr", src)
        }
        ; Any scenery: the relief panel cut from the water screenshot and
        ; laid over fairway, a 4-player scramble screen and OB sand; the
        ; scramble cards cut from the 3-player screenshot and laid over
        ; water and sand; and both again under a white grid drawn right
        ; across the picture (worse than the green's moving grid lines).
        scen := {}
        for i, f in ["relief-water-flagline.jpg", "relief-ob-rehit.jpg", "relief-water-lateral.jpg", "gspro-2p.jpg", "gspro-3p.jpg", "gspro-4p-select.jpg"] {
            src := LoadPicture(dir . "\" . f)
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            scen[f] := ShotScaled(src, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), 1920, 1196)
            DllCall("DeleteObject", "Ptr", src)
        }
        swin := {found: true, x: 0, y: 0, w: 1920, h: 1196}
        cases := [["relief", "relief-water-flagline.jpg", "gspro-2p.jpg"], ["relief", "relief-water-flagline.jpg", "gspro-4p-select.jpg"], ["relief", "relief-water-flagline.jpg", "relief-ob-rehit.jpg"]
            , ["relief", "relief-ob-rehit.jpg", "gspro-3p.jpg"], ["cards", "gspro-3p.jpg", "relief-water-lateral.jpg"], ["cards", "gspro-3p.jpg", "relief-ob-rehit.jpg"], ["cards", "gspro-4p-select.jpg", "relief-water-lateral.jpg"]]
        for i, cs in cases {
            for g, grid in [0, 1] {
                ddc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr"), sdc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
                scr0 := DllCall("GetDC", "Ptr", 0, "Ptr")
                work := DllCall("CreateCompatibleBitmap", "Ptr", scr0, "Int", 1920, "Int", 1196, "Ptr")
                DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr0)
                od := DllCall("SelectObject", "Ptr", ddc, "Ptr", work, "Ptr")
                os := DllCall("SelectObject", "Ptr", sdc, "Ptr", scen[cs[3]], "Ptr")
                DllCall("BitBlt", "Ptr", ddc, "Int", 0, "Int", 0, "Int", 1920, "Int", 1196, "Ptr", sdc, "Int", 0, "Int", 0, "UInt", 0x00CC0020)
                DllCall("SelectObject", "Ptr", sdc, "Ptr", scen[cs[2]], "Ptr")
                if (cs[1] = "relief")
                    px0 := 0, py0 := Round(1196 * 0.115), pw0 := Round(1196 * 0.38), ph0 := Round(1196 * 0.29)
                else
                    px0 := Round(1920 * 0.25), py0 := Round(1196 * 0.60), pw0 := Round(1920 * 0.50), ph0 := Round(1196 * 0.20)
                DllCall("BitBlt", "Ptr", ddc, "Int", px0, "Int", py0, "Int", pw0, "Int", ph0, "Ptr", sdc, "Int", px0, "Int", py0, "UInt", 0x00CC0020)
                if (grid) {
                    gx := 0
                    while (gx < 1920) {
                        DllCall("PatBlt", "Ptr", ddc, "Int", gx, "Int", 0, "Int", 1, "Int", 1196, "UInt", 0x00FF0062)
                        gx += 17
                    }
                    gy := 0
                    while (gy < 1196) {
                        DllCall("PatBlt", "Ptr", ddc, "Int", 0, "Int", gy, "Int", 1920, "Int", 1, "UInt", 0x00FF0062)
                        gy += 17
                    }
                }
                seen := (cs[1] = "relief") ? (ReliefLook(swin, ddc).up ? 1 : 0) : (ScrambleBoxLook(swin, ddc) ? 1 : 0)
                DllCall("SelectObject", "Ptr", sdc, "Ptr", os, "Ptr"), DllCall("SelectObject", "Ptr", ddc, "Ptr", od, "Ptr")
                DllCall("DeleteDC", "Ptr", sdc), DllCall("DeleteDC", "Ptr", ddc), DllCall("DeleteObject", "Ptr", work)
                ScrambleNote(seen ? "PASS" : "FAIL", "any scenery: " . (cs[1] = "relief" ? "relief panel" : "scramble cards") . " from " . cs[2] . " over " . cs[3] . (grid ? " under a white grid" : "") . ": " . (seen ? "seen" : "NOT seen"))
                if (!seen)
                    fails += 1
            }
        }
        ; Other picture shapes and sizes (v5.3.0, "all screens and
        ; resolutions").  Bruce's screenshots are all about 16:10.  A
        ; picture of another shape is built from them: scenery stretched
        ; to the shape, then the real relief panel (4 choices) or the real
        ; 4 scramble cards laid on it - at the same size against the
        ; picture's height, and at the size GSPro would give them if it
        ; sized its panels by the picture's width instead.  Each must be
        ; seen by the look and read in full.
        saveLearned2 := ScrambleLearned
        ScrambleLearned := {}
        pm := LoadPicture(dir . "\relief-water-mulligan.jpg")
        VarSetCapacity(bm, 32, 0)
        DllCall("GetObject", "Ptr", pm, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
        PW := NumGet(bm, 4, "Int"), PH := NumGet(bm, 8, "Int")
        pc := LoadPicture(dir . "\gspro-4p-select.jpg")
        DllCall("GetObject", "Ptr", pc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
        CW := NumGet(bm, 4, "Int"), CH := NumGet(bm, 8, "Int")
        shapes := [["16:9 (1920 x 1080)", 1920, 1080, 1.0], ["16:9, panels sized by width", 1920, 1080, 1.105]
            , ["4:3 (1440 x 1080)", 1440, 1080, 1.0], ["4:3, panels sized by width", 1440, 1080, 0.829]
            , ["5:4 (1350 x 1080)", 1350, 1080, 1.0]
            , ["21:9 (2560 x 1080)", 2560, 1080, 1.0], ["21:9, panels half-way to width", 2560, 1080, 1.22], ["21:9, panels sized by width", 2560, 1080, 1.485]
            , ["32:9 (3840 x 1080)", 3840, 1080, 1.0]
            , ["16:10 at 1440 lines (2317 x 1440)", 2317, 1440, 1.0], ["16:10 at 1300 lines (2092 x 1300)", 2092, 1300, 1.0]
            , ["16:9 at 1440 lines (2560 x 1440)", 2560, 1440, 1.0], ["16:9 at 4K (3840 x 2160)", 3840, 2160, 1.0]
            , ["16:10 at 900 lines (1448 x 900)", 1448, 900, 1.0], ["16:9 at 768 lines (1366 x 768)", 1366, 768, 1.0], ["4:3 at 768 lines (1024 x 768)", 1024, 768, 1.0]]
        for i, sp in shapes {
            tw := sp[2], th := sp[3], us := sp[4]
            for q, part in ["relief", "cards"] {
                hb := ShapePicture(part, part = "relief" ? pm : pc, part = "relief" ? PW : CW, part = "relief" ? PH : CH, tw, th, us)
                dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
                o := DllCall("SelectObject", "Ptr", dc, "Ptr", hb, "Ptr")
                swin2 := {found: true, x: 0, y: 0, w: tw, h: th, hwnd: 0}
                if (part = "relief") {
                    seen := ReliefLook(swin2, dc).up ? 1 : 0
                    scard := ScrambleBoxLook(swin2, dc) ? 1 : 0
                    DllCall("SelectObject", "Ptr", dc, "Ptr", o, "Ptr")
                    rel := ReliefRead(swin2, Func("ShotRead").Bind(hb))
                    got := ReliefNote(rel)
                    ok := seen && !scard && (got = "4 choices: 1 LATERAL DROP, 2 FLAG LINE, 3 REHIT, 4 MULLIGAN")
                    ScrambleNote(ok ? "PASS" : "FAIL", "picture shape " . sp[1] . ": relief list " . (seen ? "seen" : "NOT seen") . " by the look, read as [" . got . "]" . (scard ? ", scramble look fooled" : ""))
                } else {
                    seen := ScrambleBoxLook(swin2, dc) ? 1 : 0
                    srel := ReliefLook(swin2, dc).up ? 1 : 0
                    DllCall("SelectObject", "Ptr", dc, "Ptr", o, "Ptr")
                    st := ScrambleCardStrip(swin2)
                    how := "", nb := 0
                    for z, fz in (th >= 2000 ? [1] : th < 850 ? [3, 4] : th < 1300 ? [2, 3] : [1, 2]) {
                        rd := ShotRead(hb, st.x, st.y, st.w, st.h, fz)
                        nz := ScrambleRowButtons(rd.lines).Length()
                        how .= fz . "x: " . nz . " "
                        nb := Max(nb, nz)
                        if (nb >= 4)
                            break
                    }
                    ok := seen && !srel && nb = 4
                    ScrambleNote(ok ? "PASS" : "FAIL", "picture shape " . sp[1] . ": 4 scramble cards " . (seen ? "seen" : "NOT seen") . " by the look, " . nb . " read in the strip (" . Trim(how) . ")" . (srel ? ", relief look fooled" : ""))
                }
                DllCall("DeleteDC", "Ptr", dc)
                DllCall("DeleteObject", "Ptr", hb)
                if (!ok)
                    fails += 1
            }
        }
        ; A screen left of and above the main one has negative
        ; coordinates: the same looks through a picture placed there.
        for q, part in ["relief", "cards"] {
            hb := ShapePicture(part, part = "relief" ? pm : pc, part = "relief" ? PW : CW, part = "relief" ? PH : CH, 1920, 1080, 1.0)
            dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
            o := DllCall("SelectObject", "Ptr", dc, "Ptr", hb, "Ptr")
            DllCall("SetWindowOrgEx", "Ptr", dc, "Int", -1920, "Int", -1200, "Ptr", 0)
            nwin := {found: true, x: -1920, y: -1200, w: 1920, h: 1080, hwnd: 0}
            seen := (part = "relief") ? (ReliefLook(nwin, dc).up ? 1 : 0) : (ScrambleBoxLook(nwin, dc) ? 1 : 0)
            other := (part = "relief") ? (ScrambleBoxLook(nwin, dc) ? 1 : 0) : (ReliefLook(nwin, dc).up ? 1 : 0)
            blk := ScreenBlock(-1920, -1200, 40, 40, dc)
            px := ScreenBlockPixel(blk, -1900, -1190)
            ScreenRowsFree(blk)
            DllCall("SetWindowOrgEx", "Ptr", dc, "Int", 0, "Int", 0, "Ptr", 0)
            DllCall("SelectObject", "Ptr", dc, "Ptr", o, "Ptr")
            DllCall("DeleteDC", "Ptr", dc)
            DllCall("DeleteObject", "Ptr", hb)
            ok := seen && !other && px >= 0
            ScrambleNote(ok ? "PASS" : "FAIL", "a screen left of and above the main one (picture at -1920, -1200): " . (part = "relief" ? "relief list" : "scramble cards") . " " . (seen ? "seen" : "NOT seen") . " by the look" . (other ? ", the other look fooled" : "") . (px < 0 ? ", pixel read failed" : ""))
            if (!ok)
                fails += 1
        }
        DllCall("DeleteObject", "Ptr", pm)
        DllCall("DeleteObject", "Ptr", pc)
        ; GSPro 4's look, drawn from Bruce's bay photos: the cheap look
        ; (the bright blue Select button in a dark card), the read of
        ; every card, where each name is, with the player board up.
        for i, gc in [[3840, 2160, 4, 2], [3840, 2160, 3, 1], [2560, 1440, 4, 4], [1920, 1080, 4, 2], [1920, 1080, 2, 2], [1920, 1080, 3, 3], [1280, 800, 4, 1]] {
            tw := gc[1], th := gc[2], gn := gc[3], ghi := gc[4]
            gnames := [], gd := []
            for k, nm in ["AL", "SAM", "BOB", "DON"] {
                if (k <= gn)
                    gnames.Push(nm), gd.Push([140, 146, 144, 194][k])
            }
            g4 := G4Picture(tw, th, gnames, gd, ghi)
            dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
            o := DllCall("SelectObject", "Ptr", dc, "Ptr", g4.hbm, "Ptr")
            gwin := {found: true, x: 0, y: 0, w: tw, h: th, hwnd: 0}
            seen := ScrambleBoxLook(gwin, dc) ? 1 : 0
            rl := ReliefLook(gwin, dc)
            DllCall("SelectObject", "Ptr", dc, "Ptr", o, "Ptr")
            DllCall("DeleteDC", "Ptr", dc)
            st := ScrambleCardStrip(gwin)
            how := "", bestU := [], bestL := ""
            for z, fz in (th >= 2000 ? [1] : th < 850 ? [3, 4] : th < 1300 ? [2, 3] : [1, 2]) {
                rd := ShotRead(g4.hbm, st.x, st.y, st.w, st.h, fz)
                uz := ScrambleRowButtons(rd.lines)
                how .= fz . "x: " . uz.Length() . " "
                if (uz.Length() > bestU.Length())
                    bestU := uz, bestL := rd.lines
                if (bestU.Length() >= gn)
                    break
            }
            okNames := (bestU.Length() = gn), nameNote := ""
            if (okNames) {
                gcards := {uses: bestU, lines: bestL}
                for k, nr in g4.names {
                    ; as the program does it: the names' row from the read,
                    ; else the set distance above the Select word
                    pt := ScrambleNamePoint(gcards, k)
                    inside := IsObject(pt) && pt[1] >= nr.x && pt[1] <= nr.x + nr.w && pt[2] >= nr.y - nr.h * 0.3 && pt[2] <= nr.y + nr.h * 1.3
                    nameNote .= k . (inside ? " on the name  " : " OFF (" . (IsObject(pt) ? pt[1] . "," . pt[2] : "none") . " vs " . nr.x . "," . nr.y . " " . nr.w . "x" . nr.h . ")  ")
                    if (!inside)
                        okNames := false
                }
            }
            ok := seen && bestU.Length() = gn && okNames
            if (!okNames && IsObject(bestL)) {
                dbg := ""
                for q, ln in bestL
                    dbg .= "[" . ln.text . " @" . ln.x . "," . ln.y . " " . ln.w . "x" . ln.h . "] "
                ScrambleNote("NOTE", "lines of that read: " . SubStr(dbg, 1, 1500) . " | Select boxes: " . bestU[1].x . "," . bestU[1].y . " " . bestU[1].w . "x" . bestU[1].h)
            }
            ScrambleNote(ok ? "PASS" : "FAIL", "GSPro 4 look (drawn) " . tw . " x " . th . ", " . gn . " cards, card " . ghi . " highlighted: cards " . (seen ? "seen" : "NOT seen") . " by the look, " . bestU.Length() . " read (" . Trim(how) . "), name clicks " . Trim(nameNote) . "; the player board " . (rl.up ? "looks like a relief panel to the look" : "does not fool the relief look") . " (" . Round(rl.panel * 100) . " / " . Round(rl.card * 100) . " / " . Round(rl.blue * 100) . "%)")
            if (!ok)
                fails += 1
            DllCall("DeleteObject", "Ptr", g4.hbm)
        }
        ; no cards on screen: the look stays quiet
        g4 := G4Picture(1920, 1080, [], [], 0, 8, false)
        dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
        o := DllCall("SelectObject", "Ptr", dc, "Ptr", g4.hbm, "Ptr")
        seen := ScrambleBoxLook({found: true, x: 0, y: 0, w: 1920, h: 1080, hwnd: 0}, dc) ? 1 : 0
        DllCall("SelectObject", "Ptr", dc, "Ptr", o, "Ptr")
        DllCall("DeleteDC", "Ptr", dc)
        DllCall("DeleteObject", "Ptr", g4.hbm)
        ScrambleNote(!seen ? "PASS" : "FAIL", "GSPro 4 look (drawn), no cards up: the scramble look " . (seen ? "is fooled" : "stays quiet"))
        if (seen)
            fails += 1
        ScrambleLearned := saveLearned2
        for f, hb in scen
            DllCall("DeleteObject", "Ptr", hb)
        ; Learned cards on the real 2-player screenshot at 1920 wide: the
        ; read's buttons teach the spots; the look then sees these cards
        ; and not the relief screen; the name spot sits on the card.
        lsrc := LoadPicture(dir . "\gspro-2p.jpg")
        VarSetCapacity(bm, 32, 0)
        DllCall("GetObject", "Ptr", lsrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
        LW := NumGet(bm, 4, "Int"), LH := NumGet(bm, 8, "Int"), lth := Round(LH * 1920 / LW)
        lhbm := ShotScaled(lsrc, LW, LH, 1920, lth)
        DllCall("DeleteObject", "Ptr", lsrc)
        lwin := {found: true, x: 0, y: 0, w: 1920, h: lth}
        lb := ScrambleCardBand(lwin)
        lread := ShotRead(lhbm, lb.x, lb.y, lb.w, lb.h, 2)
        luses := ScrambleButtons({found: true, win: lwin, lines: lread.lines, text: lread.text, lc: LowerStr(lread.text)})
        ldc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
        lo := DllCall("SelectObject", "Ptr", ldc, "Ptr", lhbm, "Ptr")
        saveLearned := ScrambleLearned, ScrambleLearned := {}
        learnedOk := (luses.MaxIndex() = 2) && ScrambleLearn({uses: luses, n: 2, auto: false, lines: lread.lines}, lwin, ldc)
        seesCards := ScrambleLearnedLook(lwin, ldc)
        lnm := ScrambleNameFromLines(lread.lines, luses, 2)
        DllCall("SelectObject", "Ptr", ldc, "Ptr", lo, "Ptr")
        DllCall("DeleteDC", "Ptr", ldc)
        DllCall("DeleteObject", "Ptr", lhbm)
        rsrc := LoadPicture(dir . "\relief-water-lateral.jpg")
        VarSetCapacity(bm, 32, 0)
        DllCall("GetObject", "Ptr", rsrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
        rhbm := ShotScaled(rsrc, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), 1920, lth)
        DllCall("DeleteObject", "Ptr", rsrc)
        rdc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
        ro := DllCall("SelectObject", "Ptr", rdc, "Ptr", rhbm, "Ptr")
        seesRelief := ScrambleLearnedLook(lwin, rdc)
        DllCall("SelectObject", "Ptr", rdc, "Ptr", ro, "Ptr")
        DllCall("DeleteDC", "Ptr", rdc)
        DllCall("DeleteObject", "Ptr", rhbm)
        u2 := luses[2]
        nameOk := IsObject(lnm) && IsObject(u2) && Abs(lnm[1] - (u2.x + u2.w / 2)) < 60 && lnm[2] < u2.y - 4 * u2.h && lnm[2] > u2.y - 11 * u2.h
        ok := learnedOk && seesCards = 2 && !seesRelief && nameOk
        ScrambleNote(ok ? "PASS" : "FAIL", "learned scramble spots (gspro-2p at 1920 wide): learned " . learnedOk . ", sees the cards " . seesCards . ", sees the relief screen " . seesRelief . "; card 2's name at " . (IsObject(lnm) ? lnm[1] . "," . lnm[2] : "none") . " (USE at " . (IsObject(u2) ? Round(u2.x + u2.w / 2) . "," . u2.y : "?") . ")")
        if (!ok)
            fails += 1
        ScrambleLearned := saveLearned
        ; ---- No fixed colours (v5.3.0) ----
        ; Bruce, 2026-11-28: "people may change there colors and there
        ; scenary so id rather not rely heavily on exact colors".  His
        ; own screenshots with their colours changed twelve ways: turned
        ; round the colour wheel, red and blue swapped, half and no
        ; colour, washed out, dimmed, brightened.  The cards' sign must
        ; be there in every one that keeps any colour and never on the
        ; same view without the cards; the relief list's corner must be
        ; taken for "read this" in every one.
        ncLearned := ScrambleLearned, ScrambleLearned := {}
        recols := [["hue +60", HueMatrix(60), ""], ["hue +120", HueMatrix(120), ""], ["hue +180", HueMatrix(180), ""], ["hue +240", HueMatrix(240), ""], ["hue +300", HueMatrix(300), ""]
            , ["red and blue swapped", [0, 0, 1, 0, 1, 0, 1, 0, 0], ""], ["half colour", SatMatrix(0.5), ""], ["strong colour", SatMatrix(1.5), ""], ["no colour", SatMatrix(0), ""]
            , ["washed out", [0.85, 0, 0, 0, 0.85, 0, 0, 0, 0.85], [0.12, 0.12, 0.12]], ["dimmed", [0.7, 0, 0, 0, 0.7, 0, 0, 0, 0.7], ""], ["brightened", [1.15, 0, 0, 0, 1.15, 0, 0, 0, 1.15], [0.04, 0.04, 0.04]]]
        ncNote := "", ncBad := 0, ncN := 0, ncLeast := 99
        for i, f in ["gspro-2p.jpg", "gspro-3p.jpg", "gspro-4p.jpg", "gspro-2p-select.jpg", "gspro-3p-select.jpg", "gspro-4p-select.jpg"] {
            ncSrc := LoadPicture(dir . "\" . f)
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", ncSrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            ncW := NumGet(bm, 4, "Int"), ncH := NumGet(bm, 8, "Int")
            for k, tw in (f = "gspro-4p-select.jpg" ? [1920, 1280, ncW] : [1920]) {
                th := Round(ncH * tw / ncW)
                ncBase := ShotScaled(ncSrc, ncW, ncH, tw, th)
                ncBare := ShotNoCards(ncBase, tw, th)
                ncWin := {found: true, x: 0, y: 0, w: tw, h: th, hwnd: 0}
                for q, rcl in recols {
                    ncA := ShotRecolour(ncBase, tw, th, rcl[2], rcl[3]), ncB := ShotRecolour(ncBare, tw, th, rcl[2], rcl[3])
                    ; three looks each: a look starts on another row every time
                    sa := 0, sb := 0
                    Loop, 3 {
                        la := ShotLook("cards", ncWin, ncA), lb := ShotLook("cards", ncWin, ncB)
                        sa += (la.strong ? 1 : 0)
                        sb += (lb.strong ? 1 : 0)
                    }
                    ch := LookChanged(la, lb, false)
                    ncLeast := Min(ncLeast, ch)
                    ok := (sa = (rcl[1] = "no colour" ? 0 : 3)) && sb = 0 && ch >= 2
                    ncN += 1
                    if (!ok)
                        ncBad += 1, ncNote .= f . " " . tw . " wide, " . rcl[1] . ": sign on " . sa . " of 3 looks, without the cards on " . sb . ", parts changed " . ch . "; "
                    DllCall("DeleteObject", "Ptr", ncA), DllCall("DeleteObject", "Ptr", ncB)
                }
                DllCall("DeleteObject", "Ptr", ncBare), DllCall("DeleteObject", "Ptr", ncBase)
            }
            DllCall("DeleteObject", "Ptr", ncSrc)
        }
        ScrambleNote(ncBad ? "FAIL" : "PASS", "no fixed colours, scramble cards: Bruce's 6 screenshots (one of them at 3 sizes) recoloured 12 ways, " . ncN . " pictures - the cards' sign (a strongly coloured button of any colour in a darker card) was there on every look in every colouring that keeps colour, not once on the same view without the cards, and without any colour there is no sign (the small read finds those); cards coming up changed " . ncLeast . " or more of the strip's 70 parts (2 count)" . (ncBad ? " - " . ncBad . " WRONG: " . SubStr(ncNote, 1, 1500) : ""))
        if (ncBad)
            fails += 1
        ; the relief list's corner, and the round's board it takes the place of
        ncSrc := LoadPicture(dir . "\gspro-4p.jpg")
        VarSetCapacity(bm, 32, 0)
        DllCall("GetObject", "Ptr", ncSrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
        ncBoardH := Round(NumGet(bm, 8, "Int") * 1920 / NumGet(bm, 4, "Int"))
        ncBoard := ShotScaled(ncSrc, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), 1920, ncBoardH)
        DllCall("DeleteObject", "Ptr", ncSrc)
        ncNote := "", ncBad := 0, ncN := 0, ncLeast := 99, ncUp := 0, ncFlat := 1
        for i, f in ["relief-water-flagline.jpg", "relief-water-lateral.jpg", "relief-ob-rehit.jpg", "relief-water-mulligan-picked.jpg"] {
            ncSrc := LoadPicture(dir . "\" . f)
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", ncSrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            ncW := NumGet(bm, 4, "Int"), ncH := NumGet(bm, 8, "Int")
            for k, tw in (f = "relief-ob-rehit.jpg" ? [1920, 1280] : [1920]) {
                th := Round(ncH * tw / ncW)
                ncBase := ShotScaled(ncSrc, ncW, ncH, tw, th)
                ncBd := (tw = 1920) ? ncBoard : ShotScaled(ncBoard, 1920, ncBoardH, tw, Round(ncBoardH * tw / 1920))
                ncWin := {found: true, x: 0, y: 0, w: tw, h: th, hwnd: 0}
                ncBWin := {found: true, x: 0, y: 0, w: tw, h: Round(ncBoardH * tw / 1920), hwnd: 0}
                for q, rcl in recols {
                    ncA := ShotRecolour(ncBase, tw, th, rcl[2], rcl[3]), ncB := ShotRecolour(ncBd, tw, ncBWin.h, rcl[2], rcl[3])
                    la := ShotLook("relief", ncWin, ncA), lb := ShotLook("relief", ncBWin, ncB)
                    ch := LookChanged(la, lb, true)
                    ncLeast := Min(ncLeast, ch), ncFlat := Min(ncFlat, la.flat)
                    ncUp += (la.up ? 1 : 0)
                    ok := la.any && ch >= 3
                    ncN += 1
                    if (!ok)
                        ncBad += 1, ncNote .= f . " " . tw . " wide, " . rcl[1] . ": dark flat paint " . Round(la.flat * 100) . "%, parts changed against the board " . ch . "; "
                    DllCall("DeleteObject", "Ptr", ncA), DllCall("DeleteObject", "Ptr", ncB)
                }
                DllCall("DeleteObject", "Ptr", ncBase)
                if (ncBd != ncBoard)
                    DllCall("DeleteObject", "Ptr", ncBd)
            }
            DllCall("DeleteObject", "Ptr", ncSrc)
        }
        ScrambleNote(ncBad ? "FAIL" : "PASS", "no fixed colours, relief list: Bruce's 4 relief screenshots recoloured 12 ways, " . ncN . " pictures - the corner was taken for 'read this' on every one (dark flat paint " . Round(ncFlat * 100) . "% or more; the panel's own known colours were there on only " . ncUp . "), and the list in place of the round's board changed " . ncLeast . " or more of the corner's 48 parts (3 count)" . (ncBad ? " - " . ncBad . " WRONG: " . SubStr(ncNote, 1, 1500) : ""))
        if (ncBad)
            fails += 1
        ; Read with the real reader in four colourings: every choice,
        ; the highlighted one (the card that stands out, whatever its
        ; colour), and the words: still there in another colouring,
        ; gone on the round's view.
        for i, t in [["relief-water-flagline.jpg", 2, "LATERAL DROP|FLAG LINE|REHIT"], ["relief-water-lateral.jpg", 1, "LATERAL DROP|FLAG LINE|REHIT"], ["relief-water-mulligan-picked.jpg", 4, "LATERAL DROP|FLAG LINE|REHIT|MULLIGAN"], ["relief-ob-rehit.jpg", 1, "REHIT"]] {
            ncSrc := LoadPicture(dir . "\" . t[1])
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", ncSrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            ncW := NumGet(bm, 4, "Int"), ncH := NumGet(bm, 8, "Int"), th := Round(ncH * 1920 / ncW)
            ncBase := ShotScaled(ncSrc, ncW, ncH, 1920, th)
            DllCall("DeleteObject", "Ptr", ncSrc)
            ncWin := {found: true, x: 0, y: 0, w: 1920, h: th, hwnd: 0}
            ncOther := ShotRecolour(ncBase, 1920, th, recols[2][2], recols[2][3])
            for q, ri in [3, 6, 10, 9] {
                rcl := recols[ri]
                ncA := ShotRecolour(ncBase, 1920, th, rcl[2], rcl[3])
                rel := ReliefRead(ncWin, Func("ShotRead").Bind(ncA))
                sel := ReliefSelected(rel, Func("ShotPixel").Bind(ncA))
                names := ""
                for j, o in rel.opts
                    names .= (j > 1 ? "|" : "") . o.text
                stA := ShotWords(rel.opts, ncA, ncA), stO := ShotWords(rel.opts, ncA, ncOther), stB := ShotWords(rel.opts, ncA, ncBoard)
                ; without colour the highlight is 12 levels of grey: it may go unseen, it may not be put on another card
                ; every choice by name - or, when the reader loses one in this
                ; colouring, in its place all the same, so the numbers hold
                namesOk := (names = t[3])
                if (!namesOk && rel.opts.MaxIndex() = StrSplit(t[3], "|").MaxIndex()) {
                    namesOk := true
                    for j, nm in StrSplit(t[3], "|") {
                        if (rel.opts[j].text != nm && !rel.opts[j].gap)
                            namesOk := false
                    }
                }
                ; OB Rehit must press REHIT's own number
                wantRehit := 0
                for j, nm in StrSplit(t[3], "|") {
                    if (nm = "REHIT")
                        wantRehit := j
                }
                rehitKeys := ReliefKeysText(ReliefPlan("Rehit", rel, sel).keys)
                ok := rel.found && namesOk && (sel = t[2] || (ri = 9 && sel = 0)) && stA = 1 && stO = 1 && stB = 0 && rehitKeys = wantRehit . " {Enter}"
                ScrambleNote(ok ? "PASS" : "FAIL", "no fixed colours, " . t[1] . " " . rcl[1] . ": read [" . names . "]" . (names != t[3] && namesOk ? " (a choice the reader lost kept its place)" : "") . ", highlighted " . sel . " (want " . t[2] . (ri = 9 ? " or none" : "") . "), OB Rehit presses [" . rehitKeys . "]; the read words are still there on this picture (" . stA . "), in another colouring (" . stO . "), and gone on the round's view (" . (stB = 0 ? "gone" : stB) . ")")
                if (!ok) {
                    fails += 1
                    ScrambleNote("FAIL", "  read: " . ReliefLinesText(rel))
                }
                DllCall("DeleteObject", "Ptr", ncA)
            }
            DllCall("DeleteObject", "Ptr", ncOther), DllCall("DeleteObject", "Ptr", ncBase)
        }
        DllCall("DeleteObject", "Ptr", ncBoard)
        ; The cards, read with the real reader in three colourings: the
        ; small read finds Select words, the full strip every card, and
        ; the words are still there / gone as they should be.
        ncSrc := LoadPicture(dir . "\gspro-4p-select.jpg")
        VarSetCapacity(bm, 32, 0)
        DllCall("GetObject", "Ptr", ncSrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
        ncW := NumGet(bm, 4, "Int"), ncH := NumGet(bm, 8, "Int"), th := Round(ncH * 1920 / ncW)
        ncBase := ShotScaled(ncSrc, ncW, ncH, 1920, th)
        DllCall("DeleteObject", "Ptr", ncSrc)
        ncBare := ShotNoCards(ncBase, 1920, th)
        ncWin := {found: true, x: 0, y: 0, w: 1920, h: th, hwnd: 0}
        for q, ri in [2, 6, 9, 11] {
            rcl := recols[ri]
            ncA := ShotRecolour(ncBase, 1920, th, rcl[2], rcl[3]), ncB := ShotRecolour(ncBare, 1920, th, rcl[2], rcl[3])
            ncOther := ShotRecolour(ncBase, 1920, th, recols[4][2], recols[4][3])
            ; the small read's part of the picture, at its size for 1080 lines (2x)
            pw := Min(1920, Round(th * 1.7)), px := (1920 - pw) // 2
            small := ScrambleButtons({lines: ShotRead(ncA, px, Round(th * 0.56), pw, Round(th * 0.30), 2).lines}).Length()
            smallB := ScrambleButtons({lines: ShotRead(ncB, px, Round(th * 0.56), pw, Round(th * 0.30), 2).lines}).Length()
            st := ScrambleCardStrip(ncWin)
            uz := ScrambleRowButtons(ShotRead(ncA, st.x, st.y, st.w, st.h, 2).lines)
            stA := ShotWords(uz, ncA, ncA), stO := ShotWords(uz, ncA, ncOther), stB := ShotWords(uz, ncA, ncB)
            ok := small >= 1 && smallB = 0 && uz.Length() = 4 && stA = 1 && stO = 1 && stB = 0
            ScrambleNote(ok ? "PASS" : "FAIL", "no fixed colours, 4 scramble cards " . rcl[1] . ": the small read finds " . small . " Select words (" . smallB . " on the same view without the cards), the strip read " . uz.Length() . " cards; their words are still there on this picture (" . stA . "), in another colouring (" . stO . "), and gone without the cards (" . (stB = 0 ? "gone" : stB) . ")")
            if (!ok)
                fails += 1
            DllCall("DeleteObject", "Ptr", ncA), DllCall("DeleteObject", "Ptr", ncB), DllCall("DeleteObject", "Ptr", ncOther)
        }
        DllCall("DeleteObject", "Ptr", ncBare), DllCall("DeleteObject", "Ptr", ncBase)
        ScrambleLearned := ncLearned
        ; ---- v5.4.0: GSPro's SCOUT bar ----
        ; The bar's words as the reader gives them (from Bruce's bay
        ; photos, 2026-11-30): the bar; the bar with SCOUT misread; and
        ; the bars that are not it - the relief list's bottom bar, a
        ; dialog with Cancel / Reset / Clubs.
        sp := ScoutParse([{text: "SCOUT Arrows move the target . Click to place it . Scroll zoom . Q / E or right-drag rotate . G grid . D balls: all", x: 400, y: 1400, w: 600, h: 18}
            , {text: "CANCEL Esc", x: 392, y: 1436, w: 100, h: 20}, {text: "CLUBS M", x: 585, y: 1436, w: 85, h: 20}, {text: "RESET A", x: 682, y: 1436, w: 85, h: 20}
            , {text: "GO TO PIN W", x: 778, y: 1436, w: 110, h: 20}, {text: "AIM HERE J", x: 898, y: 1436, w: 108, h: 20}])
        sp2 := ScoutParse([{text: "SC0UT Arrows move the target", x: 400, y: 1400, w: 300, h: 18}, {text: "CANCEL Esc - + CLUBS M RESET A GO TO PIN W AIM HERE J", x: 392, y: 1436, w: 615, h: 20}])
        sp3 := ScoutParse([{text: "- + RECENTER FURTHER BACK CLOSER PREVIEW LIE", x: 392, y: 1436, w: 615, h: 20}])
        sp4 := ScoutParse([{text: "CLUBS", x: 392, y: 1400, w: 80, h: 20}, {text: "RESET", x: 500, y: 1436, w: 80, h: 20}, {text: "CANCEL", x: 600, y: 1436, w: 80, h: 20}])
        sp5 := ScoutParse([{text: "SCOUT", x: 392, y: 1400, w: 80, h: 20}, {text: "Shot Options", x: 500, y: 1436, w: 80, h: 20}])
        ok := sp.found && sp.n >= 8 && sp.boxes.Length() = 6 && sp2.found && !sp3.found && !sp4.found && !sp5.found
        ScrambleNote(ok ? "PASS" : "FAIL", "SCOUT bar words: the bar is known (" . sp.n . " of its words, " . sp.boxes.Length() . " lines), also with SCOUT misread (" . sp2.found . ": " . sp2.hits . "); the relief list's bottom bar (" . sp3.found . "), a Cancel / Reset / Clubs dialog (" . sp4.found . ") and the word SCOUT alone (" . sp5.found . ") are not it")
        if (!ok)
            fails += 1
        ; v5.4.1: the Basic screen layouts (SCOUT = Bruce's option 2)
        LoadProfile("Basic Secondary")
        sjs := ""
        for i, id in ["putt", "flyover", "heatmap", "teeleft", "teeright", "clubup", "clubdown", "up", "left", "shotcam", "resetaim"]
            sjs .= id . ":" . ScreenJob("scout", id) . " "
        ok := (sjs = "putt:GoToPin flyover:Grid heatmap:Cancel teeleft:TurnLeft teeright:TurnRight clubup:ZoomIn clubdown:ZoomOut up:own left:own shotcam:own resetaim:own ")
            && ScreenJobInfo("scout", "TurnLeft")[3] = "q" && ScreenJobInfo("scout", "TurnRight")[3] = "e" && ScreenJobInfo("scout", "ZoomIn")[3] = "@wheelup" && ScreenJobInfo("scout", "ZoomOut")[3] = "@wheeldown"
            && ScreenJobInfo("scout", "GoToPin")[3] = "w" && ScreenJobInfo("scout", "Grid")[3] = "g" && ScreenJobInfo("scout", "Cancel")[3] = "{Esc}" && ScreenJobInfo("scout", "Clubs")[3] = "m"
            && ScreenJob("scramble", "resetaim") = "Card1" && ScreenJob("scramble", "teeleft") = "Card2" && ScreenJob("scramble", "teeright") = "Card3" && ScreenJob("scramble", "shotcam") = "Card4" && ScreenJob("scramble", "right") = "Take" && ScreenJob("scramble", "putt") = "own"
            && ScreenJob("relief", "teeleft") = "Rehit" && ScreenJob("relief", "right") = "DropRehit" && ScreenJob("relief", "left") = "NextOption" && ScreenJob("relief", "up") = "MoveForward" && ScreenJob("relief", "down") = "MoveBack" && ScreenJob("relief", "clubup") = "own"
            && !ScreenCustom("scout") && !ScreenCustom("relief") && !ScreenCustom("scramble") && ScreenCardHint() = "Reset Aim 1, Tee Left 2, Tee Right 3, Shot Cam 4"
        ScrambleNote(ok ? "PASS" : "FAIL", "Basic screen layouts: SCOUT [" . sjs . "] (no FN needed: Tee Left / Right turn Q / E, Club Up / Down zoom, Putt W, Flyover G, Heat Map Esc); scramble cards 1-4 on the bottom row, Aim Right takes; relief = the FN Smart Clicks")
        if (!ok)
            fails += 1
        ; No SCOUT bar on any of Bruce's real screenshots (rounds, cards,
        ; relief lists with their own bottom bar): the read says no.
        scNo := 0, scNoLog := ""
        for i, f in ["gspro-2p.jpg", "gspro-3p-select.jpg", "gspro-4p-select.jpg", "relief-water-flagline.jpg", "relief-ob-rehit.jpg", "relief-water-mulligan.jpg"
            , "relief-penalty-flagline.jpg", "relief-penalty-mulligan.jpg", "relief-preview-flagline.jpg", "relief-preview-lateral.jpg", "relief-dropzone.jpg", "relief-ob-mulligan.jpg"] {
            src := LoadPicture(dir . "\" . f)
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            fw := NumGet(bm, 4, "Int"), fh := NumGet(bm, 8, "Int")
            fwin := {x: 0, y: 0, w: fw, h: fh}
            sr := ScoutRead(fwin, Func("ShotRead").Bind(src))
            sl := ShotLook("scout", fwin, src)
            if (sr.found)
                scNo += 1
            scNoLog .= f . " " . (sr.found ? "FOUND [" . sr.hits . "]" : "no") . " (dark flat " . Round(sl.flat * 100) . "% in the middle, " . Round(sl.out * 100) . "% beside it, sign " . sl.sign . "); "
            DllCall("DeleteObject", "Ptr", src)
        }
        ScrambleNote(scNo ? "FAIL" : "PASS", "SCOUT bar, Bruce's real screenshots without it: " . scNoLog)
        if (scNo)
            fails += 1
        ; Bruce's real SCOUT screenshots (2026-11-30: the plain bar,
        ; with CLUBS' arcs, and at the green with its grid), as captured
        ; and shrunk to six picture sizes down to 1024 wide: the bar is
        ; read, its place gives the sign, its words are found again on
        ; the same picture and not on a round's view.  (What the relief
        ; and scramble looks make of these screens is logged.)
        rvSrc := LoadPicture(dir . "\gspro-2p.jpg")
        VarSetCapacity(bm, 32, 0)
        DllCall("GetObject", "Ptr", rvSrc, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
        rvW := NumGet(bm, 4, "Int"), rvH := NumGet(bm, 8, "Int")
        for i, f in ["scout-fairway.jpg", "scout-clubs.jpg", "scout-green-grid.jpg"] {
            src := LoadPicture(dir . "\" . f)
            VarSetCapacity(bm, 32, 0)
            DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
            fw := NumGet(bm, 4, "Int"), fh := NumGet(bm, 8, "Int")
            rsBad := 0, rsLog := ""
            for k, tw in [fw, 2560, 1920, 1600, 1366, 1280, 1024] {
                th := Round(fh * tw / fw)
                hbm := (tw = fw) ? src : ShotScaled(src, fw, fh, tw, th)
                rv := ShotScaled(rvSrc, rvW, rvH, tw, th)
                fwin := {found: true, x: 0, y: 0, w: tw, h: th}
                sr := ScoutRead(fwin, Func("ShotRead").Bind(hbm))
                sl := ShotLook("scout", fwin, hbm)
                rl := ShotLook("relief", fwin, hbm)
                wA := sr.found ? ShotWords(sr.boxes, hbm, hbm) : -9, wB := sr.found ? ShotWords(sr.boxes, hbm, rv) : -9
                okS := sr.found && sl.sign && wA = 1 && wB = 0
                if (!okS)
                    rsBad += 1
                scText := ""
                if (!sr.found) {
                    for li, ln in sr.lines
                        scText .= ln.text . " / "
                }
                rsLog .= tw . "x" . th . ": " . (sr.found ? "read at " . sr.scale . "x (" . sr.n . " words)" : "NOT READ [" . sr.hits . "] {" . SubStr(scText, 1, 260) . "}") . ", dark flat " . Round(sl.flat * 100) . "% (beside " . Round(sl.out * 100) . "%) sign " . sl.sign . ", words still there " . wA . " / gone " . wB . ", relief look " . (rl.up ? "up" : "quiet") . "; "
                DllCall("DeleteObject", "Ptr", rv)
                if (hbm != src)
                    DllCall("DeleteObject", "Ptr", hbm)
            }
            DllCall("DeleteObject", "Ptr", src)
            ScrambleNote(rsBad ? "FAIL" : "PASS", "SCOUT bar, Bruce's real screenshot " . f . ": " . rsLog)
            if (rsBad)
                fails += 1
        }
        DllCall("DeleteObject", "Ptr", rvSrc)
        ; The bar drawn to the real bar's measurements, at five picture
        ; sizes (other picture shapes than Bruce's 16:10): read, its
        ; place gives the sign, its words are found again on the same
        ; picture and not on the view without the bar.
        scBad := 0, scLog := ""
        for i, sz in [[1920, 1200], [1920, 1080], [1280, 800], [2560, 1440], [3840, 2160]] {
            sbm := ScoutPicture(sz[1], sz[2], true), sbn := ScoutPicture(sz[1], sz[2], false)
            fwin := {x: 0, y: 0, w: sz[1], h: sz[2]}
            sr := ScoutRead(fwin, Func("ShotRead").Bind(sbm))
            srn := ScoutRead(fwin, Func("ShotRead").Bind(sbn))
            sl := ShotLook("scout", fwin, sbm), sln := ShotLook("scout", fwin, sbn)
            wA := sr.found ? ShotWords(sr.boxes, sbm, sbm) : -9, wB := sr.found ? ShotWords(sr.boxes, sbm, sbn) : -9
            okS := sr.found && !srn.found && sl.sign && !sln.sign && wA = 1 && wB = 0 && LookChanged(sl, sln, false) >= 2
            if (!okS)
                scBad += 1
            scText := ""
            for li, ln in sr.lines
                scText .= ln.text . " / "
            scLog .= sz[1] . "x" . sz[2] . ": " . (sr.found ? "read (" . sr.n . " words)" : "NOT READ [" . sr.hits . "] {" . SubStr(scText, 1, 220) . "}") . ", without the bar " . (srn.found ? "FOUND" : "no") . ", dark flat " . Round(sl.flat * 100) . "% (beside " . Round(sl.out * 100) . "%) / " . Round(sln.flat * 100) . "%, words still there " . wA . " / gone " . wB . "; "
            DllCall("DeleteObject", "Ptr", sbm), DllCall("DeleteObject", "Ptr", sbn)
        }
        ScrambleNote(scBad ? "FAIL" : "PASS", "SCOUT bar drawn to the real bar's measurements (a drawing, not GSPro): " . scLog)
        if (scBad)
            fails += 1
        ; Other picture shapes.  Bruce's screenshots are 16:10; whether
        ; GSPro sizes this bar by the picture's height or by its width
        ; on a 16:9, 21:9, 4:3 or 5:4 picture is not known.  Drawn both
        ; ways: the READ (what a Shot Cam press goes by) must find the
        ; bar either way.  The look's sign is logged only - it serves a
        ; bar opened without the box.
        shBad := 0, shLog := ""
        for i, sz in [[1920, 1080, 1.111], [3840, 2160, 1.111], [2560, 1080, 1.481], [2560, 1080, 1], [1600, 1200, 0.833], [1280, 1024, 0.781], [1280, 720, 1.111], [1366, 768, 1.112]] {
            sbm := ScoutPicture(sz[1], sz[2], true, sz[3])
            fwin := {x: 0, y: 0, w: sz[1], h: sz[2]}
            sr := ScoutRead(fwin, Func("ShotRead").Bind(sbm))
            sl := ShotLook("scout", fwin, sbm)
            wA := sr.found ? ShotWords(sr.boxes, sbm, sbm) : -9
            if (!sr.found || wA != 1)
                shBad += 1
            scText := ""
            if (!sr.found) {
                for li, ln in sr.lines
                    scText .= ln.text . " / "
            }
            shLog .= sz[1] . "x" . sz[2] . " bar x" . sz[3] . ": " . (sr.found ? "read at " . sr.scale . "x (" . sr.n . " words), words still there " . wA : "NOT READ [" . sr.hits . "] {" . SubStr(scText, 1, 220) . "}") . ", look " . Round(sl.flat * 100) . "% / " . Round(sl.out * 100) . "% sign " . sl.sign . "; "
            DllCall("DeleteObject", "Ptr", sbm)
        }
        ScrambleNote(shBad ? "FAIL" : "PASS", "SCOUT bar drawn on other picture shapes, sized by height (x1) or by width (a drawing, not GSPro): " . shLog)
        if (shBad)
            fails += 1
        ; The whole thing on screen, timer running as in the program:
        ; a screenshot in a window named like GSPro.
        LoadProfile("Basic Secondary")
        TurnMappingOn()
        ReliefAutoSheet := true, ReliefNoFn := true, ScrambleAutoPick := false
        ScrambleNote(A_ScreenHeight >= 1000 ? "PASS" : "FAIL", "on screen: test screen " . A_ScreenWidth . "x" . A_ScreenHeight . " at " . Round(A_ScreenDPI * 100 / 96) . "% Windows scale (needs 1080 lines, like a bay)")
        if (A_ScreenHeight < 1000)
            fails += 1
        ; Shots 3 and 4 (v5.3.0): the same two screens with another
        ; program clicked last - a video on a second screen - while
        ; GSPro's picture stays uncovered.
        ; Shots 5 and 6: the 3- and 4-player cards (GSPro 4's word,
        ; Select), the window not at the screen's corner; every card's
        ; name click checked against where the name is.  Shots 7 and
        ; 8: a small picture (1280 wide) - noted, not required.
        ; Shot 9: Auto-Pick on - its own read may leave a card out at
        ; this size; the box's cards must still be all four.
        for j, shotFile in ["relief-water-flagline.jpg", "gspro-2p.jpg", "relief-water-flagline.jpg", "gspro-2p.jpg", "gspro-3p-select.jpg", "gspro-4p-select.jpg", "relief-water-flagline.jpg", "gspro-4p-select.jpg", "gspro-4p-select.jpg", "gspro-4p-select.jpg", "gspro-4p-select.jpg", "gspro-2p.jpg", "relief-water-flagline.jpg", "gspro-4p-select.jpg", "drawn", "drawn", "relief-water-flagline.jpg", "gspro-3p-select.jpg", "gspro-4p-select.jpg", "relief-water-flagline.jpg", "relief-ob-rehit.jpg", "gspro-4p-select.jpg", "relief-water-mulligan.jpg", "gspro-2p.jpg", "relief-ob-rehit.jpg", "relief-ob-rehit.jpg", "relief-water-mulligan.jpg", "scout", "course"] {
            away := (j = 3 || j = 4)
            small := (j = 7 || j = 8 || j = 11)
            tiny := (j = 13 || j = 14)   ; shots 13, 14: a 1024 x 637 picture
            tall := (j = 10)    ; shot 10: the full 1080 lines of the screen, like full-screen 1080p
            autoOn := (j = 9 || j = 11 || j = 12 || j = 16)   ; Auto-Pick on: 4 cards, 4 cards small, 2 cards, GSPro 4 look
            ; Shots 15 and 16: GSPro 4's look, drawn from Bruce's bay
            ; photos (Auto-Pick off, then on with its countdown and card
            ; frame up as well).  Shot 17: GSPro 4's player board alone,
            ; then the relief list comes up - it must be seen at once.
            drawn := (j = 15 || j = 16)
            boardFirst := (j = 17)
            ; Shots 18 to 21 (v5.3.0, "id rather not rely heavily on exact
            ; colors"): Bruce's screenshots in other colours, on a PC that
            ; has never seen cards.  18: 3 cards, the colours turned by a
            ; third of the wheel.  19: 4 cards without any colour (no sign
            ; the program knows - the small read must find them).  20: the
            ; water list, colours turned by half the wheel.  21: the OB
            ; list without any colour.  Then the screen goes (the same
            ; view without its cards / the round's view with its board)
            ; and everything must go with it, by the words alone.
            recol := (j >= 18 && j <= 21) ? [recols[2], recols[9], recols[3], recols[9]][j - 17] : ""
            afterBmp := 0
            ; Shot 22: a round with no cards up, on a PC that has never
            ; seen cards - what the watch costs there.  With no sign to go
            ; by it may read the card strip (a small read) once per new
            ; standing view, not more often than every 5 s, and once a
            ; minute once this PC has learned its cards.
            quietShot := (j = 22)
            ; Shots 23 and 25 (v5.3.1): Bruce on the bay, 2026-11-28 -
            ; "When I use mulligan after a hazard this is not going away":
            ; the sheet stayed up over the tee.  A round's view with GSPro
            ; 4's player board first, read long ago (its wait at two
            ; minutes); then the list; the box's Mulligan (23) or Rehit
            ; (25) closes it and the round's view is back - the sheet
            ; must go with it.  Shot 24: scramble cards coming up while a
            ; wait from an earlier view is still running, and again after
            ; a card was taken - they must be read all the same.
            ; Shot 26: the OB list closed with Enter (Aim Right) - Enter
            ; may also leave a list up, so the watch gives GSPro 0.9 s
            ; before it believes the words are gone.
            closeShot := (j = 23 || j = 25 || j = 26)
            ; Shot 27 (v5.4.0): Bruce on the bay, 2026-11-30 - on v5.3.1
            ; the sheet still stayed up over the tee after Mulligan or
            ; Enter.  GSPro does not take the list away at once: it stays
            ; about a second after the press and goes while the watch is
            ; reading it again.  (Shots 23 to 26 take it away in the
            ; instant of the press, which the real program never does.)
            fadeShot := (j = 27)
            ; Shot 28 (v5.4.0): GSPro's SCOUT bar (drawn from Bruce's bay
            ; photos).  The round's view; Shot Cam on the box and the bar
            ; comes up; Putt, Flyover, Tee Left and Tee Right do the bar's
            ; jobs without FN, FN + the aim arrows turn and zoom; Tee
            ; Right (Cancel) closes it; then the bar opened another way.
            scoutShot := (j = 28)
            ; Shot 29 (v5.4.0): Bruce's screenshots of 2026-11-30 - other
            ; courses and holes, GSPro after its update (drop zone, the
            ; lie's preview, OB with a mulligan).  The round's view, then
            ; each list in turn: the sheet must be up within 3 s with
            ; that list's own Enter label, and go when the list goes.
            courseShot := (j = 29)
            closeAct := (j = 23) ? "ReliefMulligan" : (j = 25) ? "Rehit" : "DropRehit"
            staleShot := (j = 24)
            sw := A_ScreenWidth - 20, sh := Round(sw * 2137 / 3438)
            if (sh > A_ScreenHeight - 60)
                sh := A_ScreenHeight - 60, sw := Round(sh * 3438 / 2137)
            sx := 0, sy := 0
            if (small)
                sw := 1280, sh := 796
            if (tiny)
                sw := 1024, sh := 637
            if (tall)
                sh := A_ScreenHeight, sw := Round(sh * 3438 / 2137)
            if (j >= 5 && !tall)
                sx := Min(170, A_ScreenWidth - sw), sy := Min(36, A_ScreenHeight - sh)
            ; Shots 28 and 29 read the picture's bottom edge (SCOUT's bar,
            ; the relief bar's RECENTER): the whole picture stands above
            ; the taskbar.  (At 150% Windows scale the taskbar is 72 px
            ; tall; with the picture at y 36 it lay over the bottom 48 px
            ; and both bars were read as taskbar - check run 142120747046.)
            if (scoutShot || courseShot) {
                SysGet, shotWA, MonitorWorkArea
                sx := 0, sy := 0
                if (sh > shotWABottom)
                    sh := shotWABottom, sw := Round(sh * 3438 / 2137)
            }
            ; shrunk smoothly first (like GSPro drawing at this size), so
            ; the window shows clean text rather than a jagged resize
            reliefBmp := 0
            g4shot := ""
            if (scoutShot) {
                showBmp := ScoutPicture(sw, sh, false)
            } else if (courseShot) {
                showBmp := G4Picture(sw, sh, [], [], 0, 8, false).hbm
            } else if (drawn) {
                sh := Round(sw * 9 / 16)
                g4shot := G4Picture(sw, sh, ["AL", "SAM", "BOB", "DON"], [140, 146, 144, 194], j = 15 ? 3 : 4)
                showBmp := g4shot.hbm
            } else {
                src := LoadPicture(dir . "\" . shotFile)
                VarSetCapacity(bm, 32, 0)
                DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
                showBmp := ShotScaled(src, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), sw, sh)
                DllCall("DeleteObject", "Ptr", src)
                if (boardFirst)
                    reliefBmp := showBmp, showBmp := G4Picture(sw, sh, [], [], 0, 8, false).hbm
                if (closeShot || fadeShot) {
                    ; the round's view first (GSPro 4's board, drawn), the list after it, the round's view again
                    reliefBmp := showBmp, showBmp := G4Picture(sw, sh, [], [], 0, 8, false).hbm, afterBmp := G4Picture(sw, sh, [], [], 0, 8, false).hbm
                    ReliefWatchSeen := "", ReliefWatchRetry := 0, ReliefWatchHold := 0, ReliefWatchWait := 0
                }
                if (staleShot) {
                    ; the same cards for the next shot, and the view without them in between
                    viewB := ShotNoCards(showBmp, sw, sh), viewA2 := ShotScaled(showBmp, sw, sh, sw, sh)
                    ; a view that was read minutes ago and held no cards: its wait is still running, the view itself is long gone
                    ScrambleBoxSeen := "", ScrambleBoxWait := 120000, ScrambleBoxRetry := A_TickCount + 120000, ScrambleBoxHold := 0, ScrambleBoxPrev := ""
                }
                if (quietShot) {
                    ; two views of a round, the cards taken out: A (4 players' hole) and B (2 players' hole)
                    ncPlain := showBmp
                    showBmp := ShotNoCards(ncPlain, sw, sh)
                    DllCall("DeleteObject", "Ptr", ncPlain)
                    src := LoadPicture(dir . "\gspro-2p.jpg")
                    VarSetCapacity(bm, 32, 0)
                    DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
                    ncRound := ShotScaled(src, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), sw, sh)
                    DllCall("DeleteObject", "Ptr", src)
                    viewB := ShotNoCards(ncRound, sw, sh)
                    DllCall("DeleteObject", "Ptr", ncRound)
                    viewA2 := ShotScaled(showBmp, sw, sh, sw, sh), viewB2 := ShotScaled(viewB, sw, sh, sw, sh), viewA3 := ShotScaled(showBmp, sw, sh, sw, sh)
                    ScrambleLearned := {}, ScrambleBoxWeakNext := 0, ScrambleBoxWeakTries := 0, ScrambleBoxSeen := "", ScrambleBoxRetry := 0, ScrambleBoxPrev := "", ScrambleBoxHold := 0, ScrambleBoxWait := 0
                }
                if (IsObject(recol)) {
                    ncPlain := showBmp
                    showBmp := ShotRecolour(ncPlain, sw, sh, recol[2], recol[3])
                    if (j <= 19) {
                        ncBare := ShotNoCards(ncPlain, sw, sh)
                    } else {
                        src := LoadPicture(dir . "\gspro-4p.jpg")
                        VarSetCapacity(bm, 32, 0)
                        DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
                        ncRound := ShotScaled(src, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), sw, sh)
                        DllCall("DeleteObject", "Ptr", src)
                        ncBare := ShotNoCards(ncRound, sw, sh)
                        DllCall("DeleteObject", "Ptr", ncRound)
                    }
                    afterBmp := ShotRecolour(ncBare, sw, sh, recol[2], recol[3])
                    DllCall("DeleteObject", "Ptr", ncBare), DllCall("DeleteObject", "Ptr", ncPlain)
                    ; a PC that has never seen cards, nothing waiting from the shots before
                    ScrambleLearned := {}, ScrambleBoxWeakNext := 0, ScrambleBoxWeakTries := 0, ScrambleBoxSeen := "", ScrambleBoxRetry := 0, ScrambleBoxPrev := "", ScrambleBoxHold := 0, ScrambleBoxWait := 0
                    ReliefWatchSeen := "", ReliefWatchRetry := 0, ReliefWatchHold := 0, ReliefWatchWait := 0
                }
            }
            Gui, Shot:New, -Caption +ToolWindow -DPIScale +HwndShotHwnd, GSPro screen watch test
            Gui, Shot:Margin, 0, 0
            Gui, Shot:Add, Picture, x0 y0 w%sw% h%sh%, HBITMAP:%showBmp%
            if (away) {
                ; shot 3: the other program is a look-alike - a note
                ; named GSPro - which must not be taken for the game
                if (j = 3) {
                    if (!FileExist(A_ScriptDir . "\GSPro notes.txt"))
                        FileAppend, a look-alike window title`n, %A_ScriptDir%\GSPro notes.txt
                    Run, notepad.exe "%A_ScriptDir%\GSPro notes.txt", %A_WinDir%
                } else {
                    Run, notepad.exe, %A_WinDir%
                }
                WinWait, ahk_exe notepad.exe, , 10
                WinRestore, ahk_exe notepad.exe
                WinMove, ahk_exe notepad.exe, , % A_ScreenWidth - 420, 0, 400, 240
                Gui, Shot:Show, x0 y0 w%sw% h%sh% NA
                WinActivate, ahk_exe notepad.exe
                WinWaitActive, ahk_exe notepad.exe, , 3
            } else {
                Gui, Shot:Show, x%sx% y%sy% w%sw% h%sh%
                WinActivate, ahk_id %ShotHwnd%
                WinWaitActive, ahk_id %ShotHwnd%, , 3
            }
            if (autoOn) {
                ScrambleAutoPick := true, ScrambleArmedTick := 0, ScrambleCoolDown := false, ScrambleMissTicks := 0, ScrambleBoxPick := 0
                ScrambleResetReads()
                SetTimer, ScrambleTick, 2000
                SetTimer, CdTick, 500       ; Auto-Pick's own countdown and card frame, as in the program
            }
            ScreenWatchOn := true
            SetTimer, ScreenWatchTick, 400
            t0 := A_TickCount
            if (scoutShot) {
                Sleep, 2500
                quiet0 := (!ScoutUp && !CheatVisible) ? 1 : 0
                ScoutLastJob := ""
                HandleBoxKeyDown("u")           ; Putt in the round: its own job
                HandleBoxKeyUp("u")
                own0 := (ScoutLastJob = "") ? 1 : 0
                ; Shot Cam: GSPro opens SCOUT
                sb := ScoutPicture(sw, sh, true)
                GuiControl, Shot:, Static1, HBITMAP:%sb%
                HandleBoxKeyDown("j")
                HandleBoxKeyUp("j")
                t1 := A_TickCount
                while (!(ScoutUp && CheatVisible) && A_TickCount - t1 < 6000)
                    Sleep, 50
                seenMs := A_TickCount - t1
                Sleep, 500
                shown := CheatShownText
                WinGetPos, shX, shY, shW, shH, ahk_id %CheatHwnd%
                topRight := (shX != "" && shX + shW // 2 > sx + sw // 2 && shY + shH // 2 < sy + sh // 2) ? 1 : 0
                okSheet := (ScoutUp && CheatVisible && InStr(shown, "SCOUT") && InStr(shown, "NO FN NEEDED") && InStr(shown, "putt=GO TO PIN") && InStr(shown, "flyover=GRID") && InStr(shown, "teeleft=TURN LEFT") && InStr(shown, "teeright=TURN RIGHT") && InStr(shown, "clubup=ZOOM IN") && InStr(shown, "clubdown=ZOOM OUT") && InStr(shown, "heatmap=CANCEL") && InStr(shown, "resetaim=RESET") && InStr(shown, "shotcam=AIM HERE") && InStr(shown, "|left=|") && InStr(shown, "mulligan=|") && topRight) ? 1 : 0
                jobsOk := 1, jobsLog := ""
                for k, pair in [["u", "putt:w"], ["o", "flyover:g"], ["c", "teeleft:q"], ["v", "teeright:e"], ["i", "clubup:@wheelup"], ["k", "clubdown:@wheeldown"]] {
                    ScoutLastJob := ""
                    HandleBoxKeyDown(pair[1])
                    HandleBoxKeyUp(pair[1])
                    jobsLog .= ScoutLastJob . " "
                    if (ScoutLastJob != pair[2])
                        jobsOk := 0
                    Sleep, 250
                }
                ; an aim arrow without FN moves the target: not a SCOUT job
                ScoutLastJob := ""
                HandleBoxKeyDown("Left")
                HandleBoxKeyUp("Left")
                arrowOwn := (ScoutLastJob = "" && ScoutUp) ? 1 : 0
                ; FN held (Reset Aim): the profile's FN jobs (v5.4.1) - FN +
                ; Club Up is Clear View, not a SCOUT job
                ScoutLastJob := ""
                HandleBoxKeyDown("a")
                Sleep, 1100
                fnShown := CheatShownText
                HandleBoxKeyDown("i")
                HandleBoxKeyUp("i")
                fnJob1 := ScoutLastJob
                fnJob2 := ""
                HandleBoxKeyUp("a")
                okFn := (InStr(fnShown, "HOLD FN + BUTTON") && InStr(fnShown, "clubup=CLEAR VIEW") && InStr(fnShown, "heatmap=CLUB THROW") && InStr(fnShown, "teeright=GREEN GRID") && fnJob1 = "") ? 1 : 0
                Sleep, 700
                backShown := CheatShownText
                okBack := (ScoutUp && InStr(backShown, "NO FN NEEDED") && InStr(backShown, "putt=GO TO PIN")) ? 1 : 0
                ; Heat Map = CANCEL: GSPro closes SCOUT
                ScoutLastJob := ""
                HandleBoxKeyDown("y")
                HandleBoxKeyUp("y")
                cancelOk := (ScoutLastJob = "heatmap:{Esc}") ? 1 : 0
                rb := ScoutPicture(sw, sh, false)
                GuiControl, Shot:, Static1, HBITMAP:%rb%
                t2 := A_TickCount
                while ((ScoutUp || CheatVisible) && A_TickCount - t2 < 6000)
                    Sleep, 50
                goneMs := A_TickCount - t2
                Sleep, 700
                ScoutLastJob := ""
                HandleBoxKeyDown("u")
                HandleBoxKeyUp("u")
                own1 := (ScoutLastJob = "" && !ScoutUp && !CheatVisible) ? 1 : 0
                ok := quiet0 && own0 && okSheet && seenMs <= 2500 && jobsOk && arrowOwn && okFn && okBack && cancelOk && goneMs <= 1500 && own1
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, GSPro's SCOUT bar (drawn): nothing on the round's view (" . quiet0 . ", Putt its own job " . own0 . "); after Shot Cam the bar was seen in " . seenMs . " ms and the sheet came up top right (" . okSheet . ", top right " . topRight . "); Putt, Flyover, Tee Left / Right, Club Up / Down ran [" . jobsLog . "] (" . jobsOk . "), Aim Left without FN stayed an arrow (" . arrowOwn . "); FN held: the profile's FN sheet, FN + Club Up no SCOUT job [" . fnJob1 . "] (" . okFn . "), FN let go: back (" . okBack . "); Heat Map ran Cancel (" . cancelOk . ") and with the bar gone the sheet went after " . goneMs . " ms, Putt its own job again (" . own1 . ") [" . shown . "] [FN: " . fnShown . "]")
                if (!ok)
                    fails += 1
                ; SCOUT opened another way (the mouse): no Shot Cam press -
                ; the bar is seen by itself; and when it goes, so does the sheet
                Sleep, 1500
                sb := ScoutPicture(sw, sh, true)
                GuiControl, Shot:, Static1, HBITMAP:%sb%
                t3 := A_TickCount
                while (!(ScoutUp && CheatVisible) && A_TickCount - t3 < 9000)
                    Sleep, 50
                selfMs := A_TickCount - t3
                selfOk := (ScoutUp && CheatVisible) ? 1 : 0
                rb := ScoutPicture(sw, sh, false)
                GuiControl, Shot:, Static1, HBITMAP:%rb%
                t4 := A_TickCount
                while ((ScoutUp || CheatVisible) && A_TickCount - t4 < 6000)
                    Sleep, 50
                gone2 := A_TickCount - t4
                ok := selfOk && selfMs <= 5000 && gone2 <= 1500
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, GSPro's SCOUT bar opened without the box: seen by itself after " . selfMs . " ms (" . selfOk . "), gone with the bar after " . gone2 . " ms")
                if (!ok)
                    fails += 1
                ; Bruce's real SCOUT screenshots (2026-11-30) in the window,
                ; the round's view in between: after Shot Cam the first is
                ; seen and the sheet names the jobs; the other two (CLUBS'
                ; arcs, the green with its grid) are seen by themselves,
                ; no press; each time the bar goes, so does the sheet.
                Sleep, 1500
                realBad := 0, realLog := ""
                for k, f in ["scout-fairway.jpg", "scout-clubs.jpg", "scout-green-grid.jpg"] {
                    src := LoadPicture(dir . "\" . f)
                    VarSetCapacity(bm, 32, 0)
                    DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
                    sb := ShotScaled(src, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), sw, sh)
                    DllCall("DeleteObject", "Ptr", src)
                    GuiControl, Shot:, Static1, HBITMAP:%sb%
                    if (k = 1) {
                        HandleBoxKeyDown("j")
                        HandleBoxKeyUp("j")
                    }
                    t5 := A_TickCount
                    while (!(ScoutUp && CheatVisible) && A_TickCount - t5 < 9000)
                        Sleep, 50
                    upMs := A_TickCount - t5
                    Sleep, 500
                    shown := CheatShownText
                    if (k = 1 && CheatVisible)
                        RenderShot("render-4-scout", sx, sy, sw, sh)
                    upOk := (ScoutUp && CheatVisible && InStr(shown, "putt=GO TO PIN") && InStr(shown, "flyover=GRID") && InStr(shown, "teeleft=TURN LEFT") && InStr(shown, "teeright=TURN RIGHT") && InStr(shown, "clubup=ZOOM IN") && InStr(shown, "clubdown=ZOOM OUT") && InStr(shown, "heatmap=CANCEL") && InStr(shown, "shotcam=AIM HERE")) ? 1 : 0
                    hits := IsObject(ScoutLast) ? ScoutLast.hits : ""
                    Sleep, 1500
                    stayOk := (ScoutUp && CheatVisible) ? 1 : 0
                    rb := ScoutPicture(sw, sh, false)
                    GuiControl, Shot:, Static1, HBITMAP:%rb%
                    t6 := A_TickCount
                    while ((ScoutUp || CheatVisible) && A_TickCount - t6 < 6000)
                        Sleep, 50
                    goneMs := A_TickCount - t6
                    if (!upOk || !stayOk || upMs > (k = 1 ? 2500 : 5000) || goneMs > 1500)
                        realBad += 1
                    realLog .= f . (k = 1 ? " after Shot Cam" : " by itself") . ": seen in " . upMs . " ms (" . upOk . "; read: " . hits . "), stayed " . stayOk . ", gone in " . goneMs . " ms; "
                    Sleep, 1500
                }
                ScrambleNote(realBad ? "FAIL" : "PASS", "on screen " . sw . "x" . sh . ", Bruce's real SCOUT screenshots: " . realLog)
                if (realBad)
                    fails += 1
                ; For Bruce: the sheet with FN held over the round's view
                ; (Basic Secondary's FN jobs).  No Reset Aim tap at release.
                HandleBoxKeyDown("a")
                t7 := A_TickCount
                while (!CheatVisible && A_TickCount - t7 < 3000)
                    Sleep, 50
                Sleep, 400
                if (CheatVisible)
                    RenderShot("render-1-fn", sx, sy, sw, sh)
                ScrambleNote("NOTE", "the sheet with FN held over the round's view [" . CheatShownText . "]")
                FnUsedAsModifier := true
                HandleBoxKeyUp("a")
                Sleep, 500
            } else if (courseShot) {
                Sleep, 2500
                quiet := (!ReliefWatchUp && !CheatVisible) ? 1 : 0
                crsBad := 0, crsLog := ""
                ; (a third and fourth field: where RECENTER's word stands on
                ; that screenshot, as shares of the picture - the click
                ; point is then taken from the real screen, read and all,
                ; and must be well inside the button: within 2% of the
                ; picture's width and 1.2% of its height of the word's
                ; middle; the button is 7.8% wide and 4.4% tall)
                for ci, cs in [["relief-penalty-lateral.jpg", "right=ENTER: LATERAL", 0.45802, 0.95480], ["relief-penalty-flagline.jpg", "right=ENTER: FLAG LINE"], ["relief-penalty-mulligan.jpg", "right=ENTER: MULLIGAN"], ["relief-penalty-rehit.jpg", "right=ENTER: REHIT", 0.45688, 0.95260], ["relief-preview-lateral.jpg", "right=ENTER: LATERAL"]
                    , ["relief-preview-flagline.jpg", "right=ENTER: FLAG LINE"], ["relief-ob-mulligan.jpg", "right=ENTER: REHIT", 0.45768, 0.95267], ["relief-dropzone.jpg", "right=ENTER: DROP ZONE"], ["relief-dropzone-mulligan.jpg", "right=ENTER: MULLIGAN"], ["relief-ob-red.jpg", "right=ENTER: REHIT", 0.45800, 0.95500]] {
                    src := LoadPicture(dir . "\" . cs[1])
                    VarSetCapacity(bm, 32, 0)
                    DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
                    lb := ShotScaled(src, NumGet(bm, 4, "Int"), NumGet(bm, 8, "Int"), sw, sh)
                    DllCall("DeleteObject", "Ptr", src)
                    GuiControl, Shot:, Static1, HBITMAP:%lb%
                    t1 := A_TickCount
                    while (!(ReliefWatchUp && CheatVisible && InStr(CheatShownText, cs[2])) && A_TickCount - t1 < 8000)
                        Sleep, 50
                    upMs := A_TickCount - t1
                    upOk := (ReliefWatchUp && CheatVisible && InStr(CheatShownText, cs[2])) ? 1 : 0
                    upText := upOk ? "" : " [" . CheatShownText . "] read: " . (IsObject(ReliefLast) ? ReliefNote(ReliefLast) : "none")
                    Sleep, 600
                    rcNote := "", rcOk9 := 1
                    if (cs.MaxIndex() >= 4) {
                        t9 := A_TickCount
                        while (OcrBusy && A_TickCount - t9 < 3000)
                            Sleep, 30
                        w9 := ReliefWatchWin()
                        OcrLockTake()
                        ln9 := ReliefFindRecenter(w9)
                        OcrBusy := false
                        pt9 := IsObject(ln9) ? ReliefRecenterPoint(ln9) : [0, 0]
                        wantX := Round(sx + cs[3] * sw), wantY := Round(sy + cs[4] * sh)
                        rcOk9 := (IsObject(ln9) && Abs(pt9[1] - wantX) <= sw * 0.02 && Abs(pt9[2] - wantY) <= sh * 0.012) ? 1 : 0
                        rcNote := ", Recenter's click from the screen at " . pt9[1] . "," . pt9[2] . " (word at " . wantX . "," . wantY . (IsObject(ln9) ? "; the reader's box " . ln9.x . "," . ln9.y . " " . ln9.w . "x" . ln9.h : "; NOT READ") . "): " . rcOk9
                    }
                    rv := G4Picture(sw, sh, [], [], 0, 8, false).hbm
                    GuiControl, Shot:, Static1, HBITMAP:%rv%
                    t2 := A_TickCount
                    while ((ReliefWatchUp || CheatVisible) && A_TickCount - t2 < 8000)
                        Sleep, 50
                    goneMs := A_TickCount - t2
                    if (!upOk || upMs > 3000 || goneMs > 2500 || !rcOk9)
                        crsBad += 1
                    crsLog .= cs[1] . ": sheet up in " . upMs . " ms (" . upOk . ")" . upText . rcNote . ", gone in " . goneMs . " ms; "
                    Sleep, 1200
                }
                ; Bruce on the bay, 2026-12-01 (v5.4.0): out of bounds in a
                ; neighbourhood, GSPro's red tint over the OB ground - "the
                ; cheat sheet did not come up. i moved left a littel and it
                ; came up".  The red scene alone has dark flat paint in the
                ; corner (a third of the samples asked on his screenshot),
                ; so the watch reads it while GSPro flies to the ball and
                ; finds no list, and every read in vain made it wait
                ; longer.  Here: the red scene without the list, moving for
                ; 2.8 s (8 views, as GSPro's camera settles), then the list
                ; - the sheet must be up within 2.5 s.
                src := LoadPicture(dir . "\relief-ob-red-nolist.jpg")
                VarSetCapacity(bm, 32, 0)
                DllCall("GetObject", "Ptr", src, "Int", A_PtrSize = 8 ? 32 : 24, "Ptr", &bm)
                rW := NumGet(bm, 4, "Int"), rH := NumGet(bm, 8, "Int")
                FileGetSize, redTraceAt, % ConfigDir . "\ocr_trace.txt"
                Loop, 8 {
                    fb := ShotScaledFrom(src, (8 - A_Index) * 30, (8 - A_Index) * 18, rW - 240, rH - 144, sw, sh)
                    GuiControl, Shot:, Static1, HBITMAP:%fb%
                    Sleep, 350
                }
                DllCall("DeleteObject", "Ptr", src)
                holdLeft := Round(Max(ReliefWatchHold - A_TickCount, 0) / 1000, 1), retryLeft := Round(Max(ReliefWatchRetry - A_TickCount, 0) / 1000, 1)
                src := LoadPicture(dir . "\relief-ob-red.jpg")
                lb := ShotScaled(src, rW, rH, sw, sh)
                DllCall("DeleteObject", "Ptr", src)
                GuiControl, Shot:, Static1, HBITMAP:%lb%
                t1 := A_TickCount
                while (!(ReliefWatchUp && CheatVisible && InStr(CheatShownText, "right=ENTER: REHIT")) && A_TickCount - t1 < 15000)
                    Sleep, 50
                redMs := A_TickCount - t1
                redOk := (ReliefWatchUp && CheatVisible && redMs <= 2500) ? 1 : 0
                FileRead, redTrace, % ConfigDir . "\ocr_trace.txt"
                redTrace := SubStr(redTrace, redTraceAt + 1)
                StrReplace(redTrace, "the corner was read, no list", "", redReads)
                rv := G4Picture(sw, sh, [], [], 0, 8, false).hbm
                GuiControl, Shot:, Static1, HBITMAP:%rv%
                t2 := A_TickCount
                while ((ReliefWatchUp || CheatVisible) && A_TickCount - t2 < 8000)
                    Sleep, 50
                if (!redOk)
                    crsBad += 1
                crsLog .= "OB with the red tint after 2.8 s of the red scene moving (" . redReads . " reads in vain, the next read was " . holdLeft . " s / " . retryLeft . " s away): sheet up in " . redMs . " ms (" . redOk . "), gone in " . (A_TickCount - t2) . " ms; "
                ok := quiet && !crsBad
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen " . sw . "x" . sh . ", Bruce's relief lists of 2026-11-30 (other courses and holes), the round's view in between (quiet first: " . quiet . "): " . crsLog)
                if (!ok)
                    fails += 1
            } else if (fadeShot) {
                ; The drawn round view has print (the player board's rows)
                ; where the list's words stood, as the bay's tee view has
                ; trees against the sky there.  Six rounds: the list goes
                ; 30 to 250 ms into the watch's next read of it, or a fixed
                ; second after the press; the box's Mulligan button, Aim
                ; Right (Enter) and Tee Left (Rehit).  Each time the sheet
                ; must go and Aim Left must be back on its own job.
                ; The Mulligan button is pressed for real here (a Ctrl+M
                ; keystroke through the keyboard hook, the list and the
                ; sheet up): it must go by the screen watch's read ("watch").
                Sleep, 2500
                fadeBad := 0, fadeLog := "", phOpts := ""
                for fi, fd in [["m", 30], ["m", 120], ["e", 30], ["e", 250], ["r", 60], ["m", -1000]] {
                    MulliganHow := ""
                    rb := ShotScaled(reliefBmp, sw, sh, sw, sh)
                    GuiControl, Shot:, Static1, HBITMAP:%rb%
                    t1 := A_TickCount
                    while (!(ReliefWatchUp && CheatVisible) && A_TickCount - t1 < 9000)
                        Sleep, 50
                    up1 := (ReliefWatchUp && CheatVisible) ? 1 : 0
                    Sleep, 500
                    if (IsObject(ReliefLast) && ReliefLast.found) {
                        phOpts := []
                        for pi, po in ReliefLast.opts
                            phOpts.Push({x: po.x, y: po.y, w: po.w, h: po.h, text: po.text, ax: po.ax})
                    }
                    act := (fd[1] = "m") ? "ReliefMulligan" : (fd[1] = "e") ? "DropRehit" : "Rehit"
                    ReliefLastAct := "", ReliefLastActTick := 0
                    if (fd[1] = "m") {
                        SendLevel, 1                    ; the box's Mulligan button: a real Ctrl+M
                        SendEvent, ^m
                        SendLevel, 0
                    } else if (fd[1] = "e") {
                        HandleBoxKeyDown("Right")       ; no FN: Aim Right = Enter
                        HandleBoxKeyUp("Right")
                    } else {
                        HandleBoxKeyDown("c")           ; no FN: Tee Left = Rehit + Enter
                        HandleBoxKeyUp("c")
                    }
                    t2 := A_TickCount
                    while (!(ReliefLastAct = act && ReliefLastActTick) && A_TickCount - t2 < 5000)
                        Sleep, 20
                    pressed := (ReliefLastAct = act && (fd[1] != "m" || MulliganHow = "watch")) ? 1 : 0
                    pressMs := A_TickCount - t2     ; keystroke to the last key sent (v5.3.1, by its own read with the sheet up: 1265 to 1312 ms on this test PC)
                    if (fd[1] = "m" && pressMs > 1000)
                        pressed := 0
                    ; GSPro still shows the list ...
                    FadeBmp := ShotScaled(afterBmp, sw, sh, sw, sh)
                    FadeMark := ReliefWatchConfirm, FadeSince := 0, FadeAt := 0
                    if (fd[2] < 0) {
                        Sleep, % -fd[2]
                        GuiControl, Shot:, Static1, HBITMAP:%FadeBmp%
                        FadeAt := A_TickCount
                    } else {
                        ; ... and takes it away while the watch reads it again
                        FadeDelay := fd[2], FadeArmed := true
                        SetTimer, FadeSwapTick, 10
                        t3 := A_TickCount
                        while (!FadeAt && A_TickCount - t3 < 6000)
                            Sleep, 20
                        SetTimer, FadeSwapTick, Off
                        FadeArmed := false
                        if (!FadeAt) {
                            GuiControl, Shot:, Static1, HBITMAP:%FadeBmp%
                            FadeAt := A_TickCount
                            fadeLog .= "[no read came] "
                        }
                    }
                    t4 := FadeAt
                    while ((ReliefWatchUp || CheatVisible) && A_TickCount - t4 < 12000)
                        Sleep, 50
                    goneMs := A_TickCount - t4
                    Sleep, 1200
                    quiet := (!ReliefWatchUp && !CheatVisible) ? 1 : 0
                    ; a box press now: no list - Aim Left keeps its own job
                    ReliefLastAct := ""
                    handled := ReliefNoFnPress("Left") ? 1 : 0
                    own := (!handled && ReliefLastAct = "") ? 1 : 0
                    okR := up1 && pressed && goneMs <= 2500 && quiet && own
                    if (!okR)
                        fadeBad += 1
                    fadeLog .= (fi > 1 ? "; " : "") . (fd[1] = "m" ? "Mulligan (Ctrl+M keystroke, by the " . MulliganHow . ", keys out after " . pressMs . " ms)" : (fd[1] = "e" ? "Enter" : "Rehit")) . ", list gone " . (fd[2] < 0 ? (-fd[2]) . " ms after the press" : fd[2] . " ms into the read") . ": sheet gone after " . goneMs . " ms" . (okR ? "" : " FAILED (list seen " . up1 . ", pressed " . pressed . ", quiet " . quiet . ", Aim Left own job " . own . ")")
                    if (ReliefWatchUp || CheatVisible) {
                        ; left standing by a failure: cleared for the next round
                        ReliefWatchSet(false)
                        CheatHide()
                    }
                    Sleep, 600
                }
                ScrambleNote(fadeBad ? "FAIL" : "PASS", "on screen, the list stays up after the press and goes while it is read again (as GSPro does - Bruce's bay, 2026-11-30): " . fadeLog)
                if (fadeBad)
                    fails += 1
                ; The Mulligan button with the screen watch switched off
                ; (both of its settings off): no sheet, no list known - the
                ; button's own read finds the list, as in v5.2.1.
                ReliefAutoSheet := false, ReliefNoFn := false
                rb := ShotScaled(reliefBmp, sw, sh, sw, sh)
                GuiControl, Shot:, Static1, HBITMAP:%rb%
                Sleep, 1500
                offUp := (ReliefWatchUp || CheatVisible) ? 1 : 0
                ReliefLastAct := "", ReliefLastActTick := 0, MulliganHow := ""
                SendLevel, 1
                SendEvent, ^m
                SendLevel, 0
                t2 := A_TickCount
                while (!(ReliefLastAct = "ReliefMulligan" && ReliefLastActTick) && A_TickCount - t2 < 5000)
                    Sleep, 20
                ok := !offUp && ReliefLastAct = "ReliefMulligan" && MulliganHow = "read"
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, the Mulligan button (Ctrl+M keystroke) with the screen watch switched off: no sheet (" . offUp . "), the button's own read found the list and took Mulligan [" . ReliefLastAct . ", by the " . MulliganHow . "] after " . (A_TickCount - t2) . " ms")
                if (!ok)
                    fails += 1
                ab := ShotScaled(afterBmp, sw, sh, sw, sh)
                GuiControl, Shot:, Static1, HBITMAP:%ab%
                Sleep, 1200
                ReliefAutoSheet := true, ReliefNoFn := true, ReliefLast := "", ReliefLastAct := ""
                Sleep, 1500
                ; The trap itself, set by hand: the watch holds a list whose
                ; "words" are the round view's own print (what v5.3.1 was
                ; left with), so its marks match at every look.  The check
                ; read must take the sheet away all the same.
                phStill := -9, netMs := -1, own := 0
                if (IsObject(phOpts)) {
                    ph := {found: true, header: true, opts: phOpts, at: A_TickCount, readAt: A_TickCount - 9000}
                    TextStamp(ph.opts)
                    phStill := TextStillThere(ph.opts)
                    ReliefLast := ph, ReliefWatchUp := true, ReliefWatchMiss := 0, ReliefWatchConfirm := 0, ReliefLastActTick := 0, ReliefLastAct := ""
                    t5 := A_TickCount
                    Sleep, 250
                    while ((ReliefWatchUp || CheatVisible) && A_TickCount - t5 < 15000)
                        Sleep, 50
                    netMs := A_TickCount - t5
                    handled := ReliefNoFnPress("Left") ? 1 : 0
                    own := (!handled && ReliefLastAct = "") ? 1 : 0
                    if (ReliefWatchUp || CheatVisible) {
                        ReliefWatchSet(false)
                        CheatHide()
                    }
                }
                ok := (phStill = 1) && netMs >= 0 && netMs <= 6000 && own
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, the watch holding a list that is not there, its marks matching the round view (set by hand; marks say still there: " . phStill . "): the check read took the sheet away after " . netMs . " ms and Aim Left kept its own job (" . own . ")")
                if (!ok)
                    fails += 1
                DllCall("DeleteObject", "Ptr", reliefBmp), DllCall("DeleteObject", "Ptr", afterBmp)
            } else if (closeShot) {
                ; the board in the corner is read once and is not the list;
                ; minutes of play later its wait stands at two minutes
                Sleep, 4000
                hadRead := IsObject(ReliefWatchSeen) ? 1 : 0
                ReliefWatchWait := 120000, ReliefWatchRetry := A_TickCount + 120000
                GuiControl, Shot:, Static1, HBITMAP:%reliefBmp%
                t1 := A_TickCount
                while (!(ReliefWatchUp && CheatVisible) && A_TickCount - t1 < 8000)
                    Sleep, 50
                seenMs := A_TickCount - t1
                wantJob := (j = 23) ? "MULLIGAN + ENTER" : (j = 25) ? "REHIT + ENTER" : "ENTER: REHIT"
                up1 := (ReliefWatchUp && CheatVisible && InStr(CheatShownText, wantJob)) ? 1 : 0
                shown1 := CheatShownText
                ReliefLastAct := ""
                if (j = 23) {
                    MulliganPressed()               ; the box's Mulligan button (its Ctrl+M)
                } else if (j = 25) {
                    HandleBoxKeyDown("c")           ; no FN: Tee Left = Rehit + Enter
                    HandleBoxKeyUp("c")
                } else {
                    HandleBoxKeyDown("Right")       ; no FN: Aim Right = Enter on the highlighted choice
                    HandleBoxKeyUp("Right")
                }
                t2 := A_TickCount
                while (ReliefLastAct != closeAct && A_TickCount - t2 < 5000)
                    Sleep, 30
                pressed := (ReliefLastAct = closeAct) ? 1 : 0
                ranAct := ReliefLastAct
                ; GSPro takes it: the list closes, the round's view is back
                GuiControl, Shot:, Static1, HBITMAP:%afterBmp%
                t3 := A_TickCount
                while ((ReliefWatchUp || CheatVisible) && A_TickCount - t3 < 12000)
                    Sleep, 50
                goneMs := A_TickCount - t3
                Sleep, 4000
                quiet := !ReliefWatchUp && !IsObject(ScrambleBoxCards) && !CheatVisible
                ; A press in the second before that read, while the watch still
                ; has the list up: no list on screen - the button must keep
                ; its own job and the watch must stand down at once.
                ReliefWatchUp := true, ReliefLast := "", ReliefLastAct := ""
                handled := ReliefNoFnPress("Left") ? 1 : 0
                own := (!handled && !ReliefWatchUp && ReliefLastAct = "") ? 1 : 0
                ok := hadRead && up1 && pressed && goneMs <= (j = 26 ? 2500 : 2000) && quiet && own
                ScrambleNote(own ? "PASS" : "FAIL", "on screen, a box press while the watch still has the list up but the list is gone: Aim Left kept its own job (taken as a relief press: " . handled . ", watch " . ReliefWatchUp . ", relief job run: [" . ReliefLastAct . "])")
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, " . (j = 23 ? "Mulligan" : (j = 25 ? "Rehit" : "Enter")) . " on the relief list after minutes of play (GSPro 4's board in the corner, read before: " . hadRead . ", its wait at two minutes): the list was seen " . seenMs . " ms after it came up with " . wantJob . " on the sheet (" . up1 . "), the box's " . (j = 23 ? "Mulligan button" : (j = 25 ? "Tee Left without FN" : "Aim Right without FN")) . " ran (" . pressed . ": " . ranAct . "), and when the round's view came back the sheet went away after " . goneMs . " ms; nothing came up in the 4 s after (" . quiet . ": watch " . ReliefWatchUp . ", sheet " . CheatVisible . ") [" . shown1 . "]")
                if (!ok)
                    fails += 1
            } else if (staleShot) {
                while (!(IsObject(ScrambleBoxCards) && CheatVisible) && A_TickCount - t0 < 9000)
                    Sleep, 100
                seenMs := A_TickCount - t0
                up1 := (IsObject(ScrambleBoxCards) && ScrambleBoxCards.n = 2 && CheatVisible) ? 1 : 0
                ScrambleBoxPick := 0
                HandleBoxKeyDown("c")       ; Tee Left = card 2
                HandleBoxKeyUp("c")
                Sleep, 400
                pick := ScrambleBoxPick
                HandleBoxKeyDown("Right")   ; AIM right takes it
                HandleBoxKeyUp("Right")
                t1 := A_TickCount
                while ((IsObject(ScrambleBoxCards) || CheatVisible) && A_TickCount - t1 < 1500)
                    Sleep, 50
                took := (!IsObject(ScrambleBoxCards) && !CheatVisible) ? 1 : 0
                ParkMouse()
                ; the cards go, the round goes on ...
                GuiControl, Shot:, Static1, HBITMAP:%viewB%
                Sleep, 5000
                quiet := (!IsObject(ScrambleBoxCards) && !CheatVisible) ? 1 : 0
                ; ... and the next shot's cards come up
                GuiControl, Shot:, Static1, HBITMAP:%viewA2%
                t1 := A_TickCount
                while (!(IsObject(ScrambleBoxCards) && CheatVisible) && A_TickCount - t1 < 9000)
                    Sleep, 100
                seen2Ms := A_TickCount - t1
                up2 := (IsObject(ScrambleBoxCards) && ScrambleBoxCards.n = 2 && CheatVisible) ? 1 : 0
                ok := up1 && seenMs <= 5000 && pick = 2 && took && quiet && up2 && seen2Ms <= 5000
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, scramble cards with a wait from an earlier view still running: the 2 cards were seen in " . seenMs . " ms (" . up1 . "), Tee Left picked card " . pick . " and AIM right took it (sheet gone: " . took . "), nothing came up on the view without cards (" . quiet . "), and the next shot's cards were seen " . seen2Ms . " ms after they came up (" . up2 . ")")
                if (!ok)
                    fails += 1
            } else if (quietShot) {
                Sleep, 4500
                q1 := ScrambleBoxWeakTries
                w22 := ReliefWatchWin()
                sign := (w22.found && ScrambleBandLook(w22).strong) ? 1 : 0
                Sleep, 3500
                q2 := ScrambleBoxWeakTries               ; the same view 8 s: no second read
                GuiControl, Shot:, Static1, HBITMAP:%viewB%
                t1 := A_TickCount
                while (ScrambleBoxWeakTries < 2 && A_TickCount - t1 < 6000)
                    Sleep, 50
                q3 := ScrambleBoxWeakTries, q3ms := A_TickCount - t1      ; a new view: read once it stands
                GuiControl, Shot:, Static1, HBITMAP:%viewA2%
                Sleep, 2500
                q4 := ScrambleBoxWeakTries               ; another new view straight after: not within 5 s
                t1 := A_TickCount
                while (ScrambleBoxWeakTries < 3 && A_TickCount - t1 < 6000)
                    Sleep, 50
                q5 := ScrambleBoxWeakTries
                ; this PC has learned its cards on this picture shape (cards in colours that are not on screen now)
                ScrambleLearned[2] := {aspect: Round(sw * 1000 / sh), pts: [[0.40, 0.75, 0xFF00FF], [0.45, 0.75, 0xFF00FF], [0.55, 0.75, 0xFF00FF], [0.60, 0.75, 0xFF00FF]], palette: [0xFF00FF]}
                GuiControl, Shot:, Static1, HBITMAP:%viewB2%
                t1 := A_TickCount
                while (ScrambleBoxWeakTries < 4 && A_TickCount - t1 < 9000)
                    Sleep, 50
                q6 := ScrambleBoxWeakTries
                GuiControl, Shot:, Static1, HBITMAP:%viewA3%
                Sleep, 8000
                q7 := ScrambleBoxWeakTries               ; learned: the next small read is a minute away
                quiet := !ReliefWatchUp && !IsObject(ScrambleBoxCards) && !CheatVisible
                ok := !sign && q1 = 1 && q2 = 1 && q3 = 2 && q4 = 2 && q5 = 3 && q6 = 4 && q7 = 4 && quiet
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, no cards up, a PC that has never seen cards: no sign in the strip (" . sign . "), so the strip gets a small read - 1 on the first view (" . q1 . "), no second one while the view stays 8 s (" . q2 . "), 1 more " . q3ms . " ms after a new view came up (" . q3 . "), none for another new view inside 5 s (" . q4 . "), then that one (" . q5 . "); once the PC has learned its cards: one more (" . q6 . ") and then none for the next new view (" . q7 . ": a minute apart); nothing came up all along (" . quiet . ")")
                if (!ok)
                    fails += 1
                ScrambleLearned := {}
            } else if (IsObject(recol)) {
                ncCards := (j <= 19), nWant := (j = 18) ? 3 : 4
                if (ncCards) {
                    while (!(IsObject(ScrambleBoxCards) && CheatVisible) && A_TickCount - t0 < 15000)
                        Sleep, 100
                    seenMs := A_TickCount - t0
                    nc := ScrambleBoxCards
                    ok := IsObject(nc) && nc.n = nWant && CheatVisible && InStr(CheatShownText, "resetaim=CARD 1") && InStr(CheatShownText, "teeleft=CARD 2") && InStr(CheatShownText, "teeright=CARD 3") && (nWant = 4 ? InStr(CheatShownText, "shotcam=CARD 4") : !InStr(CheatShownText, "shotcam=CARD")) && !ReliefWatchUp && ((nc.weak ? 1 : 0) = (j = 19 ? 1 : 0)) && IsObject(ScrambleLearned[nWant])
                    ScrambleNote(ok ? "PASS" : "FAIL", "on screen, no fixed colours (" . recol[1] . "): the " . nWant . " scramble cards were seen in " . seenMs . " ms " . (IsObject(nc) ? (nc.weak ? "without any sign the program knows, by the small read" : "by their sign (a strongly coloured button)") . " (reads " . nc.how . ")" : "- NOT seen") . ", CARD 1-" . nWant . " on the sheet, and this PC has now learned its cards (" . (IsObject(ScrambleLearned[nWant]) ? "yes" : "no") . ") [" . CheatShownText . "]")
                } else {
                    while (!(ReliefWatchUp && CheatVisible) && A_TickCount - t0 < 12000)
                        Sleep, 100
                    seenMs := A_TickCount - t0
                    w18 := ReliefWatchWin()
                    lk := w18.found ? ReliefLook(w18) : {up: 0, any: 0, flat: 0}
                    wantText := (j = 20) ? "right=ENTER: FLAG LINE" : "right=ENTER: REHIT"
                    ok := ReliefWatchUp && CheatVisible && InStr(CheatShownText, "NO FN NEEDED") && InStr(CheatShownText, wantText)
                    ScrambleNote(ok ? "PASS" : "FAIL", "on screen, no fixed colours (" . recol[1] . "): the " . (j = 20 ? "water" : "OB") . " list was seen in " . seenMs . " ms and the sheet came up by itself with " . wantText . " (the panel's known colours " . (lk.up ? "were" : "were NOT") . " there; dark flat paint " . Round(lk.flat * 100) . "%) [" . CheatShownText . "]")
                }
                if (!ok)
                    fails += 1
                ; the screen goes
                GuiControl, Shot:, Static1, HBITMAP:%afterBmp%
                t1 := A_TickCount
                while ((ncCards ? IsObject(ScrambleBoxCards) : ReliefWatchUp) || CheatVisible) && A_TickCount - t1 < 9000
                    Sleep, 50
                goneMs := A_TickCount - t1
                Sleep, 5000
                quiet := !ReliefWatchUp && !IsObject(ScrambleBoxCards) && !CheatVisible
                ok := goneMs <= 4000 && quiet
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, no fixed colours (" . recol[1] . "): " . (ncCards ? "the cards were taken (the same view without them)" : "the list closed (the round's view with its board)") . " - sheet and box jobs back to normal after " . goneMs . " ms, by the words that were read; nothing came up in the 5 s after (" . quiet . ": watch " . ReliefWatchUp . ", cards " . IsObject(ScrambleBoxCards) . ", sheet " . CheatVisible . ")")
                if (!ok)
                    fails += 1
            } else if (autoOn) {
                ; Auto-Pick's own read must have every card and its pick
                ; must be the best shot (4 cards: DON, 173, card 4) - at
                ; this size its plain read alone leaves the highlighted
                ; card out.
                nWant := (j = 12) ? 2 : 4
                wantLead := (j = 16) ? 1 : 4      ; drawn GSPro 4 cards: 140 / 146 / 144 / 194
                lc9 := "", lead := 0
                while (A_TickCount - t0 < 16000) {
                    lc9 := ScrambleBoxCardsNow()
                    lead := ScrambleVoteLeader()
                    if (IsObject(lc9) && lc9.n = nWant && CheatVisible && lead > 0 && IsObject(ScrambleLastUses) && ScrambleLastUses.Length() = nWant && InStr(CheatShownText, "right=TAKE CARD " . lead))
                        break
                    Sleep, 100
                }
                seenMs := A_TickCount - t0
                ownN := IsObject(ScrambleLastUses) ? ScrambleLastUses.Length() : 0
                ok := IsObject(lc9) && lc9.auto && lc9.n = nWant && ownN = nWant && CheatVisible && (nWant = 4 ? (lead = wantLead && InStr(CheatShownText, "shotcam=CARD 4") && InStr(CheatShownText, "right=TAKE CARD " . wantLead)) : (lead >= 1 && lead <= 2 && InStr(CheatShownText, "teeleft=CARD 2")))
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen " . sw . "x" . sh . (drawn ? " (GSPro 4 look, drawn)" : "") . ", Auto-Pick ON, " . nWant . " cards: Auto-Pick's own read has " . ownN . " buttons and its pick is card " . lead . (nWant = 4 ? " (best: card " . wantLead . ")" : "") . " after " . seenMs . " ms; the box has " . (IsObject(lc9) ? lc9.n : 0) . " cards [" . CheatShownText . "]")
                if (!ok)
                    fails += 1
                ; Bruce, 2026-11-28: with Auto-Pick on its own panel comes
                ; up as well.  Its countdown and card frame are up together
                ; with the sheet, apart from each other, and none of them is
                ; in what the program reads from the screen.
                Sleep, 700
                WinGetPos, cdx, cdy, cdw, cdh, ahk_id %CdHwndVar%
                WinGetPos, chx, chy, chw, chh, ahk_id %CheatHwnd%
                apart := (chx + chw <= cdx || cdx + cdw <= chx || chy + chh <= cdy || cdy + cdh <= chy) ? 1 : 0
                lc9 := ScrambleBoxCardsNow()
                ok := CdVisible && ScrambleFrameVisible && CheatVisible && apart && ScramblePreviewExcluded && CheatExcluded && IsObject(lc9) && lc9.n = nWant
                ScrambleNote(ok ? "PASS" : "FAIL", "Auto-Pick ON, " . nWant . " cards: Auto-Pick's countdown (" . CdVisible . ") and card frame (" . ScrambleFrameVisible . ") are up together with the sheet (" . CheatVisible . "), apart from each other (" . apart . ": sheet " . chx . "," . chy . " " . chw . "x" . chh . ", countdown " . cdx . "," . cdy . " " . cdw . "x" . cdh . "), kept out of the screen reads (" . ScramblePreviewExcluded . " / " . CheatExcluded . "), and the cards are still read (" . (IsObject(lc9) ? lc9.n : 0) . ")")
                if (!ok)
                    fails += 1
                pickKey := (nWant = 4) ? "v" : "c", pickCard := (nWant = 4) ? 3 : 2
                HandleBoxKeyDown(pickKey)   ; Tee Right = card 3 (Tee Left = card 2 on the 2-card screen)
                HandleBoxKeyUp(pickKey)
                Sleep, 2300                 ; an Auto-Pick read after the pick
                lc9 := ScrambleBoxCardsNow()
                pt9 := IsObject(lc9) ? ScrambleNamePoint(lc9, pickCard) : ""
                u9 := IsObject(lc9) ? lc9.uses[pickCard] : ""
                ok := (ScrambleBoxPick = pickCard) && IsObject(lc9) && lc9.n = nWant && IsObject(pt9) && IsObject(u9) && Abs(pt9[1] - (u9.x + u9.w / 2)) < sw * 0.02 && ScrambleBoxTakeCard(lc9) = pickCard
                ScrambleNote(ok ? "PASS" : "FAIL", "Auto-Pick ON, " . nWant . " cards: the box picked card " . pickCard . " and the cards stay " . nWant . " after the next read (pick " . ScrambleBoxPick . ", cards " . (IsObject(lc9) ? lc9.n : 0) . ", to take " . (IsObject(lc9) ? ScrambleBoxTakeCard(lc9) : 0) . ")")
                if (!ok)
                    fails += 1
                HandleBoxKeyDown("Right")   ; AIM right takes it
                HandleBoxKeyUp("Right")
                Sleep, 300
                ok := ScrambleCoolDown && !CheatVisible
                ScrambleNote(ok ? "PASS" : "FAIL", "Auto-Pick ON, " . nWant . " cards: AIM right took the box's card (Auto-Pick stood down: " . ScrambleCoolDown . ", sheet gone: " . !CheatVisible . ")")
                if (!ok)
                    fails += 1
                ScrambleAutoPick := false
                SetTimer, ScrambleTick, Off
                SetTimer, CdTick, Off
                SetTimer, ScrambleZero, Off
                ScrambleArmedTick := 0, ScrambleCoolDown := false
                ScrambleResetReads()
                ScrambleHidePreview()
                ParkMouse()
            } else if (boardFirst) {
                ; the player board alone: nothing may come up; then the
                ; relief list takes its place and must be seen at once,
                ; whatever the watch made of the board before
                Sleep, 7000
                w17 := ReliefWatchWin()
                lk := w17.found ? ReliefLook(w17) : {up: 0, panel: 0, card: 0, blue: 0}
                quiet := !ReliefWatchUp && !CheatVisible && !IsObject(ScrambleBoxCards)
                waitLeft := Max(0, ReliefWatchRetry - A_TickCount)
                GuiControl, Shot:, Static1, HBITMAP:%reliefBmp%
                t1 := A_TickCount
                while (!(ReliefWatchUp && CheatVisible) && A_TickCount - t1 < 8000)
                    Sleep, 50
                seenMs := A_TickCount - t1
                ok := quiet && ReliefWatchUp && CheatVisible && seenMs <= 3000 && InStr(CheatShownText, "right=ENTER: FLAG LINE")
                ScrambleNote(ok ? "PASS" : "FAIL", "GSPro 4's player board (drawn), then the relief list: with the board alone nothing came up (" . quiet . "; the look " . (lk.up ? "took the board for a panel" : "was not fooled") . ", " . Round(lk.panel * 100) . " / " . Round(lk.card * 100) . " / " . Round(lk.blue * 100) . "%, next read was " . Round(waitLeft / 1000, 1) . " s away); the list was seen " . seenMs . " ms after it came up [" . CheatShownText . "]")
                if (!ok)
                    fails += 1
            } else if (away) {
                if (j = 3) {
                    while (!(ReliefWatchUp && CheatVisible) && A_TickCount - t0 < 9000)
                        Sleep, 100
                } else {
                    while (!(IsObject(ScrambleBoxCards) && CheatVisible) && A_TickCount - t0 < 12000)
                        Sleep, 100
                }
                seenMs := A_TickCount - t0
                npFront := WinActive("ahk_exe notepad.exe") ? 1 : 0
                w3 := ReliefWatchWin()
                WinGetTitle, npTitle, ahk_exe notepad.exe
                if (j = 3)
                    ok := npFront && InStr(npTitle, "GSPro") && ReliefWatchUp && CheatVisible && InStr(CheatShownText, "NO FN NEEDED") && InStr(CheatShownText, "right=ENTER: FLAG LINE") && w3.found && !w3.front && w3.hwnd = ShotHwnd
                else
                    ok := npFront && IsObject(ScrambleBoxCards) && ScrambleBoxCards.n = 2 && CheatVisible && InStr(CheatShownText, "SCRAMBLE:") && InStr(CheatShownText, "teeleft=CARD 2") && w3.found && !w3.front && w3.hwnd = ShotHwnd
                ScrambleNote(ok ? "PASS" : "FAIL", "another program in front" . (j = 3 ? " (titled '" . npTitle . "', not taken for the game)" : "") . ", GSPro uncovered: the " . (j = 3 ? "water list" : "2 scramble cards") . " seen in " . seenMs . " ms and the sheet came up by itself (Notepad still in front: " . npFront . ", watch " . (w3.found ? (w3.front ? "front" : "not in front") : "no window") . ") [" . CheatShownText . "]")
                if (!ok)
                    fails += 1
                if (j = 3) {
                    ; what the extra check costs: the game window and its six
                    ; cover points, no screen read
                    tc0 := 0, tc1 := 0, tcf := 0, k0 := 0, u0 := 0, k1 := 0, u1 := 0, cr := 0, ex := 0
                    DllCall("QueryPerformanceFrequency", "Int64*", tcf)
                    DllCall("QueryPerformanceCounter", "Int64*", tc0)
                    Loop, 50
                        ReliefWatchWin()
                    DllCall("QueryPerformanceCounter", "Int64*", tc1)
                    awayWin := (tc1 - tc0) * 1000 / tcf / 50
                    if (IsObject(ReliefLast))
                        ReliefLast.readAt := A_TickCount     ; (the 8 s check read is not part of this figure)
                    ; Three rounds of 20 looks, the cheapest counts, under
                    ; Critical: the program's own timers (the screen watch
                    ; with its reads) must not run inside the figure - two
                    ; runs at 150% scale failed at 12.5 / 13.3 ms where the
                    ; same build measured 2.3 ms (check runs 142136241896,
                    ; 142136096550, 142147722328).
                    awayCpu := 9999, awayRounds := ""
                    Critical, On
                    Loop, 3 {
                        DllCall("GetProcessTimes", "Ptr", -1, "Int64*", cr, "Int64*", ex, "Int64*", k0, "Int64*", u0)
                        DllCall("QueryPerformanceCounter", "Int64*", tc0)
                        Loop, 20 {
                            w5 := ReliefWatchWin()
                            ReliefLook(w5)
                            ScrambleBoxLook(w5)
                        }
                        DllCall("QueryPerformanceCounter", "Int64*", tc1)
                        DllCall("GetProcessTimes", "Ptr", -1, "Int64*", cr, "Int64*", ex, "Int64*", k1, "Int64*", u1)
                        roundCpu := ((k1 - k0) + (u1 - u0)) / 10000 / 20
                        awayRounds .= Round(roundCpu, 2) . " "
                        awayCpu := Min(awayCpu, roundCpu)
                    }
                    Critical, Off
                    ok := awayWin < 3 && awayCpu < 12
                    ScrambleNote(ok ? "PASS" : "FAIL", "watch cost with another program in front: window + cover check " . Round(awayWin, 3) . " ms; " . Round((tc1 - tc0) * 1000 / tcf / 20, 2) . " ms wall / " . Round(awayCpu, 2) . " ms CPU per look, cheapest of three rounds [" . awayRounds . "] (the same looks as with GSPro in front)")
                    if (!ok)
                        fails += 1
                    ; the first press: GSPro forward, then the list's job
                    ReliefLastAct := ""
                    HandleBoxKeyDown("Left")    ; no FN: Aim Left = Next Option
                    HandleBoxKeyUp("Left")
                    Sleep, 200
                    ok := (ReliefLastAct = "NextOption") && WinActive("ahk_id " . ShotHwnd)
                    ScrambleNote(ok ? "PASS" : "FAIL", "first press with another program in front: Aim Left without FN ran Next Option and GSPro came to the front [" . ReliefLastAct . "]")
                    if (!ok)
                        fails += 1
                } else {
                    ScrambleBoxPick := 0
                    HandleBoxKeyDown("c")       ; no FN: Tee Left = card 2
                    HandleBoxKeyUp("c")
                    Sleep, 200
                    ok := (ScrambleBoxPick = 2) && WinActive("ahk_id " . ShotHwnd)
                    ScrambleNote(ok ? "PASS" : "FAIL", "first press with another program in front: Tee Left picked card 2 and GSPro came to the front [pick " . ScrambleBoxPick . "]")
                    if (!ok)
                        fails += 1
                    ParkMouse()
                }
                ; another window over the game: nothing to watch, the sheet goes
                WinActivate, ahk_exe notepad.exe
                WinWaitActive, ahk_exe notepad.exe, , 3
                WinMaximize, ahk_exe notepad.exe
                t1 := A_TickCount
                while ((ReliefWatchUp || IsObject(ScrambleBoxCards) || CheatVisible) && A_TickCount - t1 < 5000)
                    Sleep, 100
                w4 := ReliefWatchWin()
                ok := !ReliefWatchUp && !IsObject(ScrambleBoxCards) && !CheatVisible && !w4.found
                ScrambleNote(ok ? "PASS" : "FAIL", "another program covering GSPro: the watch stops and the sheet goes (" . (A_TickCount - t1) . " ms; watch " . ReliefWatchUp . ", cards " . IsObject(ScrambleBoxCards) . ", sheet " . CheatVisible . ", window " . w4.found . ", FN " . FnIsDown . ") [" . CheatShownText . "]")
                if (!ok)
                    fails += 1
                WinKill, ahk_exe notepad.exe
                WinWaitClose, ahk_exe notepad.exe, , 5
            } else if (j >= 5) {
                if (j = 7 || j = 13) {
                    while (!(ReliefWatchUp && CheatVisible) && A_TickCount - t0 < 9000)
                        Sleep, 100
                    ok := ReliefWatchUp && CheatVisible && InStr(CheatShownText, "right=ENTER: FLAG LINE") && InStr(CheatShownText, "up=CLOSER")
                    seenMs := A_TickCount - t0
                    w7 := ReliefWatchWin()
                    ScrambleNote(ok ? "PASS" : "FAIL", "small picture " . sw . "x" . sh . " at " . sx . "," . sy . ": the water list " . (ok ? "was seen in " . seenMs . " ms" : "was NOT confirmed (look " . ((w7.found && ReliefLook(w7).up) ? "sees the panel" : "does not see the panel") . "; read: " . (IsObject(ReliefLast) ? ReliefNote(ReliefLast) : "none") . ")") . " [" . CheatShownText . "]")
                    if (!ok)
                        fails += 1
                } else {
                    nCards := (j = 5) ? 3 : 4
                    want := (nCards = 3) ? ["AL", "BOB", "DON"] : ["AL", "SAM", "BOB", "DON"]
                    Sleep, 300      ; the sheet for these cards (a look may have started before the clock)
                    while (!(IsObject(ScrambleBoxCards) && CheatVisible) && A_TickCount - t0 < 12000)
                        Sleep, 100
                    seenMs := A_TickCount - t0
                    okCards := IsObject(ScrambleBoxCards) && ScrambleBoxCards.n = nCards && CheatVisible && InStr(CheatShownText, "resetaim=CARD 1") && InStr(CheatShownText, "teeleft=CARD 2") && InStr(CheatShownText, "teeright=CARD 3") && (nCards = 4 ? InStr(CheatShownText, "shotcam=CARD 4") : !InStr(CheatShownText, "shotcam=CARD")) && !ReliefWatchUp
                    ; the sheet sits at the top right of the picture, clear of the cards
                    WinGetPos, chx, chy, chw, chh, ahk_id %CheatHwnd%
                    okSpot := okCards && chx + chw <= sx + sw && chx + chw > sx + sw - 60 && chy >= sy && chy < sy + 60 && chy + chh < sy + Round(sh * 0.60)
                    ; each card's click lands on that player's name: over
                    ; its Select word, above it, and the reader finds the name there
                    nameNote := "", okNames := okCards
                    if (okCards) {
                        c := ScrambleBoxCards
                        for k, nm in want {
                            pt := ScrambleNamePoint(c, k)
                            u := c.uses[k]
                            hit := ""
                            if (IsObject(pt)) {
                                OcrLockTake()
                                o := OcrRegionScaled(pt[1] - Round(sh * 0.07), pt[2] - Round(sh * 0.022), Round(sh * 0.14), Round(sh * 0.044), 3)
                                OcrBusy := false
                                hit := Trim(RegExReplace(o.text, "\s+", " "))
                            }
                            geo := IsObject(pt) && Abs(pt[1] - (u.x + u.w / 2)) < sw * 0.02 && pt[2] < u.y - sh * 0.05 && pt[2] > u.y - sh * 0.13 && pt[1] > sx && pt[2] > sy
                            nameNote .= k . ": " . (IsObject(pt) ? pt[1] . "," . pt[2] : "none") . " reads '" . hit . "'" . (geo ? "" : " (off the card)") . "  "
                            ; a two-letter name alone is too little print for the
                            ; reader's check here; its place is checked like the others.
                            ; On a drawn screen the name's place is known exactly.
                            if (IsObject(g4shot)) {
                                nr := g4shot.names[k]
                                onName := IsObject(pt) && pt[1] >= sx + nr.x && pt[1] <= sx + nr.x + nr.w && pt[2] >= sy + nr.y - nr.h * 0.3 && pt[2] <= sy + nr.y + nr.h * 1.3
                                if (!geo || !onName)
                                    okNames := false
                            } else if (!geo || (StrLen(nm) >= 3 && !InStr(hit, nm)))
                                okNames := false
                        }
                    }
                    ok := okCards && okSpot && okNames
                    readHow := IsObject(ScrambleBoxCards) ? ScrambleBoxCards.how : "no cards"
                    if (small || tiny) {
                        ScrambleNote(ok ? "PASS" : "FAIL", "small picture " . sw . "x" . sh . " at " . sx . "," . sy . ": " . nCards . " scramble cards " . (okCards ? "seen in " . seenMs . " ms" : "NOT seen") . " (reads " . readHow . "), sheet top right " . okSpot . ", names " . nameNote . "[" . CheatShownText . "]")
                        if (!ok)
                            fails += 1
                    } else {
                        ScrambleNote(ok ? "PASS" : "FAIL", "on screen " . sw . "x" . sh . " at " . sx . "," . sy . (drawn ? " (GSPro 4 look, drawn)" : "") . ", Auto-Pick off: the " . nCards . " scramble cards (Select) seen in " . seenMs . " ms, CARD 1-" . nCards . " on the sheet (reads " . readHow . "; top right: " . okSpot . " at " . chx . "," . chy . " " . chw . "x" . chh . "); name clicks " . nameNote . "[" . CheatShownText . "]")
                        if (!ok)
                            fails += 1
                        if (j = 6 && CheatVisible)
                            RenderShot("render-2-scramble", sx, sy, sw, sh)
                    }
                }
            } else if (j = 1) {
                while (!(ReliefWatchUp && CheatVisible) && A_TickCount - t0 < 9000)
                    Sleep, 100
                ok := ReliefWatchUp && CheatVisible && InStr(CheatShownText, "NO FN NEEDED") && InStr(CheatShownText, "right=ENTER: FLAG LINE") && InStr(CheatShownText, "up=CLOSER") && InStr(CheatShownText, "clubup=|")
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen " . sw . "x" . sh . ": the water list was seen in " . (A_TickCount - t0) . " ms and the sheet came up by itself [" . CheatShownText . "]")
                if (!ok)
                    fails += 1
                if (CheatVisible) {
                    CheatPixels(CheatHwnd, "relief")
                    RenderShot("render-3-relief", sx, sy, sw, sh)
                }
                ; What the watch costs: the window check and both looks,
                ; 60 times, on this 1080p screen.
                tc0 := 0, tc1 := 0, tcf := 0, k0 := 0, u0 := 0, k1 := 0, u1 := 0, cr := 0, ex := 0
                DllCall("QueryPerformanceFrequency", "Int64*", tcf)
                if (IsObject(ReliefLast))
                    ReliefLast.readAt := A_TickCount     ; (the 8 s check read is not part of this figure)
                DllCall("GetProcessTimes", "Ptr", -1, "Int64*", cr, "Int64*", ex, "Int64*", k0, "Int64*", u0)
                DllCall("QueryPerformanceCounter", "Int64*", tc0)
                Loop, 60 {
                    w2 := ReliefWatchWin()
                    ReliefLook(w2)
                    ScrambleBoxLook(w2)
                }
                DllCall("QueryPerformanceCounter", "Int64*", tc1)
                DllCall("GetProcessTimes", "Ptr", -1, "Int64*", cr, "Int64*", ex, "Int64*", k1, "Int64*", u1)
                perLook := (tc1 - tc0) * 1000 / tcf / 60
                cpuLook := ((k1 - k0) + (u1 - u0)) / 10000 / 60   ; 100 ns units -> ms (Windows counts in 15.6 ms ticks: 60 looks for a steady figure)
                ; parts, for the record: each look alone, the window check,
                ; one copy of a single row, of the panel corner, of the whole
                ; game picture
                parts := ""
                for pk, part in ["win", "relief", "scramble", "row", "corner", "full"] {
                    DllCall("QueryPerformanceCounter", "Int64*", tc0)
                    Loop, 10 {
                        if (part = "win")
                            ReliefWatchWin()
                        else if (part = "relief")
                            ReliefLook(w2)
                        else if (part = "scramble")
                            ScrambleBoxLook(w2)
                        else if (part = "row")
                            ScreenRowsFree(ScreenBlock(w2.x, w2.y + 100, Round(w2.h * 0.5), 1))
                        else if (part = "corner")
                            ScreenRowsFree(ScreenBlock(w2.x, w2.y + Round(w2.h * 0.08), Round(w2.h * 0.5), Round(w2.h * 0.2)))
                        else
                            ScreenRowsFree(ScreenBlock(w2.x, w2.y, w2.w, w2.h))
                    }
                    DllCall("QueryPerformanceCounter", "Int64*", tc1)
                    parts .= part . " " . Round((tc1 - tc0) * 1000 / tcf / 10, 2) . " ms, "
                }
                ; the cost per 400 ms tick: relief look every tick, scramble
                ; look every other tick (Auto-Pick off)
                ok := w2.found && cpuLook < 12
                ScrambleNote(ok ? "PASS" : "FAIL", "watch cost: " . Round(perLook, 2) . " ms wall / " . Round(cpuLook, 2) . " ms CPU per look (window check + relief look + scramble look); CPU use about " . Round(cpuLook / 4, 2) . "% of one core at most [" . parts . "]")
                if (!ok)
                    fails += 1
                ; v5.4.0: the highlighted choice, read at every press on the
                ; list.  With the sheet up (a window left out of screen
                ; copies) each read of the screen waits about a frame: 20
                ; points one by one (before), or one copy for all of them.
                if (IsObject(ReliefLast) && ReliefLast.found && CheatVisible) {
                    tp0 := 0, tp1 := 0, tpf := 0
                    DllCall("QueryPerformanceFrequency", "Int64*", tpf)
                    DllCall("QueryPerformanceCounter", "Int64*", tp0)
                    Loop, 3
                        selOld := ReliefSelectedBy(ReliefLast, Func("ReliefScreenPixel"))
                    DllCall("QueryPerformanceCounter", "Int64*", tp1)
                    oldMs := (tp1 - tp0) * 1000 / tpf / 3
                    DllCall("QueryPerformanceCounter", "Int64*", tp0)
                    Loop, 3
                        selNew := ReliefSelected(ReliefLast)
                    DllCall("QueryPerformanceCounter", "Int64*", tp1)
                    newMs := (tp1 - tp0) * 1000 / tpf / 3
                    ok := (selOld = selNew) && selNew >= 1 && newMs < 80
                    ScrambleNote(ok ? "PASS" : "FAIL", "watch cost, the highlighted choice with the sheet up: " . Round(newMs, 1) . " ms from one screen copy (point by point, as up to v5.3.1: " . Round(oldMs, 1) . " ms); both say choice " . selNew . " (" . selOld . ")")
                    if (!ok)
                        fails += 1
                }
                ReliefLastAct := ""
                HandleBoxKeyDown("Right")   ; no FN: Drop Ball = Enter on Flag Line
                HandleBoxKeyUp("Right")
                ok := (ReliefLastAct = "DropRehit")
                ScrambleNote(ok ? "PASS" : "FAIL", "AIM right without FN on the relief list ran Drop Ball (Enter): [" . ReliefLastAct . "]")
                if (!ok)
                    fails += 1
                Sleep, 2500
                ok := ReliefWatchUp && IsObject(ReliefLast) && ReliefLast.found
                ScrambleNote(ok ? "PASS" : "FAIL", "the list still up after Enter was read again (Flag Line shows the lie with the list up)")
                if (!ok)
                    fails += 1
            } else {
                while (!(IsObject(ScrambleBoxCards) && CheatVisible) && A_TickCount - t0 < 12000)
                    Sleep, 100
                ok := IsObject(ScrambleBoxCards) && ScrambleBoxCards.n = 2 && CheatVisible && InStr(CheatShownText, "SCRAMBLE:") && InStr(CheatShownText, "teeleft=CARD 2") && InStr(CheatShownText, "teeright=|") && !ReliefWatchUp && IsObject(ScrambleLearned[2])
                sw2 := ReliefWatchWin()
                diag := ""
                if (!ok) {
                    OcrLockTake()
                    dscan := ScanWinClient(GSProWinNeedle, GSProWinExclude)
                    OcrBusy := false
                    duses := dscan.found ? ScrambleButtons(ScrambleRecoverCards(dscan)) : ""
                    dtext := dscan.found ? SubStr(RegExReplace(dscan.text, "\s+", " "), 1, 300) : ""
                    diag := " read now: found " . dscan.found . ", " . (dscan.found ? dscan.lines.MaxIndex() : 0) . " lines, " . (IsObject(duses) ? duses.MaxIndex() : 0) . " USE/Select; hits " . ScrambleBoxHits . ", wait " . ScrambleBoxWait . " [" . dtext . "]"
                }
                ScrambleNote(ok ? "PASS" : "FAIL", "on screen, Auto-Pick off: the 2 scramble cards were seen in " . (A_TickCount - t0) . " ms and the sheet shows the bottom row [" . CheatShownText . "] (look " . (sw2.found ? (ScrambleBoxLook(sw2) ? "sees the cards" : "does not see the cards") : "no GSPro window") . ")" . diag)
                if (!ok)
                    fails += 1
                if (CheatVisible)
                    CheatPixels(CheatHwnd, "scramble-screen")
            }
            ; shots 1 and 2: the sheet's own timer stopped (as when a hide
            ; lands in the middle of a redraw) - the screen watch alone
            ; must still take the sheet away
            if (j <= 2)
                SetTimer, CheatTick, Off
            Gui, Shot:Destroy
            Sleep, 1200
            ok := !ReliefWatchUp && !IsObject(ScrambleBoxCards) && !CheatVisible && !(CheatHwnd && DllCall("IsWindowVisible", "Ptr", CheatHwnd))
            ScrambleNote(ok ? "PASS" : "FAIL", "screen gone" . (j <= 2 ? " (the sheet's own timer stopped)" : "") . ": sheet and box jobs back to normal (watch " . ReliefWatchUp . ", cards " . IsObject(ScrambleBoxCards) . ", sheet " . CheatVisible . ", FN " . FnIsDown . ")")
            if (!ok)
                fails += 1
        }
        SetTimer, ScreenWatchTick, Off
        ScreenWatchOn := false
        FileAppend, % (fails ? "FAIL: " . fails . " relief checks failed" : "PASS: GSPro 4 relief screens read and planned") . "`n", % A_ScriptDir . "\result.txt"
        ExitApp, % fails ? 1 : 0
    } catch failure {
        FileAppend, % "FAIL: " . failure.Message . " (line " . failure.Line . ")`n", % A_ScriptDir . "\result.txt"
        ExitApp, 1
    }
Return

; GSPro's SCOUT view, drawn after Bruce's bay photos (2026-11-30): the
; bar 0.888 to 0.983 heights down, 0.766 heights wide, centred (as
; measured on Bruce's screenshots of 2026-11-30) - SCOUT
; and its hint line, then CANCEL Esc, - +, CLUBS M, RESET A, GO TO PIN
; W and the blue AIM HERE J; the target's label over the fairway, the
; mini map bottom left, the board and the data tiles on top.
; bar = false: the same view without the bar (SCOUT closed).
; A drawing, not GSPro: it shows the read and the looks cope with a
; bar of this size and place.
ScoutPicture(tw, th, bar := true, k := 1) {
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    out := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", tw, "Int", th, "Ptr")
    dc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    old := DllCall("SelectObject", "Ptr", dc, "Ptr", out, "Ptr")
    H := th
    ; fairway in daylight, mown in bands (light: no dark paint there)
    G4Fill(dc, 0, 0, tw, th, 0x5A9648)
    Loop, 10
        G4Fill(dc, 0, Round(H * (A_Index - 1) * 0.1), tw, Round(H * 0.05), 0x4F8A40)
    ; the player board
    bx := Round(H * 0.013), by := Round(H * 0.020)
    G4Fill(dc, bx, by, Round(H * 0.29), Round(H * 0.030), 0xC83232)
    G4Text(dc, "AL", bx + Round(H * 0.006), by, Round(H * 0.2), Round(H * 0.030), Round(H * 0.022), 0xFFFFFF, 0)
    G4Fill(dc, bx, by + Round(H * 0.030), Round(H * 0.29), Round(H * 0.030), 0x0B111F)
    G4Text(dc, "319.8yd    6ft 6    Rough", bx + Round(H * 0.006), by + Round(H * 0.030), Round(H * 0.26), Round(H * 0.030), Round(H * 0.013), 0xFFFFFF, 0, 400)
    ; data tiles
    Loop, 6 {
        ty := Round(H * 0.020) + (A_Index - 1) * Round(H * 0.060)
        G4Fill(dc, tw - Round(H * 0.115), ty, Round(H * 0.105), Round(H * 0.055), 0x0B111F)
        G4Text(dc, 80 + A_Index * 7 . "." . A_Index, tw - Round(H * 0.115), ty, Round(H * 0.105), Round(H * 0.055), Round(H * 0.028))
    }
    ; the mini map, bottom left
    G4Fill(dc, Round(H * 0.02), Round(H * 0.545), Round(H * 0.20), Round(H * 0.045), 0x141C2D)
    G4Text(dc, "Rough", Round(H * 0.02), Round(H * 0.545), Round(H * 0.20), Round(H * 0.045), Round(H * 0.022))
    G4Fill(dc, Round(H * 0.02), Round(H * 0.59), Round(H * 0.20), Round(H * 0.36), 0x35662E)
    ; the target's label
    lx := (tw - Round(H * 0.14)) // 2
    G4Fill(dc, lx, Round(H * 0.20), Round(H * 0.14), Round(H * 0.115), 0x141C2D)
    G4Text(dc, "177 YD", lx, Round(H * 0.205), Round(H * 0.14), Round(H * 0.05), Round(H * 0.036))
    G4Text(dc, "FAIRWAY  149 yd to pin", lx, Round(H * 0.285), Round(H * 0.14), Round(H * 0.025), Round(H * 0.0105), 0xFFFFFF, 1, 600)
    if (bar) {
        ; k: the bar sized by the picture's width instead of its height
        ; (1 = a 16:10 picture's bar, as on Bruce's screenshots); it
        ; keeps its distance to the bottom edge.
        HB := Round(th * k)
        bw := Round(HB * 0.766), bh := Round(HB * 0.095), x0 := (tw - bw) // 2, y0 := th - Round(HB * 0.112)
        G4Fill(dc, x0, y0, bw, bh, 0x141C2D)
        G4Text(dc, "SCOUT", x0 + Round(HB * 0.014), y0 + Round(HB * 0.008), Round(HB * 0.07), Round(HB * 0.028), Round(HB * 0.021), 0xFFFFFF, 0, 800)
        G4Text(dc, "Arrows move the target  .  Click to place it  .  Scroll zoom  .  Q / E or right-drag rotate  .  G grid  .  D balls: all", x0 + Round(HB * 0.078), y0 + Round(HB * 0.010), bw - Round(HB * 0.085), Round(HB * 0.024), Round(HB * 0.0125), 0xE5E7EB, 0, 500)
        ry := y0 + Round(HB * 0.046), rh := Round(HB * 0.041)
        for i, b in [["CANCEL", "Esc", 0.012, 0.108, 0], ["-", "", 0.128, 0.035, 0], ["+", "", 0.170, 0.035, 0], ["CLUBS", "M", 0.214, 0.092, 0], ["RESET", "A", 0.316, 0.092, 0], ["GO TO PIN", "W", 0.418, 0.118, 0], ["AIM HERE", "J", 0.546, 0.116, 1]] {
            bx2 := x0 + Round(HB * b[3] * 1.136), bw2 := Round(HB * b[4] * 1.136)
            G4Fill(dc, bx2, ry, bw2, rh, 0x4B5563)
            G4Fill(dc, bx2 + 2, ry + 2, bw2 - 4, rh - 4, b[5] ? 0x2563EB : 0x1E293B)
            if (b[2] = "") {
                G4Text(dc, b[1], bx2, ry, bw2, rh, Round(HB * 0.018))
            } else {
                kw := Round(HB * (StrLen(b[2]) > 1 ? 0.030 : 0.020))
                G4Text(dc, b[1], bx2 + Round(HB * 0.008), ry, bw2 - kw - Round(HB * 0.018), rh, Round(HB * 0.0135), 0xFFFFFF, 1, 700)
                G4Fill(dc, bx2 + bw2 - kw - Round(HB * 0.008), ry + Round(HB * 0.012), kw, rh - Round(HB * 0.024), 0x374151)
                G4Text(dc, b[2], bx2 + bw2 - kw - Round(HB * 0.008), ry + Round(HB * 0.012), kw, rh - Round(HB * 0.024), Round(HB * 0.0105), 0xFFFFFF, 1, 600)
            }
        }
    }
    DllCall("SelectObject", "Ptr", dc, "Ptr", old, "Ptr")
    DllCall("DeleteDC", "Ptr", dc)
    return out
}

; Shot 27: the list goes FadeDelay ms after the screen watch began
; its next read of it (ReliefWatchConfirm moves when that read starts).
FadeSwapTick() {
    global FadeArmed, FadeMark, FadeSince, FadeDelay, FadeAt, FadeBmp, ReliefWatchConfirm, OcrBusy
    if (!FadeArmed || FadeAt)
        return
    if (!FadeSince) {
        if (ReliefWatchConfirm != FadeMark && OcrBusy)
            FadeSince := A_TickCount
        return
    }
    if (A_TickCount - FadeSince >= FadeDelay) {
        GuiControl, Shot:, Static1, HBITMAP:%FadeBmp%
        FadeAt := A_TickCount
    }
}

; ---- Colours changed (v5.3.0) ----
; A copy of a picture with every pixel's colour put through a 3 x 3
; matrix plus an offset (GDI+ ColorMatrix): m[(in - 1) * 3 + out] is
; what the source's red / green / blue (in) gives to the result's
; red / green / blue (out); off: [r, g, b] added, 0..1.
ShotRecolour(hbm, w, h, m, off := "") {
    static token := 0
    if (!token) {
        DllCall("LoadLibrary", "Str", "gdiplus", "Ptr")
        VarSetCapacity(si, 24, 0), NumPut(1, si, 0, "UInt")
        DllCall("gdiplus\GdiplusStartup", "Ptr*", token, "Ptr", &si, "Ptr", 0)
    }
    src := 0, dst := 0, g := 0, attr := 0, out := 0
    DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", hbm, "Ptr", 0, "Ptr*", src)
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", dst)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", dst, "Ptr*", g)
    DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", 5)     ; nearest pixel: a 1:1 copy
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", 2)
    DllCall("gdiplus\GdipCreateImageAttributes", "Ptr*", attr)
    VarSetCapacity(cm, 100, 0)
    Loop, 3 {
        i := A_Index
        Loop, 3
            NumPut(m[(i - 1) * 3 + A_Index], cm, ((i - 1) * 5 + A_Index - 1) * 4, "Float")
    }
    NumPut(1.0, cm, (3 * 5 + 3) * 4, "Float")
    Loop, 3
        NumPut(IsObject(off) ? off[A_Index] : 0.0, cm, (4 * 5 + A_Index - 1) * 4, "Float")
    NumPut(1.0, cm, (4 * 5 + 4) * 4, "Float")
    DllCall("gdiplus\GdipSetImageAttributesColorMatrix", "Ptr", attr, "Int", 0, "Int", 1, "Ptr", &cm, "Ptr", 0, "Int", 0)
    DllCall("gdiplus\GdipDrawImageRectRectI", "Ptr", g, "Ptr", src, "Int", 0, "Int", 0, "Int", w, "Int", h, "Int", 0, "Int", 0, "Int", w, "Int", h, "Int", 2, "Ptr", attr, "Ptr", 0, "Ptr", 0)
    DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", dst, "Ptr*", out, "UInt", 0)
    DllCall("gdiplus\GdipDisposeImageAttributes", "Ptr", attr)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", dst)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", src)
    if (!out)
        throw Exception("ShotRecolour: no picture")
    ; the same kind of bitmap as every other test picture
    res := ShotScaled(out, w, h, w, h)
    DllCall("DeleteObject", "Ptr", out)
    return res
}

; The colours turned round the colour wheel by deg degrees, brightness
; kept (the matrix of the web's hue-rotate filter).
HueMatrix(deg) {
    c := Cos(deg * 0.017453292519943), s := Sin(deg * 0.017453292519943)
    a := [0.213, 0.715, 0.072]
    b := [0.787, -0.715, -0.072, -0.213, 0.285, -0.072, -0.213, -0.715, 0.928]
    d := [-0.213, -0.715, 0.928, 0.143, 0.140, -0.283, -0.787, 0.715, 0.072]
    m := []
    Loop, 3 {
        i := A_Index
        Loop, 3
            m.Push(a[i] + c * b[(A_Index - 1) * 3 + i] + s * d[(A_Index - 1) * 3 + i])
    }
    return m
}

; k times the colour: 0 none (grey), 0.5 half, 1.5 strong.
SatMatrix(k) {
    w := [0.299, 0.587, 0.114]
    m := []
    Loop, 3 {
        i := A_Index
        Loop, 3
            m.Push((1 - k) * w[i] + (A_Index = i ? k : 0))
    }
    return m
}

; A copy of a 2/3/4-player scramble screenshot without its cards: the
; grass left of them laid over them (the round's view as it is before
; the cards come up; the player board stays).
ShotNoCards(hbm, w, h) {
    out := ShotScaled(hbm, w, h, w, h)
    dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", dc, "Ptr", out, "Ptr")
    x0 := Round(w * 0.335), wid := Round(w * 0.67) - x0, y0 := Round(h * 0.625), hh := Round(h * 0.80) - y0
    DllCall("BitBlt", "Ptr", dc, "Int", x0, "Int", y0, "Int", wid, "Int", hh, "Ptr", dc, "Int", x0 - wid, "Int", y0, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", dc, "Ptr", old, "Ptr")
    DllCall("DeleteDC", "Ptr", dc)
    return out
}

; One look at a test picture: the card strip or the panel corner.
ShotLook(kind, win, hbm) {
    dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", dc, "Ptr", hbm, "Ptr")
    res := (kind = "cards") ? ScrambleBandLook(win, dc) : (kind = "scout") ? ScoutLook(win, dc) : ReliefLook(win, dc)
    DllCall("SelectObject", "Ptr", dc, "Ptr", old, "Ptr")
    DllCall("DeleteDC", "Ptr", dc)
    return res
}

; The words in `boxes` remembered on one picture: are they still there
; on another?  1 yes, 0 no, -1 cannot tell.
ShotWords(boxes, hbmStamp, hbmNow) {
    marks := []
    for i, o in boxes
        marks.Push({x: o.x, y: o.y, w: o.w, h: o.h})
    dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", dc, "Ptr", hbmStamp, "Ptr")
    TextStamp(marks, dc)
    DllCall("SelectObject", "Ptr", dc, "Ptr", hbmNow, "Ptr")
    res := TextStillThere(marks, dc)
    DllCall("SelectObject", "Ptr", dc, "Ptr", old, "Ptr")
    DllCall("DeleteDC", "Ptr", dc)
    return res
}

; ---- GSPro 4's look, drawn (v5.3.0) ----
; Bruce's bay photos (2026-11-28) show how GSPro 4 draws the scramble
; screen.  A phone photo of a projector is no screenshot, so the screen
; is drawn here from what the photos show: dark solid cards, the
; highlighted one dark blue with a light blue edge and a bright blue
; Select button, grey buttons on the others; the player board (dark
; navy rows, each ending in a blue or red box) in the top left corner;
; data tiles top right.  Sizes are shares of the picture's height taken
; from the photos; colours are worked out from them (the Auto-Pick
; panel in one photo has a known colour).  A drawing, not GSPro: it
; shows the looks and reads cope with this look.
; {hbm, names: [{x, y, w, h}], btns: [...]}
G4Picture(tw, th, names, dists, hi, boardRows := 8, cards := true) {
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    out := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", tw, "Int", th, "Ptr")
    dc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    old := DllCall("SelectObject", "Ptr", dc, "Ptr", out, "Ptr")
    H := th
    G4Fill(dc, 0, 0, tw, Round(H * 0.48), 0x78A0D2)
    G4Fill(dc, 0, Round(H * 0.48), tw, th - Round(H * 0.48), 0x3C6E32)
    ; the player board
    bx := Round(H * 0.013), by := Round(H * 0.020), rowH := Round(H * 0.052), rowP := Round(H * 0.057)
    if (boardRows > 0) {
        G4Fill(dc, bx, by, Round(H * 0.29), Round(H * 0.030), 0xC83232)
        G4Text(dc, "AL", bx + Round(H * 0.006), by, Round(H * 0.2), Round(H * 0.030), Round(H * 0.022), 0xFFFFFF, 0)
        G4Fill(dc, bx, by + Round(H * 0.030), Round(H * 0.29), Round(H * 0.030), 0x0B111F)
        G4Text(dc, "332.6yd    11.0yd    Tee", bx + Round(H * 0.006), by + Round(H * 0.030), Round(H * 0.26), Round(H * 0.030), Round(H * 0.013), 0xFFFFFF, 0, 400)
    }
    Loop, % boardRows - 1 {
        ry := by + Round(H * 0.066) + (A_Index - 1) * rowP
        G4Fill(dc, bx, ry, Round(H * 0.205), rowH, 0x0B111F)
        G4Fill(dc, bx + Round(H * 0.205), ry, Round(H * 0.045), rowH, A_Index <= 4 ? 0x2563EB : 0xC83232)
        G4Text(dc, "Player" . A_Index, bx + Round(H * 0.006), ry, Round(H * 0.19), rowH // 2, Round(H * 0.013), 0xFFFFFF, 0, 400)
        G4Text(dc, "336.1yds    11.0yds    Tee", bx + Round(H * 0.006), ry + rowH // 2, Round(H * 0.19), rowH // 2, Round(H * 0.013), 0xFFFFFF, 0, 400)
        G4Text(dc, "E", bx + Round(H * 0.205), ry, Round(H * 0.045), rowH, Round(H * 0.026))
    }
    ; data tiles
    Loop, 6 {
        ty := Round(H * 0.020) + (A_Index - 1) * Round(H * 0.060)
        G4Fill(dc, tw - Round(H * 0.115), ty, Round(H * 0.105), Round(H * 0.055), 0x0B111F)
        G4Text(dc, 80 + A_Index * 7 . "." . A_Index, tw - Round(H * 0.115), ty, Round(H * 0.105), Round(H * 0.055), Round(H * 0.028))
    }
    res := {hbm: out, names: [], btns: []}
    if (cards) {
        n := names.Length()
        cw := Round(H * 0.104), ch := Round(H * 0.140), pitch := Round(H * 0.113), edge := Max(2, Round(H * 0.003))
        x0 := (tw - ((n - 1) * pitch + cw)) // 2, cy := Round(H * 0.606)
        for k, nm in names {
            cx := x0 + (k - 1) * pitch
            if (k = hi) {
                G4Fill(dc, cx - edge, cy - edge, cw + 2 * edge, ch + 2 * edge, 0x6EA0EB)
                G4Fill(dc, cx, cy, cw, ch, 0x2C3856)
            } else {
                G4Fill(dc, cx, cy, cw, ch, 0x1A222C)
            }
            G4Text(dc, k, cx + Round(H * 0.004), cy + Round(H * 0.003), Round(H * 0.02), Round(H * 0.022), Round(H * 0.017), 0xFFFFFF, 0)
            G4Text(dc, nm, cx, cy + Round(H * 0.012), cw, Round(H * 0.030), Round(H * 0.024))
            G4Text(dc, dists[k], cx, cy + Round(H * 0.046), cw, Round(H * 0.028), Round(H * 0.022), 0xFFFFFF, 1, 600)
            G4Text(dc, "ROUGH", cx + Round(H * 0.008), cy + Round(H * 0.077), Round(H * 0.06), Round(H * 0.018), Round(H * 0.012), 0xFFFFFF, 0)
            G4Text(dc, "2ND", cx + cw - Round(H * 0.040), cy + Round(H * 0.077), Round(H * 0.032), Round(H * 0.018), Round(H * 0.012), 0xFFFFFF, 2)
            bw := Round(H * 0.081), bh := Round(H * 0.025), bxx := cx + (cw - bw) // 2, byy := cy + Round(H * 0.103)
            G4Fill(dc, bxx, byy, bw, bh, k = hi ? 0x3B82F6 : 0x374151)
            G4Text(dc, "Select", bxx, byy, bw, bh, Round(H * 0.015), 0xFFFFFF, 1, 600)
            res.names.Push({x: cx, y: cy + Round(H * 0.012), w: cw, h: Round(H * 0.030)})
            res.btns.Push({x: bxx, y: byy, w: bw, h: bh})
        }
    }
    DllCall("SelectObject", "Ptr", dc, "Ptr", old, "Ptr")
    DllCall("DeleteDC", "Ptr", dc)
    return res
}

G4Fill(dc, x, y, w, h, rgb) {
    VarSetCapacity(rc, 16, 0)
    NumPut(x, rc, 0, "Int"), NumPut(y, rc, 4, "Int"), NumPut(x + w, rc, 8, "Int"), NumPut(y + h, rc, 12, "Int")
    br := DllCall("CreateSolidBrush", "UInt", ((rgb & 0xFF) << 16) | (rgb & 0xFF00) | ((rgb >> 16) & 0xFF), "Ptr")
    DllCall("FillRect", "Ptr", dc, "Ptr", &rc, "Ptr", br)
    DllCall("DeleteObject", "Ptr", br)
}

; align: 0 left, 1 centre, 2 right
G4Text(dc, text, x, y, w, h, px, rgb := 0xFFFFFF, align := 1, weight := 700) {
    font := DllCall("CreateFont", "Int", -px, "Int", 0, "Int", 0, "Int", 0, "Int", weight, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 4, "UInt", 0, "Str", "Segoe UI", "Ptr")
    old := DllCall("SelectObject", "Ptr", dc, "Ptr", font, "Ptr")
    DllCall("SetTextColor", "Ptr", dc, "UInt", ((rgb & 0xFF) << 16) | (rgb & 0xFF00) | ((rgb >> 16) & 0xFF))
    DllCall("SetBkMode", "Ptr", dc, "Int", 1)
    VarSetCapacity(rc, 16, 0)
    NumPut(x, rc, 0, "Int"), NumPut(y, rc, 4, "Int"), NumPut(x + w, rc, 8, "Int"), NumPut(y + h, rc, 12, "Int")
    text := text . ""
    DllCall("DrawText", "Ptr", dc, "Str", text, "Int", -1, "Ptr", &rc, "UInt", 0x20 | 0x4 | 0x100 | (align = 1 ? 0x1 : align = 2 ? 0x2 : 0))
    DllCall("SelectObject", "Ptr", dc, "Ptr", old, "Ptr")
    DllCall("DeleteObject", "Ptr", font)
}

; A picture of another shape: sky over grass, tw x th, then one part
; of the real screenshot `src` (SW x SH) laid on it, `us` times its size against the picture's height: the relief
; panel in the top left corner, or the scramble cards in the middle
; above the bottom edge.
ShapePicture(part, src, SW, SH, tw, th, us) {
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    out := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", tw, "Int", th, "Ptr")
    ddc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    sdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    od := DllCall("SelectObject", "Ptr", ddc, "Ptr", out, "Ptr")
    for i, band in [[0, Round(th * 0.45), 0xD2A078], [Round(th * 0.45), th, 0x326E3C]] {   ; sky, grass (0x00BBGGRR)
        br := DllCall("CreateSolidBrush", "UInt", band[3], "Ptr")
        ob := DllCall("SelectObject", "Ptr", ddc, "Ptr", br, "Ptr")
        DllCall("PatBlt", "Ptr", ddc, "Int", 0, "Int", band[1], "Int", tw, "Int", band[2] - band[1], "UInt", 0x00F00021)
        DllCall("SelectObject", "Ptr", ddc, "Ptr", ob, "Ptr")
        DllCall("DeleteObject", "Ptr", br)
    }
    os := DllCall("SelectObject", "Ptr", sdc, "Ptr", src, "Ptr")
    DllCall("SetStretchBltMode", "Ptr", ddc, "Int", 4)
    DllCall("SetBrushOrgEx", "Ptr", ddc, "Int", 0, "Int", 0, "Ptr", 0)
    k := us * th / SH
    if (part = "relief") {
        ; the panel with a little of what is around it: 0 to 0.40
        ; heights across, 0.10 to 0.47 heights down
        cropX := 0, cropY := Round(SH * 0.10), cropW := Round(SH * 0.40), cropH := Round(SH * 0.37)
        dx := 0, dy := Round(cropY * k)
    } else {
        ; the cards: the middle 44% of the width, 0.60 to 0.82 heights down
        cropX := Round(SW * 0.28), cropY := Round(SH * 0.60), cropW := Round(SW * 0.44), cropH := Round(SH * 0.22)
        dx := Round((tw - cropW * k) / 2), dy := th - Round((SH - cropY) * k)
    }
    DllCall("StretchBlt", "Ptr", ddc, "Int", dx, "Int", dy, "Int", Round(cropW * k), "Int", Round(cropH * k), "Ptr", sdc, "Int", cropX, "Int", cropY, "Int", cropW, "Int", cropH, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", sdc, "Ptr", os, "Ptr")
    DllCall("SelectObject", "Ptr", ddc, "Ptr", od, "Ptr")
    DllCall("DeleteDC", "Ptr", sdc)
    DllCall("DeleteDC", "Ptr", ddc)
    return out
}

; A picture shrunk or grown to tw x th (HALFTONE, like a smaller window).
ShotScaled(src, W, H, tw, th) {
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    sdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old1 := DllCall("SelectObject", "Ptr", sdc, "Ptr", src, "Ptr")
    out := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", tw, "Int", th, "Ptr")
    ddc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old2 := DllCall("SelectObject", "Ptr", ddc, "Ptr", out, "Ptr")
    DllCall("SetStretchBltMode", "Ptr", ddc, "Int", 4)
    DllCall("SetBrushOrgEx", "Ptr", ddc, "Int", 0, "Int", 0, "Ptr", 0)
    DllCall("StretchBlt", "Ptr", ddc, "Int", 0, "Int", 0, "Int", tw, "Int", th, "Ptr", sdc, "Int", 0, "Int", 0, "Int", W, "Int", H, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", ddc, "Ptr", old2, "Ptr")
    DllCall("DeleteDC", "Ptr", ddc)
    DllCall("SelectObject", "Ptr", sdc, "Ptr", old1, "Ptr")
    DllCall("DeleteDC", "Ptr", sdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    return out
}

; A part of a picture (X0, Y0, SW x SH) stretched to tw x th: a view
; that moves (GSPro's camera settling).
ShotScaledFrom(src, X0, Y0, SW, SH, tw, th) {
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    sdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old1 := DllCall("SelectObject", "Ptr", sdc, "Ptr", src, "Ptr")
    out := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", tw, "Int", th, "Ptr")
    ddc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old2 := DllCall("SelectObject", "Ptr", ddc, "Ptr", out, "Ptr")
    DllCall("SetStretchBltMode", "Ptr", ddc, "Int", 4)
    DllCall("SetBrushOrgEx", "Ptr", ddc, "Int", 0, "Int", 0, "Ptr", 0)
    DllCall("StretchBlt", "Ptr", ddc, "Int", 0, "Int", 0, "Int", tw, "Int", th, "Ptr", sdc, "Int", X0, "Int", Y0, "Int", SW, "Int", SH, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", ddc, "Ptr", old2, "Ptr")
    DllCall("DeleteDC", "Ptr", ddc)
    DllCall("SelectObject", "Ptr", sdc, "Ptr", old1, "Ptr")
    DllCall("DeleteDC", "Ptr", sdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    return out
}

; ReliefRead's reader on a picture: the same region, enlarged by
; `scale` exactly like OcrRegionScaled, boxes mapped back.
ShotRead(hbm, x, y, w, h, scale) {
    if (scale <= 1)
        return ShotOcr(hbm, x, y, w, h)
    part := ShotScaledPart(hbm, x, y, w, h, scale)
    stream := HBitmapToRandomAccessStream(part)
    DllCall("DeleteObject", "Ptr", part)
    res := ocr_words(stream)
    o := {lines: [], text: res.text}
    for k, ln in res.lines {
        ln.x := Round(ln.x / scale) + x
        ln.y := Round(ln.y / scale) + y
        ln.w := Round(ln.w / scale)
        ln.h := Round(ln.h / scale)
        o.lines.Push(ln)
    }
    return o
}

ShotScaledPart(hbm, x, y, w, h, scale) {
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    sdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old1 := DllCall("SelectObject", "Ptr", sdc, "Ptr", hbm, "Ptr")
    out := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", w * scale, "Int", h * scale, "Ptr")
    ddc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    old2 := DllCall("SelectObject", "Ptr", ddc, "Ptr", out, "Ptr")
    DllCall("SetStretchBltMode", "Ptr", ddc, "Int", 4)
    DllCall("SetBrushOrgEx", "Ptr", ddc, "Int", 0, "Int", 0, "Ptr", 0)
    DllCall("StretchBlt", "Ptr", ddc, "Int", 0, "Int", 0, "Int", w * scale, "Int", h * scale, "Ptr", sdc, "Int", x, "Int", y, "Int", w, "Int", h, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", ddc, "Ptr", old2, "Ptr")
    DllCall("DeleteDC", "Ptr", ddc)
    DllCall("SelectObject", "Ptr", sdc, "Ptr", old1, "Ptr")
    DllCall("DeleteDC", "Ptr", sdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    return out
}

; ReliefSelected's pixel source on a picture (0x00BBGGRR, like GetPixel on the screen).
ShotPixel(hbm, x, y) {
    dc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", dc, "Ptr", hbm, "Ptr")
    c := DllCall("GetPixel", "Ptr", dc, "Int", x, "Int", y, "UInt")
    DllCall("SelectObject", "Ptr", dc, "Ptr", old, "Ptr")
    DllCall("DeleteDC", "Ptr", dc)
    return c
}

; For Bruce (2026-11-30): what the screen looks like with the sheet on
; it - the shot window and the sheet together.  The sheet is left out of
; screen captures (so the reads see GSPro); it is let in for this one
; copy and left out again.
RenderShot(name, x, y, w, h) {
    global CheatHwnd
    if (CheatHwnd)
        DllCall("SetWindowDisplayAffinity", "Ptr", CheatHwnd, "UInt", 0)
    DllCall("dwmapi\DwmFlush")
    Sleep, 200
    dc := DllCall("GetDC", "Ptr", 0, "Ptr")
    memory := DllCall("CreateCompatibleDC", "Ptr", dc, "Ptr")
    VarSetCapacity(info, 40, 0)
    NumPut(40, info, 0, "UInt"), NumPut(w, info, 4, "Int"), NumPut(-h, info, 8, "Int")
    NumPut(1, info, 12, "UShort"), NumPut(32, info, 14, "UShort")
    bitmap := DllCall("CreateDIBSection", "Ptr", dc, "Ptr", &info, "UInt", 0, "Ptr*", pixels, "Ptr", 0, "UInt", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", memory, "Ptr", bitmap, "Ptr")
    DllCall("BitBlt", "Ptr", memory, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", dc, "Int", x, "Int", y, "UInt", 0x40CC0020)
    SaveDibBmp(A_ScriptDir . "\" . name . ".bmp", pixels, w, h)
    DllCall("SelectObject", "Ptr", memory, "Ptr", old)
    DllCall("DeleteObject", "Ptr", bitmap)
    DllCall("DeleteDC", "Ptr", memory)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", dc)
    if (CheatHwnd)
        DllCall("SetWindowDisplayAffinity", "Ptr", CheatHwnd, "UInt", 0x11)
}
'''


def ocr_available():
    """Ask Windows itself (outside AutoHotkey) whether an OCR engine exists."""
    probe = ("Add-Type -AssemblyName System.Runtime.WindowsRuntime; "
             "$null = [Windows.Media.Ocr.OcrEngine, Windows.Foundation, ContentType = WindowsRuntime]; "
             "$e = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages(); "
             "if ($e) { 'OCR ' + $e.RecognizerLanguage.LanguageTag } else { 'NOOCR' }")
    try:
        out = subprocess.run(["powershell", "-NoProfile", "-Command", probe], capture_output=True, text=True, timeout=60)
    except (OSError, subprocess.TimeoutExpired) as error:
        return False, f"probe failed: {error}"
    text = (out.stdout + out.stderr).strip()
    return text.startswith("OCR "), text


def open_windows_text(pid):
    """Titles and child text of the visible top-level windows of pid
    (a hang is usually an error or message box waiting for a click)."""
    import ctypes
    from ctypes import wintypes
    user32 = ctypes.windll.user32
    found = []
    proc = ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)

    def text_of(hwnd):
        buf = ctypes.create_unicode_buffer(1024)
        user32.GetWindowTextW(hwnd, buf, 1024)
        return buf.value

    def on_child(hwnd, _):
        t = text_of(hwnd)
        if t.strip():
            found.append("    " + t.replace("\r", " ").replace("\n", " | ")[:600])
        return True

    def on_top(hwnd, _):
        owner = wintypes.DWORD()
        user32.GetWindowThreadProcessId(hwnd, ctypes.byref(owner))
        if owner.value == pid and user32.IsWindowVisible(hwnd):
            cls = ctypes.create_unicode_buffer(256)
            user32.GetClassNameW(hwnd, cls, 256)
            found.append(f"[{cls.value}] {text_of(hwnd)}")
            user32.EnumChildWindows(hwnd, proc(on_child), 0)
        return True

    user32.EnumWindows(proc(on_top), 0)
    return "\n".join(found) or "(no visible windows)"


def runtime_checks(source, ahk):
    assert os.name == "nt", "AutoHotkey runtime checks require Windows"
    digest = hashlib.sha256(ahk.read_bytes()).hexdigest()
    assert digest == "effdea83c6b7a1dc2ce9e9d40e91dfd59bed9fcbd580903423648b7ca97d9696", "Use official AutoHotkey v1.1.37.02 Unicode 64-bit"
    with tempfile.TemporaryDirectory(prefix="BA-Remapper-tests-") as directory:
        work = Path(directory)
        shutil.copytree(ROOT / "assets", work / "assets")
        # Parse the exact production source without running its startup section.
        syntax = subprocess.run([str(ahk), "/ErrorStdOut", "/iLib", str(work / "includes.ahk"), str(ROOT / "BARemapper.ahk")], capture_output=True, text=True, timeout=40)
        assert syntax.returncode == 0, syntax.stdout + syntax.stderr
        print("PASS: AutoHotkey parsed production source")
        isolated = source.replace('ConfigDir    := DocsRoot . "\\BA Custom Products\\Remapper"', 'ConfigDir    := A_ScriptDir . "\\data"')
        isolated = isolated.replace('TriggerFile  := A_Temp . "\\baremapper_show.tmp"', 'TriggerFile  := A_ScriptDir . "\\show.tmp"')
        isolated = isolated.replace("BARemapper_BACustomProducts_SingleInstance", "BARemapper_Regression_" + work.name)
        isolated = isolated.replace("\nMigrateLegacyFiles()\n", "\n; migration disabled in isolated test\n")
        isolated = isolated.replace("\nRefreshAutoStartPath()\n", "\n; startup repair disabled in isolated test\n")
        marker = "SetTimer, OcrWarmup, -3000\nReturn"
        assert marker in isolated
        isolated = isolated.replace(marker, "SetTimer, UiSmoke, -50\nReturn", 1)
        (work / "smoke.ahk").write_text(isolated + "\n" + SMOKE, encoding="utf-8-sig")
        (work / "sink.ahk").write_text(SINK, encoding="utf-8-sig")
        smoke = subprocess.Popen([str(ahk), "/ErrorStdOut", str(work / "smoke.ahk"), "/show"], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        try:
            out, err = smoke.communicate(timeout=120)
        except subprocess.TimeoutExpired:
            windows = open_windows_text(smoke.pid)
            smoke.kill()
            smoke.communicate()
            done = (work / "checks.txt").read_text().splitlines() if (work / "checks.txt").exists() else []
            raise AssertionError("UiSmoke timed out. Last checks:\n" + "\n".join(done[-6:]) + "\nOpen windows:\n" + windows)
        result = subprocess.CompletedProcess(smoke.args, smoke.returncode, out, err)
        artifacts = ROOT / "verification"
        artifacts.mkdir(exist_ok=True)
        for artifact in list(work.glob("*.bmp")) + list(work.glob("*.txt")):
            shutil.copy2(artifact, artifacts / artifact.name)
        print((work / "checks.txt").read_text() if (work / "checks.txt").exists() else "No runtime checks reached")
        report = (work / "result.txt").read_text() if (work / "result.txt").exists() else "No result"
        assert result.returncode == 0 and report.startswith("PASS:"), report + "\n" + result.stdout + result.stderr
        rows = [tuple(map(int, row.split(","))) for row in (work / "events.txt").read_text().splitlines()]
        downs, durations = {}, []
        for tick, message, key in rows:
            if message in (0x100, 0x104):
                downs.setdefault(key, tick)
            elif key in downs:
                durations.append((key, tick - downs.pop(key)))
        b_taps = [duration for key, duration in durations if key == 0x42]
        assert len(b_taps) == 5 and all(duration >= 40 for duration in b_taps), f"B taps: {b_taps}, events: {rows}"
        assert not any(key in (0x41, 0x49, 0x4B) for _, _, key in rows), f"Unexpected FN/club key leak: {rows}"
        assert any(key == 0x27 for _, _, key in rows), "Arrow was not received"
        assert any(key == 0x11 for _, _, key in rows) and any(key == 0x4D for _, _, key in rows), "Ctrl+M was not received"
        # v5.4.1: FN + Heat Map = Club Throw (Shift+C), FN + Tee Right =
        # Green Grid (G), between the F11 / F12 markers
        key_downs = [i for i, (_, message, key) in enumerate(rows) if message in (0x100, 0x104)]
        i7 = next((i for i in key_downs if rows[i][2] == 0x7A), None)
        i9 = next((i for i in key_downs if rows[i][2] == 0x7B and i7 is not None and i > i7), None)
        assert i7 is not None and i9 is not None, f"F11 / F12 markers around Club Throw and Green Grid: {rows}"
        seg = rows[i7 + 1:i9]
        shift_down, shift_at, c_down, g_down = False, 0, None, None
        c_presses, g_presses = [], []
        for tick, message, key in seg:
            down, up = message in (0x100, 0x104), message in (0x101, 0x105)
            if key in (0x10, 0xA0, 0xA1):
                if down and not shift_down:
                    shift_at = tick
                shift_down = True if down else (False if up else shift_down)
            elif key == 0x43 and down and c_down is None:
                c_down = (tick, shift_down, tick - shift_at)
            elif key == 0x43 and up and c_down is not None:
                c_presses.append((tick - c_down[0], c_down[1], c_down[2]))
                c_down = None
            elif key == 0x47 and down and g_down is None:
                g_down = tick
            elif key == 0x47 and up and g_down is not None:
                g_presses.append(tick - g_down)
                g_down = None
        assert len(c_presses) == 1 and c_presses[0][1] and c_presses[0][0] >= 40, f"Club Throw: one C under Shift, held 40 ms or more: {c_presses}, {seg}"
        assert len(g_presses) == 1 and g_presses[0] >= 40, f"Green Grid: one G held 40 ms or more: {g_presses}, {seg}"
        assert not any(key in (0x41, 0x56, 0x59) for _, _, key in seg), f"FN + Heat Map / Tee Right leaked the box's own A, V or Y: {seg}"
        print(f"PASS: FN + Heat Map gave GSPro Shift+C as a normal press (C held {c_presses[0][0]} ms, Shift down {c_presses[0][2]} ms before it); FN + Tee Right gave G (held {g_presses[0]} ms)")
        rest = rows[:i7] + rows[i9:]
        assert not any(key in (0x43, 0x25) for _, _, key in rest), f"FN + Tee Left / Aim Left leaked their own keys: {rows}"
        downs = [key for _, message, key in rows if message in (0x100, 0x104)]
        assert 0x77 in downs and 0x78 in downs, f"F8 / F9 markers around the Mulligan press: {downs}"
        between = downs[downs.index(0x77) + 1:downs.index(0x78)]
        assert 0x4D in between and 0x0D not in between and not any(0x30 <= key <= 0x39 for key in between), f"Mulligan button without the relief list: Ctrl+M only, got {between}"
        # v5.4.1: between each F13 and F14 mapping was OFF: every Ctrl+M
        # there reached the game as it was sent (not this program's 60 ms
        # press); the one from another process in one instant is there.
        off_pairs, i13 = [], None
        for i, (_, message, key) in enumerate(rows):
            if message not in (0x100, 0x104):
                continue
            if key == 0x7C and i13 is None:
                i13 = i
            elif key == 0x7D and i13 is not None:
                off_pairs.append((i13, i))
                i13 = None
        assert len(off_pairs) >= 2, f"F13 / F14 markers around the Ctrl+M presses with mapping OFF: {off_pairs}"
        off_segments, outside, last = [], [], 0
        for a13, a14 in off_pairs:
            outside += rows[last:a13]
            last = a14 + 1
            seg_held, seg_downs, seg_ctrl = [], {}, False
            for tick, message, key in rows[a13 + 1:a14]:
                down, up = message in (0x100, 0x104), message in (0x101, 0x105)
                if key == 0x11:
                    seg_ctrl = True if down else (False if up else seg_ctrl)
                elif key == 0x4D and down:
                    seg_downs[key] = (tick, seg_ctrl)
                elif key == 0x4D and up and key in seg_downs:
                    seg_held.append((tick - seg_downs[key][0], seg_downs.pop(key)[1]))
            off_segments.append(seg_held)
        outside += rows[last:]
        off_all = [h for seg in off_segments for h in seg]
        assert any(len(seg) == 1 for seg in off_segments) and all(ctrl and held < 30 for held, ctrl in off_all), f"Mapping OFF: Ctrl+M reaches the game as the keyboard sent it (M under Ctrl, held under 30 ms, not taken and sent again): {off_segments}"
        print(f"PASS: with Button Mapping OFF Ctrl+M reached the game as it was sent (M held {[h for h, _ in off_all]} ms), not taken and given out again")
        o_downs, m_taps = {}, []
        for tick, message, key in outside:
            if key != 0x4D:
                continue
            if message in (0x100, 0x104):
                o_downs.setdefault(key, tick)
            elif key in o_downs:
                m_taps.append(tick - o_downs.pop(key))
        assert m_taps and all(duration >= 40 for duration in m_taps), f"Every M that reached the game with mapping ON must be a normal press (40 ms or more): {m_taps}"
        print(f"PASS: the box's Ctrl+M reached the game as a normal press every time (M held {m_taps} ms); no number or Enter followed it without the relief list")
        assert 0x75 in downs and 0x76 in downs, f"F6 / F7 markers around the scramble take: {downs}"
        take = downs[downs.index(0x75) + 1:downs.index(0x76)]
        assert take == [0x31], f"Scramble screen: AIM right sent the card's number 1 and nothing else, got {take}"
        print("PASS: scramble cards from the box: Tee Left / Reset Aim tap picked, AIM right sent 1; no A, V or arrow leaked")
        assert 0x72 in downs and 0x73 in downs, f"F3 / F4 markers around the tap with another program in front: {downs}"
        away = downs[downs.index(0x72) + 1:downs.index(0x73)]
        assert away == [0x55], f"Putt tapped with another program in front: U reached GSPro and nothing else, got {away}"
        print("PASS: a box tap with another program in front: GSPro was brought to the front and got the key (U)")
        assert 0x74 in downs, f"F5 marker after the tap with a look-alike title in front: {downs}"
        like = downs[downs.index(0x73) + 1:downs.index(0x74)]
        assert like == [0x55], f"Putt tapped with a look-alike 'GSPro' title in front: U reached the real GSPro window and nothing else, got {like}"
        print("PASS: a look-alike window title (a note named GSPro, maximized, in front) is not taken for the game: the tap reached the real GSPro window")
        relief_downs = [key for _, message, key in rows if message in (0x100, 0x104) and key in (0x32, 0x33, 0x0D, 0x34, 0x71, 0x58)]
        assert relief_downs[:6] == [0x32, 0x33, 0x0D, 0x34, 0x71, 0x58], f"Panel keys 2, 3, Enter; sequence 4, F2; custom tap X: {relief_downs}"
        assert not any(key in (0x59, 0x56, 0x4F) for _, _, key in rows), f"Heat Map / Tee Right / Flyover leaked their printed keys: {rows}"
        print(f"PASS: five real B keypresses held {b_taps} ms (the fifth with the cheat sheet showing); no A/I/K leak; arrow and Ctrl+M received")
        print("PASS: GSPro 4 relief panel: FN + Aim Left sent 2 (Next Option), FN + Tee Left sent 3 then Enter (OB Rehit); no C / Left leak")
        print("PASS: custom layouts: key sequence 4 then F2 and custom tap X reached the key target; no Y / V / O leak")
        print("PASS: Exit completed without hanging")
        for mode, extra, arguments in [("ProgramSmoke", PROGRAM, []), ("BootSmoke", BOOT, ["/startup"]), ("FactorySmoke", FACTORY, [])]:
            (work / "result.txt").unlink(missing_ok=True)
            candidate = isolated.replace("SetTimer, UiSmoke, -50", f"SetTimer, {mode}, -50", 1)
            script = work / (mode + ".ahk")
            script.write_text(candidate + "\n" + SMOKE + "\n" + extra, encoding="utf-8-sig")
            try:
                check = subprocess.run([str(ahk), "/ErrorStdOut", str(script), *arguments], capture_output=True, text=True, timeout=40 if mode == "ProgramSmoke" else 15)
            except subprocess.TimeoutExpired:
                for artifact in list(work.glob("*.bmp")) + list(work.glob("*.txt")):
                    shutil.copy2(artifact, artifacts / artifact.name)
                report = (work / "factory-checks.txt").read_text() if (work / "factory-checks.txt").exists() else "No phase reached"
                raise AssertionError(f"{mode} timed out: {report}")
            report = (work / "result.txt").read_text() if (work / "result.txt").exists() else "No result"
            assert check.returncode == 0, mode + ": " + report + check.stdout + check.stderr
            if mode == "ProgramSmoke":
                assert report.startswith("PASS:"), "Program-launch checks failed: " + report
                print("PASS: opened by a program = mapping on, tray only, startup profile; reopen by a program re-enables mapping without the window; /show brings it up; log names the opener")
            elif mode == "BootSmoke":
                assert (work / "result.txt").read_text().startswith("PASS:"), "Startup checks failed"
                print("PASS: startup loads the chosen profile, enables mapping and stays hidden")
            else:
                backups = list((work / "data Backups").glob("*/settings.ini"))
                assert len(backups) == 1, "Factory reset did not create one backup"
                assert (backups[0].parent / "profiles" / "Regression Copy.ini").exists(), "Backup lost custom profile"
                assert not (work / "data" / "settings.ini").exists(), "Factory reset retained preferences"
                assert not (work / "data" / "profiles").exists(), "Factory reset retained profiles"
                assert (work / "data" / "launch_log.txt").exists(), "Factory reset removed diagnostic log"
                print("PASS: factory reset backs up profiles/preferences before clearing them; logs remain")
        has_ocr, ocr_note = ocr_available()
        print(f"Windows OCR on this machine: {ocr_note}")
        (work / "result.txt").unlink(missing_ok=True)
        candidate = isolated.replace("SetTimer, UiSmoke, -50", "SetTimer, ScrambleSmoke, -50", 1)
        script = work / "ScrambleSmoke.ahk"
        script.write_text(candidate + "\n" + SMOKE + "\n" + SCRAMBLE, encoding="utf-8-sig")
        try:
            check = subprocess.run([str(ahk), "/ErrorStdOut", str(script), "ocr" if has_ocr else "noocr"], capture_output=True, text=True, timeout=360)
            returncode = check.returncode
            output = check.stdout + check.stderr
        except subprocess.TimeoutExpired:
            returncode, output = -1, "timed out"
        for artifact in list(work.glob("*.bmp")) + list(work.glob("*.txt")):
            shutil.copy2(artifact, artifacts / artifact.name)
        notes = (work / "scramble-checks.txt").read_text(encoding="utf-8-sig") if (work / "scramble-checks.txt").exists() else "No scramble checks reached"
        print(notes)
        annotate("notice", "Scramble checks (" + ("real Windows OCR: " + ocr_note if has_ocr else "no OCR engine") + ")", notes)
        dumps = sorted((work / "data").glob("ocr_scenario_*.txt"))
        report = (work / "result.txt").read_text() if (work / "result.txt").exists() else "No result"
        # GitHub keeps only 10 notices per step: raw OCR dumps only when a read failed,
        # so the real-screenshot summary below is never crowded out.
        if dumps and not report.startswith("PASS:"):
            annotate("notice", "OCR scenario reads", "\n".join(d.read_text(errors="replace") for d in dumps))
        assert returncode == 0 and report.startswith("PASS:"), "ScrambleSmoke: " + report + output
        print("PASS: " + ("green feet/inches, around-the-green and yards cards read with the real Windows OCR in this build" if has_ocr else "distance parsing in this build (real-OCR card reads skipped: no OCR engine)"))

        if has_ocr:
            (work / "result.txt").unlink(missing_ok=True)
            (work / "checks.txt").unlink(missing_ok=True)
            candidate = isolated.replace("SetTimer, UiSmoke, -50", "SetTimer, PreviewSmoke, -50", 1)
            script = work / "PreviewSmoke.ahk"
            script.write_text(candidate + "\n" + SMOKE + "\n" + SCRAMBLE + "\n" + PREVIEW, encoding="utf-8-sig")
            try:
                check = subprocess.run([str(ahk), "/ErrorStdOut", str(script)], capture_output=True, text=True, timeout=90)
                returncode, output = check.returncode, check.stdout + check.stderr
            except subprocess.TimeoutExpired:
                returncode, output = -1, "timed out"
            for artifact in list(work.glob("*.bmp")) + list(work.glob("*.txt")):
                shutil.copy2(artifact, artifacts / artifact.name)
            checks = (work / "checks.txt").read_text() if (work / "checks.txt").exists() else "No preview checks reached"
            print(checks)
            annotate("notice", "Scramble preview checks", checks)
            report = (work / "result.txt").read_text() if (work / "result.txt").exists() else "No result"
            assert returncode == 0 and report.startswith("PASS:"), "PreviewSmoke: " + report + output
            print("PASS: voted-card preview, parsed units, physical geometry, focus, click-through, capture exclusion, real OCR and visual cleanup")

            # Bruce's real GSPro scramble screenshots (2/3/4 players, names
            # replaced): the real Windows OCR must find every card in a full
            # read and in the card strip alone, pick correctly from both, and
            # the highlight frame must sit on the real card edges.
            (work / "result.txt").unlink(missing_ok=True)
            (work / "scramble-checks.txt").unlink(missing_ok=True)
            candidate = isolated.replace("SetTimer, UiSmoke, -50", "SetTimer, RealShotSmoke, -50", 1)
            script = work / "RealShotSmoke.ahk"
            script.write_text(candidate + "\n" + SMOKE + "\n" + SCRAMBLE + "\n" + REALSHOT, encoding="utf-8-sig")
            try:
                check = subprocess.run([str(ahk), "/ErrorStdOut", str(script), str(ROOT / "tests" / "fixtures" / "gspro")], capture_output=True, text=True, timeout=360)
                returncode, output = check.returncode, check.stdout + check.stderr
            except subprocess.TimeoutExpired:
                returncode, output = -1, "timed out"
            notes = (work / "scramble-checks.txt").read_text(encoding="utf-8-sig") if (work / "scramble-checks.txt").exists() else "No real-screenshot reads recorded"
            print(notes)
            annotate("notice", "Real GSPro screenshots", notes)
            report = (work / "result.txt").read_text() if (work / "result.txt").exists() else "No result"
            assert returncode == 0 and report.startswith("PASS:"), "RealShotSmoke: " + report + output
            print("PASS: real GSPro 2/3/4-player screenshots: every card read (full and strip), correct pick, frame on the card edges")

            # Bruce's GSPro 4 relief screenshots (water: Lateral Drop and
            # Flag Line highlighted; OB: Rehit), as captured and at 1920
            # wide: the panel, every choice, the highlighted one, and the
            # keys each box button would press.
            (work / "result.txt").unlink(missing_ok=True)
            (work / "scramble-checks.txt").unlink(missing_ok=True)
            candidate = isolated.replace("SetTimer, UiSmoke, -50", "SetTimer, ReliefShotSmoke, -50", 1)
            script = work / "ReliefShotSmoke.ahk"
            script.write_text(candidate + "\n" + SMOKE + "\n" + SCRAMBLE + "\n" + REALSHOT + "\n" + RELIEF, encoding="utf-8-sig")
            try:
                check = subprocess.run([str(ahk), "/ErrorStdOut", str(script), str(ROOT / "tests" / "fixtures" / "gspro")], capture_output=True, text=True, timeout=840)
                returncode, output = check.returncode, check.stdout + check.stderr
            except subprocess.TimeoutExpired:
                returncode, output = -1, "timed out"
            notes = (work / "scramble-checks.txt").read_text(encoding="utf-8-sig") if (work / "scramble-checks.txt").exists() else "No relief reads recorded"
            (ROOT / "verification").mkdir(exist_ok=True)
            for render in work.glob("render-*.bmp"):
                shutil.copy2(render, ROOT / "verification" / render.name)
            print(notes)
            annotate("notice", "GSPro 4 relief screenshots", notes)
            report = (work / "result.txt").read_text() if (work / "result.txt").exists() else "No result"
            failed = "\n".join(line for line in notes.splitlines() if line.startswith("FAIL") or "on screen" in line or "watch cost" in line or "another program" in line or "no fixed colours" in line)
            assert returncode == 0 and report.startswith("PASS:"), "ReliefShotSmoke: " + report + failed + output
            print("PASS: GSPro 4 relief screenshots: panel, choices, highlighted choice and the keys for every box button")
            for line in notes.splitlines():
                if "watch cost" in line or "on screen" in line or "another program" in line or "no fixed colours" in line:
                    print(line)
                    annotate("notice", "Screen watch", line)



def screen_watch_only(source, ahk):
    """The on-screen screen-watch checks alone (ReliefShotSmoke), for a
    second run at another Windows display scale."""
    assert os.name == "nt", "AutoHotkey runtime checks require Windows"
    with tempfile.TemporaryDirectory(prefix="BA-Remapper-scale-") as directory:
        work = Path(directory)
        shutil.copytree(ROOT / "assets", work / "assets")
        isolated = source.replace('ConfigDir    := DocsRoot . "\\BA Custom Products\\Remapper"', 'ConfigDir    := A_ScriptDir . "\\data"')
        isolated = isolated.replace('TriggerFile  := A_Temp . "\\baremapper_show.tmp"', 'TriggerFile  := A_ScriptDir . "\\show.tmp"')
        isolated = isolated.replace("BARemapper_BACustomProducts_SingleInstance", "BARemapper_Regression_" + work.name)
        isolated = isolated.replace("\nMigrateLegacyFiles()\n", "\n; migration disabled in isolated test\n")
        isolated = isolated.replace("\nRefreshAutoStartPath()\n", "\n; startup repair disabled in isolated test\n")
        marker = "SetTimer, OcrWarmup, -3000\nReturn"
        assert marker in isolated
        candidate = isolated.replace(marker, "SetTimer, ReliefShotSmoke, -50\nReturn", 1)
        script = work / "ReliefShotSmoke.ahk"
        script.write_text(candidate + "\n" + SMOKE + "\n" + SCRAMBLE + "\n" + REALSHOT + "\n" + RELIEF, encoding="utf-8-sig")
        try:
            check = subprocess.run([str(ahk), "/ErrorStdOut", str(script), str(ROOT / "tests" / "fixtures" / "gspro")], capture_output=True, text=True, timeout=840)
            returncode, output = check.returncode, check.stdout + check.stderr
        except subprocess.TimeoutExpired:
            returncode, output = -1, "timed out"
        notes = (work / "scramble-checks.txt").read_text(encoding="utf-8-sig") if (work / "scramble-checks.txt").exists() else "No notes recorded"
        shown = [line for line in notes.splitlines() if line.startswith("FAIL") or any(word in line for word in ("on screen", "watch cost", "another program", "small picture", "Auto-Pick ON", "screen gone", "picture shape", "a screen left", "GSPro 4", "no fixed colours"))]
        for line in shown:
            print("SCALE RUN " + line)
        screens = next((line for line in notes.splitlines() if "screens as the program sees them" in line), "NOTE: no screens line")
        print("SCALE RUN " + screens)
        report = (work / "result.txt").read_text() if (work / "result.txt").exists() else "No result"
        expect = os.environ.get("BA_EXPECT_SCALE", "")
        if expect:
            # the run must really be at that scale: the step changed it
            # for the main screen, the program must see it so
            assert f"at {expect}% (main)" in screens, f"Scale run: the main screen is not at {expect}% for the program: {screens}"
        assert returncode == 0 and report.startswith("PASS:"), "Scale run: " + report + output
        print("PASS: the on-screen screen-watch checks passed at this Windows display scale" + (f" ({expect}%, as the program sees it)" if expect else ""))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--baseline", type=Path)
    parser.add_argument("--ahk", type=Path)
    parser.add_argument("--screen-watch-only", action="store_true")
    # another build's script for the screen-watch-only run (the multi-
    # screen rig runs these checks on the released 5.4.1, where the new
    # checks must FAIL: a check that passes on the old build too does
    # not catch what was fixed)
    parser.add_argument("--source", type=Path)
    args = parser.parse_args()
    source = (args.source or (ROOT / "BARemapper.ahk")).read_text(encoding="utf-8-sig")
    if args.source and not args.screen_watch_only:
        parser.error("--source is for --screen-watch-only runs")
    if args.screen_watch_only:
        for stream in (sys.stdout, sys.stderr):
            if hasattr(stream, "reconfigure"):
                stream.reconfigure(encoding="utf-8", errors="replace")
        screen_watch_only(source, args.ahk.resolve())
        return
    baseline = args.baseline.read_text(encoding="utf-8-sig") if args.baseline else subprocess.check_output(["git", "show", BASE + ":BARemapper.ahk"], cwd=ROOT).decode("utf-8-sig")
    # The scramble checks print feet/inch marks (curly quotes, primes) that
    # the Windows console code page cannot encode.
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8", errors="replace")
    try:
        static_checks(source, baseline)
        if args.ahk:
            runtime_checks(source, args.ahk.resolve())
    except Exception as failure:
        annotate("error", "Regression check failed", f"{type(failure).__name__}: {failure}")
        raise


if __name__ == "__main__":
    main()
