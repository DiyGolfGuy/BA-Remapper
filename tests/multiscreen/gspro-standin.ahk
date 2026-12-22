; GSPro's stand-in for the multi-screen test (test PC only).
;
; A borderless window titled GSPro on one screen, showing one of
; Bruce's GSPro screenshots.  Like the real game it works in its own
; screen's real pixels (per-monitor DPI aware), so a program that is
; not (BA Remapper up to 5.4.1 is system-aware) sees it the way it
; sees GSPro on a screen with another Windows scale.
;
;   gspro-standin.ahk <work folder> <main | other> [<max width>x<max height>]
;   (a GSPro window smaller than the screen, as on a small projector)
;
; In the work folder:
;   rect.txt     written once: hwnd,x,y,w,h,dpi - where the window
;                stands, in real pixels, and its screen's DPI
;   picture.txt  the harness writes a picture's full path; the window
;                shows it (read every 100 ms) and writes shown.txt
;   events.txt   what GSPro got: key,<vk> (key,<vk>,c with Ctrl down) /
;                click,<x>,<y> (the window's own pixels) / wheel,<delta>
;   times.txt    the same as they came, with the time (QueryPerformance-
;                Counter, ms): d,<vk>,<ms> down (repeats too) / u,<vk>,<ms>
;                up / w,<delta>,<ms> wheel
;   react.txt    a picture's full path: shown at once when Ctrl+M comes
;                (GSPro highlights Mulligan on Ctrl+M); used once
;   shot.txt     the harness writes a .jpg path: the whole desktop in
;                real pixels is saved there, then shot.txt is deleted
;   box.txt      keys the BOX sends (AutoHotkey key names, e.g. {Right} or
;                ^m): sent at once at send level 1, as another program's
;                input that BA Remapper's hotkeys see like the box's
;   quit.txt     the stand-in closes
;   rect.txt also gives the stand-in's process id and Windows integrity
;   level (8192 medium, 12288 high = as administrator).
#NoEnv
#SingleInstance Off
#Persistent
SetBatchLines, -1
SetWinDelay, -1
DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr")
global Work := A_Args[1], GHwnd := 0, GW := 0, GH := 0, Shown := "", ReactFile := "", ReactHbm := 0, LastWant := ""
where := A_Args[2], most := A_Args[3]
DllCall("LoadLibrary", "Str", "gdiplus", "Ptr")
VarSetCapacity(si, 24, 0), NumPut(1, si, 0, "UInt")
gdipToken := 0
DllCall("gdiplus\GdiplusStartup", "Ptr*", gdipToken, "Ptr", &si, "Ptr", 0)

SysGet, mc, MonitorCount
SysGet, mp, MonitorPrimary
mon := mp
if (where = "other") {
    Loop, %mc% {
        if (A_Index != mp) {
            mon := A_Index
            break
        }
    }
}
; (the work area: GSPro's bottom bar - RECENTER - above the taskbar)
SysGet, m, MonitorWorkArea, %mon%
sw := mRight - mLeft, sh := mBottom - mTop
; Bruce's screenshots are 16:10: as large as the screen allows, top left
GW := sw, GH := Round(sw * 10 / 16)
if (GH > sh)
    GH := sh, GW := Round(sh * 16 / 10)
if (RegExMatch(most, "^(\d+)x(\d+)$", mx)) {
    if (GW > mx1)
        GW := mx1, GH := Round(mx1 * 10 / 16)
    if (GH > mx2)
        GH := mx2, GW := Round(mx2 * 16 / 10)
}
Gui, G:New, -Caption -DPIScale +HwndGHwnd, GSPro
Gui, G:Margin, 0, 0
Gui, G:Color, 203020
Gui, G:Add, Picture, x0 y0 w%GW% h%GH% vGPic
Gui, G:Show, x%mLeft% y%mTop% w%GW% h%GH%, GSPro
; (moved onto a screen with another scale, a per-monitor window keeps
; its size only if it is put back: place it again and check)
Loop, 3 {
    DllCall("SetWindowPos", "Ptr", GHwnd, "Ptr", 0, "Int", mLeft, "Int", mTop, "Int", GW, "Int", GH, "UInt", 0x14)
    Sleep, 200
}
VarSetCapacity(rc, 16, 0)
DllCall("GetWindowRect", "Ptr", GHwnd, "Ptr", &rc)
dpi := DllCall("GetDpiForWindow", "Ptr", GHwnd, "UInt")
FileDelete, %Work%\rect.txt
FileAppend, % GHwnd . "," . NumGet(rc, 0, "Int") . "," . NumGet(rc, 4, "Int") . "," . (NumGet(rc, 8, "Int") - NumGet(rc, 0, "Int")) . "," . (NumGet(rc, 12, "Int") - NumGet(rc, 4, "Int")) . "," . dpi . "," . DllCall("GetCurrentProcessId") . "," . OwnIntegrity(), %Work%\rect.txt
OnMessage(0x100, "OnKey")
OnMessage(0x104, "OnKey")
OnMessage(0x101, "OnKeyUp")
OnMessage(0x105, "OnKeyUp")
OnMessage(0x201, "OnClick")
OnMessage(0x20A, "OnWheel")
SetTimer, Poll, 100
return

Poll:
    if FileExist(Work . "\quit.txt")
        ExitApp
    ; The picture for Ctrl+M is made ready as soon as react.txt names
    ; it, so the switch on Ctrl+M is instant like GSPro's highlight
    ; (decoding and scaling a 4K screenshot took longer than the 0.35 s
    ; after which BA Remapper looks at the highlight: run 47906623500
    ; saw the old picture still up at 2560 and 3840 wide).
    react := ""
    if FileExist(Work . "\react.txt") {
        FileRead, react, %Work%\react.txt
        react := Trim(react, " `r`n")
    }
    if (react != ReactFile) {
        ReactFile := react
        ReactHbm := (react != "") ? PictureHbm(react) : 0
    }
    ; A picture is shown when the harness NAMES a new one, not whenever
    ; another is up: the Ctrl+M picture stays until the next one is
    ; named.  (Until 2026-12-07 this put the named picture straight
    ; back after Ctrl+M; a slow redraw hid that - the highlight lasted
    ; about as long as decoding the next picture took.)
    FileRead, want, %Work%\picture.txt
    want := Trim(want, " `r`n")
    if (want != "" && want != LastWant) {
        if (ShowPicture(want)) {
            LastWant := want
            Shown := want
            FileDelete, %Work%\shown.txt
            FileAppend, %want%, %Work%\shown.txt
        }
    }
    if FileExist(Work . "\box.txt") {
        FileRead, box, %Work%\box.txt
        FileDelete, %Work%\box.txt
        box := Trim(box, " `r`n")
        if (box != "") {
            SendLevel, 1
            SendInput, %box%
            SendLevel, 0
        }
    }
    FileRead, shot, %Work%\shot.txt
    shot := Trim(shot, " `r`n")
    if (shot != "") {
        DesktopShot(shot)
        FileDelete, %Work%\shot.txt
    }
return

GGuiClose:
ExitApp

; The time as every process on this PC sees it, in ms.
Qpc() {
    static f := 0
    if (!f)
        DllCall("QueryPerformanceFrequency", "Int64*", f)
    c := 0
    DllCall("QueryPerformanceCounter", "Int64*", c)
    return Round(c * 1000 / f, 1)
}

OnKeyUp(wParam, lParam, msg, hwnd) {
    FileAppend, % "u," . wParam . "," . Qpc() . "`n", %Work%\times.txt
}

OnKey(wParam, lParam, msg, hwnd) {
    FileAppend, % "d," . wParam . "," . Qpc() . "`n", %Work%\times.txt
    c := GetKeyState("Ctrl") ? ",c" : ""
    FileAppend, % "key," . wParam . c . "`n", %Work%\events.txt
    if (wParam = 77 && c != "" && ReactHbm) {
        hbm := ReactHbm, r := ReactFile
        GuiControl, G:, GPic, *w0 *h0 HBITMAP:%hbm%
        ReactHbm := 0
        FileDelete, %Work%\react.txt
        ReactFile := ""
        Shown := r
        FileDelete, %Work%\shown.txt
        FileAppend, %r%, %Work%\shown.txt
    }
}

OnClick(wParam, lParam, msg, hwnd) {
    VarSetCapacity(pt, 8, 0)
    NumPut(lParam << 48 >> 48, pt, 0, "Int"), NumPut(lParam << 32 >> 48, pt, 4, "Int")
    DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", &pt)
    DllCall("ScreenToClient", "Ptr", GHwnd, "Ptr", &pt)
    FileAppend, % "click," . NumGet(pt, 0, "Int") . "," . NumGet(pt, 4, "Int") . "`n", %Work%\events.txt
}

OnWheel(wParam, lParam, msg, hwnd) {
    FileAppend, % "w," . (wParam << 32 >> 48) . "," . Qpc() . "`n", %Work%\times.txt
    FileAppend, % "wheel," . (wParam << 32 >> 48) . "`n", %Work%\events.txt
}

; The screenshot, shrunk smoothly to the window (as GSPro draws at
; this size), so the text is clean.
ShowPicture(file) {
    hbm := PictureHbm(file)
    if (!hbm)
        return false
    GuiControl, G:, GPic, *w0 *h0 HBITMAP:%hbm%
    return true
}

; The screenshot decoded and scaled to the window, as a bitmap handle (0: no such file).
PictureHbm(file) {
    src := 0
    DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", file, "Ptr*", src)
    if (!src)
        return 0
    dst := DrawScaled(src, 0, 0, 0, 0, GW, GH)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", src)
    hbm := 0
    DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", dst, "Ptr*", hbm, "UInt", 0xFF000000)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", dst)
    return hbm
}

; A new GDI+ bitmap tw x th with src (or its part sx, sy, sw, sh) drawn smoothly into it.
DrawScaled(src, sx, sy, sw, sh, tw, th) {
    if (!sw) {
        DllCall("gdiplus\GdipGetImageWidth", "Ptr", src, "UInt*", sw)
        DllCall("gdiplus\GdipGetImageHeight", "Ptr", src, "UInt*", sh)
    }
    dst := 0, g := 0, ia := 0
    DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", tw, "Int", th, "Int", 0, "Int", 0x26200A, "Ptr", 0, "Ptr*", dst)
    DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", dst, "Ptr*", g)
    DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", 7)
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", 2)
    DllCall("gdiplus\GdipCreateImageAttributes", "Ptr*", ia)
    DllCall("gdiplus\GdipSetImageAttributesWrapMode", "Ptr", ia, "Int", 3, "UInt", 0, "Int", 0)
    DllCall("gdiplus\GdipDrawImageRectRectI", "Ptr", g, "Ptr", src, "Int", 0, "Int", 0, "Int", tw, "Int", th
        , "Int", sx, "Int", sy, "Int", sw, "Int", sh, "Int", 2, "Ptr", ia, "Ptr", 0, "Ptr", 0)
    DllCall("gdiplus\GdipDisposeImageAttributes", "Ptr", ia)
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g)
    return dst
}

; The whole desktop in real pixels, half size, as a JPEG.
DesktopShot(file) {
    SysGet, vx, 76
    SysGet, vy, 77
    SysGet, vw, 78
    SysGet, vh, 79
    sdc := DllCall("GetDC", "Ptr", 0, "Ptr")
    mdc := DllCall("CreateCompatibleDC", "Ptr", sdc, "Ptr")
    hbm := DllCall("CreateCompatibleBitmap", "Ptr", sdc, "Int", vw, "Int", vh, "Ptr")
    old := DllCall("SelectObject", "Ptr", mdc, "Ptr", hbm, "Ptr")
    DllCall("BitBlt", "Ptr", mdc, "Int", 0, "Int", 0, "Int", vw, "Int", vh, "Ptr", sdc, "Int", vx, "Int", vy, "UInt", 0x40CC0020)
    DllCall("SelectObject", "Ptr", mdc, "Ptr", old)
    DllCall("DeleteDC", "Ptr", mdc)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", sdc)
    src := 0
    DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", hbm, "Ptr", 0, "Ptr*", src)
    dst := DrawScaled(src, 0, 0, vw, vh, vw // 2, vh // 2)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", src)
    DllCall("DeleteObject", "Ptr", hbm)
    VarSetCapacity(clsid, 16, 0)
    DllCall("ole32\CLSIDFromString", "WStr", "{557CF401-1A04-11D3-9A73-0000F81EF32E}", "Ptr", &clsid)
    DllCall("gdiplus\GdipSaveImageToFile", "Ptr", dst, "WStr", file, "Ptr", &clsid, "Ptr", 0)
    DllCall("gdiplus\GdipDisposeImage", "Ptr", dst)
}

; This process's Windows integrity level (RID: 8192 medium, 12288 high).
OwnIntegrity() {
    tok := 0
    if (!DllCall("advapi32\OpenProcessToken", "Ptr", DllCall("GetCurrentProcess", "Ptr"), "UInt", 8, "Ptr*", tok))
        return "?"
    VarSetCapacity(buf, 64, 0), need := 0
    ok := DllCall("advapi32\GetTokenInformation", "Ptr", tok, "Int", 25, "Ptr", &buf, "UInt", 64, "UInt*", need)
    DllCall("CloseHandle", "Ptr", tok)
    if (!ok)
        return "?"
    sid := NumGet(buf, 0, "Ptr")
    n := NumGet(DllCall("advapi32\GetSidSubAuthorityCount", "Ptr", sid, "Ptr"), 0, "UChar")
    return NumGet(DllCall("advapi32\GetSidSubAuthority", "Ptr", sid, "UInt", n - 1, "Ptr"), 0, "UInt")
}
