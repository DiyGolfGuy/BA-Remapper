; What a system-aware AutoHotkey program (like BA Remapper up to 5.4.1)
; sees of the screens, and what the same program sees in each screen's
; own pixels.  Test PC only.
#NoEnv
#SingleInstance Off
out := A_Args[1]
t := "AutoHotkey " . A_AhkVersion . ", A_ScreenDPI " . A_ScreenDPI . "`n"
t .= Screens("system-aware (as 5.4.1 runs)")
DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")
t .= Screens("each screen's own pixels (the draft fix)")
FileAppend, %t%, %out%
ExitApp

Screens(title) {
    SysGet, n, MonitorCount
    SysGet, p, MonitorPrimary
    t := title . ": " . n . " screen(s), main " . p . "`n"
    Loop, %n% {
        SysGet, m, Monitor, %A_Index%
        t .= "  " . A_Index . ": " . mLeft . "," . mTop . " to " . mRight . "," . mBottom . " (" . (mRight - mLeft) . "x" . (mBottom - mTop) . ")`n"
    }
    return t
}
