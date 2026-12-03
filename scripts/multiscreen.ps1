# Multi-screen test rig for the Windows test PC (GitHub Actions), not for
# any simulator PC.  Bruce, 2026-12-02: "Unless you can create a virtual
# environment with multiple screens and scales?" - a customer's GSPro
# projector at 100 %, his other screens at 150 %.
#
#   multiscreen.ps1 add            add one virtual screen (Amyuni usbmmidd,
#                                  an indirect display driver)
#   multiscreen.ps1 report         every screen: place, size, Windows scale
#   multiscreen.ps1 scale <s> <p>  set screen s (main, other, or a number in
#                                  the report's order) to p percent
#   multiscreen.ps1 mode <s> <w> <h>  set screen s's resolution (and list
#                                  the sizes it offers)
#   multiscreen.ps1 shot <file>    a JPEG of the whole desktop, real pixels
#   multiscreen.ps1 medium <command line> <folder>
#                                  start a program at medium integrity (as
#                                  a normal user's program) from this
#                                  administrator's test PC; prints its pid
param([string]$Action = "report", [string]$A1 = "", [string]$A2 = "", [string]$A3 = "")
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
# (Windows PowerShell 5.1: its Add-Type compiles against the full .NET
# Framework, which pwsh 7 does not offer for System.Drawing.)

if (-not ('Screens' -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class Screens {
    [DllImport("user32.dll")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
    [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint flags, out uint np, out uint nm);
    [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint flags, ref uint np, byte[] paths, ref uint nm, byte[] modes, IntPtr topo);
    [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(byte[] packet);
    [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(byte[] packet);
    [DllImport("user32.dll")] static extern int GetSystemMetrics(int i);
    [DllImport("user32.dll")] static extern IntPtr MonitorFromPoint(long pt, uint flags);
    [DllImport("shcore.dll")] static extern int GetDpiForMonitor(IntPtr hm, int type, out uint dx, out uint dy);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsEx(string dev, ref DEVMODE dm, IntPtr hwnd, uint flags, IntPtr lParam);
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct DEVMODE {
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
        public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
        public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
        public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
        public short dmLogPixels;
        public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
        public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
    }
    static readonly int[] Steps = {100, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500};
    const int PathSize = 72, ModeSize = 64;

    public class Src { public uint Low; public int High; public uint Id; public int X, Y, W, H; }

    static void PerMonitor() { SetThreadDpiAwarenessContext(new IntPtr(-4)); }

    public static List<Src> Sources() {
        PerMonitor();
        uint np, nm;
        int r = GetDisplayConfigBufferSizes(2, out np, out nm);
        if (r != 0) throw new Exception("GetDisplayConfigBufferSizes " + r);
        byte[] paths = new byte[np * PathSize], modes = new byte[nm * ModeSize];
        r = QueryDisplayConfig(2, ref np, paths, ref nm, modes, IntPtr.Zero);
        if (r != 0) throw new Exception("QueryDisplayConfig " + r);
        var list = new List<Src>();
        for (int i = 0; i < np; i++) {
            int o = i * PathSize;
            var s = new Src { Low = BitConverter.ToUInt32(paths, o), High = BitConverter.ToInt32(paths, o + 4), Id = BitConverter.ToUInt32(paths, o + 8) };
            uint mi = BitConverter.ToUInt32(paths, o + 12);
            if (mi < nm) {
                int m = (int)mi * ModeSize;
                s.W = BitConverter.ToInt32(modes, m + 16); s.H = BitConverter.ToInt32(modes, m + 20);
                s.X = BitConverter.ToInt32(modes, m + 28); s.Y = BitConverter.ToInt32(modes, m + 32);
            }
            list.Add(s);
        }
        return list;
    }

    static byte[] Header(int type, int size, Src s) {
        byte[] p = new byte[size];
        BitConverter.GetBytes(type).CopyTo(p, 0); BitConverter.GetBytes(size).CopyTo(p, 4);
        BitConverter.GetBytes(s.Low).CopyTo(p, 8); BitConverter.GetBytes(s.High).CopyTo(p, 12);
        BitConverter.GetBytes(s.Id).CopyTo(p, 16);
        return p;
    }

    // Windows' scale steps for a screen: {min, cur, max} relative to its recommended step.
    static int[] Rel(Src s) {
        byte[] p = Header(-3, 32, s);
        int r = DisplayConfigGetDeviceInfo(p);
        if (r != 0) throw new Exception("get scale " + r);
        return new int[] { BitConverter.ToInt32(p, 20), BitConverter.ToInt32(p, 24), BitConverter.ToInt32(p, 28) };
    }

    // The screen's GDI name (\\.\DISPLAY2).
    static string GdiName(Src s) {
        byte[] p = Header(1, 84, s);
        int r = DisplayConfigGetDeviceInfo(p);
        if (r != 0) throw new Exception("source name " + r);
        return System.Text.Encoding.Unicode.GetString(p, 20, 64).TrimEnd('\0');
    }

    static int Which(List<Src> all, string which) {
        int n = 0;
        for (int i = 0; i < all.Count && n == 0; i++) {
            bool main = all[i].X == 0 && all[i].Y == 0;
            if ((which == "main" && main) || (which == "other" && !main)) n = i + 1;
        }
        if (n == 0) int.TryParse(which, out n);
        return (n >= 1 && n <= all.Count) ? n : 0;
    }

    public static string SetMode(string which, int w, int h) {
        var all = Sources();
        int n = Which(all, which);
        if (n == 0) return "no screen " + which;
        string dev = GdiName(all[n - 1]);
        var sizes = new List<string>();
        DEVMODE dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        for (int i = 0; EnumDisplaySettings(dev, i, ref dm); i++) {
            string t = dm.dmPelsWidth + "x" + dm.dmPelsHeight;
            if (!sizes.Contains(t)) sizes.Add(t);
        }
        string note = dev + " offers " + string.Join(" ", sizes.ToArray());
        dm = new DEVMODE();
        dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
        if (!EnumDisplaySettings(dev, -1, ref dm)) return note + "; current mode not read";
        dm.dmPelsWidth = w; dm.dmPelsHeight = h; dm.dmFields = 0x80000 | 0x100000;
        int res = ChangeDisplaySettingsEx(dev, ref dm, IntPtr.Zero, 1, IntPtr.Zero);
        return note + "\n" + dev + " -> " + w + "x" + h + ": " + (res == 0 ? "ok" : "error " + res);
    }

    public static int Percent(Src s) {
        int[] r = Rel(s);
        int i = Math.Abs(r[0]) + r[1];
        return (i >= 0 && i < Steps.Length) ? Steps[i] : -1;
    }

    public static string SetPercent(string which, int percent) {
        var all = Sources();
        int n = Which(all, which);
        if (n == 0) return "no screen " + which + " (" + all.Count + " active)";
        Src s = all[n - 1];
        int[] r = Rel(s);
        int want = Array.IndexOf(Steps, percent) - Math.Abs(r[0]);
        if (want < r[0] || want > r[2]) return "screen " + n + ": " + percent + "% is outside its steps " + r[0] + ".." + r[2];
        byte[] p = Header(-4, 24, s);
        BitConverter.GetBytes(want).CopyTo(p, 20);
        int res = DisplayConfigSetDeviceInfo(p);
        return "screen " + n + " -> " + percent + "%: " + (res == 0 ? "ok" : "error " + res);
    }

    public static string Report() {
        var all = Sources();
        string t = all.Count + " active screen(s)";
        int n = 0;
        foreach (var s in all) {
            n++;
            uint dx = 0, dy = 0;
            long pt = ((long)(s.Y + s.H / 2) << 32) | (uint)(s.X + s.W / 2);
            IntPtr hm = MonitorFromPoint(pt, 2);
            GetDpiForMonitor(hm, 0, out dx, out dy);
            t += "\n  " + n + ": " + s.W + "x" + s.H + " at " + s.X + "," + s.Y + ", scale " + Percent(s) + "% (dpi " + dx + ")" + (s.X == 0 && s.Y == 0 ? " (main)" : "");
        }
        return t;
    }

    [DllImport("advapi32.dll", SetLastError = true)] static extern bool OpenProcessToken(IntPtr p, uint access, out IntPtr tok);
    [DllImport("kernel32.dll")] static extern IntPtr GetCurrentProcess();
    [DllImport("advapi32.dll", SetLastError = true)] static extern bool DuplicateTokenEx(IntPtr tok, uint access, IntPtr attr, int level, int type, out IntPtr dup);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool ConvertStringSidToSid(string s, out IntPtr sid);
    [DllImport("advapi32.dll")] static extern int GetLengthSid(IntPtr sid);
    [StructLayout(LayoutKind.Sequential)] public struct TML { public IntPtr Sid; public uint Attributes; }
    [DllImport("advapi32.dll", SetLastError = true)] static extern bool SetTokenInformation(IntPtr tok, int cls, ref TML info, int len);
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct SI {
        public int cb; public string lpReserved, lpDesktop, lpTitle; public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags;
        public short wShowWindow, cbReserved2; public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError; }
    [StructLayout(LayoutKind.Sequential)] public struct PI { public IntPtr hProcess, hThread; public int dwProcessId, dwThreadId; }
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool CreateProcessAsUser(IntPtr tok, string app, string cmd, IntPtr pa, IntPtr ta, bool inherit, uint flags, IntPtr env, string cwd, ref SI si, out PI pi);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool CreateProcessWithTokenW(IntPtr tok, uint logon, string app, string cmd, uint flags, IntPtr env, string cwd, ref SI si, out PI pi);

    // A program at medium integrity: this process's own token, its
    // integrity label lowered (Microsoft's way to start a program at a
    // lower integrity level).  Returns the new process id.
    public static string StartMedium(string cmd, string cwd) {
        IntPtr tok, dup, sid;
        if (!OpenProcessToken(GetCurrentProcess(), 0x0002 | 0x0008 | 0x0001 | 0x0080 | 0x0100, out tok)) return "OpenProcessToken error " + Marshal.GetLastWin32Error();
        if (!DuplicateTokenEx(tok, 0x02000000, IntPtr.Zero, 2, 1, out dup)) return "DuplicateTokenEx error " + Marshal.GetLastWin32Error();
        if (!ConvertStringSidToSid("S-1-16-8192", out sid)) return "ConvertStringSidToSid error " + Marshal.GetLastWin32Error();
        TML t = new TML(); t.Sid = sid; t.Attributes = 0x20;
        if (!SetTokenInformation(dup, 25, ref t, Marshal.SizeOf(typeof(TML)) + GetLengthSid(sid))) return "SetTokenInformation error " + Marshal.GetLastWin32Error();
        SI si = new SI(); si.cb = Marshal.SizeOf(typeof(SI));
        PI pi;
        if (CreateProcessAsUser(dup, null, cmd, IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero, cwd, ref si, out pi)) return "pid " + pi.dwProcessId;
        int e1 = Marshal.GetLastWin32Error();
        if (CreateProcessWithTokenW(dup, 0, null, cmd, 0, IntPtr.Zero, cwd, ref si, out pi)) return "pid " + pi.dwProcessId + " (CreateProcessWithTokenW; CreateProcessAsUser error " + e1 + ")";
        return "CreateProcessAsUser error " + e1 + ", CreateProcessWithTokenW error " + Marshal.GetLastWin32Error();
    }

    public static void Shot(string file) {
        PerMonitor();
        int x = GetSystemMetrics(76), y = GetSystemMetrics(77), w = GetSystemMetrics(78), h = GetSystemMetrics(79);
        using (var b = new Bitmap(w, h)) {
            using (var g = Graphics.FromImage(b)) g.CopyFromScreen(x, y, 0, 0, new Size(w, h));
            int tw = Math.Min(w, 2000), th = (int)((long)h * tw / w);
            using (var small = new Bitmap(b, new Size(tw, th))) small.Save(file, ImageFormat.Jpeg);
        }
    }
}
'@
}

switch ($Action) {
    "add" {
        $dir = Join-Path $env:RUNNER_TEMP "usbmmidd"
        Invoke-WebRequest https://www.amyuni.com/downloads/usbmmidd_v2.zip -OutFile "$dir.zip"
        Expand-Archive "$dir.zip" $dir -Force
        $inf = Get-ChildItem $dir -Recurse -Filter usbmmidd.inf | Select-Object -First 1
        $cat = Get-ChildItem $inf.DirectoryName -Filter *.cat | Select-Object -First 1
        # trust the driver's publisher first, so Windows asks nobody
        $cert = (Get-AuthenticodeSignature $cat.FullName).SignerCertificate
        if ($cert) {
            $cer = Join-Path $env:RUNNER_TEMP "usbmmidd.cer"
            [IO.File]::WriteAllBytes($cer, $cert.Export("Cert"))
            Import-Certificate -FilePath $cer -CertStoreLocation Cert:\LocalMachine\TrustedPublisher | Out-Null
            Write-Host "driver signed by: $($cert.Subject)"
        } else { Write-Host "driver catalog is not signed" }
        Push-Location $inf.DirectoryName
        foreach ($a in @("install usbmmidd.inf usbmmidd", "enableidd 1")) {
            $p = Start-Process .\deviceinstaller64.exe -ArgumentList $a -PassThru -NoNewWindow
            if (-not $p.WaitForExit(90000)) { $p.Kill(); Write-Host "deviceinstaller64 $a did not finish in 90 s (a Windows prompt?)" }
            else { Write-Host "deviceinstaller64 $a -> exit $($p.ExitCode)" }
        }
        Pop-Location
        Start-Sleep -Seconds 5
        Write-Host ([Screens]::Report())
    }
    "report" { Write-Host ([Screens]::Report()) }
    "scale" { Write-Host ([Screens]::SetPercent($A1, [int]$A2)); Start-Sleep -Seconds 3; Write-Host ([Screens]::Report()) }
    "mode" { Write-Host ([Screens]::SetMode($A1, [int]$A2, [int]$A3)); Start-Sleep -Seconds 3; Write-Host ([Screens]::Report()) }
    "medium" { Write-Host ([Screens]::StartMedium($A1, $A2)) }
    "shot" { [Screens]::Shot($A1); Write-Host "desktop picture: $A1" }
}
