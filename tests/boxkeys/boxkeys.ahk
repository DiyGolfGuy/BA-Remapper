; Appended to a copy of BARemapper.ahk by tests/boxkeys_check.py (test
; PC only).  The program runs as it does on a bay - its own timers, its
; own hotkeys - with GSPro's stand-in in front; the box's keys come from
; another program.  This part only switches the mapping on, keeps the
; stand-in in front and writes down every 100 ms what the program sees.
MultiScreenSmoke:
    BkWork := A_Args[1]
    FileRead, bkR, % BkWork . "\rect.txt"
    BkG := StrSplit(Trim(bkR, " `r`n"), ",")[1] + 0
    RemapActive := true
    MulliganHotkeySync()
    ScreenWatchOn := true
    if (A_Args[2] = "autopick") {       ; Auto-Pick on: its watcher reads GSPro every 2 s
        ScrambleAutoPick := true
        SetTimer, ScrambleTick, 2000
    }
    SetTimer, ScreenWatchTick, 400
    WinActivate, ahk_id %BkG%
    SetTimer, BkState, 100
Return

BkState:
    if (FileExist(BkWork . "\quit-app.txt"))
        ExitApp
    if (FileExist(BkWork . "\busy.txt")) {     ; the program answers nothing for 0.6 s, as during a slow screen read
        FileDelete, %BkWork%\busy.txt
        DllCall("Sleep", "UInt", 600)
    }
    bkF := FileOpen(BkWork . "\state.txt", "w")
    if (IsObject(bkF)) {
        bkF.Write((ScoutUp ? 1 : 0) . "," . (ReliefWatchUp ? 1 : 0) . "," . (CheatVisible ? 1 : 0) . "," . (WinActive("ahk_id " . BkG) ? 1 : 0))
        bkF.Close()
    }
Return
