; Appended to a copy of BARemapper.ahk by tests/multiscreen_check.py
; (test PC only).  GSPro's stand-in (gspro-standin.ahk) is another
; program, in its own screen's real pixels like the game.  Every
; place below is measured in real pixels (DWM's frame bounds of the
; windows, the stand-in's own record of its clicks), whatever this
; program's own view of the screens is.  The box presses go through
; the program's own HandleBoxKeyDown / HandleBoxKeyUp.  (Inside try a
; command that sets ErrorLevel throws: files are checked before they are
; read or deleted.)
MultiScreenSmoke:
    SetTimer, ScrambleTick, Off
    SetTimer, CdTick, Off
    SetTimer, OcrWarmup, Off
    SetTimer, ScreenWatchTick, Off
    MsWork := A_Args[1], MsFix := A_Args[2], MsOnly := A_Args[3]
    MsFails := 0
    try {
        FileRead, msR, % MsWork . "\rect.txt"
        msP := StrSplit(Trim(msR, " `r`n"), ",")
        MsG := msP[1] + 0
        MsGx := msP[2] + 0, MsGy := msP[3] + 0, MsGw := msP[4] + 0, MsGh := msP[5] + 0
        msAw := DllCall("GetAwarenessFromDpiAwarenessContext", "Ptr", DllCall("GetThreadDpiAwarenessContext", "Ptr"))
        WinGetPos, msLx, msLy, msLw, msLh, ahk_id %MsG%
        MsNote("NOTE", "integrity: this program " . MsIntegrity(DllCall("GetCurrentProcessId")) . ", GSPro's stand-in " . msP[8] . " (as this program can read it: " . MsIntegrity(msP[7]) . "); 8192 = normal, 12288 = as administrator")
        MsNote("NOTE", "GSPro's stand-in: " . MsGw . "x" . MsGh . " at " . MsGx . "," . MsGy . " (real pixels) on a screen at " . Round(msP[6] * 100 / 96) . "%; this program (A_ScreenDPI " . A_ScreenDPI . ", DPI awareness " . msAw . ") sees it as " . msLw . "x" . msLh . " at " . msLx . "," . msLy . "; screens as this program sees them: " . MsScreens())
        ScreenWatchOn := true
        SetTimer, ScreenWatchTick, 400
        MsPicture("relief-ob-red-nolist.jpg")
        WinActivate, ahk_id %MsG%
        WinWaitActive, ahk_id %MsG%, , 3
        Sleep, 2500

        ; 1. FN held over the round's view: the sheet comes up on GSPro
        ; and stays; FN + Club Up = Clear View (B), FN + Tee Right =
        ; Green Grid (G) reach GSPro.
        if (MsWant("fn")) {
            msN0 := MsEventCount()
            HandleBoxKeyDown("a")
            msRes := MsSheet(3000, 3000)
            MsShot("fn")
            HandleBoxKeyDown("i")
            HandleBoxKeyUp("i")
            Sleep, 300
            HandleBoxKeyDown("v")
            HandleBoxKeyUp("v")
            Sleep, 300
            FnUsedAsModifier := true
            HandleBoxKeyUp("a")
            Sleep, 600
            msKeys := MsKeysAfter(msN0)
            msOk := msRes.up >= 0 && msRes.hides = 0 && msRes.wins = 1 && msRes.inside && InStr(msKeys, "|66|") && InStr(msKeys, "|71|")
            MsCheck(msOk, "FN held over the round's view: " . MsSheetText(msRes) . "; FN + Club Up and FN + Tee Right gave GSPro keys [" . msKeys . "] (want 66 = B and 71 = G)")
            Sleep, 1000
        }

        ; 2. GSPro's relief list (water, mulligans on): the sheet comes
        ; up by itself with the list's own Enter label and stays; Aim
        ; Left (Next Option) gives GSPro the next choice's number, 2.
        if (MsWant("relief")) {
            msN0 := MsEventCount()
            MsPicture("relief-water-mulligan.jpg")
            msRes := MsSheet(6000, 3000, "right=ENTER: LATERAL")
            MsShot("relief")
            HandleBoxKeyDown("Left")
            HandleBoxKeyUp("Left")
            Sleep, 600
            msKeys := MsKeysAfter(msN0)
            msOk := msRes.up >= 0 && msRes.up <= 3000 && msRes.hides = 0 && msRes.wins = 1 && msRes.inside && InStr(msKeys, "|50|")
            MsCheck(msOk, "relief list: " . MsSheetText(msRes) . "; Aim Left gave GSPro keys [" . msKeys . "] (want 50 = the 2 of Next Option)")
        }

        ; 3. Recenter (a relief-list job): the bottom bar is read and its
        ; RECENTER button clicked - the click must land on the button.
        if (MsWant("recenter")) {
            msT9 := A_TickCount
            while (OcrBusy && A_TickCount - msT9 < 3000)
                Sleep, 30
            msN0 := MsEventCount()
            msRc := ReliefClickRecenter()
            Sleep, 600
            msClk := MsClickAfter(msN0)
            msWx := Round(MsGw * 1572 / 3427), msWy := Round(MsGh * 2036 / 2137)
            msOk := msRc && msClk.found && Abs(msClk.x - msWx) <= MsGw * 0.02 && Abs(msClk.y - msWy) <= MsGh * 0.012
            MsCheck(msOk, "Recenter: found " . (msRc ? 1 : 0) . ", GSPro got " . (msClk.found ? "a click at " . msClk.x . "," . msClk.y : "no click") . " (the button's middle is at " . msWx . "," . msWy . ")")
            Sleep, 800
        }

        ; 4. Scramble cards (four players): the sheet comes up by
        ; itself; Tee Left picks card 2 (a click on its name) and Aim
        ; Right takes it (the key 2).
        if (MsWant("scramble")) {
            MsPicture("relief-ob-red-nolist.jpg")
            Sleep, 2500
            msN0 := MsEventCount()
            MsPicture("gspro-4p.jpg")
            msRes := MsSheet(8000, 2000, "SCRAMBLE")
            MsShot("scramble")
            HandleBoxKeyDown("c")
            HandleBoxKeyUp("c")
            Sleep, 300
            HandleBoxKeyDown("Right")
            HandleBoxKeyUp("Right")
            Sleep, 600
            msClk := MsClickAfter(msN0)
            msKeys := MsKeysAfter(msN0)
            ; card 2 (SAM) on that screenshot: 42.3 % to 49.9 % across,
            ; 63.3 % to 77.8 % down
            msIn := msClk.found && msClk.x >= MsGw * 0.423 && msClk.x <= MsGw * 0.499 && msClk.y >= MsGh * 0.633 && msClk.y <= MsGh * 0.778
            msOk := msRes.up >= 0 && msRes.hides = 0 && msRes.inside && msIn && InStr(msKeys, "|50|")
            MsCheck(msOk, "scramble cards: " . MsSheetText(msRes) . "; Tee Left: " . (msClk.found ? "a click at " . msClk.x . "," . msClk.y : "no click") . " (card 2 is " . Round(MsGw * 0.423) . "-" . Round(MsGw * 0.499) . " across, " . Round(MsGh * 0.633) . "-" . Round(MsGh * 0.778) . " down); Aim Right gave GSPro keys [" . msKeys . "] (want 50 = card 2)")
        }

        ; 5. GSPro's SCOUT bar (Bruce's screenshot): the sheet comes up
        ; by itself; Putt is Go to pin (W) there, no FN needed.
        if (MsWant("scout")) {
            MsPicture("relief-ob-red-nolist.jpg")
            Sleep, 2500
            msN0 := MsEventCount()
            MsPicture("scout-fairway.jpg")
            msRes := MsSheet(8000, 2000, "SCOUT")
            MsShot("scout")
            HandleBoxKeyDown("u")
            HandleBoxKeyUp("u")
            Sleep, 600
            msKeys := MsKeysAfter(msN0)
            msOk := msRes.up >= 0 && msRes.hides = 0 && msRes.inside && InStr(msKeys, "|87|")
            MsCheck(msOk, "SCOUT: " . MsSheetText(msRes) . "; Putt gave GSPro keys [" . msKeys . "] (want 87 = W, Go to pin)")
        }

        ; 6. A list with FIVE choices (GSPro's PENALTY AREA - NO PENALTY:
        ; 1 Lateral Drop, 2 Play It As It Lies - highlighted, 3 Flag Line,
        ; 4 Rehit, 5 Mulligan).  A customer's photo (2026-12-02) showed
        ; only "1 PLAY IT AS IT LIES PICKED" and ENTER on it.  Built from
        ; Bruce's real penalty-area screenshots (make_five_choice.py).
        ; Every choice must be read: Next = 3 Flag Line, Tee Left = Rehit
        ; (4), Mulligan = 5.
        if (MsWant("five")) {
            MsPicture("relief-ob-red-nolist.jpg")
            Sleep, 2500
            msN0 := MsEventCount()
            MsPicture("relief-nopenalty-five.jpg")
            msRes := MsSheet(6000, 2000, "2 PLAY IT AS")
            msT := CheatShownText
            MsShot("five")
            ; Next Option, then Rehit: GSPro must get 3, then 4 and Enter
            ; (the names on the sheet may carry a misread letter on a
            ; small picture; the numbers may not)
            HandleBoxKeyDown("Left")
            HandleBoxKeyUp("Left")
            Sleep, 1000
            HandleBoxKeyDown("c")
            HandleBoxKeyUp("c")
            Sleep, 800
            msKeys := MsKeysAfter(msN0)
            msOk := msRes.up >= 0 && msRes.hides = 0 && msRes.inside && InStr(msT, "PICKED") && InStr(msT, "left=NEXT: 3 F") && InStr(msT, "teeleft=REHIT + ENTER") && InStr(msT, "mulligan=MULLIGAN + ENTER") && InStr(msKeys, "|51|52|13|")
            MsCheck(msOk, "five choices, no penalty: " . MsSheetText(msRes) . "; the whole sheet [" . msT . "]; Aim Left then Tee Left gave GSPro keys [" . msKeys . "] (want 51, then 52 and 13 = 3, then Rehit's 4 and Enter); the read: " . MsReliefNote())
            if (!msOk)
                MsNote("NOTE", "five choices - the choices as read: " . MsOptsText() . " || the lines read: " . MsLinesText())
        }

        ; 7. The Mulligan button on the relief list (a customer, 2026-12-02,
        ; out of bounds: "it switched to it on the screen, but did not
        ; actually let me do a mulligan").  The box's Ctrl+M goes to GSPro;
        ; then the Remapper must send Enter (GSPro highlighted Mulligan on
        ; Ctrl+M) or Mulligan's number and Enter (it did not).
        if (MsWant("mulligan")) {
            RemapActive := true
            for msI, msM in [["relief-water-mulligan.jpg", "relief-water-mulligan-picked.jpg", "|13|", "water list, GSPro highlights Mulligan on Ctrl+M: want Ctrl+M then Enter (13)"]
                , ["relief-water-mulligan.jpg", "", "|52|13|", "water list, GSPro does not highlight on Ctrl+M: want Ctrl+M then 4 and Enter (52, 13)"]
                , ["relief-ob-mulligan.jpg", "", "|50|13|", "out of bounds (Rehit, Mulligan): want Ctrl+M then 2 and Enter (50, 13)"]
                , ["relief-nopenalty-five.jpg", "relief-nopenalty-five-mulligan.jpg", "|13|", "five choices, GSPro highlights 5 MULLIGAN on Ctrl+M: want Ctrl+M then Enter (13)"]
                , ["relief-nopenalty-five.jpg", "", "|53|13|", "five choices, GSPro does not highlight on Ctrl+M: want Ctrl+M then 5 and Enter (53, 13)"]] {
                MsPicture("relief-ob-red-nolist.jpg")
                Sleep, 3000
                if (msM[2] != "")
                    MsWriteFile(MsWork . "\react.txt", MsFix . "\" . msM[2])
                msN0 := MsEventCount()
                MsPicture(msM[1])
                msRes := MsSheet(6000, 1200, "mulligan=MULLIGAN + ENTER")
                MulliganKey()
                Sleep, 2500
                msKeys := MsKeysAfter(msN0)
                msAfter := InStr(msKeys, "|77,c|") ? SubStr(msKeys, InStr(msKeys, "|77,c|") + 5) : ""
                msOk := msRes.up >= 0 && msAfter != "" && InStr(msAfter, msM[3]) = 1
                MsCheck(msOk, "Mulligan button, " . msM[4] . ": " . MsSheetText(msRes) . "; GSPro got keys [" . msKeys . "]")
                MsWriteFile(MsWork . "\react.txt", "")
            }
        }

        ; 8. The box's own keys, sent by another program (GSPro's stand-in,
        ; at send level 1) as the box sends them: BA Remapper's hotkeys must
        ; take them.  Aim Right on the relief list must reach GSPro as Enter
        ; (not as the right arrow), the Mulligan button as Ctrl+M then 4 and
        ; Enter.  (A customer, 2026-12-02: Mulligan and Rehit picked, "the
        ; enter doesn't work by hitting right arrow"; the keyboard's Enter
        ; works.)
        if (MsWant("box")) {
            RemapActive := true
            MsPicture("relief-ob-red-nolist.jpg")
            Sleep, 3000
            msN0 := MsEventCount()
            MsPicture("relief-water-mulligan.jpg")
            msRes := MsSheet(6000, 1200, "right=ENTER: LATERAL")
            MsWriteFile(MsWork . "\box.txt", "{Right}")
            Sleep, 1500
            msKeys := MsKeysAfter(msN0)
            msOk := msRes.up >= 0 && InStr(msKeys, "|13|") && !InStr(msKeys, "|39|")
            MsCheck(msOk, "the box's Aim Right on the relief list: " . MsSheetText(msRes) . "; GSPro got keys [" . msKeys . "] (want 13 = Enter, not 39 = the right arrow)")
            MsPicture("relief-ob-red-nolist.jpg")
            Sleep, 3000
            msN0 := MsEventCount()
            MsPicture("relief-water-mulligan.jpg")
            msRes := MsSheet(6000, 1200, "mulligan=MULLIGAN + ENTER")
            MsWriteFile(MsWork . "\box.txt", "^m")
            Sleep, 3000
            msKeys := MsKeysAfter(msN0)
            msAfter := InStr(msKeys, "|77,c|") ? SubStr(msKeys, InStr(msKeys, "|77,c|") + 5) : ""
            msOk := msRes.up >= 0 && InStr(msAfter, "|52|13|") = 1
            MsCheck(msOk, "the box's Mulligan button (Ctrl+M) on the relief list: " . MsSheetText(msRes) . "; GSPro got keys [" . msKeys . "] (want Ctrl+M, then 52 and 13 = 4 and Enter)")
        }
    } catch msErr {
        MsFails += 1
        MsNote("FAIL", "the test stopped: " . msErr.Message . " " . msErr.What . " line " . msErr.Line)
    }
    SetTimer, ScreenWatchTick, Off
    FileAppend, % (MsFails ? "FAIL: " . MsFails . " check(s) failed" : "PASS: every multi-screen check passed"), % MsWork . "\multi-result.txt"
    ExitApp

; Which checks this run makes ("" = all; else a list like relief,five).
MsWant(name) {
    global MsOnly
    return (MsOnly = "" || InStr("," . MsOnly . ",", "," . name . ","))
}

; What the program read of the list last (its own note, as in the trace).
MsReliefNote() {
    global ReliefLast
    return IsObject(ReliefLast) ? ReliefNote(ReliefLast) : "(nothing read)"
}

; A small file for the stand-in, written whole.  The stand-in reads it
; every 100 ms, so it may be open for a moment: try again (FileOpen
; does not throw).
MsWriteFile(path, text) {
    Loop, 40 {
        f := FileOpen(path, "w", "UTF-8-RAW")
        if (IsObject(f)) {
            f.Write(text)
            f.Close()
            return true
        }
        Sleep, 25
    }
    return false
}

MsNote(kind, text) {
    global MsWork
    FileAppend, % kind . " " . text . "`n", % MsWork . "\multi-checks.txt"
}

MsCheck(ok, text) {
    global MsFails
    if (!ok)
        MsFails += 1
    MsNote(ok ? "PASS" : "FAIL", text)
}

; The screens as this program sees them (5.4.1 sees them in the main
; screen's scale).
MsScreens() {
    SysGet, n, MonitorCount
    t := ""
    Loop, %n% {
        SysGet, m, Monitor, %A_Index%
        t .= (A_Index > 1 ? "; " : "") . A_Index . ": " . (mRight - mLeft) . "x" . (mBottom - mTop) . " at " . mLeft . "," . mTop
    }
    return t
}

; A window's place in real pixels.
MsRect(h) {
    VarSetCapacity(rc, 16, 0)
    if (DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", h, "UInt", 9, "Ptr", &rc, "UInt", 16) != 0)
        DllCall("GetWindowRect", "Ptr", h, "Ptr", &rc)
    return {x: NumGet(rc, 0, "Int"), y: NumGet(rc, 4, "Int"), w: NumGet(rc, 8, "Int") - NumGet(rc, 0, "Int"), h: NumGet(rc, 12, "Int") - NumGet(rc, 4, "Int")}
}

MsSheetUp(want) {
    global CheatVisible, CheatHwnd, CheatShownText
    return (CheatVisible && CheatHwnd && DllCall("IsWindowVisible", "Ptr", CheatHwnd) && (want = "" || InStr(CheatShownText, want))) ? 1 : 0
}

; Wait up to maxWait ms for the sheet (with want in it), then watch it
; for watch ms: every time it went away, every new sheet window.
MsSheet(maxWait, watch, want := "") {
    global CheatVisible, CheatHwnd, CheatShownText, MsG
    t0 := A_TickCount, up := -1
    while (A_TickCount - t0 < maxWait) {
        if (MsSheetUp(want)) {
            up := A_TickCount - t0
            break
        }
        Sleep, 30
    }
    r := {up: up, hides: 0, wins: 0, inside: 0, rect: "", text: CheatShownText}
    if (up < 0)
        return r
    h0 := CheatHwnd, r.wins := 1, last := 1
    t1 := A_TickCount
    while (A_TickCount - t1 < watch) {
        v := MsSheetUp(want)
        if (!v && last)
            r.hides += 1
        if (v && CheatHwnd != h0)
            r.wins += 1, h0 := CheatHwnd
        last := v
        Sleep, 30
    }
    if (CheatVisible && CheatHwnd) {
        s := MsRect(CheatHwnd), g := MsRect(MsG)
        cx := s.x + s.w // 2, cy := s.y + s.h // 2
        r.inside := (cx >= g.x && cx < g.x + g.w && cy >= g.y && cy < g.y + g.h) ? 1 : 0
        r.rect := s.w . "x" . s.h . " at " . s.x . "," . s.y
    }
    r.text := CheatShownText
    return r
}

MsSheetText(r) {
    if (r.up < 0)
        return "the sheet did NOT come up [" . r.text . "]"
    return "the sheet came up in " . r.up . " ms, then went away " . r.hides . " time(s) and used " . r.wins . " window(s) while watched; it stood " . r.rect . " (real pixels), its middle on GSPro: " . r.inside . " [" . SubStr(r.text, 1, 160) . "]"
}

; Show one of Bruce's screenshots in the stand-in and wait until it is up.
MsPicture(name) {
    global MsWork, MsFix
    MsWriteFile(MsWork . "\picture.txt", MsFix . "\" . name)
    t0 := A_TickCount
    while (A_TickCount - t0 < 5000) {
        s := ""
        if FileExist(MsWork . "\shown.txt") {
            try {
                FileRead, s, % MsWork . "\shown.txt"
            }
        }
        if (InStr(s, name))
            return true
        Sleep, 50
    }
    return false
}

; The whole desktop as it is, sheet and all (the sheet is kept out of
; screen captures, so it is let in for this picture only).
MsShot(name) {
    global MsWork, CheatHwnd, CheatVisible
    if (CheatVisible && CheatHwnd)
        DllCall("SetWindowDisplayAffinity", "Ptr", CheatHwnd, "UInt", 0)
    Sleep, 100
    MsWriteFile(MsWork . "\shot.txt", MsWork . "\desk-" . name . ".jpg")
    t0 := A_TickCount
    while (FileExist(MsWork . "\shot.txt") && A_TickCount - t0 < 5000)
        Sleep, 50
    if (CheatVisible && CheatHwnd)
        DllCall("SetWindowDisplayAffinity", "Ptr", CheatHwnd, "UInt", 0x11)
}

; What GSPro got (the stand-in's record), from byte n0 on.
MsEventsAfter(n0) {
    global MsWork
    s := "", f := MsWork . "\events.txt"
    if FileExist(f) {
        try {
            FileRead, s, %f%
        }
    }
    return StrSplit(Trim(SubStr(s, n0 + 1), " `r`n"), "`n", "`r")
}

; Where the record stands now (its size in bytes).
MsEventCount() {
    global MsWork
    n := 0, f := MsWork . "\events.txt"
    if FileExist(f) {
        try {
            FileGetSize, n, %f%
        }
    }
    return n + 0
}

; "|vk|vk|..." of the keys GSPro got after n0.
MsKeysAfter(n0) {
    t := "|"
    for i, l in MsEventsAfter(n0) {
        if (SubStr(l, 1, 4) = "key,")
            t .= SubStr(l, 5) . "|"
    }
    return t
}

; GSPro's first click after n0, in its own pixels.
MsClickAfter(n0) {
    for i, l in MsEventsAfter(n0) {
        if (SubStr(l, 1, 6) = "click,") {
            p := StrSplit(SubStr(l, 7), ",")
            return {found: true, x: p[1] + 0, y: p[2] + 0}
        }
    }
    return {found: false, x: 0, y: 0}
}

; A process's Windows integrity level as this program can read it.
MsIntegrity(pid) {
    hp := DllCall("OpenProcess", "UInt", 0x1000, "Int", 0, "UInt", pid, "Ptr")
    if (!hp)
        return "process not opened (error " . A_LastError . ")"
    tok := 0
    ok := DllCall("advapi32\OpenProcessToken", "Ptr", hp, "UInt", 8, "Ptr*", tok)
    err := A_LastError
    DllCall("CloseHandle", "Ptr", hp)
    if (!ok)
        return "token not opened (error " . err . ")"
    VarSetCapacity(buf, 64, 0), need := 0
    ok := DllCall("advapi32\GetTokenInformation", "Ptr", tok, "Int", 25, "Ptr", &buf, "UInt", 64, "UInt*", need)
    DllCall("CloseHandle", "Ptr", tok)
    if (!ok)
        return "not read"
    sid := NumGet(buf, 0, "Ptr")
    n := NumGet(DllCall("advapi32\GetSidSubAuthorityCount", "Ptr", sid, "Ptr"), 0, "UChar")
    return NumGet(DllCall("advapi32\GetSidSubAuthority", "Ptr", sid, "UInt", n - 1, "Ptr"), 0, "UInt")
}

; The last read's choices with their places (text@x,y,h ax lead).
MsOptsText() {
    global ReliefLast
    if (!IsObject(ReliefLast))
        return "(none)"
    t := ""
    for i, o in ReliefLast.opts
        t .= (i > 1 ? " | " : "") . o.text . "@" . o.x . "," . o.y . "," . o.h . " ax " . o.ax . (o.lead ? " lead" : "")
    return t
}

MsLinesText() {
    global ReliefLast
    return IsObject(ReliefLast) ? SubStr(ReliefLinesText(ReliefLast), 1, 2500) : "(none)"
}
