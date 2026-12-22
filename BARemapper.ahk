#NoEnv
;@Ahk2Exe-SetName BA Remapper
;@Ahk2Exe-SetDescription BA Custom Products Control Box Remapper
;@Ahk2Exe-SetCompanyName BA Custom Products LLC
;@Ahk2Exe-SetCopyright (c) 2026 BA Custom Products LLC
;@Ahk2Exe-SetVersion 5.4.3
;@Ahk2Exe-SetOrigFilename BARemapper.exe
;@Ahk2Exe-SetMainIcon BARemapper.ico
#SingleInstance Off
#Persistent
#MaxThreadsPerHotkey 3
#KeyHistory 60
SetWorkingDir %A_ScriptDir%
SendMode, Input
SetMouseDelay, 10
SetBatchLines, -1
CoordMode, Mouse, Screen

DllCall("SetProcessDPIAware")
; v5.4.2 (Bruce, 2026-12-02: a customer's projector at 100 %, his other
; screens at 150 % - the cheat sheet flickered and the FN jobs did
; nothing): this thread - the one that does ALL of the program's
; screen work, its windows, screen copies, the sheet and every click -
; works in each screen's real pixels (per-monitor DPI aware, v2).
; Before, Windows showed the program every screen at the main screen's
; scale and converted GSPro's position on a screen with another scale;
; GSPro then looked 1.5 times its size and the sheet and the reads
; could land beside it.  Still ONE coordinate space (see the click
; layer): an earlier build switched only the click thread into another
; mode - two spaces, reverted; this is set once, first thing, before
; any window or position exists.  Windows 10 before 1607 has no such
; mode: the program then stays as it was.  On a single screen, or
; screens that share one scale, nothing changes.
DpiPerMonitor := false
if (DllCall("GetProcAddress", "Ptr", DllCall("GetModuleHandle", "Str", "user32", "Ptr"), "AStr", "SetThreadDpiAwarenessContext", "Ptr"))
    DpiPerMonitor := DllCall("SetThreadDpiAwarenessContext", "Ptr", -4, "Ptr") ? true : false

; ============================================================
;  BA CUSTOM PRODUCTS - CONTROL BOX REMAPPER v5.4.3
;  bacustomproducts@gmail.com   GitHub: DiyGolfGuy
;
;  CHANGES IN v5.4.3  (released Dec 22 2026 on Bruce's word)
;  - TAPS THAT DID NOTHING (Bruce, Dec 22 2026: SCOUT's zoom, turn and
;    Go To Pin "kinda hit or miss"; Dec 13: Next on the water / OB list).
;    From v5.3.0 on, a second tap of the same button within about 0.6 s
;    on GSPro's relief list, scramble cards or SCOUT bar was taken for
;    the first one still held, and dropped: the button came up while the
;    press was still being worked on, and the program noted it as held
;    afterwards.  Quick Next Option taps on the relief list were also
;    taken for repeats.  Shown and tested with the box's keys as real
;    keystrokes (tests/boxkeys_check.py): 5.4.2 loses every second tap.
;  - HOLDING A BUTTON ON THE SCOUT BAR WORKS LIKE HOLDING THE KEY ("q and
;    e work really well on a keyboard holding it down but not the box"):
;    turn, zoom and the aim arrows go on until the button is let go.
;  - LATE OR DOUBLE PRESSES WITH SCRAMBLE AUTO-PICK ON: its watcher read
;    GSPro's whole window every 2 s, also on the SCOUT bar and the relief
;    list, and a press during a read had to wait.  It stands aside there
;    now, and the check reads wait for a quiet moment.
;
;  CHANGES IN v5.4.2  (released Dec 7 2026 on Bruce's word)
;  - SCREENS WITH DIFFERENT WINDOWS SCALES (two customers, Dec 2026:
;    the cheat sheet flickered or never came up, the buttons did not
;    change on the relief list, the scramble cards or SCOUT, and
;    Mulligan / Rehit moved GSPro's highlight but the choice was not
;    taken; all of it went away with the same scale on every screen):
;    the program now works in each screen's own pixels (see the top of
;    this file), so GSPro's window, the reads, the sheet and the clicks
;    agree on any mix of scales.  Checked on the test PC with a virtual
;    second screen (100 % / 150 %, 150 % / 100 %, 4K): 5.4.1 failed the
;    mixed layouts, this passes them all.  One scale everywhere works
;    as before.
;  - FIVE-CHOICE RELIEF LIST (penalty area, no penalty: 1 LATERAL DROP,
;    2 PLAY IT AS IT LIES, 3 FLAG LINE, 4 REHIT, 5 MULLIGAN; seen in a
;    customer's photo, Dec 2 2026): on a small GSPro picture the reader
;    could miss the top card, and the choices below moved up a number
;    (Rehit sent as 3; "1 PLAY IT AS LIES" on the sheet).  GSPro's own
;    numbers in the circles now keep every choice on its number; Rehit and
;    Mulligan are also found by their own second lines when their title
;    is not read; PLAY IT AS IT LIES is printed by name.  Checked with a
;    five-choice picture built from Bruce's screenshots, highlighted as
;    it comes up and after the Mulligan button, from 4K down to 1152 wide.
;
;  CHANGES IN v5.4.1  (released Dec 1 2026 on Bruce's word)
;  - Button Mapping OFF gives Ctrl+M back to the keyboard: 5.4.0 took
;    it even then and gave it out again (a quarter second late in
;    another program; a second Ctrl+M within 0.3 s dropped).  The
;    Mulligan hotkey is now switched off and on with the mapping.
;  - Every FN key, relief, scramble and SCOUT press waited for GSPro
;    to come forward with WinWaitActive (sets ErrorLevel when GSPro is
;    slow; inside a try that can become an exception): now the same
;    short wait loop GsproToFront has used since 5.3.
;  - A custom tap key with Ctrl, Alt or Shift in it (say Ctrl+M on
;    Putt) goes out as a normal press, like every FN key: sent in one
;    instant, GSPro can miss the modifier (the Mulligan lesson).
;    Plain tap keys keep their quick tap.
;  - SCOUT, Bruce's choice ("option 2", Nov 30 2026): no FN needed.
;    Tee Left / Tee Right turn the view (Q / E), Club Up / Club Down
;    zoom (wheel), Putt Go To Pin (W), Flyover Grid (G), Heat Map Cancel
;    (Esc); Reset Aim (A) and Shot Cam (J, Aim Here) as printed; the aim
;    arrows move the target.  FN on SCOUT does the profile's FN jobs.
;  - YOUR OWN LAYOUT PER SCREEN (Bruce: "allow someone to build the
;    layout they want per screen"): in Button Builder a SCREEN choice -
;    Play, Relief list, Scramble cards, SCOUT.  On a screen a click on a
;    button picks its job there (that screen's jobs, its own key or
;    nothing).  Saved in the profile as [Relief] / [Scramble] / [Scout];
;    checked on load and import like every key; Use Basic Layout takes a
;    screen back.  Basic Secondary always has the Basic layouts.  See
;    SCREEN LAYOUTS.
;  - OUT OF BOUNDS OVER GSPro's RED TINT (Bruce on the bay with 5.4.0,
;    2026-12-01: "i hit ob and the cheat sheet did not come up. i moved
;    left a littel and it came up"): the red ground's shadows are dark
;    flat paint in the panel corner, so the watch read the scene while
;    GSPro flew to the ball, found no list, and waited longer after each
;    read in vain; the list came up during a wait - the likeliest
;    cause, NOT reproduced: with his screenshot (after the round's view,
;    and after 2.8 s of the red scene moving) 5.4.0 brings the sheet
;    up within a second too.  GSPro 4's own panel colours coming into
;    the corner are now read at once, whatever the waits say (once per
;    run of such looks), and a read that finds no list with those
;    colours there writes what it saw into the trace.  Recenter is
;    read once more, one step larger, when its word was missed (missed
;    on that screenshot on screen at 1641 x 1020).
;  - YOUR OWN LABELS (Bruce: "add new labels to each button and how
;    they want"; his pick: a label box for the FN job and each screen
;    job): up to 17 plain letters shown on the cheat sheet, in the
;    Builder and in the Screen Guide instead of the automatic name;
;    blank = automatic.  [Labels] in the profile, checked on load and
;    import.  A label never changes what is sent.  Export now also
;    carries the screen layouts (and labels) - it left them out.
;  - SCREEN GUIDE (Bruce: "where each screen comes up include the
;    screenshots"): a window with a real GSPro picture of each of the
;    three screens (from the fixtures, fake player names), when it
;    comes up, what each button does there now for this profile and how
;    to change it.  Opened from the main window and the Builder, and by
;    itself beside the Builder when a screen is chosen there.  In-app
;    Help, HOW_TO_USE and README describe SCOUT and the layouts.
;  - Basic Secondary (Bruce, Nov 30 2026, evening): FN + Tee Right =
;    Green Grid (G); FN + Heat Map = Club Throw (Shift+C), "a new
;    thing people want for fun" in GSPro - GSPro decides when a throw
;    is allowed.  Not on a club button: Clear View stays on both club
;    buttons (v5.0.9, his bays' boxes send I and K the other way
;    round).  Neither is printed on the box; the cheat sheet shows
;    both.  Each goes out as a normal press (Shift down, then C).
;
;  CHANGES IN v5.4.0  (Bruce on the bay, Nov 30 2026)
;  - The relief sheet still stayed up over the tee after Mulligan or
;    Enter.  GSPro does not take the list away in the instant of the
;    press (Bruce's trace of that day: Enter at 10:42:47.0, the list
;    read again at 10:42:48.4, "list gone" at 10:44:03 when the view
;    changed).  v5.3.1 read the corner again 0.9 s after the press;
;    that read could still read the closing list, and the words'
;    marks were then taken AFTER the read - from the tee picture.  The
;    tee picture matched itself at every look: the sheet stayed and
;    the buttons kept their relief jobs.  (The v5.3.1 tests took the
;    list away in the instant of the press; the new one keeps it up
;    and takes it away during the read - it fails on v5.3.1.)  Now
;    the corner is copied BEFORE the read and the marks come from
;    that copy; words that went while they were read are a list that
;    is closing.  Belt and braces: while the list is up a check read
;    every 8 s, and two in a row without the list take the sheet away.
;  - The box's Mulligan button: "Nothing happens" on the hazard
;    list; "when the code is running I have to hold or hit the
;    mulligan a lot of times even when not in a hazard"; Ctrl+M on a
;    keyboard worked at once; with the Remapper closed GSPro took the
;    button more often, not always.  His box sends Ctrl and M in the
;    same instant.  His ruling: the Remapper takes that key and gives
;    GSPro "a normal press that a normal person would", without
;    making it slow.  Now: $^m with no condition (v5.3.0 had two #If
;    conditions on Ctrl+M, which Windows waits for) - the box's own M
;    is kept back and GSPro gets a whole Ctrl+M, M held 60 ms under
;    Ctrl, the press every FN key uses, when the box has let go (a
;    held button after 0.25 s).  One press for one press.
;    Mapping OFF or no GSPro: the same press goes on to whatever is
;    in front.  On the relief list the button goes by the screen
;    watch's read (no second read), and the highlighted choice comes
;    from ONE screen copy (it was 20 single reads, 0.3 to 1.0 s from
;    press to keys in his trace).  The trace writes down how long
;    the box held its keys and an M that arrives before its Ctrl.
;    NOT shown: that the v5.3.x conditions were what cost the box
;    its presses (a test's key waits for the hook, a box's does not).
;  - NEW: GSPro's SCOUT bar (Shot Cam opens it now).  Putt = Go to
;    pin, Flyover = Grid, Tee Left = Clubs, Tee Right = Cancel, FN +
;    aim arrows turn and zoom; the aim arrows, Shot Cam, Reset Aim,
;    Heat Map and the club buttons keep their own jobs.  The sheet
;    comes up by itself, top right.  See GSPRO'S SCOUT BAR.  The
;    bar's place and print as measured on Bruce's screenshots.
;  - Relief list: DROP ZONE is printed by its name like the others.
;    On a small picture (1280 wide) the reader gave "DROP" for
;    LATERAL DROP on Bruce's new screenshots and every choice under
;    it moved up one number: a known name's last word with its detail
;    line starting to its left is that name, in its place.  Recenter
;    is clicked in the middle of its button (the reader's box for the
;    word stood a line too low on two of the screenshots).
;  - A full ocr_trace.txt becomes ocr_trace_old.txt (was deleted).
;
;  CHANGES IN v5.3.1  (Bruce on the bay, Nov 28 2026)
;  - "When I use mulligan after a hazard this is not going away": the
;    relief sheet stayed up over the tee.  After Mulligan, Rehit or
;    Enter the watch reads the corner again to see whether the list
;    is still up; that read was held back by the wait of a picture
;    read before the list came (GSPro 4's player board stands in the
;    same corner; the wait grows to two minutes during play).  The
;    wait now belongs to its remembered picture only, and a list that
;    is up without a read to check it by is read as soon as GSPro
;    has taken the press.  The scramble watch had the same leftover
;    wait (the next shot's cards could wait for their read).
;
;  CHANGES IN v5.3.0  (Bruce, Nov 27 2026)
;  - The cheat sheet is a real picture of the V2.5 box (top-down,
;    made from Bruce's product photo, round buttons) drawn with GDI+
;    (built into Windows) with the yellow print on it, sharp at any
;    size, resolution, Windows scale or number of screens.
;  - Screen watch: a cheap pixel look (no OCR) finds GSPro 4's relief
;    list (water / OB) and the scramble cards; one OCR read confirms.
;    The sheet then comes up by itself and says what each button does
;    on that screen, and the buttons work there without FN.  FN stays
;    for Clear View and every job that is not on that screen.
;  - Scramble cards from the box: Reset Aim (tap) / Tee Left / Tee
;    Right / Shot Cam pick card 1-4 (frame + a click on the player's
;    name so GSPro shows the ball), AIM right takes it.  Auto-Pick
;    keeps counting; a box pick is the card it takes at zero.
;  - Main window: two new settings for the screen watch.
;  - The watch follows GSPro's picture whenever nothing covers it,
;    also after a click on another screen (a video on screen 2): the
;    sheet still comes up by itself and the first box press brings
;    GSPro forward and does that screen's job.  Same look, same pace.
;  - Which window is GSPro: the title rule as before, but a browser
;    tab, the GSPro Discord, a folder or a note with "GSPro" in its
;    title is never taken for the game (GsproLookAlike).
;
;  CHANGES IN v5.2.2  (Bruce, Nov 24 2026)
;  - Mulligan button on GSPro 4's water relief list: it highlighted
;    Mulligan but did not press Enter (Bruce's log: the highlighted
;    4th card was not read - its number circle started its line left
;    of the title column).  The highlighted card now counts, a card
;    without its detail line counts when it sits one spacing lower,
;    a title is the capital words at the start of its line, the list
;    is read up to three times, Enter alone takes a highlighted
;    Mulligan, and Ctrl+M is watched with GSPro behind another window.
;
;  CHANGES IN v5.2.1  (Bruce, Nov 23 2026)
;  - Mulligan button on GSPro 4's relief list: when Mulligan is one of
;    the choices, the box takes it (Ctrl+M as always, then Mulligan's
;    number and Enter).  Anywhere else Ctrl+M is unchanged.
;  - Cheat sheet: the Drop Ball / Rehit button reads ENTER on the
;    relief list, and the sheet updates to the relief-list labels
;    once the FN-down read sees the list.
;
;  CHANGES IN v5.2.0  (Bruce, Nov 16 2026: "lets do all of it")
;  Custom layouts:
;  - GSPro Hotkey: "Custom key or combo..." captures any key with
;    Ctrl / Alt / Shift; more keys in the list (E, M, X, -, =,
;    F2-F12, Home, End, ...).  Saved keys are checked (KeyValid):
;    a profile can only press keys - no Win key, no clicks, no text.
;  - Key Sequence: up to 4 keys in a row with a set pause.
;  - Tap (white) function can be changed per custom profile; Basic
;    Secondary stays locked to the box print.
;  - Smart Click actions for GSPro 4's relief list: Choice 1 / 2 /
;    3 + Enter, Lateral Drop / Flag Line / Mulligan + Enter, and the
;    map's Rotate (Q / E), Zoom (wheel) and Recenter.
;  - Export / Import a profile (.baprofile); imports are checked
;    the same way and anything unsafe is turned off.
;  - Builder test mode (press box buttons, see what they do,
;    nothing is sent) and a layout check.
;  - Typing in the app's own text boxes passes box keys through
;    (profile names, the custom key box) instead of remapping.
;  Players:
;  - FN cheat sheet: hold FN and the yellow functions of the
;    current profile show over GSPro (bottom left to start).  On/off
;    and Size and Place (live, drag, Lock it in) on the main window.
;
;  CHANGES IN v5.1.6  (Bruce, Nov 16 2026: GSPro 4 relief screens)
;  - GSPro 4 replaced the relief menu with a numbered list (a
;    RELIEF OPTIONS / YOUR OPTIONS panel at the top left: number
;    key picks a choice, Enter takes it, B / F move a Flag Line
;    drop further back / closer).  The box keeps its printed
;    meaning on both GSPro versions:
;      OB Rehit (FN+Tee Left)      -> Rehit's number, then Enter
;      Drop Ball / Rehit (FN+Right)-> Enter (the highlighted choice)
;      Next Option (FN+Left)       -> the next choice's number
;      Move Forward / Back (FN+Up/Down) -> F / B, Flag Line only
;    A small read of the panel corner decides; without that panel
;    every press goes to the older menu's Smart Click exactly as
;    before (RunOcrAction unchanged).
;
;  CHANGES IN v5.1.5  (Bruce, Nov 7 2026: "auto scramble does not
;  seem to be working anymore")
;  - GSPro's update renamed the scramble card button from "USE" to
;    "Select" (Bruce's photo of the bay, same card layout).  Every
;    place that found the cards by an exact "USE" now accepts
;    either word (ScrambleButtons / ScrambleIsButtonWord), so the
;    old and new GSPro both work.  Reading, voting, countdown,
;    the pick rule and key delivery are unchanged.
;
;  CHANGES IN v5.1.4  (Bruce: mapping must be ON whatever opens it)
;  - Mapping turns ON every time the app opens.  Before, only the
;    Windows startup shortcut (/startup) turned it on, so a bay
;    where BayLauncher's golf card opens the Remapper came up with
;    the full window and mapping OFF.
;  - Opened by another program (BayLauncher, a script) = same as
;    Windows startup: stays in the tray and loads the startup
;    profile.  Opened by hand (desktop, Start menu, taskbar - the
;    parent is explorer.exe) or with /show = window shows.
;  - A second launch by a program while it is already running
;    keeps the window hidden and turns mapping back ON; a second
;    launch by hand still brings the window up.
;  - launch_log.txt names the program that opened it.
;
;  CHANGES IN v5.1.3  (checked on Bruce's real GSPro screenshots)
;  - Card-strip retry reads 45%-92% of the game height.  25%-75%
;    cut through the USE buttons on real GSPro screens (they sit at
;    ~74.5%), so the safety net found 0 of 3 and 0 of 4 cards.
;  - The chosen-card frame fits the real card edges (it ran ~90 px
;    above and ~40 px below the card at 2100 px tall).
;  - Preview windows are no longer owned by the GSPro window (a
;    cross-program owner ties the two programs' input together).
;
;  CHANGES IN v5.1.2
;  - A feet-only read such as 100' stays 100 feet. The trailing
;    tick is treated as a misread inch mark only after TWO numbers,
;    preserving Windows OCR's known 291 71' -> 29' 7" recovery.
;  - Show the voted scramble card with a click-through outline,
;    parsed distance/lie, selection reason and countdown.
;  - All green letter-recovery paths use the same distance guard.
;  - When a full GSPro read misses the scramble cards, retry the
;    central card strip, relative to that game's client rectangle.
;
;  CHANGES IN v5.1.1
;  - 64-bit Unicode is the release build from v5.1.0 on (every
;    version through 5.0.9 was 32-bit ANSI).  Audited for the
;    switch: handles/pointers are pointer-sized throughout; the one
;    difference was typographic feet/inch marks on green distances.
;    The 32-bit build got them as cp1252 bytes 145-148; 64-bit gets
;    real Unicode, so 14' 7" read as "141 7" + a curly inch mark was
;    taken as 141 ft (and could flip a green pick).
;    ScrambleNormQuotes maps every quote/prime mark first, in both.
;  - Green distances: the real Windows reader (tested on a Windows
;    runner) read 29' 7" as "291 71'" - the inch mark as "1'" - and
;    the parser took 29171 ft.  A lone trailing ' is now the inch
;    mark, a trailing 1 past 11 inches is dropped, and a "green
;    distance" over 199 ft is treated as unreadable, never scored.
;  - Installer refuses 32-bit Windows with a plain message instead
;    of installing an exe that cannot start there.
;
;  CHANGES IN v5.1.0
;  - UI: independent mapping/Auto-Pick status; copy a preset;
;    read-only preset labels; action previews; readable scrolling;
;    Quick Start and clearer Windows Startup Profile controls.
;  - Everyday OCR reset clears learned spots and transient click
;    caches only. Factory reset is separate and offers backup.
;  - FN autorepeat no longer forgets a secondary was used. FN
;    hotkeys focus GSPro and send a 60ms keypress with SendEvent.
;    Smart Click recognition, learning and scramble logic stay as-is.
;
;  CHANGES IN v5.0.9  (field report 9 Oct: FN + Club Down did not
;  Clear View on either bay; every Smart Click worked)
;  - Basic Secondary: Clear View (b) is on BOTH club buttons with
;    FN - Club Up and Club Down.  A box whose club buttons send
;    I/K the other way round (the reason to tick Swap Club
;    Up/Down) put FN + "Club Down" on Club Up, which had nothing
;    assigned, so nothing happened.  Either club button now works
;    however the box is wired and whether Swap is ticked or not.
;  - Key trace: a key-type secondary now logs the key it sent, an
;    FN combo with nothing assigned logs that, and FN down logs
;    the active profile - one press shows exactly what happened.
;
;  CHANGES IN v5.0.8  (field dumps 4 Oct 18:40 and 18:46)
;  - Scramble CLOSE-UP READ: when a card's distance is missing
;    from the full-window read (Windows' reader skipped CARTER's
;    28' 0" in all six reads; it skips a lone "8" every time),
;    that card's distance area is read again: enlarged, then with
;    only the white text kept, the number isolated on a white
;    page, and finally with a marker word ("DIST 8") so a single
;    digit is not skipped.  A zero read as the letter O on the
;    green is accepted.  If even that finds nothing the area is
;    saved as scramble_card<N>.bmp.
;  - Scramble READS ALL THROUGH THE COUNTDOWN (Ba): every 2s look
;    from the first sighting parses the cards and votes for a
;    pick, so the decision is made before zero.  At zero a quick
;    look at the USE buttons confirms the cards are still up and
;    the card most reads agree on gets its key - right at zero,
;    not on the next 2s look, and one bad frame cannot swing it.
;    Nothing decided by zero: 3 more looks, then it stands down.
;    The decision log is written once per pick, with the reads.
;  - Tray: Key Test (last keys received) - shows what each box
;    button actually sends (a dead button never appears).
;
;  CHANGES IN v5.0.7  (from the 4 Oct sim session logs/photos)
;  - Drop Ball locked spot: the second button's word changes
;    (Drop Ball / Rehit / "Go to DZ" in a water drop zone), so it
;    is now confirmed by Move Forward + Move Back in their locked
;    places and clicked whatever it says.  Locked button sizes
;    are judged against the menu's own text-height range, so
;    Drop Ball -> Rehit no longer fails the size check (it fell
;    back to two full reads every time).
;  - OB dialog: its Rehit button wobbles ~30px sideways; the
;    agreement and locked checks follow the button's width.
;  - After a locked spot fails to confirm, up to 8 reads (fast
;    menu-area reads after the first) instead of 3 - a menu that
;    re-slides in after Move Back is waited out - but three empty
;    full reads in a row end a press made with no menu up.
;  - Scramble: cards are remembered across frames (the putting-
;    green grid spoils a different card each frame); stand-alone
;    grid marks ("l", "|") are dropped; on the green a feet/inch
;    distance is read even when its marks misread as letters;
;    6 tries before standing down; the stand-down dump has every
;    line's position (ocr_last_scramble_miss.txt).
;  - Key trace: every FN / button event on a Smart Click profile
;    goes to ocr_trace.txt (Move Forward presses never reached
;    the Smart Click in the field trace - this shows why).
;
;  CHANGES IN v5.0.6
;  - LOCKED SMART CLICK SPOTS: the first verified Smart Click
;    on a PC saves every relief-menu button position (keyed to
;    the GSPro window size); later presses read only the
;    button's small area, confirm the word is there at the
;    saved size, and click - tens of ms instead of two full
;    reads (~1s on the field PC).  Re-learned automatically on
;    a window size change or when the confirm fails; tray menu
;    "Reset Smart Click spots" forces it.
;  - The learn path's confirming read covers only the menu
;    area; the FN prefetch is skipped once spots are locked;
;    the scramble watcher stands aside while FN is held; extra
;    taps of Drop Ball / Rehit made during a press are dropped
;    (they used to run after the drop and search 5s for a menu
;    that was gone).
;  - Scramble rule (Ba): fewest strokes -> GREEN always wins ->
;    shortest distance.  The lie never blocks a pick: v5.0.5
;    stood down on a card it read perfectly as CONCRETE.  Only a
;    word that may be a misread GREEN stands down.
;  - Green distances: the OCR reads the ' mark as "1" (14' 7"
;    -> "141 7"); feet/inches are now parsed with that in mind.
;
;  CHANGES IN v5.0.5
;  - Scramble FIX: the lie row is now every OCR line on the
;    shot-ordinal row, joined.  Depending on screen size the OCR
;    engine returns "ROUGH 4TH" as one line or as two; v5.0.4
;    read only the "4TH" piece, saw no lie and stood down (the
;    countdown ran out and nothing was picked).  Lie words now
;    tolerate one misread letter; a misread shot digit is
;    recovered from its suffix (ZND -> 2).  The distance must be
;    centered on the card, so the corner badge digit can never
;    stand in for it.
;  - Smart Clicks: TWO-FRAME AGREEMENT - a click happens only
;    when two consecutive reads put the button in the same
;    place.  A single frame caught while GSPro animates the menu
;    in could put Next Option's spot between Drop Ball and Move
;    Back.  The FN-press prefetch is now only the first frame.
;  - OCR never throws: a failed decode/recognition step returns
;    an empty read and the next frame is used (the "-4" errors).
;    No second recognition is ever started on top of another
;    (OCR Test and warm-up take the lock; deferred presses wait
;    instead of forcing it; the re-click check releases it
;    between its two looks).
;  - Diagnostics FIX: inside a try block AutoHotkey throws when
;    FileDelete/FileGetSize meet a file that does not exist yet,
;    so OCR Test always failed on a PC that had never written
;    ocr_last_scan.txt, and ocr_trace / ocr_last_miss / error_log
;    were never created on fresh installs.  All file housekeeping
;    now checks first.  scramble_log.txt keeps the last ~100
;    pick attempts with what was read on every card; OCR Test
;    shows what the picker would choose from that frame;
;    launch_log.txt records the version.
;
;  CHANGES IN v5.0.4
;  - Scramble: lie, GREEN and shot number now come from the
;    card's LIE ROW only (the ordinal row above USE).  Reading
;    them from any line in the column let a player NAME win -
;    "DEEP ROUGH DAN", Woods, Sandy, Rocky - so a ball on the
;    green could be scored as rough and lose the pick.  The
;    corner badge digit merged into the name could likewise
;    become the shot number.
;  - A distance candidate containing letters is rejected (a
;    mangled "143" read as "!4E" used to strip to "4").
;  - A failed card parse now retries up to 4 frames before
;    standing down: on the putting green the animated grid can
;    spoil a single capture, which used to end the pick.
;  - Smart Clicks retry over ~3.5s (was ~2s) so a menu still
;    fading in is waited out instead of the customer having to
;    press twice; the scan cache is dropped after every click;
;    a deferred press is never silently discarded.
;
;  CHANGES IN v5.0.3
;  - CRITICAL FIX: the scramble decision logger (added in
;    5.0.1) ran INSIDE the decision path and was not protected.
;    When it threw, ScrambleDecide never returned and the shot
;    keystroke was never sent - countdown finished, nothing
;    happened.  Every diagnostic writer is now self-contained
;    and can never abort a pick, a click or a scan.
;  - error_log now records what/extra/version, and a new
;    ocr_trace.txt records every Smart Click press end to end.
;  - Removed the low-resolution band upscale and the monitor
;    lookup from the window pick: fewer moving parts.
;
;  CHANGES IN v5.0.2
;  - Fixed: a keypress could freeze an in-flight scan (AHK runs
;    one thread at a time), starving the scramble pick and all
;    Smart Clicks.  Presses now queue to a timer; a lock
;    watchdog clears any stale OCR lock after 6s.
;  - Fixed: low-resolution scramble upscale exceeded the OCR
;    engine's max image size; now scans the card band only.
;
;  CHANGES IN v5.0.1
;  - Relief menu: "Options X / 3" counter added as a lattice
;    anchor - full redundancy with mulligans OFF (4-button menu).
;  - FN-hold prefetch: the menu is read the moment FN goes down,
;    so the arrow press clicks from a hot cache.
;  - A press during an in-flight scan now waits for it instead
;    of being dropped.
;  - Slot-mismatch guard: an inferred slot is never clicked if a
;    different menu word is readable there.
;  - OB dialog recognized by its title ("You have hit OB!") -
;    works with or without the Mulligan button.
;
;  CHANGES IN v5.0  (the OCR release)
;  - SMART CLICKS: secondary functions can now use the OCR
;    engine built into Windows 10/11 to find and click GSPro
;    menu buttons by reading the screen - no taught positions,
;    no setup, resolution-independent.  Available actions:
;    Move Forward, Move Back, Next Option, Drop Ball / Rehit,
;    OB Rehit.  (OCR stack proven in ProTee AutoStart.)
;  - BUILT-IN PRESET: a "Basic Secondary" profile ships with
;    the app, matching the yellow print on the physical box.
;    Select it from the dropdown and everything just works,
;    zero programming.  Delete its file to restore defaults.
;  - SELECT SHOT 1-4: GSPro's scramble shot-select keys are
;    now assignable as secondary functions.
;  - AUTO-PICK SCRAMBLE: optional watcher reads the scramble
;    shot-select cards and, after a configurable delay
;    (5/10/15/20s), presses the key for the best ball:
;    the fewest-strokes balls are considered first (a 2nd
;    shot ball beats a closer 3rd-shot ball after a penalty),
;    then anything on the GREEN wins, then lowest distance.
;    Global setting (applies to all profiles),
;    watching whenever the app is running.
;  - Builder panel now prints each button's secondary function
;    in yellow next to the button, exactly like the physical
;    box print, and updates live as you remap.
;  - New per-button config dialog: GSPro Hotkey / Smart Click
;    (OCR) / Taught Screen Click / None in one window.
;  - Windows OCR library inlined at the end of this file.
;
;  CHANGES IN v4.1
;  - Builder redesigned to mirror the physical control box.
;  - Mutex-based reopen detection; stale trigger file cleanup.
;  - Builder syncs on profile switch.  Startup-folder docs.
;
;  STORAGE
;    All data lives in:
;      %UserProfile%\Documents\BA Custom Products\Remapper\
;    settings.ini       app-wide preferences (small)
;    profiles\<name>.ini  one file per profile (like JoyToKey)
;
;  REAL-APP BEHAVIOR
;    Double-click .exe        -> shows GUI (running or not)
;    Tray icon click          -> shows GUI
;    Minimize to Tray         -> hides window, mapping continues
;    Exit                     -> full quit, mapping stops
;    Windows boot (auto)      -> loads Boot Profile, mapping ON,
;                                window hidden to tray
;
;  TWO KINDS OF "CURRENT PROFILE"
;    Active Profile           the one you're using right now
;    Boot Profile             the one auto-loaded at Windows boot
;    [BOOT] in the dropdown marks the Boot Profile.
;
;  EVERYTHING AUTO-SAVES
;    Configure a button       -> profile saved instantly
;    Toggle a checkbox        -> settings saved instantly
;    Switch profile           -> old saved before new loaded
;
;  AUTO-START
;    Uses a shortcut in the Windows Startup folder
;    (shell:startup) - visible, reliable, easy to remove.
;    Reset Smart Click Spots re-learns OCR positions only.
;    Factory Reset separately removes profiles/settings/startup.
; ============================================================

; ============================================================
;  CONSTANTS / PATHS
; ============================================================
AppVersion := "5.4.3"
MainWinTitle    := "BA Custom Control Box Remapper"
BuilderWinTitle := "BA Custom Control Box - Button Builder"
HelpWinTitle    := "BA Custom Control Box - Help"
WM_SHOWAPP      := 0x8001
RegistryRunKey  := "HKCU\Software\Microsoft\Windows\CurrentVersion\Run"
RegistryRunName := "BARemapper"

; Storage location - visible Documents folder, easy to find
DocsRoot     := A_MyDocuments
ConfigDir    := DocsRoot . "\BA Custom Products\Remapper"
ProfilesDir  := ConfigDir . "\profiles"
ConfigFile   := ConfigDir . "\settings.ini"
TriggerFile  := A_Temp . "\baremapper_show.tmp"

; Legacy locations (for one-time migration on first v4.0 launch)
LegacyScriptIni  := A_ScriptDir . "\ba_remapper.ini"
LegacyAppDataIni := A_AppData . "\BA Custom Products\Remapper\settings.ini"

; ============================================================
;  BUTTON CONSTANTS (fixed for the 12-button BA control box)
;  These never change - they describe the physical hardware.
; ============================================================
AllBtnIds := ["heatmap","putt","flyover","clubup","clubdown","resetaim"
            ,"teeleft","teeright","shotcam","left","right","up","down"]

BtnPrimary := {}
BtnPrimary["heatmap"]   := "y"
BtnPrimary["putt"]      := "u"
BtnPrimary["flyover"]   := "o"
BtnPrimary["clubup"]    := "i"
BtnPrimary["clubdown"]  := "k"
BtnPrimary["resetaim"]  := "a"
BtnPrimary["teeleft"]   := "c"
BtnPrimary["teeright"]  := "v"
BtnPrimary["shotcam"]   := "j"
BtnPrimary["left"]      := "{Left}"
BtnPrimary["right"]     := "{Right}"
BtnPrimary["up"]        := "{Up}"
BtnPrimary["down"]      := "{Down}"
BtnPrimary["mulligan"]  := "^m"

KeyToBtnId := {}
KeyToBtnId["y"]     := "heatmap"
KeyToBtnId["u"]     := "putt"
KeyToBtnId["o"]     := "flyover"
KeyToBtnId["i"]     := "clubup"
KeyToBtnId["k"]     := "clubdown"
KeyToBtnId["a"]     := "resetaim"
KeyToBtnId["c"]     := "teeleft"
KeyToBtnId["v"]     := "teeright"
KeyToBtnId["j"]     := "shotcam"
KeyToBtnId["Left"]  := "left"
KeyToBtnId["Right"] := "right"
KeyToBtnId["Up"]    := "up"
KeyToBtnId["Down"]  := "down"

BtnNames := {heatmap: "Heat Map", putt: "Putt", flyover: "Flyover", clubup: "Club Up"
    , clubdown: "Club Down", resetaim: "Reset Aim", teeleft: "Tee Left", teeright: "Tee Right"
    , shotcam: "Shot Cam", left: "Aim Left", right: "Aim Right", up: "Aim Up", down: "Aim Down"}
; Box order for the cheat sheet and the layout check
BtnOrder := ["clubup","clubdown","heatmap","putt","flyover","teeleft","teeright","shotcam"
    ,"up","down","left","right","resetaim"]

; ============================================================
;  GSPRO ACTIONS LIST  (for the Builder dropdown)
; ============================================================
GSProActions := "None|"
    . "A - Aim Reset|B - Camera Clip / Clear View|C - Tee Left|D - Vertical Dots|"
    . "F - FPS Toggle|G - Green Grid|H - Hide UI|I - Club Up|"
    . "J - Shot Cam|K - Club Down|L - Lighting|N - Switch Hand|"
    . "O - Flyover|P - Pin Indicator|Q - Minimap Zoom Out|"
    . "R - Rangefinder|S - Map Expand|T - Scorecard|"
    . "U - Putt Toggle|V - Tee Right|W - Minimap Zoom In|"
    . "Y - Heat Map|Z - 3D Grass Toggle|"
    . "1 - Select Shot 1|2 - Select Shot 2|3 - Select Shot 3|4 - Select Shot 4|"
    . "5 - Camera Go To Ball|6 - Camera Fly To Ball|"
    . "8 - Go To Ball (practice)|9 - Previous Hole (practice)|0 - Next Hole (practice)|"
    . "F1 - Clear Tracer|F3 - Aimpoint|F5 - Free Look|"
    . "F8 - Console (short)|F9 - Console (tall)|F11 - Fullscreen|"
    . "Tab - Shortcuts / Keyboard|Ctrl+M - Mulligan|Shift+C - Club Throw|Space - Fast Forward|"
    . "Esc - Show UI|- (Minus) - Sound Off|= (Equals / Plus) - Sound On|"
    . "E - Rotate Map (relief list)|"
    . "Up Arrow|Down Arrow|Left Arrow|Right Arrow|"
    . "Enter|Backspace|"
    . "M|X|"
    . "F2|F4|F6|F7|F10|F12|"
    . "Home|End|Page Up|Page Down|Insert|Delete"
GSProCustomEntry := "Custom key or combo..."

GSProKeyMap := {}
GSProKeyMap["None"] := ""
GSProKeyMap["A - Aim Reset"]         := "a"
GSProKeyMap["B - Camera Clip / Clear View"] := "b"
GSProKeyMap["C - Tee Left"]          := "c"
GSProKeyMap["D - Vertical Dots"]     := "d"
GSProKeyMap["F - FPS Toggle"]        := "f"
GSProKeyMap["G - Green Grid"]        := "g"
GSProKeyMap["H - Hide UI"]           := "h"
GSProKeyMap["I - Club Up"]           := "i"
GSProKeyMap["J - Shot Cam"]          := "j"
GSProKeyMap["K - Club Down"]         := "k"
GSProKeyMap["L - Lighting"]          := "l"
GSProKeyMap["N - Switch Hand"]       := "n"
GSProKeyMap["O - Flyover"]           := "o"
GSProKeyMap["P - Pin Indicator"]     := "p"
GSProKeyMap["Q - Minimap Zoom Out"]  := "q"
GSProKeyMap["R - Rangefinder"]       := "r"
GSProKeyMap["S - Map Expand"]        := "s"
GSProKeyMap["T - Scorecard"]         := "t"
GSProKeyMap["U - Putt Toggle"]       := "u"
GSProKeyMap["V - Tee Right"]         := "v"
GSProKeyMap["W - Minimap Zoom In"]   := "w"
GSProKeyMap["Y - Heat Map"]          := "y"
GSProKeyMap["Z - 3D Grass Toggle"]   := "z"
GSProKeyMap["1 - Select Shot 1"]     := "1"
GSProKeyMap["2 - Select Shot 2"]     := "2"
GSProKeyMap["3 - Select Shot 3"]     := "3"
GSProKeyMap["4 - Select Shot 4"]     := "4"
GSProKeyMap["5 - Camera Go To Ball"] := "5"
GSProKeyMap["6 - Camera Fly To Ball"] := "6"
GSProKeyMap["8 - Go To Ball (practice)"] := "8"
GSProKeyMap["9 - Previous Hole (practice)"] := "9"
GSProKeyMap["0 - Next Hole (practice)"] := "0"
GSProKeyMap["F8 - Console (short)"]  := "{F8}"
GSProKeyMap["F9 - Console (tall)"]   := "{F9}"
GSProKeyMap["F11 - Fullscreen"]      := "{F11}"
GSProKeyMap["F1 - Clear Tracer"]     := "{F1}"
GSProKeyMap["F3 - Aimpoint"]         := "{F3}"
GSProKeyMap["F5 - Free Look"]        := "{F5}"
GSProKeyMap["Tab - Shortcuts / Keyboard"] := "{Tab}"
GSProKeyMap["Ctrl+M - Mulligan"]     := "^m"
GSProKeyMap["Shift+C - Club Throw"]  := "+c"     ; GSPro, Nov 2026 (Bruce)
GSProKeyMap["Space - Fast Forward"]  := "{Space}"
GSProKeyMap["Up Arrow"]              := "{Up}"
GSProKeyMap["Down Arrow"]            := "{Down}"
GSProKeyMap["Left Arrow"]            := "{Left}"
GSProKeyMap["Right Arrow"]           := "{Right}"
GSProKeyMap["Enter"]                 := "{Enter}"
GSProKeyMap["Esc - Show UI"]         := "{Escape}"
GSProKeyMap["Backspace"]             := "{Backspace}"
GSProKeyMap["E - Rotate Map (relief list)"] := "e"
GSProKeyMap["M"]                     := "m"
GSProKeyMap["X"]                     := "x"
GSProKeyMap["- (Minus) - Sound Off"] := "-"
GSProKeyMap["= (Equals / Plus) - Sound On"] := "="
for i, fk in ["F2","F4","F6","F7","F10","F12"]
    GSProKeyMap[fk] := "{" . fk . "}"
GSProKeyMap["Home"]                  := "{Home}"
GSProKeyMap["End"]                   := "{End}"
GSProKeyMap["Page Up"]               := "{PgUp}"
GSProKeyMap["Page Down"]             := "{PgDn}"
GSProKeyMap["Insert"]                := "{Insert}"
GSProKeyMap["Delete"]                := "{Delete}"

GSProNameMap := {}
for name, key in GSProKeyMap {
    if (key != "")
        GSProNameMap[key] := name
}

; ============================================================
;  SMART CLICK (OCR) ACTIONS
;
;  These read the live GSPro screen with the Windows built-in
;  OCR engine (library inlined at the bottom of this file),
;  find the named menu button, and click it.  No taught
;  coordinates, works at any resolution.
;
;  Needles are tried in order; the first needle with a match
;  wins.  Among multiple matches of a needle, the BOTTOM-MOST
;  is clicked (menu titles repeat the button words above the
;  actual buttons - e.g. the popup titled "Rehit" contains a
;  Rehit button below it).
;
;  Stateless by design: press FN+button -> find text -> click.
;  If the target is grayed out, the click lands harmlessly and
;  the player cycles with Next Option and presses again.  The
;  software never guesses what page the menu is on.
; ============================================================
OcrActionIds   := ["MoveForward","MoveBack","NextOption","DropRehit","Rehit"
    ,"ReliefChoice1","ReliefChoice2","ReliefChoice3","ReliefLateral","ReliefFlagLine","ReliefMulligan"
    ,"ReliefRotateLeft","ReliefRotateRight","ReliefZoomIn","ReliefZoomOut","ReliefRecenter"]
OcrActionName  := {}
OcrActionName["MoveForward"] := "Move Forward"
OcrActionName["MoveBack"]    := "Move Back"
OcrActionName["NextOption"]  := "Next Option"
OcrActionName["DropRehit"]   := "Drop Ball / Rehit"
OcrActionName["Rehit"]       := "OB Rehit"
; v5.2.0: GSPro 4 relief list only (the older menu has no match)
OcrActionName["ReliefChoice1"]     := "Relief list: Choice 1 + Enter"
OcrActionName["ReliefChoice2"]     := "Relief list: Choice 2 + Enter"
OcrActionName["ReliefChoice3"]     := "Relief list: Choice 3 + Enter"
OcrActionName["ReliefLateral"]     := "Relief list: Lateral Drop + Enter"
OcrActionName["ReliefFlagLine"]    := "Relief list: Flag Line + Enter"
OcrActionName["ReliefMulligan"]    := "Relief list: Mulligan + Enter (OB)"
OcrActionName["ReliefRotateLeft"]  := "Relief map: Rotate Left (Q)"
OcrActionName["ReliefRotateRight"] := "Relief map: Rotate Right (E)"
OcrActionName["ReliefZoomIn"]      := "Relief map: Zoom In"
OcrActionName["ReliefZoomOut"]     := "Relief map: Zoom Out"
OcrActionName["ReliefRecenter"]    := "Relief map: Recenter"

OcrActionNeedles := {}
OcrActionNeedles["MoveForward"] := ["move forward"]
OcrActionNeedles["MoveBack"]    := ["move back"]
OcrActionNeedles["NextOption"]  := ["next option"]
OcrActionNeedles["DropRehit"]   := ["drop ball", "rehit"]
OcrActionNeedles["Rehit"]       := ["rehit"]

; Dropdown list string + reverse lookup (display name -> id)
OcrActionList := ""
OcrActionByName := {}
for i, aid in OcrActionIds {
    if (i > 1)
        OcrActionList .= "|"
    OcrActionList .= OcrActionName[aid]
    OcrActionByName[OcrActionName[aid]] := aid
}

; GSPro window anchor for all OCR scans (per OCR handoff:
; scan the game window, exclude the "GSPro Configuration" app)
GSProWinNeedle  := "gspro"
GSProWinExclude := "configuration"

FnChoiceMap := {}
FnChoiceMap["Reset Aim (A)"]   := "resetaim"
FnChoiceMap["Heat Map (Y)"]    := "heatmap"
FnChoiceMap["Putt (U)"]        := "putt"
FnChoiceMap["Flyover (O)"]     := "flyover"
FnChoiceMap["Club Up (I)"]     := "clubup"
FnChoiceMap["Club Down (K)"]   := "clubdown"
FnChoiceMap["Tee Left (C)"]    := "teeleft"
FnChoiceMap["Tee Right (V)"]   := "teeright"
FnChoiceMap["Shot Cam (J)"]    := "shotcam"

; ============================================================
;  GLOBAL STATE
; ============================================================
RemapActive := false
SwapIK      := false

ActiveProfile  := "Basic Secondary"   ; v5.3.0: a new install starts on the box print
StartupProfile := "Basic Secondary"
ProfileList    := []

; Per-profile data loaded into these
FnButtonId  := "resetaim"
FnSendKey   := "a"
SecType     := {}
SecValue    := {}
SecX        := {}
SecY        := {}

; FN-detection state
FnIsDown        := false
FnUsedAsModifier := false
FnLastDownTime  := 0
SETTLE_MS       := 150

; Dialog/config dialog temp state
ConfiguringBtnId         := ""
ConfiguringDisplayName   := ""
ConfiguringProfile       := ""
MainHwnd                 := 0
BuilderHwnd              := 0
CfgHwnd                  := 0
ScrollViews              := {}
ScrollUpdating           := false

; ---- OCR / Smart Click state ----
; ClickDelayMs is the OCR library's hover-before-click pacing.
; The library default (1000ms) is tuned for unattended startup
; automation; at the tee a long hover feels broken, so 300ms.
ClickDelayMs := 300
OcrBusy      := false        ; guards against overlapping OCR actions
OcrBusySince := 0            ; when the lock was taken (watchdog)
PendingOcrAction := ""       ; press deferred while a scan is in flight
PendingOcrSince  := 0
LastActionId := ""           ; repeat fast path: last smart-click action
LastClickX   := 0            ; ... and where it clicked
LastClickY   := 0
LastFireTick := 0            ; when the last smart click fired
LastScanObj  := ""           ; scan cache (reused across quick presses)
LastScanTick := 0
VerifyActionId := ""         ; background fade-proof verify state
VerifyY      := 0
VerifyBandPx := 90           ; vertical tolerance for verify match
LastLatticeNote := ""        ; diagnostics for miss dumps
LastResolveBand := 90
LastRef := {}                ; geometry of the last resolved target
ScrambleMemo := {}           ; what earlier frames read on each card
SpotWin := ""                ; GSPro client rect the locked spots belong to
Spots := {}                  ; locked Smart Click spots (see LOCKED SPOTS)
ReliefLast := ""             ; last read of the GSPro 4 relief panel (see GSPRO 4 RELIEF SCREEN)
ProfPrimary := {}            ; custom tap (white) keys of the active profile (v5.2.0)
ProfScreen  := {}            ; the profile's own screen layouts (v5.4.1): {relief|scramble|scout: {btnId: job}}
ProfLabel   := {}            ; the profile's own labels (v5.4.1): {"play_teeleft": "GRID", "scout_heatmap": ...}
BuilderScreen := "play"      ; the screen the Builder shows: play (tap and FN) or a screen id (v5.4.1)
ScreenMenuBtn := ""          ; the button a screen-job menu is open for
ScreenMenuMap := {}          ; menu item text -> job
ProfileLoadNotes := []       ; saved entries LoadProfile turned off (layout check)
ShowFnCheat := true          ; FN cheat sheet in GSPro (settings.ini [App] FnCheatSheet)
CheatSizePct := 35           ; its width, % of the GSPro screen (settings.ini [App] FnCheatSize, 20-80)
CheatPosX := 0               ; its spot: 0 = left ... 1000 = right of the free space (FnCheatX)
CheatPosY := 1000            ; 0 = top ... 1000 = bottom (FnCheatY); default bottom left
CheatAdjusting := false      ; Size and place mode (main window button) is open
CheatAdjHwnd := 0
CheatShownKey := ""          ; relief state the sheet on screen was drawn for
CheatPendingKey := ""
MulliganPressTick := 0
MulliganWaitUp := 0          ; a held Ctrl+M has had its press (the tick): nothing more until its M comes up
MulliganHow := ""            ; how the Mulligan button last found the relief list: "watch" (the screen watch had it) or "read" (its own read)
CheatAdjOrig := ""
CheatDrag := ""
CheatVisible := false
CheatExcluded := true
CheatShownFor := 0
CheatHwnd := 0
CheatAuto := false           ; the sheet on screen came up by itself on the relief list (v5.3.0)
CheatWinAdjust := -1         ; the sheet's window: -1 none, 0 over GSPro, 1 Size and Place
CheatShownText := ""         ; what the sheet on screen says (title | chip | print), for the trace and tests
CheatTickLast := 0           ; when the sheet's own timer last ran (the screen watch restarts it if it stopped)
ReliefAutoSheet := true      ; v5.3.0: show the sheet by itself on GSPro 4's relief list (settings.ini [App] ReliefSheet)
ReliefNoFn := true           ; ... and its relief buttons work there without FN (settings.ini [App] ReliefNoFn)
ReliefWatchUp := false       ; relief watch: the list is on screen (panel colours seen + one OCR read)
ReliefWatchHits := 0         ; looks in a row that saw the panel
ReliefWatchMiss := 0         ; looks in a row that did not
ReliefWatchRetry := 0        ; an OCR read found no list: next read not before this tick
ScreenWatchOn := true        ; the screen watch timer runs (tests switch it off)
WatchGameHwnd := 0           ; the GSPro game window while another program is in front ...
WatchGameSeek := 0           ; ... looked up again not before this tick
WatchSeenHwnd := 0           ; the game window the screen watch saw uncovered ...
WatchSeenTick := 0           ; ... and when (GsproShown)
ScreenWatchFast := 0         ; quick looks left after a press (see ScreenWatchHurry)
ScrambleAutoStamp := ""      ; Auto-Pick's cards with their Select words remembered {id, uses}
ReliefWatchSeen := ""        ; the look a read found no list in {look, changed}
ReliefWatchHold := 0         ; no read before this tick, changed picture or not
ReliefWatchConfirm := 0      ; the list is up without a read to check it by: next read not before this tick
ScrambleBoxPause := 0        ; a card was just taken or the cards were not there at a press: no read before this tick
ScoutUp := false             ; GSPro's SCOUT bar is on screen (see GSPRO'S SCOUT BAR)
ScoutLast := ""              ; its read: {found, boxes: [{x, y, w, h, text, mask}], hits, at, readAt}
ScoutMiss := 0               ; looks in a row without its words
ScoutSeen := ""              ; the bar's place as it looked at a read that found no SCOUT bar
ScoutWait := 0               ; ... and how long that same look is left alone (ms)
ScoutNext := 0               ; ... until this tick
ScoutAsk := 0                ; Shot Cam was pressed: the bar's place is read until this tick, whatever it looks like
ScoutHold := 0               ; no read of the bar's place before this tick
ScoutTicks := 0              ; looks counted (the bar's place is looked at on every third one while it is not up)
ScoutLastJob := ""           ; the last SCOUT job a box press ran ("putt:w"), for support and tests
ScoutFails := {n: 0, at: 0}  ; reads of a changing dark look that found no bar, in a row (see WatchHold)
ReliefWatchFails := {n: 0, at: 0}   ; reads in a row that found nothing (WatchHold)
ScrambleBoxSeen := ""        ; the same for the cards
ScrambleBoxHold := 0
ScrambleBoxFails := {n: 0, at: 0}
ScrambleBoxPrev := ""        ; the card strip at the last look (does it stand still?)
ScrambleBoxWeakNext := 0     ; no small read (cards without a known sign) before this tick
ScrambleBoxWeakTries := 0    ; small reads that found no cards
ScrambleFullFor := 0         ; Auto-Pick, small pictures: the cards (armed tick) whose full count is known ...
ScrambleFullN := 0           ; ... that count (ScrambleRecoverCards)
ScrambleSmallRetry := 0      ; ... and no enlarged read before this tick (a stray button word)
ScrambleBoxBest := ""        ; Auto-Pick on: the fullest read of the cards on screen {id, uses, lines}
ScrambleBoxDeepId := ""      ; ... and the cards the box has read enlarged itself (small pictures)
ScrambleAutoGoneId := ""     ; Auto-Pick's cards the watch saw go (picked by mouse): sheet and frame go at once
ScrambleAutoMiss := 0
BoxKeyUps := {}              ; how often each box button has come up: a press is over when this count has moved on since it began
ScreenJobHeld := {}          ; buttons pressed for a screen job {btn: {ups: that count at the press, at: last sign of it}} (one press per push)
ScoutHeld := {}              ; SCOUT buttons whose key is down in GSPro now {btn: {key, at, ups, ...}} (see ScoutHoldStart)
ScoutPressAt := 0            ; the last box press on the SCOUT bar, or the last held button let go
ScoutWheelBack := ""         ; where the pointer was before a SCOUT zoom put it on GSPro's picture {x, y, tx, ty, at}
ReliefWatchWait := 0         ; back-off after a look the OCR read did not confirm
ReliefWatchUpRun := 0        ; looks in a row with GSPro 4's own panel colours in the corner (v5.4.1)
ReliefWatchUpTried := false  ; that run of looks has had its read (v5.4.1)
ScrambleBoxWait := 0
ScrambleBoxTick := false     ; the scramble look runs every other watch tick
ScrambleLearned := {}        ; what this PC's GSPro draws at the cards' buttons, per card count (settings.ini [Scramble])
ScrambleLearnedId := ""
ScrambleLastLines := ""      ; Auto-Pick's last read of the cards (for the name spots)
ScrambleBoxCards := ""        ; v5.3.0 Auto-Pick off: the scramble cards the screen watch read
ScrambleBoxPick := 0         ; card picked on the box (1-4) ...
ScrambleBoxFor := ""         ; ... for these cards (ScrambleBoxCardsNow().id)
ScrambleBoxHits := 0
ScrambleBoxMiss := 0
ScrambleBoxRetry := 0
ScrambleBoxPending := 0      ; AIM right waiting for Auto-Pick's read in flight
ScrambleBoxBoost := ""       ; vote key the box choice was added to
ScrambleBoxOkTick := 0       ; last small read that proved the cards are up ...
ScrambleBoxOkId := ""        ; ... and for which cards
GdipToken := 0               ; GDI+ (built into Windows) for the sheet's picture
BoxPicPath := ConfigDir . "\box-v25.jpg"
ScreenPicDir := ConfigDir    ; v5.4.1: the Screen Guide's pictures (screen-*.jpg)
ScrGuideHwnd := 0
ScrGuideScreen := "scout"
BoxPicBmp := 0
BuilderTestMode := false
TestFnDown := false
TestFnUsed := false
ReliefLastAct := ""          ; ... last box action sent to it, and when
ReliefLastActTick := 0
ReliefExpectSel := 0         ; choice Next Option just highlighted (GSPro redraws a frame later)
ReliefExpectTick := 0
OcrWarmedUp  := false

; ---- Auto-Pick Scramble state (settings loaded from ini) ----
ScrambleAutoPick  := false   ; global toggle (all profiles)
ScrambleDelaySec  := 15      ; 5 / 10 / 15 / 20
ScrambleArmedTick := 0       ; tick when USE screen first seen (0 = not armed)
ScrambleCoolDown  := false   ; true after firing until screen disappears
ScrambleBusy      := false   ; re-entrancy guard for the watcher timer
ScrambleDumped    := false   ; one-shot diagnostic dump guard
ScrambleTries     := 0       ; reads after zero with no pick decided
ScrambleVotes     := {}      ; pick each countdown read decided ("cards-winner" -> count)
ScrambleReadsN    := {}      ; countdown reads per number of cards seen
ScrambleVoteLast  := ""      ; most recent read's pick (breaks a tie)
ScrambleLastRead  := ""      ; last read's cards, for the decision log
ScrambleLastUses  := ""      ; last read's USE buttons (quick confirm at zero)
ScrambleLastHwnd  := 0       ; GSPro window the cards were read in
ScrambleFbTick    := 0       ; throttle for full-screen fallback scans
ScrambleMissTicks := 0       ; consecutive scans without the cards
ScrambleCountdown := true    ; show on-screen countdown before auto-pick
CdVisible         := false   ; countdown overlay currently shown
CdWinW            := 240     ; measured overlay size (set at creation)
CdWinH            := 46
CdHwndVar         := 0       ; countdown overlay window handle
ScramblePreviewRead := ""   ; latest valid geometry/details, visual feedback only
ScramblePreviewWindows := []
ScramblePreviewOwner := 0
ScramblePreviewExcluded := false
ScrambleFrameVisible := false

; ============================================================
;  STARTUP-LAUNCH DETECTION
;  /startup = the Windows Startup shortcut opened us.
;  /show    = always show the window (installer's Launch box).
;  No argument: explorer.exe as the parent means a person opened
;  it (desktop, Start menu, taskbar); any other parent is a
;  program such as BayLauncher.  Mapping turns ON in every case
;  (v5.1.4); only Windows startup and programs stay in the tray.
; ============================================================
LaunchParent := LaunchParentName()
LaunchHow := LaunchMode(A_Args, LaunchParent)
isStartupLaunch := (LaunchHow = "startup")
launchHidden := (LaunchHow = "startup" || LaunchHow = "program")

; ============================================================
;  FILESYSTEM SETUP - happens before anything else reads/writes
; ============================================================
InitConfigPaths()
BoxPicInstall()
ScreenPicsInstall()

; Unconditional launch log - answers "did Windows even run us
; at boot" from a file instead of a guess.  Newest entries at
; the bottom; trimmed when it grows past ~20KB.
llFile := ConfigDir . "\launch_log.txt"
if (SafeFileSize(llFile) > 20000)
    SafeFileDelete(llFile)
llMode := isStartupLaunch ? "WINDOWS-STARTUP" : (LaunchHow = "program" ? "opened-by-program" : (LaunchHow = "show" ? "show" : "manual"))
llFrom := (LaunchParent != "") ? LaunchParent : "unknown"
llLine := A_YYYY . "-" . A_MM . "-" . A_DD . " " . A_Hour . ":" . A_Min . ":" . A_Sec
llLine .= "  v" . AppVersion . "  " . llMode . "  " . A_ScriptFullPath . "  from " . llFrom . "`n"
; v5.4.2, for support: every screen with its size and Windows scale
llLine .= "    screens: " . ScreensNote() . "; pixels: " . (DpiPerMonitor ? "each screen's own" : "the main screen's scale") . "`n"
FileAppend, %llLine%, %llFile%

; Strip our own Mark-of-the-Web.  Downloaded files carry a
; hidden internet tag; Windows screening lets an INTERACTIVE
; launch through (the user clicks Run anyway) but silently
; blocks the same file at LOGON via the Startup shortcut -
; "blocked a file that may be unsafe" with nobody to ask.
; Deleting the tag is exactly what the Properties > Unblock
; checkbox does, so the first manual run permanently clears
; the boot path.  (Locally-compiled exes never carry the tag,
; which is why ProTee AutoStart never hit this.)
if (A_IsCompiled) {
    zid := A_ScriptFullPath . ":Zone.Identifier"
    FileDelete, %zid%
}

MigrateLegacyFiles()

InitConfigPaths() {
    global ConfigDir, ProfilesDir
    IfNotExist, %ConfigDir%
        FileCreateDir, %ConfigDir%
    IfNotExist, %ProfilesDir%
        FileCreateDir, %ProfilesDir%
}

; If the user is upgrading from v3.1.x, parse the old one-big-INI
; format and split into the new per-profile files.  Touches only
; the new Documents location - leaves old files alone (user can
; delete them via Cleanup later).
MigrateLegacyFiles() {
    global ConfigFile, ProfilesDir, LegacyScriptIni, LegacyAppDataIni, AllBtnIds
    ; If new settings already exist, nothing to do
    if (FileExist(ConfigFile))
        return

    ; Find a legacy source file
    sourceFile := ""
    if (FileExist(LegacyScriptIni))
        sourceFile := LegacyScriptIni
    else if (FileExist(LegacyAppDataIni))
        sourceFile := LegacyAppDataIni
    if (sourceFile = "")
        return  ; first-time user, nothing to migrate

    ; Read app-level keys
    IniRead, profList,   %sourceFile%, App, Profiles,      Default
    IniRead, activeProf, %sourceFile%, App, ActiveProfile, Default
    IniRead, swapVal,    %sourceFile%, App, SwapIK,        0
    IniRead, wx,         %sourceFile%, App, WinX,          CENTER
    IniRead, wy,         %sourceFile%, App, WinY,          CENTER

    ; Write new settings.ini
    IniWrite, %activeProf%, %ConfigFile%, App, ActiveProfile
    IniWrite, %activeProf%, %ConfigFile%, App, StartupProfile
    IniWrite, %swapVal%,    %ConfigFile%, App, SwapIK
    IniWrite, %wx%,         %ConfigFile%, App, WinX
    IniWrite, %wy%,         %ConfigFile%, App, WinY

    ; Parse profile names then migrate each profile section
    legacyProfiles := []
    Loop, Parse, profList, |
    {
        if (A_LoopField != "")
            legacyProfiles.Push(A_LoopField)
    }
    for i, pname in legacyProfiles
    {
        oldSection := "Profile_" . pname
        newProfFile := ProfilesDir . "\" . pname . ".ini"
        IniRead, fnBtn, %sourceFile%, %oldSection%, FnButtonId, resetaim
        IniWrite, %fnBtn%, %newProfFile%, Profile, FnButtonId
        for j, bid in AllBtnIds
        {
            IniRead, st, %sourceFile%, %oldSection%, %bid%_Type,  none
            IniRead, sv, %sourceFile%, %oldSection%, %bid%_Value,
            IniRead, sx, %sourceFile%, %oldSection%, %bid%_X,     0
            IniRead, sy, %sourceFile%, %oldSection%, %bid%_Y,     0
            IniWrite, %st%, %newProfFile%, Profile, %bid%_Type
            IniWrite, %sv%, %newProfFile%, Profile, %bid%_Value
            IniWrite, %sx%, %newProfFile%, Profile, %bid%_X
            IniWrite, %sy%, %newProfFile%, Profile, %bid%_Y
        }
    }
    TrayTip, BA Remapper, Profiles migrated to Documents folder, 4, 1
}

; ============================================================
;  SECOND-INSTANCE HANDLER  (mutex-based, v4.1)
;
;  A named Windows mutex tells us with 100% certainty whether
;  another BARemapper instance is already running - no window
;  title matching involved, works compiled or uncompiled.
;
;  When the .exe is opened again while already running:
;    1. CreateMutex reports ERROR_ALREADY_EXISTS (183)
;    2. This (second) instance drops a trigger file AND tries
;       PostMessage for an instant response
;    3. Second instance exits
;    4. Running instance picks up either signal:
;       "show" (opened by hand)    -> shows GUI
;       "on"   (program / startup) -> mapping ON, stays hidden
;       (trigger file is polled every 500ms as the fallback)
; ============================================================
MutexHandle := DllCall("CreateMutex", "Ptr", 0, "Int", 0, "Str", "BARemapper_BACustomProducts_SingleInstance", "Ptr")
if (DllCall("GetLastError") = 183) {   ; ERROR_ALREADY_EXISTS
    signal := launchHidden ? "on" : "show"
    signalW := launchHidden ? 1 : 0
    FileAppend, %signal%, %TriggerFile%
    DetectHiddenWindows, On
    SetTitleMatchMode, 2
    existingHwnd := WinExist(MainWinTitle)
    if (existingHwnd)
        PostMessage, %WM_SHOWAPP%, %signalW%, 0, , ahk_id %existingHwnd%
    DetectHiddenWindows, Off
    Sleep, 100
    ExitApp
}
; We are the first (only) instance.  Clear any stale trigger
; file left over from a crash so the window doesn't pop open
; unexpectedly (especially during a hidden boot launch).
FileDelete, %TriggerFile%

; Register message handler for future second-instance signals
OnMessage(WM_SHOWAPP, "ShowMainFromMessage")
; Only the settings windows use these messages. The game, OCR
; coordinates and keyboard mapping are unaffected.
OnMessage(0x114, "SettingsScroll")
OnMessage(0x115, "SettingsScroll")
OnMessage(0x20A, "SettingsWheel")
OnMessage(0x201, "CheatAdjMouseDown")   ; drag the FN cheat sheet in Size and Place

ShowMainFromMessage(wParam, lParam, msg, hwnd) {
    if (wParam = 1) {   ; reopened by a program: mapping ON, no window
        TurnMappingOn()
        return
    }
    Gui, Main:Show
    KeepWindowOnScreen(hwnd)
    WinActivate, BA Custom Control Box Remapper
}

; ============================================================
;  EXIT  (no OnExit handler - auto-save during operation
;  means we don't need to save on exit, which keeps the exit
;  path completely uninterruptible)
; ============================================================

; ============================================================
;  HELPER FUNCTIONS
; ============================================================
StripBraces(s) {
    s := Trim(s)
    if (SubStr(s, 1, 1) = "{" && SubStr(s, 0) = "}")
        return SubStr(s, 2, StrLen(s) - 2)
    return s
}

ApplyIKSwap(pk) {
    global SwapIK
    if (!SwapIK)
        return pk
    if (pk = "i")
        return "k"
    if (pk = "k")
        return "i"
    return pk
}

; ============================================================
;  CUSTOM LAYOUTS  (v5.2.0)
;
;  Every key a profile can send is stored in Send form and checked
;  by KeyValid before it is loaded, imported or saved: up to three
;  of Ctrl ^ / Alt ! / Shift +, then ONE key - a printable character
;  or a {Name} from the list below.  No Win key, no {Click}, no
;  {Raw}/{Text}, no strings: a profile file - typed by hand or
;  imported from someone else - can only ever press a key.
; ============================================================
KeyNameAllowed(name) {
    static names := "|Enter|Escape|Esc|Tab|Space|Backspace|BS|Delete|Del|Insert|Ins|Home|End|PgUp|PgDn|Up|Down|Left|Right|AppsKey|NumpadEnter|NumpadAdd|NumpadSub|NumpadMult|NumpadDiv|NumpadDot|"
    if (RegExMatch(name, "i)^F([1-9]|1[0-9]|2[0-4])$") || RegExMatch(name, "i)^Numpad[0-9]$"))
        return true
    return InStr(names, "|" . name . "|") > 0
}

KeyValid(k) {
    if (!RegExMatch(k, "^([\^!+]{0,3})(.+)$", m))
        return false
    key := m2
    if (StrLen(key) = 1)
        return RegExMatch(key, "^[\x21-\x7E]$") && !InStr("{}^!+#", key)
    if (RegExMatch(key, "^\{([A-Za-z0-9]+)\}$", n))
        return KeyNameAllowed(n1)
    return false
}

; Key Sequence value: "<pause ms>:<key>|<key>..." - 1 to 4 keys.
SeqParse(v) {
    if (!RegExMatch(v, "^(\d{2,4}):(.+)$", m))
        return ""
    pause := m1 + 0
    if (pause < 50 || pause > 2000)
        return ""
    keys := StrSplit(m2, "|")
    if (keys.MaxIndex() < 1 || keys.MaxIndex() > 4)
        return ""
    for i, k in keys {
        if (!KeyValid(k))
            return ""
    }
    return {pause: pause, keys: keys}
}

SecondaryValid(type, value) {
    global OcrActionName
    if (type = "key")
        return KeyValid(value)
    if (type = "ocr")
        return OcrActionName.HasKey(value)
    if (type = "seq")
        return IsObject(SeqParse(value))
    if (type = "click")
        return true
    return false
}

; Gui Hotkey control text ("^+E", "F7", "Numpad1") -> Send form
; ("^+e", "{F7}", "{Numpad1}"); "" when it is not an allowed key.
HotkeyToSend(hk) {
    if (!RegExMatch(hk, "^([\^!+#]*)(.+)$", m))
        return ""
    if (InStr(m1, "#"))
        return ""
    key := m2
    if (StrLen(key) = 1) {
        StringLower, key, key   ; "E" would send Shift+E
        out := m1 . key
    } else {
        out := m1 . "{" . key . "}"
    }
    return KeyValid(out) ? out : ""
}

; Send form -> the Hotkey control's text (to show a saved key)
SendToHotkey(k) {
    RegExMatch(k, "^([\^!+]*)(.*)$", m)
    key := m2
    if (RegExMatch(key, "^\{(.+)\}$", n))
        key := n1
    return m1 . key
}

; "Ctrl+Shift+E", "F7", or the list name ("B - Camera Clip / Clear View")
KeyDisplayName(k) {
    global GSProNameMap
    if (GSProNameMap.HasKey(k))
        return GSProNameMap[k]
    RegExMatch(k, "^([\^!+]*)(.*)$", m)
    t := ""
    if (InStr(m1, "^"))
        t .= "Ctrl+"
    if (InStr(m1, "!"))
        t .= "Alt+"
    if (InStr(m1, "+"))
        t .= "Shift+"
    key := m2
    if (RegExMatch(key, "^\{(.+)\}$", n))
        key := n1
    else
        StringUpper, key, key
    return t . key
}

; Short key name for the cheat sheet / sequences: "B", "Enter", "Ctrl+M"
KeyShortName(k) {
    name := KeyDisplayName(k)
    pos := InStr(name, " - ")
    if (pos)
        name := SubStr(name, 1, pos - 1)
    pos := InStr(name, " (")
    if (pos)
        name := SubStr(name, 1, pos - 1)
    return name
}

; What FN + this button does, in words (cheat sheet, test mode, check)
SecondaryLongName(btnId) {
    global SecType, SecValue, SecX, SecY, OcrActionName
    if (!SecType.HasKey(btnId) || SecType[btnId] = "" || SecType[btnId] = "none")
        return ""
    t := SecType[btnId], v := SecValue[btnId]
    if (t = "key") {
        if (v = "b")
            return "Clear View (B)"
        name := KeyDisplayName(v)
        pos := InStr(name, " - ")
        return pos ? SubStr(name, pos + 3) . " (" . SubStr(name, 1, pos - 1) . ")" : "Key " . name
    }
    if (t = "ocr")
        return OcrActionName.HasKey(v) ? OcrActionName[v] : v
    if (t = "seq") {
        q := SeqParse(v)
        if (!IsObject(q))
            return "Key sequence"
        out := "Keys "
        for i, k in q.keys
            out .= (i > 1 ? " > " : "") . KeyShortName(k)
        return out
    }
    if (t = "click")
        return "Screen click at " . SecX[btnId] . ", " . SecY[btnId]
    return ""
}

; What a plain tap sends: the profile's own tap key, else the box print
BoxTapKey(btnId) {
    global ProfPrimary, BtnPrimary
    if (ProfPrimary.HasKey(btnId) && ProfPrimary[btnId] != "")
        return ProfPrimary[btnId]
    return ApplyIKSwap(BtnPrimary[btnId])
}

TapLongName(btnId) {
    global ProfPrimary
    name := KeyDisplayName(BoxTapKey(btnId))
    return (ProfPrimary.HasKey(btnId) ? name . " (custom tap)" : name)
}

; Box keys typed into one of this app's own text boxes (a profile
; name, the custom key box) reach that box instead of being remapped.
OwnTextFocus() {
    WinGet, apid, PID, A
    if (apid != DllCall("GetCurrentProcessId", "UInt"))
        return false
    ; GetFocus/GetClassName set no ErrorLevel (ControlGetFocus would
    ; throw when called from inside a try with nothing focused).
    h := DllCall("GetFocus", "Ptr")
    if (!h)
        return false
    VarSetCapacity(fc, 256, 0)
    DllCall("GetClassName", "Ptr", h, "Str", fc, "Int", 128)
    return (fc = "Edit" || fc = "msctls_hotkey32")
}

; ------------------------------------------------------------
;  Builder test mode: box presses show what they would do in the
;  Builder's status line; nothing reaches GSPro.
; ------------------------------------------------------------
BuilderTestActive() {
    global BuilderTestMode, BuilderHwnd
    return (BuilderTestMode && BuilderHwnd && WinActive("ahk_id " . BuilderHwnd))
}

BuilderTestKey(btnId, down) {
    global FnButtonId, TestFnDown, TestFnUsed, BtnNames
    if (btnId = FnButtonId) {
        if (down) {
            if (TestFnDown)
                return
            TestFnDown := true
            TestFnUsed := false
            msg := "TEST: FN (" . BtnNames[btnId] . ") held - press a button to see its yellow function"
        } else {
            TestFnDown := false
            if (TestFnUsed)
                return
            msg := "TEST: " . BtnNames[btnId] . " tapped alone -> " . BuilderTestTapText(btnId)
        }
    } else {
        if (!down)
            return
        if (TestFnDown) {
            TestFnUsed := true
            sec := SecondaryLongName(btnId)
            msg := "TEST: FN + " . BtnNames[btnId] . " -> " . (sec = "" ? "nothing assigned" : sec)
        } else {
            msg := "TEST: " . BtnNames[btnId] . " -> " . BuilderTestTapText(btnId)
        }
    }
    GuiControl, Builder:, BuilderStatus, % msg . "   (test mode - nothing sent)"
}

; What a press without FN does in test mode: its tap, or (v5.4.1) its
; job on the screen the Builder shows.
BuilderTestTapText(btnId) {
    global BuilderScreen
    if (BuilderScreen = "" || BuilderScreen = "play")
        return TapLongName(btnId)
    job := ScreenJob(BuilderScreen, btnId)
    t := (job = "own") ? TapLongName(btnId) . " (its own key)" : (job = "none") ? "nothing" : ScreenJobText(BuilderScreen, job)
    return t . " on " . ScreenTitle(BuilderScreen)
}

; ------------------------------------------------------------
;  Layout check: things in the active profile worth a look.
; ------------------------------------------------------------
ProfileCheck() {
    global ProfileLoadNotes, SecType, SecValue, SecX, SecY, FnButtonId, BtnNames, BtnOrder, AllBtnIds
    notes := []
    for i, n in ProfileLoadNotes
        notes.Push(n)
    taps := {}
    for i, id in BtnOrder {
        t := SecType.HasKey(id) ? SecType[id] : "none"
        if (id = FnButtonId && t != "none" && t != "")
            notes.Push(BtnNames[id] . " is the FN button - its FN function never fires")
        if (t = "click" && SecX[id] = 0 && SecY[id] = 0)
            notes.Push(BtnNames[id] . ": Taught Screen Click has no position - capture one")
        if (id != FnButtonId) {
            k := BoxTapKey(id)
            if (k != "" && taps.HasKey(k))
                notes.Push(BtnNames[taps[k]] . " and " . BtnNames[id] . " both tap " . KeyShortName(k))
            else if (k != "")
                taps[k] := id
        }
    }
    ; v5.4.1: a scramble layout of the profile's own picks every card
    ; and has a button that takes it
    if (ScreenCustom("scramble")) {
        have := {}
        for i, id in AllBtnIds
            have[ScreenJob("scramble", id)] := true
        Loop, 4 {
            if (!have.HasKey("Card" . A_Index))
                notes.Push("Scramble cards: no button picks card " . A_Index)
        }
        if (!have.HasKey("Take"))
            notes.Push("Scramble cards: no button takes the picked card")
    }
    if (ScreenCustom("relief")) {
        have := {}
        for i, id in AllBtnIds
            have[ScreenJob("relief", id)] := true
        if (!have.HasKey("DropRehit"))
            notes.Push("Relief list: no button takes the highlighted choice (Enter)")
    }
    return notes
}

UpdateLayoutCheck() {
    global BuilderWinTitle
    if (!WinExist(BuilderWinTitle))
        return
    notes := ProfileCheck()
    n := notes.MaxIndex() ? notes.MaxIndex() : 0
    text := n ? "Layout check: " . n . (n = 1 ? " thing" : " things") . " to look at - " . notes[1] . (n > 1 ? "  (Details)" : "") : "Layout check: OK"
    GuiControl, Builder:, BuilderCheck, %text%
}

; ------------------------------------------------------------
;  FN cheat sheet: while FN is held over GSPro, a small copy of
;  the control box shows at the bottom left of the game - every
;  button where it sits on the box, the FN button marked, and the
;  yellow function of the current profile printed under each
;  button like the real yellow print.  Main window checkbox turns
;  it on / off.  Same overlay style as the scramble highlight:
;  click-through, never takes focus, left out of screen capture
;  (OcrLockTake hides it before a read if Windows cannot).
; ------------------------------------------------------------
; Box layout in Builder units (900 x 560, from the Builder replica):
; [id, left, top, printed name]
CheatBoxButtons() {
    static b := [["mulligan", 25, 10, "MULLIGAN"], ["heatmap", 250, 10, "HEAT MAP"], ["putt", 475, 10, "PUTT"], ["flyover", 770, 10, "FLYOVER"]
        , ["clubup", 160, 118, "CLUB UP"], ["up", 615, 118, "AIM UP"]
        , ["left", 505, 230, "AIM LEFT"], ["right", 775, 230, "AIM RIGHT"]
        , ["clubdown", 160, 340, "CLUB DOWN"], ["down", 615, 340, "AIM DOWN"]
        , ["resetaim", 25, 450, "RESET AIM"], ["teeleft", 355, 450, "TEE LEFT"], ["teeright", 530, 450, "TEE RIGHT"], ["shotcam", 770, 450, "SHOT CAM"]]
    return b
}

; The yellow print for every button: [{id, name, yellow, fn}]
; st: CheatReliefState() (taken fresh when not given).  On GSPro 4's
; relief list each label says what the press does on that screen for
; the choice highlighted right now (v5.2.1).
CheatModel(st := "") {
    global FnButtonId
    if (!IsObject(st))
        st := CheatReliefState()
    model := []
    for i, b in CheatBoxButtons() {
        id := b[1]
        isFn := (id = FnButtonId)
        if (id = "mulligan")
            yellow := (st.on && ReliefFind(st.rel, "mulligan")) ? "MULLIGAN + ENTER" : ""
        else
            yellow := isFn ? "FN - HOLD" : YellowSecName(id, st.on ? st : false)
        model.Push({id: id, name: b[4], yellow: yellow, fn: isFn, x: b[2], y: b[3]})
    }
    return model
}

; Is GSPro 4's relief list up (read in the last 4 s; FN-down reads
; keep it fresh) and which choice is highlighted?  The highlight is
; read from the pixels of the blue card - no OCR - or taken from a
; Next Option press of the last 0.7 s while GSPro redraws.
CheatReliefState() {
    global ReliefLast, ReliefExpectSel, ReliefExpectTick
    rel := ReliefLast
    if (!IsObject(rel) || !rel.found || rel.used || rel.gone || (A_TickCount - rel.at) >= 4000)
        return {on: false, sel: 0, key: "off"}
    ; (the sheet asks several times a second while the list is up:
    ; ReliefSelected takes one copy of the cards' corner, not a screen
    ; read per sample point)
    sel := ReliefSelected(rel)
    if (ReliefExpectSel && (A_TickCount - ReliefExpectTick) < 700)
        sel := ReliefExpectSel
    names := ""
    for i, o in rel.opts
        names .= o.text . "|"
    return {on: true, rel: rel, sel: sel, key: sel . "|" . names}
}

; A relief choice's title, short enough for one line of yellow print.
ReliefShortName(t) {
    t := Trim(t)
    StringUpper, t, t
    if (FuzzyIs(t, "lateral drop"))
        return "LATERAL"
    ; v5.3.0: a known choice is printed by its name, also when the
    ; reader got a letter wrong on a very small picture ("FUG LINE").
    ; (v5.4.0: DROP ZONE - Bruce's screenshots, 2026-11-30.  v5.4.2:
    ; PLAY IT AS IT LIES - read as "PLAY IT AS LIES" on a small picture.)
    for i, name in ["FLAG LINE", "REHIT", "MULLIGAN", "DROP ZONE", "PLAY IT AS IT LIES"] {
        if (FuzzyIs(t, name))
            return name
    }
    return t
}

; Saved size: whole percent of GSPro's width, 20 to 80.
CheatSizeValid(v) {
    return RegExMatch(v, "^\d{2}$") && v >= 20 && v <= 80
}

; Saved spot: 0 to 1000 across the free space (see CheatGeom).
CheatPosValid(v) {
    return RegExMatch(v, "^\d{1,4}$") && v >= 0 && v <= 1000
}

CheatStart() {
    global ShowFnCheat, CheatAdjusting
    if (ShowFnCheat && !CheatAdjusting)
        SetTimer, CheatShow, -450
}

; The area the sheet is placed in: GSPro's game picture, or (only
; for Size and place with GSPro closed) the primary screen.
CheatArea(allowScreen := false) {
    global GSProWinNeedle, GSProWinExclude
    win := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
    if (win.found || !allowScreen)
        return win
    SysGet, mon, Monitor
    return {found: true, screen: true, hwnd: 0, x: monLeft, y: monTop, w: monRight - monLeft, h: monBottom - monTop}
}

; Size and spot inside an area.  The spot is stored as a share of
; the free space (0 = left/top edge, 1000 = right/bottom edge), so
; a sheet placed in a corner stays in that corner at any size and
; on any screen resolution.
CheatGeom(win) {
    global CheatSizePct, CheatPosX, CheatPosY
    ; v5.3.0: 940 x 710 units - a title line over the box picture
    ; (1.45 wide to 1 high), 16 around.  Size in physical pixels
    ; (like the scramble panel), at least 300 px and never more than
    ; fits.  Everything else follows the width, so the sheet looks
    ; the same on any screen, resolution or Windows scale.
    pw := Round(Min(Max(win.w * CheatSizePct / 100, 300), win.w - 40, (win.h - 40) * 940 / 710))
    sc := pw / 940
    pad := Round(16 * sc)
    head := Round(52 * sc)
    bw := pw - 2 * pad
    bh := Round(bw / 1.45)
    ph := pad + head + bh + pad
    freeW := Max(0, win.w - pw - 2 * pad)
    freeH := Max(0, win.h - ph - 2 * pad)
    x := win.x + pad + Round(freeW * CheatPosX / 1000)
    y := win.y + pad + Round(freeH * CheatPosY / 1000)
    return {pw: pw, ph: ph, sc: sc, pad: pad, head: head, bw: bw, bh: bh, x: x, y: y, freeW: freeW, freeH: freeH}
}

; What the sheet prints for each button: [{id, text, dim, fn}].
; Only what the buttons can do on the screen that is up right now
; (Bruce, 2026-11-27: "the options are only what they can do on that
; specific screen at that time"):
;  - GSPro 4's relief list: the relief jobs (and Mulligan when it is a
;    choice), nothing else; the FN ring only when FN is still needed.
;  - anywhere else (FN held in play): the FN jobs that work in play -
;    Clear View, a custom key, a key sequence, a screen click - and not
;    the relief jobs, which only do something on the relief list.
CheatSheetLabels(model, st) {
    global SecType, SecValue
    noFn := st.on && ReliefNoFnActive()
    out := []
    for i, m in model {
        t := "", isFn := m.fn
        relJob := (SecType[m.id] = "ocr" && ReliefNoFnAction(SecValue[m.id]))
        ; v5.4.1: without FN the relief list shows the profile's relief
        ; layout (its Basic layout is the FN Smart Clicks, as before)
        lay := noFn ? ScreenJob("relief", m.id) : ""
        rlb := (noFn && lay != "none" && (lay = "own" || ReliefNoFnAction(lay))) ? LabelGet("relief", m.id) : ""
        if (rlb != "") {
            t := rlb    ; v5.4.1: the profile's own label
            isFn := false
        } else if (noFn && ReliefNoFnAction(lay)) {
            t := RegExReplace(YellowReliefLabel(lay, st.rel, st.sel), " \((F|B)\)$")   ; GSPro's own bar names the keys
            isFn := false
        } else if (m.fn) {
            t := noFn ? "" : "FN - HOLD"
            isFn := !noFn
        } else if (st.on) {
            if (m.id = "mulligan" || (!noFn && relJob))
                t := RegExReplace(m.yellow, " \((F|B)\)$")   ; GSPro's own bar names the keys
        } else if (!relJob && m.id != "mulligan") {
            t := m.yellow
        }
        out.Push({id: m.id, text: t, dim: false, fn: isFn})
    }
    return out
}

; adjust = Size and place mode: drawn over GSPro even when it is
; not the active window (or over the screen with GSPro closed), not
; click-through so it can be dragged, with a green outline.
;
; Drawing and hiding are each done in one piece (v5.3.0): no timer
; or key press can cut in between their steps.  A hide that landed
; in the middle of a redraw left the sheet on screen with nothing
; watching it (seen once in the Windows tests, when a window covered
; the game just as the sheet was being redrawn).
CheatDraw(adjust := false) {
    wasCritical := A_IsCritical
    Critical, On
    CheatDrawNow(adjust)
    Critical, % wasCritical ? wasCritical : "Off"
}

CheatDrawNow(adjust := false) {
    global ActiveProfile, CheatVisible, CheatExcluded, CheatShownFor, FnIsDown, CheatAuto
    global CheatPanelW, CheatPanelH, CheatHwnd, CheatAdjHwnd, CheatShownKey, CheatWinAdjust, CheatShownText
    win := CheatArea(adjust)
    if (!win.found || (!adjust && !GsproShown(win.hwnd))) {
        CheatHide(adjust)
        return
    }
    global ReliefNoFn, ScoutUp
    st := CheatReliefState()
    scr := (!adjust && ReliefNoFn && !st.on) ? ScrambleBoxCardsNow() : ""
    ; (v5.4.1: FN held on SCOUT shows the profile's FN functions)
    sct := (!adjust && ReliefNoFn && !st.on && !IsObject(scr) && ScoutUp && !FnIsDown) ? true : false
    model := CheatModel(st)
    labels := IsObject(scr) ? CheatScrambleLabels(model, scr) : (sct ? CheatScoutLabels(model) : CheatSheetLabels(model, st))
    any := false
    for i, l in labels {
        if (!l.fn && l.text != "")
            any := true
    }
    if (!any && !adjust) {
        CheatHide()
        return
    }
    CheatShownKey := IsObject(scr) ? "s|" . scr.id . "|" . ScrambleBoxTakeCard(scr) : (sct ? "c|" : st.key . "|" . (FnIsDown ? 1 : 0))
    chip := "", chipColor := 0
    if (adjust) {
        title := "DRAG TO PLACE  -  " . ActiveProfile
    } else if (IsObject(scr)) {
        k := ScrambleBoxPickNow(scr)
        title := "SCRAMBLE:  " . (k ? "CARD " . k . " PICKED" : "PICK A CARD")
        chip := "NO FN NEEDED", chipColor := 0xFF2ECC71
    } else if (sct) {
        title := "SCOUT"
        chip := "NO FN NEEDED", chipColor := 0xFF2ECC71
    } else if (st.on) {
        title := "RELIEF LIST" . ((st.sel && st.rel.opts.HasKey(st.sel)) ? ":  " . st.sel . " " . ReliefShortName(st.rel.opts[st.sel].text) . " PICKED" : "")
        if (ReliefNoFnActive())
            chip := "NO FN NEEDED", chipColor := 0xFF2ECC71
        else
            chip := "HOLD FN", chipColor := 0xFFFFD400
    } else {
        title := "HOLD FN + BUTTON  -  " . ActiveProfile
    }
    ; One window, painted again in place: no flicker when the relief
    ; choice changes.  A new one only when the kind changes.
    kind := adjust ? 1 : 0
    if (CheatWinAdjust != kind || !CheatHwnd || !DllCall("IsWindow", "Ptr", CheatHwnd)) {
        if (CheatWinAdjust != -1)
            Gui, Cheat:Destroy
        ; Click-through (0x20) and never activated (0x08000000), over
        ; GSPro but not owned by it (see ScramblePreviewWindow); Size
        ; and Place takes the mouse so the sheet can be dragged.
        ex := adjust ? "+E0x08080000" : "+E0x08080020"
        Gui, Cheat:New, +AlwaysOnTop -Caption +ToolWindow -DPIScale %ex% +Hwndch
        ; Left out of screen captures, so the OCR reads see GSPro under it.
        DllCall("SetWindowDisplayAffinity", "Ptr", ch, "UInt", 0x11)
        affinity := 0
        DllCall("GetWindowDisplayAffinity", "Ptr", ch, "UInt*", affinity)
        CheatExcluded := (affinity = 0x11)
        CheatHwnd := ch
        CheatWinAdjust := kind
    }
    g := CheatGeom(win)
    ; Scramble screen: the sheet goes to the top right, clear of the
    ; cards (Bruce, 2026-11-27).  Everywhere else it is where Size and
    ; Place put it; the size is the chosen one on every screen.
    if (IsObject(scr) || sct) {
        g.x := win.x + win.w - g.pw - g.pad
        g.y := win.y + g.pad
    }
    if (!CheatVisible || !DllCall("IsWindowVisible", "Ptr", CheatHwnd)) {
        cx := g.x, cy := g.y, cw := g.pw, chh := g.ph
        Gui, Cheat:Show, x%cx% y%cy% w%cw% h%chh% NoActivate
    }
    spec := {title: title, chip: chip, chipColor: chipColor, labels: labels, adjust: adjust}
    painted := CheatPaint(CheatHwnd, g.x, g.y, g, spec)
    shown := title . "|" . chip
    for i, l in labels
        shown .= "|" . l.id . "=" . l.text
    CheatShownText := shown . (painted ? "" : "|(plain)")
    CheatShownFor := win.hwnd
    CheatPanelW := g.pw, CheatPanelH := g.ph
    CheatVisible := true
    CheatAuto := !FnIsDown && !adjust
    ; Size and Place: its control box stays above the sheet, so the
    ; sheet can be dragged anywhere without covering the buttons.
    if (adjust && CheatAdjHwnd)
        DllCall("SetWindowPos", "Ptr", CheatAdjHwnd, "Ptr", -1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)
}

; force: also hides the sheet being placed (Size and place mode);
; FN release, mapping off and OCR reads leave that one alone.
CheatHide(force := false) {
    wasCritical := A_IsCritical
    Critical, On
    CheatHideNow(force)
    Critical, % wasCritical ? wasCritical : "Off"
}

CheatHideNow(force := false) {
    global CheatVisible, CheatAdjusting, CheatWinAdjust, CheatAuto, CheatShownText
    if (CheatAdjusting && !force)
        return
    SetTimer, CheatShow, Off
    SetTimer, CheatTick, Off
    if (CheatVisible || CheatWinAdjust != -1)
        Gui, Cheat:Destroy
    CheatVisible := false
    CheatWinAdjust := -1
    CheatAuto := false
    CheatShownText := ""
}

; ------------------------------------------------------------
;  Drawing the sheet (v5.3.0).  The whole sheet is one picture made
;  with GDI+, the drawing engine built into Windows, and handed to
;  a layered window (UpdateLayeredWindow): a real picture of the box
;  with smooth round buttons and the yellow print on it, sharp at
;  any size.  No add-ons, nothing to install.  The box picture is
;  carried inside the program (BoxPicInstall).  If it cannot be
;  used, the same sheet is drawn on a plain navy box.
; ------------------------------------------------------------

; v5.3.0: the control-box picture the sheet shows - a top-down V2.5
; made from Bruce's product photo.  Written next to the settings at
; every start, so the sheet never depends on another file.
; v5.4.1: the Screen Guide's three pictures - real GSPro screenshots
; from tests/fixtures/gspro (the scramble players' names are made up),
; 690 x 431 so they stay sharp at 150% (shown at 460 x 287).  The temp
; folder when the settings folder is not writable, as for the box
; picture.
ScreenPicsInstall() {
    global ScreenPicDir
    try {
        FileInstall, assets\screen-relief.jpg, %ScreenPicDir%\screen-relief.jpg, 1
        FileInstall, assets\screen-scramble.jpg, %ScreenPicDir%\screen-scramble.jpg, 1
        FileInstall, assets\screen-scout.jpg, %ScreenPicDir%\screen-scout.jpg, 1
    } catch e {
    }
    if (!FileExist(ScreenPicDir . "\screen-scout.jpg")) {
        ScreenPicDir := A_Temp
        try {
            FileInstall, assets\screen-relief.jpg, %A_Temp%\screen-relief.jpg, 1
            FileInstall, assets\screen-scramble.jpg, %A_Temp%\screen-scramble.jpg, 1
            FileInstall, assets\screen-scout.jpg, %A_Temp%\screen-scout.jpg, 1
        } catch e {
        }
    }
}

ScreenPicPath(scr) {
    global ScreenPicDir
    return ScreenPicDir . "\screen-" . scr . ".jpg"
}

BoxPicInstall() {
    global BoxPicPath
    FileInstall, assets\box-v25.jpg, %BoxPicPath%, 1
    if (!FileExist(BoxPicPath)) {
        ; settings folder not writable (e.g. Windows' folder protection):
        ; the temp folder always is
        BoxPicPath := A_Temp . "\BARemapper-box-v25.jpg"
        FileInstall, assets\box-v25.jpg, %BoxPicPath%, 1
    }
}

; Where each button and its print sit on the box picture, in
; thousandths of the picture: button x, y, print x, y, print align
; (c centre, l from the left, r up to the right), widest print.
CheatPicLayout() {
    static t := {mulligan: [110, 150, 110, 252, "c", 210], heatmap: [379, 150, 379, 252, "c", 210]
        , putt: [618, 150, 618, 252, "c", 210], flyover: [893, 150, 893, 252, "c", 200]
        , clubup: [244, 317, 244, 418, "c", 210], up: [753, 317, 753, 418, "c", 210]
        , left: [618, 486, 609, 588, "c", 200], right: [893, 486, 893, 588, "c", 200]
        , clubdown: [244, 652, 307, 652, "l", 165], down: [753, 652, 690, 652, "r", 180]
        , resetaim: [110, 874, 110, 975, "c", 210], teeleft: [379, 874, 379, 975, "c", 210]
        , teeright: [618, 874, 618, 975, "c", 210], shotcam: [893, 874, 893, 975, "c", 200]}
    return t
}

GdipReady() {
    global GdipToken
    if (GdipToken)
        return true
    if (!DllCall("GetModuleHandle", "Str", "gdiplus", "Ptr"))
        DllCall("LoadLibrary", "Str", "gdiplus", "Ptr")
    VarSetCapacity(si, 24, 0)
    NumPut(1, si, 0, "UInt")
    tok := 0
    if (DllCall("gdiplus\GdiplusStartup", "Ptr*", tok, "Ptr", &si, "Ptr", 0) != 0 || !tok)
        return false
    GdipToken := tok
    return true
}

; The box picture as a GDI+ bitmap held in memory (the file is not
; kept open, so Factory Reset can always remove it).  0 = none.
CheatBoxPicture() {
    global BoxPicPath, BoxPicBmp
    if (BoxPicBmp)
        return BoxPicBmp
    if (!GdipReady() || !FileExist(BoxPicPath))
        return 0
    img := 0
    if (DllCall("gdiplus\GdipCreateBitmapFromFile", "WStr", BoxPicPath, "Ptr*", img) != 0 || !img)
        return 0
    w := 0, h := 0
    DllCall("gdiplus\GdipGetImageWidth", "Ptr", img, "UInt*", w)
    DllCall("gdiplus\GdipGetImageHeight", "Ptr", img, "UInt*", h)
    mem := 0
    if (w > 0 && h > 0 && DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", 0, "Int", 0xE200B, "Ptr", 0, "Ptr*", mem) = 0 && mem) {
        gr := 0
        DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", mem, "Ptr*", gr)
        DllCall("gdiplus\GdipDrawImageRectI", "Ptr", gr, "Ptr", img, "Int", 0, "Int", 0, "Int", w, "Int", h)
        DllCall("gdiplus\GdipDeleteGraphics", "Ptr", gr)
    }
    DllCall("gdiplus\GdipDisposeImage", "Ptr", img)
    BoxPicBmp := mem
    return mem
}

; A rounded rectangle as a GDI+ path (caller deletes it).
GdipRoundPath(x, y, w, h, r) {
    p := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", p)
    d := Max(1, r * 2)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", p, "Float", x, "Float", y, "Float", d, "Float", d, "Float", 180, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", p, "Float", x + w - d, "Float", y, "Float", d, "Float", d, "Float", 270, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", p, "Float", x + w - d, "Float", y + h - d, "Float", d, "Float", d, "Float", 0, "Float", 90)
    DllCall("gdiplus\GdipAddPathArc", "Ptr", p, "Float", x, "Float", y + h - d, "Float", d, "Float", d, "Float", 90, "Float", 90)
    DllCall("gdiplus\GdipClosePathFigure", "Ptr", p)
    return p
}

GdipFillRound(gr, argb, x, y, w, h, r) {
    p := GdipRoundPath(x, y, w, h, r)
    br := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
    DllCall("gdiplus\GdipFillPath", "Ptr", gr, "Ptr", br, "Ptr", p)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
    DllCall("gdiplus\GdipDeletePath", "Ptr", p)
}

; Text as a path in Arial Bold: size px, ink box placed at x (al: c
; centre, l left edge, r right edge) and centred on y, never wider
; than maxW (smaller type instead).  outline > 0 draws a dark edge
; first so yellow reads on any background.  Returns the ink width.
GdipText(gr, text, size, x, y, al, maxW, argb, outline := 0) {
    static fam := 0, fmt := 0
    if (text = "")
        return 0
    if (!fam) {
        if (DllCall("gdiplus\GdipCreateFontFamilyFromName", "WStr", "Arial", "Ptr", 0, "Ptr*", fam) != 0)
            DllCall("gdiplus\GdipGetGenericFontFamilySansSerif", "Ptr*", fam)
        DllCall("gdiplus\GdipCreateStringFormat", "Int", 0x1000, "Int", 0, "Ptr*", fmt)   ; no wrapping
    }
    p := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 1, "Ptr*", p)
    VarSetCapacity(rc, 16, 0)
    VarSetCapacity(bd, 16, 0)
    Loop, 2 {
        NumPut(0, rc, 0, "Float"), NumPut(0, rc, 4, "Float"), NumPut(100000, rc, 8, "Float"), NumPut(size * 3, rc, 12, "Float")
        DllCall("gdiplus\GdipResetPath", "Ptr", p)
        DllCall("gdiplus\GdipAddPathString", "Ptr", p, "WStr", text, "Int", -1, "Ptr", fam, "Int", 1, "Float", size, "Ptr", &rc, "Ptr", fmt)
        DllCall("gdiplus\GdipGetPathWorldBounds", "Ptr", p, "Ptr", &bd, "Ptr", 0, "Ptr", 0)
        bx := NumGet(bd, 0, "Float"), by := NumGet(bd, 4, "Float"), bw := NumGet(bd, 8, "Float"), bh := NumGet(bd, 12, "Float")
        if (bw <= maxW || A_Index = 2 || bw <= 0)
            break
        size := size * maxW / bw * 0.98
    }
    ; move the ink box to its place
    tx := (al = "l") ? x : (al = "r") ? x - bw : x - bw / 2
    ty := y - bh / 2
    m := 0
    DllCall("gdiplus\GdipCreateMatrix2", "Float", 1, "Float", 0, "Float", 0, "Float", 1, "Float", tx - bx, "Float", ty - by, "Ptr*", m)
    DllCall("gdiplus\GdipTransformPath", "Ptr", p, "Ptr", m)
    DllCall("gdiplus\GdipDeleteMatrix", "Ptr", m)
    if (outline > 0) {
        pen := 0
        DllCall("gdiplus\GdipCreatePen1", "UInt", 0xE6080A16, "Float", outline, "Int", 2, "Ptr*", pen)
        DllCall("gdiplus\GdipSetPenLineJoin", "Ptr", pen, "Int", 2)
        DllCall("gdiplus\GdipDrawPath", "Ptr", gr, "Ptr", pen, "Ptr", p)
        DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
    }
    br := 0
    DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
    DllCall("gdiplus\GdipFillPath", "Ptr", gr, "Ptr", br, "Ptr", p)
    DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
    DllCall("gdiplus\GdipDeletePath", "Ptr", p)
    return bw
}

; Paint the sheet (g = CheatGeom) into the layered window hwnd at
; x, y.  False when GDI+ is not available (nothing drawn).
CheatPaint(hwnd, x, y, g, spec) {
    global FnButtonId
    if (!GdipReady())
        return false
    w := g.pw, h := g.ph, sc := g.sc
    VarSetCapacity(bi, 40, 0)
    NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int")
    NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
    bits := 0
    hdc := DllCall("CreateCompatibleDC", "Ptr", 0, "Ptr")
    dib := DllCall("CreateDIBSection", "Ptr", hdc, "Ptr", &bi, "UInt", 0, "Ptr*", bits, "Ptr", 0, "UInt", 0, "Ptr")
    if (!dib) {
        DllCall("DeleteDC", "Ptr", hdc)
        return false
    }
    old := DllCall("SelectObject", "Ptr", hdc, "Ptr", dib, "Ptr")
    gr := 0
    DllCall("gdiplus\GdipCreateFromHDC", "Ptr", hdc, "Ptr*", gr)
    DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", gr, "Int", 4)
    DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", gr, "Int", 7)
    DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", gr, "Int", 2)
    DllCall("gdiplus\GdipGraphicsClear", "Ptr", gr, "UInt", 0)
    ; card behind everything
    GdipFillRound(gr, 0xEC10121A, 0, 0, w, h, 14 * sc)
    ; title line, and the chip saying how the buttons work right now
    ty := g.pad + g.head / 2 - 4 * sc
    chipW := 0
    if (spec.chip != "") {
        cs := 15 * sc
        ; measure: draw nothing, just the width
        cw := GdipTextWidth(spec.chip, cs) + 26 * sc
        cx1 := w - g.pad, cx0 := cx1 - cw
        GdipFillRound(gr, spec.chipColor, cx0, ty - 15 * sc, cw, 30 * sc, 15 * sc)
        GdipText(gr, spec.chip, cs, (cx0 + cx1) / 2, ty, "c", cw, 0xFF0B1A0F)
        chipW := cw + 12 * sc
    }
    GdipText(gr, spec.title, 22 * sc, g.pad, ty, "l", w - 2 * g.pad - chipW, 0xFFFFFFFF)
    ; the box: soft shadow, then the picture with rounded corners
    bx := g.pad, by := g.pad + g.head, bw := g.bw, bh := g.bh
    GdipFillRound(gr, 0x70000000, bx + 2 * sc, by + 4 * sc, bw, bh, 10 * sc)
    lay := CheatPicLayout()
    pic := CheatBoxPicture()
    clip := GdipRoundPath(bx, by, bw, bh, 10 * sc)
    DllCall("gdiplus\GdipSetClipPath", "Ptr", gr, "Ptr", clip, "Int", 0)
    if (pic) {
        DllCall("gdiplus\GdipDrawImageRectI", "Ptr", gr, "Ptr", pic, "Int", Round(bx), "Int", Round(by), "Int", Round(bw), "Int", Round(bh))
    } else {
        ; plain box: navy with cream buttons where the real ones are
        GdipFillRound(gr, 0xFF26283F, bx, by, bw, bh, 0)
        br := 0
        DllCall("gdiplus\GdipCreateSolidFill", "UInt", 0xFFEAE5D6, "Ptr*", br)
        r := bw * 0.0557
        for id, t in lay
            DllCall("gdiplus\GdipFillEllipse", "Ptr", gr, "Ptr", br, "Float", bx + bw * t[1] / 1000 - r, "Float", by + bh * t[2] / 1000 - r, "Float", 2 * r, "Float", 2 * r)
        DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
    }
    DllCall("gdiplus\GdipResetClip", "Ptr", gr)
    DllCall("gdiplus\GdipDeletePath", "Ptr", clip)
    ; the yellow print, and a yellow ring round the FN button
    fs := bh * 0.044
    for i, l in spec.labels {
        if (!lay.HasKey(l.id))
            continue
        t := lay[l.id]
        if (l.fn) {
            r := bw * 0.0557, ccx := bx + bw * t[1] / 1000, ccy := by + bh * t[2] / 1000
            for k, ring in [[9 * sc, 0x55FFD400, r + 6 * sc], [3.5 * sc, 0xFFFFD400, r + 5 * sc]] {
                pen := 0
                DllCall("gdiplus\GdipCreatePen1", "UInt", ring[2], "Float", ring[1], "Int", 2, "Ptr*", pen)
                DllCall("gdiplus\GdipDrawEllipse", "Ptr", gr, "Ptr", pen, "Float", ccx - ring[3], "Float", ccy - ring[3], "Float", 2 * ring[3], "Float", 2 * ring[3])
                DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
            }
        }
        if (l.text = "")
            continue
        GdipText(gr, l.text, l.dim ? fs * 0.9 : fs, bx + bw * t[3] / 1000, by + bh * t[4] / 1000, t[5], bw * t[6] / 1000
            , l.dim ? 0xFFC8CDD7 : 0xFFFFD400, Max(2, fs * 0.17))
    }
    if (spec.adjust) {
        ; green outline: this is the sheet being placed
        pen := 0
        bwid := Max(3, 6 * sc)
        DllCall("gdiplus\GdipCreatePen1", "UInt", 0xFF2ECC71, "Float", bwid, "Int", 2, "Ptr*", pen)
        p := GdipRoundPath(bwid / 2, bwid / 2, w - bwid, h - bwid, 14 * sc)
        DllCall("gdiplus\GdipDrawPath", "Ptr", gr, "Ptr", pen, "Ptr", p)
        DllCall("gdiplus\GdipDeletePath", "Ptr", p)
        DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
    }
    DllCall("gdiplus\GdipDeleteGraphics", "Ptr", gr)
    ; hand the picture to the window (per-pixel alpha)
    VarSetCapacity(pt, 8, 0), VarSetCapacity(sz, 8, 0), VarSetCapacity(src, 8, 0), VarSetCapacity(bf, 4, 0)
    NumPut(x, pt, 0, "Int"), NumPut(y, pt, 4, "Int")
    NumPut(w, sz, 0, "Int"), NumPut(h, sz, 4, "Int")
    NumPut(0x01FF0000, bf, 0, "UInt")   ; AC_SRC_OVER, 255, AC_SRC_ALPHA
    ok := DllCall("UpdateLayeredWindow", "Ptr", hwnd, "Ptr", 0, "Ptr", &pt, "Ptr", &sz, "Ptr", hdc, "Ptr", &src, "UInt", 0, "Ptr", &bf, "UInt", 2)
    DllCall("SelectObject", "Ptr", hdc, "Ptr", old, "Ptr")
    DllCall("DeleteObject", "Ptr", dib)
    DllCall("DeleteDC", "Ptr", hdc)
    return ok ? true : false
}

; Width of text in Arial Bold at size px (GdipText's ink box).
GdipTextWidth(text, size) {
    static fam := 0
    if (!fam) {
        if (DllCall("gdiplus\GdipCreateFontFamilyFromName", "WStr", "Arial", "Ptr", 0, "Ptr*", fam) != 0)
            DllCall("gdiplus\GdipGetGenericFontFamilySansSerif", "Ptr*", fam)
    }
    p := 0
    DllCall("gdiplus\GdipCreatePath", "Int", 1, "Ptr*", p)
    VarSetCapacity(rc, 16, 0), VarSetCapacity(bd, 16, 0)
    NumPut(100000, rc, 8, "Float"), NumPut(size * 3, rc, 12, "Float")
    DllCall("gdiplus\GdipAddPathString", "Ptr", p, "WStr", text, "Int", -1, "Ptr", fam, "Int", 1, "Float", size, "Ptr", &rc, "Ptr", 0)
    DllCall("gdiplus\GdipGetPathWorldBounds", "Ptr", p, "Ptr", &bd, "Ptr", 0, "Ptr", 0)
    DllCall("gdiplus\GdipDeletePath", "Ptr", p)
    return NumGet(bd, 8, "Float")
}

; ------------------------------------------------------------
;  Export / Import a profile (.baprofile = the profile's own ini
;  plus a [BA Remapper] header).  Imports go through the same
;  checks as LoadProfile; anything unsafe or unknown is turned off.
; ------------------------------------------------------------
ExportProfile(name, outFile) {
    global ProfilesDir, AllBtnIds, AppVersion, ActiveProfile
    if (name = ActiveProfile && !IsPresetProfile(name))
        SaveProfile(name)
    src := ProfilesDir . "\" . name . ".ini"
    if (!FileExist(src))
        return false
    ; (no ErrorLevel commands that can fail here: they would throw
    ; when called from inside a try)
    if (FileExist(outFile))
        FileDelete, %outFile%
    IniWrite, %name%, %outFile%, BA Remapper, Name
    IniWrite, %AppVersion%, %outFile%, BA Remapper, Version
    IniRead, fn, %src%, Profile, FnButtonId, resetaim
    IniWrite, %fn%, %outFile%, Profile, FnButtonId
    for i, id in AllBtnIds {
        for j, f in ["Type", "Value", "X", "Y", "Primary"] {
            IniRead, v, %src%, Profile, %id%_%f%, %A_Space%
            if (v = "ERROR")
                v := ""
            IniWrite, %v%, %outFile%, Profile, %id%_%f%
        }
    }
    ; v5.4.1: the screen layouts and the labels go with it
    for i, scr in ScreenIds() {
        r := ScreenReadSection(src, scr)
        if (IsObject(r))
            ScreenWriteSection(outFile, scr, r.map)
    }
    r := LabelsRead(src)
    if (IsObject(r))
        LabelsWrite(outFile, r.map)
    return FileExist(outFile) ? true : false
}

ProfileNameUsable(name) {
    global ProfileList
    if (name = "" || StrLen(name) > 80 || RegExMatch(name, "[\\/:*?""<>|\x00-\x1F]")
        || RegExMatch(name, "[. ]$") || RegExMatch(name, "i)^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])(\.|$)"))
        return false
    for i, existing in ProfileList {
        if (existing = name)
            return false
    }
    return true
}

; Returns {name: "...", notes: [...]} or {error: "..."}.
ImportProfileFile(inFile) {
    global ProfilesDir, ProfileList, AllBtnIds, BtnPrimary, BtnNames
    if (!FileExist(inFile))
        return {error: "The file was not found."}
    IniRead, fn, %inFile%, Profile, FnButtonId, ERROR
    if (fn = "ERROR")
        return {error: "This is not a BA Remapper profile (no [Profile] section)."}
    IniRead, name, %inFile%, BA Remapper, Name, %A_Space%
    name := Trim(RegExReplace(name, "[\\/:*?""<>|\x00-\x1F]", ""))
    if (name = "" || name = "ERROR")
        SplitPath, inFile, , , , name
    name := Trim(RegExReplace(name, "[. ]+$", ""))
    if (name = "" || IsPresetProfile(name))
        name := (name = "" ? "Imported" : name . " (imported)")
    base := name, n := 1
    while (!ProfileNameUsable(name) && n < 50) {
        n += 1
        name := (n = 2 && !InStr(base, "(imported)")) ? base . " (imported)" : base . " (" . n . ")"
    }
    if (!ProfileNameUsable(name))
        return {error: "Could not find a free name for this profile."}
    notes := []
    if (!BtnPrimary.HasKey(fn) || fn = "mulligan") {
        notes.Push("FN button was not valid - set to Reset Aim")
        fn := "resetaim"
    }
    out := ProfilesDir . "\" . name . ".ini"
    IniWrite, %fn%, %out%, Profile, FnButtonId
    clicks := 0
    for i, id in AllBtnIds {
        IniRead, st, %inFile%, Profile, %id%_Type, none
        IniRead, sv, %inFile%, Profile, %id%_Value, %A_Space%
        IniRead, sx, %inFile%, Profile, %id%_X, 0
        IniRead, sy, %inFile%, Profile, %id%_Y, 0
        IniRead, sp, %inFile%, Profile, %id%_Primary, %A_Space%
        if (st = "ERROR" || st = "")
            st := "none"
        if (sv = "ERROR")
            sv := ""
        if (st != "none" && !SecondaryValid(st, sv)) {
            notes.Push(BtnNames[id] . ": FN function was not a plain key or known action - turned off")
            st := "none", sv := ""
        }
        sx := RegExMatch(sx, "^-?\d{1,6}$") ? sx + 0 : 0
        sy := RegExMatch(sy, "^-?\d{1,6}$") ? sy + 0 : 0
        if (st = "click")
            clicks += 1
        else
            sx := 0, sy := 0
        if (sp = "ERROR")
            sp := ""
        if (sp != "" && !KeyValid(sp)) {
            notes.Push(BtnNames[id] . ": tap key was not a plain key - box print used")
            sp := ""
        }
        IniWrite, %st%, %out%, Profile, %id%_Type
        IniWrite, %sv%, %out%, Profile, %id%_Value
        IniWrite, %sx%, %out%, Profile, %id%_X
        IniWrite, %sy%, %out%, Profile, %id%_Y
        IniWrite, %sp%, %out%, Profile, %id%_Primary
    }
    ; v5.4.1: screen layouts, checked like everything else
    for i, scr in ScreenIds() {
        r := ScreenReadSection(inFile, scr)
        if (!IsObject(r))
            continue
        ScreenWriteSection(out, scr, r.map)
        for k, note in r.bad
            notes.Push(note . " - left out")
    }
    r := LabelsRead(inFile)
    if (IsObject(r)) {
        LabelsWrite(out, r.map)
        for k, note in r.bad
            notes.Push(note . " - left out")
    }
    if (clicks)
        notes.Push(clicks . " Taught Screen Click" . (clicks > 1 ? "s were" : " was") . " captured on another PC - check the spot" . (clicks > 1 ? "s" : "") . " in the Builder")
    ProfileList.Push(name)
    return {name: name, notes: notes}
}

FnPhysicallyHeld() {
    global FnButtonId, BtnPrimary
    if (!BtnPrimary.HasKey(FnButtonId))
        return false
    physKey := StripBraces(BtnPrimary[FnButtonId])
    if (physKey = "")
        return false
    return GetKeyState(physKey, "P")
}

FriendlyAction(k) {
    if (k = "{Click Left}")   return "Left Click"
    if (k = "{Click Right}")  return "Right Click"
    if (k = "{Click Middle}") return "Middle Click"
    return k
}

; ============================================================
;  SETTINGS I/O
; ============================================================
LoadSettings() {
    global ConfigFile, ActiveProfile, StartupProfile, SwapIK
    global ScrambleAutoPick, ScrambleDelaySec, ScrambleCountdown, ClickDelayMs, ShowFnCheat, CheatSizePct, CheatPosX, CheatPosY
    global ReliefAutoSheet, ReliefNoFn
    IniRead, ActiveProfile,  %ConfigFile%, App, ActiveProfile,  Basic Secondary
    IniRead, StartupProfile, %ConfigFile%, App, StartupProfile, %ActiveProfile%
    IniRead, swapVal,        %ConfigFile%, App, SwapIK,         0
    SwapIK := (swapVal + 0) ? true : false
    IniRead, spVal,          %ConfigFile%, App, ScrambleAutoPick, 0
    ScrambleAutoPick := (spVal + 0) ? true : false
    IniRead, sdVal,          %ConfigFile%, App, ScrambleDelay,  15
    sdVal += 0
    if (sdVal != 5 && sdVal != 10 && sdVal != 15 && sdVal != 20)
        sdVal := 15
    ScrambleDelaySec := sdVal
    IniRead, cdVal,          %ConfigFile%, App, ScrambleCountdown, 1
    ScrambleCountdown := (cdVal + 0) ? true : false
    IniRead, fcVal,          %ConfigFile%, App, FnCheatSheet, 1
    ShowFnCheat := (fcVal + 0) ? true : false
    IniRead, fsVal,          %ConfigFile%, App, FnCheatSize, 35
    CheatSizePct := CheatSizeValid(fsVal) ? fsVal + 0 : 35
    global ScrambleLearned
    for i, cn in [2, 3, 4] {
        IniRead, lpVal, %ConfigFile%, Scramble, Cards%cn%, %A_Space%
        lp := ScrambleParsePattern(lpVal)
        if (IsObject(lp))
            ScrambleLearned[cn] := lp
    }
    IniRead, rsVal,          %ConfigFile%, App, ReliefSheet, 1
    ReliefAutoSheet := (rsVal + 0) ? true : false
    IniRead, rnVal,          %ConfigFile%, App, ReliefNoFn, 1
    ReliefNoFn := (rnVal + 0) ? true : false
    IniRead, fxVal,          %ConfigFile%, App, FnCheatX, 0
    IniRead, fyVal,          %ConfigFile%, App, FnCheatY, 1000
    CheatPosX := CheatPosValid(fxVal) ? fxVal + 0 : 0
    CheatPosY := CheatPosValid(fyVal) ? fyVal + 0 : 1000
    ; Power-user knob: Smart Click hover-before-click pacing.
    ; Edit settings.ini [App] ClickDelayMs (100-1000, default
    ; 300) to tune click feel at the sim without a new build.
    IniRead, cdms,           %ConfigFile%, App, ClickDelayMs, 300
    cdms += 0
    if (cdms < 100 || cdms > 1000)
        cdms := 300
    ClickDelayMs := cdms
}

SaveSettings() {
    global ConfigFile, ActiveProfile, StartupProfile, SwapIK
    global ScrambleAutoPick, ScrambleDelaySec, ScrambleCountdown, ClickDelayMs, ShowFnCheat, CheatSizePct, CheatPosX, CheatPosY
    global CheatAdjusting, CheatAdjOrig, ReliefAutoSheet, ReliefNoFn
    IniWrite, %ActiveProfile%,  %ConfigFile%, App, ActiveProfile
    IniWrite, %StartupProfile%, %ConfigFile%, App, StartupProfile
    swapWrite := SwapIK ? 1 : 0
    IniWrite, %swapWrite%, %ConfigFile%, App, SwapIK
    spWrite := ScrambleAutoPick ? 1 : 0
    IniWrite, %spWrite%, %ConfigFile%, App, ScrambleAutoPick
    IniWrite, %ScrambleDelaySec%, %ConfigFile%, App, ScrambleDelay
    cdWrite := ScrambleCountdown ? 1 : 0
    IniWrite, %cdWrite%, %ConfigFile%, App, ScrambleCountdown
    IniWrite, %ClickDelayMs%, %ConfigFile%, App, ClickDelayMs
    fcWrite := ShowFnCheat ? 1 : 0
    IniWrite, %fcWrite%, %ConfigFile%, App, FnCheatSheet
    rsWrite := ReliefAutoSheet ? 1 : 0
    IniWrite, %rsWrite%, %ConfigFile%, App, ReliefSheet
    rnWrite := ReliefNoFn ? 1 : 0
    IniWrite, %rnWrite%, %ConfigFile%, App, ReliefNoFn
    ; While Size and Place is open only Lock it in saves its values.
    keep := (CheatAdjusting && IsObject(CheatAdjOrig)) ? CheatAdjOrig : {size: CheatSizePct, x: CheatPosX, y: CheatPosY}
    fsWrite := keep.size, fxWrite := keep.x, fyWrite := keep.y
    IniWrite, %fsWrite%, %ConfigFile%, App, FnCheatSize
    IniWrite, %fxWrite%, %ConfigFile%, App, FnCheatX
    IniWrite, %fyWrite%, %ConfigFile%, App, FnCheatY
}

LoadWindowPos(ByRef wx, ByRef wy) {
    global ConfigFile
    IniRead, wx, %ConfigFile%, App, WinX, CENTER
    IniRead, wy, %ConfigFile%, App, WinY, CENTER
}

SaveWindowPos() {
    global ConfigFile, MainWinTitle
    WinGetPos, wx, wy, , , %MainWinTitle%
    if (wx != "")
        IniWrite, %wx%, %ConfigFile%, App, WinX
    if (wy != "")
        IniWrite, %wy%, %ConfigFile%, App, WinY
}

; Settings windows keep their readable, DPI-scaled layout. A
; smaller display gets a scrollable viewport, not smaller text.
SettingsWorkArea(ByRef left, ByRef top, ByRef right, ByRef bottom, x := "", y := "") {
    SysGet, monitor, MonitorPrimary
    if (RegExMatch(x, "^-?\d+$") && RegExMatch(y, "^-?\d+$")) {
        SysGet, count, MonitorCount
        Loop, %count% {
            SysGet, area, MonitorWorkArea, %A_Index%
            if (x >= areaLeft && x < areaRight && y >= areaTop && y < areaBottom) {
                monitor := A_Index
                break
            }
        }
    }
    SysGet, area, MonitorWorkArea, %monitor%
    left := areaLeft, top := areaTop, right := areaRight, bottom := areaBottom
}

ShowSettingsWindow(name, hwnd, contentW, contentH, hidden := false, x := "", y := "") {
    global ScrollViews
    SettingsWorkArea(left, top, right, bottom, x, y)
    scale := A_ScreenDPI / 96
    viewW := Max(200, Min(contentW, Floor((right - left - 48) / scale)))
    viewH := Max(160, Min(contentH, Floor((bottom - top - 80) / scale)))
    ScrollViews[hwnd] := {w: Round(contentW * scale), h: Round(contentH * scale)}
    if (!RegExMatch(x, "^-?\d+$") || !RegExMatch(y, "^-?\d+$")) {
        x := left + 16
        y := top + 16
    }
    ; Construct hidden, position inside the work area, then show.
    ; Boot launches never flash a settings window.
    Gui, %name%:Show, Hide w%viewW% h%viewH% x%x% y%y%
    KeepWindowOnScreen(hwnd)
    UpdateSettingsScroll(hwnd)
    if (!hidden)
        Gui, %name%:Show
}

KeepWindowOnScreen(hwnd) {
    if (!hwnd)
        return
    oldDetect := A_DetectHiddenWindows
    DetectHiddenWindows, On
    WinGetPos, x, y, w, h, ahk_id %hwnd%
    if (w != "") {
        SettingsWorkArea(left, top, right, bottom, x + w // 2, y + h // 2)
        w := Min(w, right - left)
        h := Min(h, bottom - top)
        x := Max(left, Min(x, right - w))
        y := Max(top, Min(y, bottom - h))
        WinMove, ahk_id %hwnd%, , %x%, %y%, %w%, %h%
    }
    DetectHiddenWindows, %oldDetect%
}

UpdateSettingsScroll(hwnd) {
    global ScrollViews, ScrollUpdating
    if (ScrollUpdating || !ScrollViews.HasKey(hwnd))
        return
    ScrollUpdating := true
    try {
        ; A scrollbar changes the other axis's available space.
        ; Two passes settle both ranges after a resize.
        Loop, 2 {
            VarSetCapacity(rect, 16, 0)
            DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &rect)
            Loop, 2 {
                axis := A_Index - 1
                page := NumGet(rect, axis ? 12 : 8, "Int")
                extent := axis ? ScrollViews[hwnd].h : ScrollViews[hwnd].w
                VarSetCapacity(si, 28, 0)
                NumPut(28, si, 0, "UInt"), NumPut(0x17, si, 4, "UInt")
                DllCall("GetScrollInfo", "Ptr", hwnd, "Int", axis, "Ptr", &si)
                oldPos := NumGet(si, 20, "Int")
                newPos := Max(0, Min(oldPos, extent - page))
                NumPut(0, si, 8, "Int"), NumPut(extent - 1, si, 12, "Int")
                NumPut(page, si, 16, "UInt"), NumPut(newPos, si, 20, "Int")
                DllCall("SetScrollInfo", "Ptr", hwnd, "Int", axis, "Ptr", &si, "Int", true)
                if (oldPos != newPos)
                    DllCall("ScrollWindow", "Ptr", hwnd, "Int", axis ? 0 : oldPos - newPos
                        , "Int", axis ? oldPos - newPos : 0, "Ptr", 0, "Ptr", 0)
            }
        }
    } finally {
        ScrollUpdating := false
    }
}

SettingsScroll(wParam, lParam, msg, hwnd) {
    global ScrollViews
    ; lParam identifies a control scrollbar. Leave dropdowns,
    ; edit boxes and every other window's scrolling alone.
    if (lParam || !ScrollViews.HasKey(hwnd))
        return
    axis := (msg = 0x115) ? 1 : 0
    VarSetCapacity(si, 28, 0)
    NumPut(28, si, 0, "UInt"), NumPut(0x17, si, 4, "UInt")
    DllCall("GetScrollInfo", "Ptr", hwnd, "Int", axis, "Ptr", &si)
    oldPos := NumGet(si, 20, "Int")
    maxPos := Max(0, NumGet(si, 12, "Int") - NumGet(si, 16, "UInt") + 1)
    step := Round(40 * A_ScreenDPI / 96)
    page := Max(step, NumGet(si, 16, "UInt") - step)
    code := wParam & 0xFFFF
    if (code = 0)
        pos := oldPos - step
    else if (code = 1)
        pos := oldPos + step
    else if (code = 2)
        pos := oldPos - page
    else if (code = 3)
        pos := oldPos + page
    else if (code = 4 || code = 5)
        pos := NumGet(si, 24, "Int")
    else if (code = 6)
        pos := 0
    else if (code = 7)
        pos := maxPos
    else
        return 0
    pos := Max(0, Min(pos, maxPos))
    if (pos != oldPos) {
        NumPut(0x4, si, 4, "UInt"), NumPut(pos, si, 20, "Int")
        DllCall("SetScrollInfo", "Ptr", hwnd, "Int", axis, "Ptr", &si, "Int", true)
        DllCall("ScrollWindow", "Ptr", hwnd, "Int", axis ? 0 : oldPos - pos
            , "Int", axis ? oldPos - pos : 0, "Ptr", 0, "Ptr", 0)
    }
    return 0
}

SettingsWheel(wParam, lParam, msg, hwnd) {
    global ScrollViews
    root := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
    if (!ScrollViews.HasKey(root))
        return
    ; Let a focused list/edit control retain its normal wheel.
    if (hwnd != root) {
        WinGetClass, cls, ahk_id %hwnd%
        if (cls = "ComboBox" || cls = "Edit" || cls = "ComboLBox")
            return
    }
    delta := (wParam >> 16) & 0xFFFF
    if (delta & 0x8000)
        delta -= 0x10000
    axisMsg := (wParam & 0x4) ? 0x114 : 0x115 ; Shift = horizontal
    Loop, % Max(1, Abs(delta) // 40)
        SettingsScroll(delta > 0 ? 0 : 1, 0, axisMsg, root)
    return 0
}

; ============================================================
;  PROFILE I/O  (one file per profile)
; ============================================================
ScanProfileList() {
    global ProfilesDir, ProfileList
    ProfileList := []
    Loop, %ProfilesDir%\*.ini
    {
        SplitPath, A_LoopFileName, , , , baseName
        ProfileList.Push(baseName)
    }
    ; v5.3.0: a first run has no blank "Default" any more - the
    ; Basic Secondary preset (SeedPresetProfiles, right after) is the
    ; profile a new install starts on.
}

; v5.3.0 (Bruce: "make sure the basic setup the default is what we
; have been talking about"): a PC still on the blank "Default"
; profile that 5.2.x and older created at first run - no FN job, no
; custom tap, FN on Reset Aim - is moved to Basic Secondary once.
; Any profile with something in it is left exactly as it is.
MigrateBlankDefault() {
    global ActiveProfile, StartupProfile, ProfilesDir, AllBtnIds
    if (ActiveProfile != "Default" && StartupProfile != "Default")
        return false
    pf := ProfilesDir . "\Default.ini"
    if (FileExist(pf)) {
        IniRead, fnId, %pf%, Profile, FnButtonId, resetaim
        if (fnId != "resetaim")
            return false
        for i, id in AllBtnIds {
            IniRead, t, %pf%, Profile, %id%_Type, none
            IniRead, pk, %pf%, Profile, %id%_Primary, %A_Space%
            if ((t != "none" && t != "") || Trim(pk) != "")
                return false
        }
    }
    if (ActiveProfile = "Default")
        ActiveProfile := "Basic Secondary"
    if (StartupProfile = "Default")
        StartupProfile := "Basic Secondary"
    return true
}

; ============================================================
;  BUILT-IN PRESET: "Basic Secondary"
;
;  Matches the yellow print on the physical control box.
;  Ships with the app - select it from the dropdown and every
;  secondary works with zero programming:
;
;    FN + CLUB DOWN (K)  -> Clear View (b)
;    FN + CLUB UP   (I)  -> Clear View (b)   (same key: works
;                           whichever way the box's club buttons
;                           are wired, Swap ticked or not)
;    FN + TEE LEFT (C)   -> OB Rehit          (Smart Click)
;    FN + TEE RIGHT (V)  -> Green Grid (G)    (v5.4.1, Bruce)
;    FN + HEAT MAP (Y)   -> Club Throw (Shift+C)  (v5.4.1, Bruce:
;                           "a new thing people want for fun";
;                           not on a club button, so Clear View
;                           stays on both of them - see v5.0.9)
;    FN + AIM UP         -> Move Forward      (Smart Click)
;    FN + AIM DOWN       -> Move Back         (Smart Click)
;    FN + AIM LEFT       -> Next Option       (Smart Click)
;    FN + AIM RIGHT      -> Drop Ball / Rehit (Smart Click)
;  On GSPro 4's numbered relief panel the same buttons press keys
;  (see GSPRO 4 RELIEF SCREEN): Rehit's number + Enter, Enter,
;  the next number, and F / B on Flag Line.
;
;  Recreated automatically if its file is missing, so deleting
;  profiles\Basic Secondary.ini restores factory defaults.
;  User edits persist (the file exists, so it is not touched).
; ============================================================
IsPresetProfile(n) {
    return (n = "Basic Secondary")
}

SeedPresetProfiles() {
    global ProfilesDir, ProfileList, AllBtnIds
    pf := ProfilesDir . "\Basic Secondary.ini"
    ; ALWAYS rewritten at launch: the preset is hard-coded and
    ; self-heals no matter what happened to the file.
    FileDelete, %pf%
    IniWrite, resetaim, %pf%, Profile, FnButtonId
    for i, id in AllBtnIds
    {
        st := "none", sv := ""
        if (id = "clubdown" || id = "clubup") {
            st := "key",  sv := "b"
        } else if (id = "teeright") {
            st := "key",  sv := "g"
        } else if (id = "heatmap") {
            st := "key",  sv := "+c"
        } else if (id = "teeleft") {
            st := "ocr",  sv := "Rehit"
        } else if (id = "up") {
            st := "ocr",  sv := "MoveForward"
        } else if (id = "down") {
            st := "ocr",  sv := "MoveBack"
        } else if (id = "left") {
            st := "ocr",  sv := "NextOption"
        } else if (id = "right") {
            st := "ocr",  sv := "DropRehit"
        }
        IniWrite, %st%, %pf%, Profile, %id%_Type
        IniWrite, %sv%, %pf%, Profile, %id%_Value
        IniWrite, 0,   %pf%, Profile, %id%_X
        IniWrite, 0,   %pf%, Profile, %id%_Y
    }
    ; Add to the in-memory list if not present
    already := false
    for i, p in ProfileList
    {
        if (p = "Basic Secondary")
            already := true
    }
    if (!already)
        ProfileList.Push("Basic Secondary")
}

LoadProfile(profileName) {
    global ProfilesDir, BtnPrimary, AllBtnIds, BtnNames
    global FnButtonId, FnSendKey, SecType, SecValue, SecX, SecY
    global ProfPrimary, ProfileLoadNotes, ProfScreen
    pf := ProfilesDir . "\" . profileName . ".ini"
    IniRead, FnButtonId, %pf%, Profile, FnButtonId, resetaim
    if (!BtnPrimary.HasKey(FnButtonId) || FnButtonId = "mulligan")
        FnButtonId := "resetaim"
    FnSendKey := BtnPrimary[FnButtonId]
    SecType  := {}
    SecValue := {}
    SecX     := {}
    SecY     := {}
    ProfPrimary := {}
    ProfileLoadNotes := []
    for i, id in AllBtnIds
    {
        IniRead, st, %pf%, Profile, %id%_Type,  none
        IniRead, sv, %pf%, Profile, %id%_Value,
        IniRead, sx, %pf%, Profile, %id%_X,     0
        IniRead, sy, %pf%, Profile, %id%_Y,     0
        IniRead, sp, %pf%, Profile, %id%_Primary,
        if (st != "none" && st != "ERROR" && st != "") {
            ; v5.2.0: a hand-edited or imported entry that is not a
            ; plain key / known action is turned off, never sent.
            if (!SecondaryValid(st, sv)) {
                ProfileLoadNotes.Push(BtnNames[id] . ": saved FN function was not valid and is off")
            } else {
                SecType[id]  := st
                SecValue[id] := sv
                SecX[id]     := sx + 0
                SecY[id]     := sy + 0
            }
        }
        if (sp != "" && sp != "ERROR") {
            if (KeyValid(sp))
                ProfPrimary[id] := sp
            else
                ProfileLoadNotes.Push(BtnNames[id] . ": saved tap key was not valid; the box print is used")
        }
    }
    ; v5.4.1: the profile's own screen layouts (none = the Basic ones)
    ProfScreen := {}
    if (!IsPresetProfile(profileName)) {
        for i, scr in ScreenIds() {
            r := ScreenReadSection(pf, scr)
            if (!IsObject(r))
                continue
            ProfScreen[scr] := r.map
            for k, note in r.bad
                ProfileLoadNotes.Push(note)
        }
    }
    ; v5.4.1: the profile's own labels
    global ProfLabel
    ProfLabel := {}
    if (!IsPresetProfile(profileName)) {
        r := LabelsRead(pf)
        if (IsObject(r)) {
            ProfLabel := r.map
            for k, note in r.bad
                ProfileLoadNotes.Push(note)
        }
    }
}

SaveProfile(profileName) {
    global ProfilesDir, AllBtnIds, FnButtonId, SecType, SecValue, SecX, SecY, ProfPrimary, ProfScreen
    pf := ProfilesDir . "\" . profileName . ".ini"
    ; v5.4.1: screen layouts - a section only for a screen this profile
    ; changed (a profile without any stays as it was)
    for i, scr in ScreenIds()
        ScreenWriteSection(pf, scr, (IsObject(ProfScreen) && ProfScreen.HasKey(scr)) ? ProfScreen[scr] : "")
    global ProfLabel
    LabelsWrite(pf, ProfLabel)
    IniWrite, %FnButtonId%, %pf%, Profile, FnButtonId
    for i, id in AllBtnIds
    {
        st := SecType.HasKey(id)  ? SecType[id]  : "none"
        sv := SecValue.HasKey(id) ? SecValue[id] : ""
        sx := SecX.HasKey(id)     ? SecX[id]     : 0
        sy := SecY.HasKey(id)     ? SecY[id]     : 0
        sp := ProfPrimary.HasKey(id) ? ProfPrimary[id] : ""
        IniWrite, %st%, %pf%, Profile, %id%_Type
        IniWrite, %sv%, %pf%, Profile, %id%_Value
        IniWrite, %sx%, %pf%, Profile, %id%_X
        IniWrite, %sy%, %pf%, Profile, %id%_Y
        ; A custom tap is written only when there is one, so profiles
        ; without custom taps (and the presets) stay byte-identical.
        if (sp != "") {
            IniWrite, %sp%, %pf%, Profile, %id%_Primary
        } else {
            IniRead, had, %pf%, Profile, %id%_Primary, %A_Space%
            if (had != "")
                IniDelete, %pf%, Profile, %id%_Primary
        }
    }
}

ResetProfile() {
    global FnButtonId, FnSendKey, SecType, SecValue, SecX, SecY, BtnPrimary, ProfPrimary, ProfileLoadNotes
    FnButtonId := "resetaim"
    FnSendKey  := BtnPrimary["resetaim"]
    SecType  := {}
    SecValue := {}
    SecX     := {}
    SecY     := {}
    ProfPrimary := {}
    global ProfScreen, ProfLabel
    ProfScreen := {}
    ProfLabel := {}
    ProfileLoadNotes := []
}

; ============================================================
;  AUTO-START via Windows Startup folder shortcut
;
;  Puts a "BARemapper.lnk" shortcut into:
;    %AppData%\Microsoft\Windows\Start Menu\Programs\Startup
;
;  Windows always runs everything in that folder at login.
;  This is more reliable and more user-visible than the
;  registry Run key (which can be silently blocked by AV,
;  Windows startup-app filtering, or other gatekeeping).
;  The user can navigate to the Startup folder in Explorer
;  and see the shortcut directly.
; ============================================================
StartupLink() {
    return A_Startup . "\BARemapper.lnk"
}

IsAutoStart() {
    return FileExist(StartupLink()) ? true : false
}

SetAutoStart(enable) {
    global RegistryRunKey, RegistryRunName
    link := StartupLink()

    ; Always remove any legacy Run-key entry from earlier versions
    ; so the two methods don't fight each other.
    RegDelete, %RegistryRunKey%, %RegistryRunName%

    if (enable) {
        if (A_IsCompiled) {
            ; Compiled .exe - direct shortcut to the exe with /startup arg
            FileCreateShortcut, %A_ScriptFullPath%, %link%, %A_ScriptDir%, /startup, BA Custom Control Box Remapper
        } else {
            ; Uncompiled .ahk - shortcut to AutoHotkey.exe with script as arg
            args := """" . A_ScriptFullPath . """ /startup"
            FileCreateShortcut, %A_AhkPath%, %link%, %A_ScriptDir%, %args%, BA Custom Control Box Remapper
        }
        EnsureStartupApproved()
    } else {
        if FileExist(link)
            FileDelete, %link%
    }
}

; Windows keeps its OWN enabled/disabled flag for every startup
; item (the Task Manager "Startup apps" list), stored under
; StartupApproved and keyed by the shortcut NAME.  Once marked
; disabled there, the item stays suppressed even if the .lnk is
; deleted and recreated and the exe replaced - a silent, sticky
; boot blocker.  When autostart is ON we verify the flag and
; re-enable it if Windows has it off (first byte 02 = enabled).
EnsureStartupApproved() {
    keyPath := "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder"
    RegRead, apVal, %keyPath%, BARemapper.lnk
    if (ErrorLevel)
        return   ; no entry = default enabled
    if (SubStr(apVal, 1, 2) = "02")
        return   ; already enabled
    RegWrite, REG_BINARY, %keyPath%, BARemapper.lnk, 020000000000000000000000
    if (!ErrorLevel)
        TrayTip, BA Remapper, Windows had "Start with Windows" DISABLED in Startup apps - re-enabled it. It will now run at boot., 8, 2
    else
        TrayTip, BA Remapper, Windows has this app DISABLED under Task Manager > Startup apps. Please right-click it there and choose Enable., 10, 3
}

; Refresh the shortcut on every launch so its target stays
; current if the user moved the .exe to a new folder.  If it
; was pointing at a DIFFERENT copy (old download, deleted
; file), say so - a silently healed shortcut looks like a
; random boot failure from the outside.
RefreshAutoStartPath() {
    if (!IsAutoStart())
        return
    link := StartupLink()
    oldTarget := ""
    FileGetShortcut, %link%, oldTarget
    SetAutoStart(true)
    if (A_IsCompiled && oldTarget != "" && oldTarget != A_ScriptFullPath)
        TrayTip, BA Remapper, Start with Windows was pointing at a different copy - now fixed to this one. Keep the exe at one permanent location., 8, 2
}

; ============================================================
;  KEY HANDLERS
;
;  Triple-layer FN detection:
;    1. Software flag (FnIsDown) - fast normal case
;    2. Physical state check - catches dropped wireless events
;    3. 80ms grace window - catches very brief flicker
;  Any one true -> secondary fires.
; ============================================================
HandleBoxKeyDown(keyName) {
    global KeyToBtnId, FnButtonId, FnIsDown, FnUsedAsModifier
    global FnLastDownTime, BtnPrimary, OcrBusy, ActiveProfile
    btnId := KeyToBtnId[keyName]
    if (btnId = "")
        return
    ups := BoxUps(btnId)
    ; v5.2.0: Builder test mode shows the press instead of sending it;
    ; typing in this app's own text boxes gets the plain key.
    if (BuilderTestActive()) {
        BuilderTestKey(btnId, true)
        return
    }
    if (OwnTextFocus()) {
        Send, {Blind}{%keyName%}
        return
    }

    if (btnId = FnButtonId) {
        ; Windows repeats a held key. A repeated FN-down must
        ; not forget that a secondary already used this hold,
        ; or releasing FN would also fire Reset Aim afterward.
        if (FnIsDown)
            return
        ; Key trace (Smart Click profiles only): every FN and
        ; button event lands in ocr_trace.txt, so a press that
        ; never reached a Smart Click shows exactly why.
        if (!FnIsDown && AnyOcrSecondary())
            OcrTrace("key FN (" . keyName . ") down  [profile: " . ActiveProfile . "]")
        FnIsDown := true
        FnUsedAsModifier := false
        FnLastDownTime := A_TickCount
        CheatStart()
        ; Prefetch: start reading the GSPro menu NOW, so by the
        ; time the arrow lands (~half a second later for a human)
        ; the scan is already cached and the click is instant.
        if (AnyOcrSecondary() && !OcrBusy)
            SetTimer, OcrPrefetch, -1
        return
    }

    fnHeld := FnIsDown
    if (!fnHeld)
        fnHeld := FnPhysicallyHeld()
    if (!fnHeld && FnLastDownTime > 0 && (A_TickCount - FnLastDownTime < 80))
        fnHeld := true

    if (fnHeld) {
        FnUsedAsModifier := true
        if (AnyOcrSecondary())
            OcrTrace("key " . keyName . " (" . btnId . ") down with FN held")
        ; (v5.4.1: FN on GSPro's SCOUT bar does the profile's FN jobs;
        ; turning and zooming have their own buttons there)
        FireSecondary(btnId)
        return
    }

    ; v5.3.0: on GSPro 4's relief list the relief buttons work without
    ; FN; on the scramble screen the bottom row picks a card.  A button
    ; held down after such a press stays quiet: its auto-repeat must
    ; not become its own key (an aim move) once the screen has closed.
    ; v5.4.3: "held" is no key-up since that press began.  Until then
    ; the mark was made after the job and taken away by the key-up; a
    ; job takes 0.1 s or more, a tap is let go in that time, so the mark
    ; stayed behind and the next press of that button within 0.6 s was
    ; dropped as still held - every second tap (Bruce, 2026-12-22:
    ; "kinda hit or miss").
    global ScreenJobHeld
    m := ScreenJobHeld[btnId]
    if (IsObject(m) && m.ups = ups && (ScoutHoldIsDown(btnId) || A_TickCount - m.at < 600)) {
        m.at := A_TickCount
        ScoutHoldRepeat(btnId)
        return
    }
    m := ScreenJobHeld[btnId] := {ups: ups, at: A_TickCount}
    if (ScreenPress(btnId, ups)) {
        m.at := A_TickCount
        return
    }
    ScreenJobHeld.Delete(btnId)
    pk := BoxTapKey(btnId)
    if (AnyOcrSecondary())
        OcrTrace("key " . keyName . " (" . btnId . ") down, FN not held -> sent " . pk)
    if (pk != "") {
        GsproToFront()
        SendTapKey(pk)
        ; v5.4.0: J opens GSPro's SCOUT - its bar is looked for now
        if (pk = "j")
            ScoutAskNow()
    }
}

; A press on one of the three screens (relief list, scramble cards,
; SCOUT): true = that screen's job was done (or the layout says
; nothing).  The FN button's job is done by its tap (on release).
; ups: how often the button had come up when this press began (BoxUps).
ScreenPress(btnId, ups := "") {
    return ReliefNoFnPress(btnId) || ScrambleBoxPress(btnId) || ScoutPress(btnId, ups)
}

BoxUps(btnId) {
    global BoxKeyUps
    return BoxKeyUps.HasKey(btnId) ? BoxKeyUps[btnId] : 0
}

HandleBoxKeyUp(keyName) {
    global KeyToBtnId, FnButtonId, FnIsDown, FnUsedAsModifier
    global FnLastDownTime, BtnPrimary
    global BoxKeyUps, ScoutHeld
    btnId := KeyToBtnId[keyName]
    if (btnId = "")
        return
    BoxKeyUps[btnId] := BoxUps(btnId) + 1
    if (BuilderTestActive()) {
        BuilderTestKey(btnId, false)
        return
    }
    if (ScoutHeld.Count())
        ScoutHoldStep()             ; a key held down on the SCOUT bar comes up now
    if (btnId = FnButtonId) {
        CheatFnReleased()
        if (AnyOcrSecondary())
            OcrTrace("key FN (" . keyName . ") up" . (FnUsedAsModifier ? "" : " - tapped alone, sent its own key"))
        if (!FnUsedAsModifier && !OwnTextFocus() && !ScreenPress(btnId, BoxUps(btnId) - 1)) {
            pk := BoxTapKey(btnId)
            if (pk != "") {
                GsproToFront()
                SendTapKey(pk)
            }
        }
        FnIsDown := false
        FnUsedAsModifier := false
        FnLastDownTime := 0
    }
}

FireSecondary(btnId) {
    global SecType, SecValue, SecX, SecY, SETTLE_MS
    if (!SecType.HasKey(btnId) || SecType[btnId] = "" || SecType[btnId] = "none") {
        if (AnyOcrSecondary())
            OcrTrace("  nothing assigned to " . btnId . " with FN on this profile")
        return
    }
    stype := SecType[btnId]
    if (stype = "key") {
        sval := SecValue[btnId]
        if (sval != "") {
            sent := SendSecondaryKey(sval)
            OcrTrace("secondary " . btnId . " -> " . sval . (sent ? " sent (held keypress)" : " not sent (GSPro not focused)"))
        }
    }
    else if (stype = "seq") {
        ; v5.2.0 Key Sequence: each key a held press into GSPro,
        ; the set pause between them.
        q := SeqParse(SecValue[btnId])
        if (IsObject(q)) {
            for i, k in q.keys {
                if (i > 1)
                    Sleep, % q.pause
                if (!SendSecondaryKey(k))
                    break
            }
            OcrTrace("secondary " . btnId . " -> key sequence " . SecValue[btnId])
        }
    }
    else if (stype = "click") {
        ; Taught positions are captured AND clicked in physical
        ; pixels (DpiGetCursor / DpiClickAt) so display scaling
        ; can never shift them.
        DpiClickAt(SecX[btnId], SecY[btnId])
        Sleep, 80
        ParkMouse()
    }
    else if (stype = "ocr") {
        OcrTrace("secondary fired: " . btnId . " -> " . SecValue[btnId])
        SmartAction(SecValue[btnId])
    }
}

; v5.3.0 (Bruce: "make sure ... the gspro screen has to be in focus"):
; a box tap goes to GSPro.  If GSPro is open but another window is in
; front, GSPro is brought forward first (about 0.1-0.3 s, only then);
; with GSPro already in front this is one quick check.  Never when
; GSPro is not open, never from the Remapper's own windows (typing
; there gets plain keys before this point), never while a GSPro
; window is minimized by the player.
GsproToFront() {
    global GSProWinNeedle, GSProWinExclude
    h := DllCall("GetForegroundWindow", "Ptr")
    if (h) {
        if (GsproIsGame(h))
            return true
        WinGet, fpid, PID, ahk_id %h%
        if (fpid = DllCall("GetCurrentProcessId"))
            return false
    }
    game := GsproWinRect(GSProWinNeedle, GSProWinExclude)
    if (!game.found)
        return false
    g := game.hwnd
    WinGet, mm, MinMax, ahk_id %g%
    if (mm = -1)
        return false
    WinActivate, ahk_id %g%
    ; a short wait loop, not WinWaitActive (no ErrorLevel: it would
    ; throw if this ever runs inside a try)
    t0 := A_TickCount
    while (!WinActive("ahk_id " . g) && A_TickCount - t0 < 600)
        Sleep, 20
    ok := WinActive("ahk_id " . g) ? true : false
    ; for support: which window was taken as the game (the other
    ; program's title is not written down)
    OcrTrace("box press: GSPro " . (ok ? "brought to the front" : "did not come to the front") . " - " . WinNote(g) . "; in front was " . (h ? WinNote(h, false) : "nothing"))
    return ok
}

; Frame-polled game input can miss an instantaneous SendInput
; down/up between frames. Match a
; deliberate physical tap, and focus the same GSPro game window
; Smart Clicks use. Only FN hotkeys use this path.
SendSecondaryKey(keys) {
    global GSProWinNeedle, GSProWinExclude
    game := GsproWinRect(GSProWinNeedle, GSProWinExclude)
    if (!game.found) {
        ShowGsproTip("FN hotkey: open GSPro first", 1800)
        return false
    }
    h := game.hwnd
    if (!WinActive("ahk_id " . h)) {
        WinActivate, ahk_id %h%
        ; v5.4.1: a short wait loop, not WinWaitActive - the same as
        ; GsproToFront, for the reason given there (WinWaitActive sets
        ; ErrorLevel when GSPro is slow to come forward, which inside a
        ; try can become an exception).  Same 0.6 s, same result.
        t0 := A_TickCount
        while (!WinActive("ahk_id " . h) && A_TickCount - t0 < 600)
            Sleep, 20
    }
    if (!WinActive("ahk_id " . h))
        return false
    oldDelay := A_KeyDelay
    oldDuration := A_KeyDuration
    try {
        SetKeyDelay, 15, 60
        ; Explicit SendEvent is required: SendMode Input ignores
        ; SetKeyDelay. Braced keys and Ctrl+M still use the normal
        ; AutoHotkey key syntax and always release after the tap.
        SendEvent, %keys%
    } finally {
        SetKeyDelay, %oldDelay%, %oldDuration%
    }
    return true
}

; ============================================================
;  GSPRO 4 RELIEF SCREEN  (v5.1.6)
;
;  GSPro 4 (Nov 2026) shows water / OB relief as a numbered list
;  in a panel at the top left - "RELIEF OPTIONS" (water: 1 Lateral
;  Drop, 2 Flag Line, 3 Rehit) or "YOUR OPTIONS" (OB: 1 Rehit, and
;  2 Mulligan when mulligans are on).  A number key picks a choice
;  (it turns blue), Enter takes it, and with Flag Line picked B / F
;  move the drop further back / closer.  Bruce's ruling: the box
;  keeps its printed meaning, nothing more advanced - the mouse
;  and keyboard are there for that.
;
;  Every Smart Click press goes through SmartAction: a small read
;  of the panel corner (left 30%, top 50% of the GSPro window, 2x
;  below 1300px tall like the scramble read) decides which GSPro
;  is on screen.  A choice is a CAPITALS title with its detail line
;  ("... yd to pin", "From your last spot", "Replay the shot")
;  right under it, numbered top to bottom.  The highlighted choice
;  is read from the pixels (its card is blue).  No panel -> nothing
;  is sent (v5.3.0: the older menu's reading was removed).
; ============================================================
SmartAction(actionId) {
    global ReliefLast, OcrBusy, PendingOcrAction, PendingOcrSince
    rel := ReliefLast
    age := IsObject(rel) ? A_TickCount - rel.at : 99999
    fresh := (age <= 1500 && IsObject(rel) && !rel.used && !rel.gone)     ; a read a closing press used, or of a list that was closing, is never used twice
    ; A remembered panel may have been closed with the mouse: unless
    ; the read is brand new, a highlighted choice must still be there.
    if (fresh && rel.found && age > 400 && ReliefSelected(rel) = 0)
        fresh := false
    if (!fresh) {
        OcrStaleCheck()
        if (OcrBusy) {
            PendingOcrAction := actionId
            PendingOcrSince := A_TickCount
            SetTimer, OcrDeferred, -60
            OcrTrace("press " . actionId . " deferred (scan in flight)")
            return
        }
        OcrLockTake()
        try {
            rel := ReliefProbe()
        } catch appErr {
            LogAppError("ReliefProbe", appErr)
            rel := ""
        }
        OcrBusy := false
    }
    if (IsObject(rel) && rel.found) {
        ReliefRun(actionId, rel)
        return
    }
    ; v5.3.0: GSPro 4 only (Bruce, 2026-11-27: "we shouldent need any
    ; of the old gspro stuff anymore").  The older relief menu's
    ; reading and learned click spots are gone.
    OcrTrace("press " . actionId . ": no GSPro 4 relief list on screen - nothing sent")
    ShowGsproTip(YellowOcrName(actionId) . " - works on GSPro 4's relief list", 1800)
}

; v5.2.0 actions that exist only on GSPro 4's relief list
ReliefOnlyAction(actionId) {
    return (SubStr(actionId, 1, 6) = "Relief")
}

; ------------------------------------------------------------
;  RELIEF WATCH  (v5.3.0, Bruce 2026-11-27: "the cool cheat sheet
;  comes up when it sees the right screen for it - either OB or the
;  hazard"; "the only thing we would need FN for would be the clear
;  view")
;
;  Cheap on purpose: while mapping is on and GSPro's picture is on
;  screen (in front, or uncovered behind a click on another screen),
;  about three times a second ReliefLook copies 64 x 24
;  pixels of GSPro's panel corner in one go - no OCR, no text.
;  GSPro 4's relief panel is a solid dark navy block (R11 G17 B31)
;  with its cards on it; a round has little of that colour there
;  (Bruce's water and OB screenshots: 21-56% of the look, also with
;  the UI 20% smaller or bigger or 15% darker or brighter; his round
;  screenshots: 9% at most).  Seen twice in a row -> ONE OCR read
;  of the panel (ReliefProbe - the same read an FN press makes)
;  confirms the list.  Then the cheat sheet comes up by itself and
;  the box's relief buttons work without FN.  The panel gone (two
;  looks) -> everything is back to normal at once.
;
;  Every size is a share of the game picture's height, from its top
;  left corner, so any resolution, Windows scale, window size or
;  number of screens reads the same (the panel is anchored there).
; ------------------------------------------------------------

; The GSPro game window when its picture can be seen, else found:
; false.  In front: one check of the window in front, nothing else.
; Another program clicked last (Bruce, 2026-11-27: "most of us sim
; golfers have 2 or 3 screens"): the game window is still watched as
; long as nothing covers it, so the sheet comes up by itself and the
; first box press does that screen's job.  front: true / false.
ReliefWatchWin() {
    global GSProWinNeedle, GSProWinExclude, WatchGameHwnd, WatchGameSeek
    h := DllCall("GetForegroundWindow", "Ptr")
    if (h && WatchIsGame(h)) {
        win := WatchClient(h)
        if (win.found) {
            win.front := true
            WatchNoteGame(win)
            return win
        }
    }
    ; Not in front.  The game window is looked up (a walk through
    ; the open windows) at most every 2 s; in between only this one
    ; window is checked.
    g := WatchGameHwnd
    if (A_TickCount >= WatchGameSeek || (g && (!DllCall("IsWindow", "Ptr", g) || !WatchIsGame(g)))) {
        WatchGameSeek := A_TickCount + 2000
        found := GsproWinRect(GSProWinNeedle, GSProWinExclude)
        g := WatchGameHwnd := found.found ? found.hwnd : 0
    }
    if (!g || !DllCall("IsWindowVisible", "Ptr", g) || DllCall("IsIconic", "Ptr", g))
        return {found: false}
    win := WatchClient(g)
    if (!win.found || !WatchUncovered(win))
        return {found: false}
    win.front := false
    WatchNoteGame(win)
    return win
}

; v5.4.2, for support: once per GSPro window (and when it changes
; size or place), the trace says which window the watch follows, where
; and on a screen at which Windows scale.
WatchNoteGame(win) {
    static last := ""
    k := win.hwnd . "|" . win.x . "," . win.y . "," . win.w . "x" . win.h
    if (k = last)
        return
    last := k
    if (AnyOcrSecondary())
        OcrTrace("screen watch: GSPro is " . WinNote(win.hwnd) . ", picture " . win.w . "x" . win.h . " at " . win.x . "," . win.y . " on a screen at " . ScreenScaleAt(win.x + win.w // 2, win.y + win.h // 2) . "%; screens: " . ScreensNote())
}

; The GSPro game window (see WHICH WINDOW IS GSPRO).
WatchIsGame(h) {
    return GsproIsGame(h)
}

; A window's picture (client area) on the screen: {found, hwnd, x, y,
; w, h}.  Not GSPro's small connector or a minimized window.
WatchClient(h) {
    VarSetCapacity(rc, 16, 0), VarSetCapacity(pt, 8, 0)
    if (!DllCall("GetClientRect", "Ptr", h, "Ptr", &rc) || !DllCall("ClientToScreen", "Ptr", h, "Ptr", &pt))
        return {found: false}
    cw := NumGet(rc, 8, "Int"), ch := NumGet(rc, 12, "Int")
    if (cw < 640 || ch < 400)
        return {found: false}
    return {found: true, hwnd: h, x: NumGet(pt, 0, "Int"), y: NumGet(pt, 4, "Int"), w: cw, h: ch}
}

; Is the game picture uncovered where the watch looks (the relief
; panel's corner and the scramble card strip)?  Six points: the
; window Windows would hand a click to there must be the game.  No
; message is sent to any program and nothing is read from the screen.
; Click-through pictures (this program's sheet and card frame, a
; graphics card's overlay) and this program's own tips do not count.
WatchUncovered(win) {
    static pts := [[0.05, 0.10, 1], [0.25, 0.18, 1], [0.45, 0.27, 1], [0.25, 0.62, 0], [0.50, 0.72, 0], [0.75, 0.82, 0]]
    own := DllCall("GetCurrentProcessId")
    for i, p in pts {
        x := win.x + Round((p[3] ? win.h : win.w) * p[1]), y := win.y + Round(win.h * p[2])
        top := DllCall("WindowFromPoint", "Int64", (x & 0xFFFFFFFF) | (y << 32), "Ptr")
        root := top ? DllCall("GetAncestor", "Ptr", top, "UInt", 2, "Ptr") : 0
        if (root = win.hwnd)
            continue
        if (!root)
            return false
        WinGet, ex, ExStyle, ahk_id %root%
        if (ex & 0x20)
            continue
        WinGet, rpid, PID, ahk_id %root%
        WinGet, st, Style, ahk_id %root%
        if (rpid = own && !(st & 0xC00000))
            continue
        return false
    }
    return true
}

; GSPro's picture is there for the sheet and the box: its window is
; in front, or the screen watch has just seen it uncovered (another
; program was clicked last, on another screen).
GsproShown(hwnd) {
    global WatchSeenHwnd, WatchSeenTick
    if (!hwnd)
        return false
    if (WinActive("ahk_id " . hwnd))
        return true
    return (WatchSeenHwnd = hwnd && A_TickCount - WatchSeenTick < 3000)
}

; Some pixel rows of the screen (or srcDC): ONE 1:1 copy of the band
; from the first row to the last (x0..x0+w), read back row by row.
; Every screen copy has a fixed cost (on the test PC a stretched copy
; took 0.8 s and a copy per row added up), so a look makes exactly
; one.  {ok, bits, w, off: [byte offset of each row]} + handles;
; ScreenRowsFree releases them.
ScreenRows(srcDC, x0, w, ys) {
    y0 := ys[1], y1 := ys[ys.MaxIndex()]
    h := y1 - y0 + 1
    VarSetCapacity(bi, 40, 0)
    NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int")
    NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
    bits := 0
    screenDC := 0
    if (!srcDC)
        srcDC := screenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
    mdc := DllCall("CreateCompatibleDC", "Ptr", srcDC, "Ptr")
    dib := DllCall("CreateDIBSection", "Ptr", mdc, "Ptr", &bi, "UInt", 0, "Ptr*", bits, "Ptr", 0, "UInt", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", mdc, "Ptr", dib, "Ptr")
    ok := (dib && bits && h > 0 && DllCall("BitBlt", "Ptr", mdc, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", srcDC, "Int", x0, "Int", y0, "UInt", 0x00CC0020))
    if (screenDC)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", screenDC)
    off := []
    for i, y in ys
        off.Push((y - y0) * w * 4)
    return {ok: ok, bits: bits, w: w, off: off, rows: ys.MaxIndex(), mdc: mdc, dib: dib, old: old}
}

; One 1:1 copy of a screen rectangle (a single BitBlt), freed with
; ScreenRowsFree.  {ok, bits, w, rows, x, y}.
ScreenBlock(x, y, w, h, srcDC := 0) {
    VarSetCapacity(bi, 40, 0)
    NumPut(40, bi, 0, "UInt"), NumPut(w, bi, 4, "Int"), NumPut(-h, bi, 8, "Int")
    NumPut(1, bi, 12, "UShort"), NumPut(32, bi, 14, "UShort")
    bits := 0
    sdc := srcDC ? srcDC : DllCall("GetDC", "Ptr", 0, "Ptr")
    mdc := DllCall("CreateCompatibleDC", "Ptr", sdc, "Ptr")
    dib := DllCall("CreateDIBSection", "Ptr", mdc, "Ptr", &bi, "UInt", 0, "Ptr*", bits, "Ptr", 0, "UInt", 0, "Ptr")
    old := DllCall("SelectObject", "Ptr", mdc, "Ptr", dib, "Ptr")
    ok := dib && bits && DllCall("BitBlt", "Ptr", mdc, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", sdc, "Int", x, "Int", y, "UInt", 0x00CC0020)
    if (!srcDC)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", sdc)
    return {ok: ok, bits: bits, w: w, rows: h, x: x, y: y, mdc: mdc, dib: dib, old: old}
}

; A pixel of a ScreenBlock in GetPixel's 0x00BBGGRR form (-1 outside).
ScreenBlockPixel(blk, x, y) {
    x -= blk.x, y -= blk.y
    if (!blk.ok || x < 0 || y < 0 || x >= blk.w || y >= blk.rows)
        return -1
    c := NumGet(blk.bits + 0, (y * blk.w + x) * 4, "UInt")
    return ((c >> 16) & 0xFF) | (c & 0xFF00) | ((c & 0xFF) << 16)
}

ScreenRowsFree(o) {
    DllCall("SelectObject", "Ptr", o.mdc, "Ptr", o.old, "Ptr")
    DllCall("DeleteObject", "Ptr", o.dib)
    DllCall("DeleteDC", "Ptr", o.mdc)
}

; One look at the panel corner: share of panel-navy, card-navy and
; highlight-blue pixels in 64 samples on each of 6 rows (0.08 to 0.28
; heights down) of the area 0.50 heights wide from the left edge.
; up = the relief panel is there.  srcDC (tests): a DC holding a
; screenshot.  The colour families are wide on purpose (any
; brightness, HDR, a UI 20% bigger or smaller than Bruce's screens):
; his relief screens give 21-56% navy, his round screens at most 9%;
; one OCR read decides anyway.
ReliefLook(win, srcDC := 0) {
    res := {panel: 0, card: 0, blue: 0, flat: 0, up: false, any: false, bins: "", lum: ""}
    w := Min(Round(win.h * 0.50), win.w)
    if (w < 64 || win.h < 100)
        return res
    ys := []
    for i, f in [0.08, 0.12, 0.16, 0.20, 0.24, 0.28]
        ys.Push(win.y + Round(win.h * f))
    o := ScreenRows(srcDC, win.x, w, ys)
    panel := 0, card := 0, blue := 0, flat := 0, n := 0
    bins := [], lums := []
    if (o.ok) {
        rows := o.rows
        Loop, % rows {
            ri := A_Index
            row := o.off[ri]
            ; the pixel two rows away, inside the copied band
            vert := (ri = rows) ? -2 * w * 4 : 2 * w * 4
            ; each row in 8 parts of 8 samples
            Loop, 8 {
                gi := A_Index, ls := 0, fl := 0
                Loop, 8 {
                    xi := Floor(((gi - 1) * 8 + A_Index - 0.5) * w / 64)
                    at := row + xi * 4
                    c := NumGet(o.bits + 0, at, "UInt")
                    b := c & 0xFF, g := (c >> 8) & 0xFF, r := (c >> 16) & 0xFF
                    if (r <= 50 && g <= 50 && b <= 50 && b >= 18 && b - r >= 10 && b - g >= 6)
                        panel += 1      ; the panel's dark navy (R11 G17 B31)
                    else if (r >= 8 && r <= 48 && g >= 16 && g <= 60 && b >= 34 && b <= 90 && b - r >= 16 && b - g >= 10)
                        card += 1       ; a card (R24 G33 B53)
                    else if (b - r >= 50 && b > 70 && g > 30)
                        blue += 1       ; the highlighted card
                    lum := r * 77 + g * 150 + b * 29
                    ls += lum
                    ; Without colours (Bruce, 2026-11-28: "id rather not rely
                    ; heavily on exact colors"): a dark pixel that looks the
                    ; same two pixels across and down is a panel's flat
                    ; paint, whatever its shade; scenery has grain.  Every
                    ; other sample is asked (4 in a part).
                    if ((A_Index & 1) && lum <= 25600) {
                        c2 := NumGet(o.bits + 0, at + vert + ((xi + 2 < w) ? 8 : -8), "UInt")
                        if (Abs((c2 & 0xFF) - b) <= 8 && Abs(((c2 >> 8) & 0xFF) - g) <= 8 && Abs(((c2 >> 16) & 0xFF) - r) <= 8)
                            fl += 1
                    }
                }
                bins.Push(fl), lums.Push(ls >> 8)
                flat += fl
            }
        }
        n := rows * 64
    }
    ScreenRowsFree(o)
    if (!n)
        return res
    res.panel := panel / n, res.card := card / n, res.blue := blue / n, res.flat := flat * 2 / n, res.bins := bins, res.lum := lums
    ; up: GSPro 4's own panel colours.  any: those, or dark flat paint
    ; there in any colour, 6% of the samples asked (the smallest list,
    ; OB with one choice, gives 14% or more on Bruce's screenshots at
    ; four sizes and in every recolouring tried; scenery by day gives
    ; none) - the screen watch reads the corner then, and only the
    ; words read decide what it is.
    res.up := (res.panel >= 0.06 && res.panel + res.card + res.blue >= 0.18)
    res.any := res.up || res.flat >= 0.06
    return res
}

; Has the screen changed between two looks?  No colour is expected of
; it: a look is compared with an earlier look at the same place, part
; by part (8 samples each).  A part differs when its brightness moved
; by 8 levels on average - one sample going from paint to a letter
; does that; pixel noise of 12 levels either way did not, on any of
; Bruce's screenshots.
; gate (the panel corner): only parts that are flat dark paint in
; either look count (2 of the 4 samples asked) - a panel, a board -
; so the sky and the trees moving behind them are not "the screen
; changing"; there a part also differs when its flat paint came or
; went (3 of 4).
; Returns the number of parts that differ.  Tried on Bruce's
; screenshots at four to six sizes, as they are and recoloured 17
; ways: the relief list in place of the round's board changes 7 parts
; or more of the corner (3 count as a change; pixel noise on a board
; changes 1 at most), cards coming up change 3 parts or more of the
; strip (2 count; pixel noise changes none).
LookChanged(a, b, gate := true) {
    if (!IsObject(a) || !IsObject(b) || !IsObject(a.lum) || !IsObject(b.lum) || a.lum.Length() != b.lum.Length())
        return 0
    n := 0
    Loop, % a.lum.Length() {
        if (gate) {
            fa := a.bins[A_Index], fb := b.bins[A_Index]
            if (fa < 2 && fb < 2)
                continue
            if (Abs(fa - fb) >= 3) {
                n += 1
                continue
            }
        }
        if (Abs(a.lum[A_Index] - b.lum[A_Index]) >= 64)
            n += 1
    }
    return n
}

; A read that a CHANGED picture asked for found nothing.  How long
; until the next changed picture may be read (the same picture waits
; longer anyway, see the watches)?  The first two such reads in a row
; are free - a list or the cards coming up in steps are read at once -
; then 1.5, 3, 6 and at most 12 s, so a screen that keeps changing
; without ever showing a list (dark clouds moving behind the board)
; costs one read in 12 s.  st: {n, at}.
WatchHold(st) {
    st.n := (st.at && A_TickCount - st.at < 20000) ? st.n + 1 : 1
    st.at := A_TickCount
    return (st.n <= 2) ? 0 : Min(12000, 1500 * (2 ** (st.n - 3)))
}

; ---- The print that was read, as light and dark (v5.3.0) ----
; Whether a list or the cards are STILL on screen is not asked of
; colours: the words that were read are looked for where they were.
; A word's place gives 48 marks - along two rows of its box, which
; pixels are on the lighter side.  The same word on another colour
; (the highlight moved, another display setting) gives the same
; marks; the word gone gives others.  Tried on the Select / USE words
; of Bruce's screenshots at three sizes: the same in 13 recolourings
; and under pixel noise, gone on the same view without the cards.
TextMask(blk, x, y, w, h) {
    m := ""
    for i, f in [0.36, 0.64] {
        yy := Round(y + h * f)
        lums := [], lo := 255, hi := 0
        Loop, 24 {
            c := ScreenBlockPixel(blk, Round(x + (A_Index - 0.5) * w / 24), yy)
            if (c < 0) {
                lums.Push(-1)
                continue
            }
            l := ((c & 0xFF) * 77 + ((c >> 8) & 0xFF) * 150 + ((c >> 16) & 0xFF) * 29) >> 8
            lums.Push(l)
            lo := Min(lo, l), hi := Max(hi, l)
        }
        ; print = clearly two brightnesses on the row; a mark is on the
        ; lighter side of the middle between them, so the same word on
        ; another button colour gives the same marks
        mid := (hi - lo >= 60) ? (lo + hi) / 2 : 999
        for k, l in lums
            m .= (l < 0) ? "x" : (l >= mid ? "1" : "0")
    }
    return m
}

; 1 the same print, 0 another, -1 cannot tell (no print in the marks).
; The letters are the smaller share of the marks (light print on a
; dark button, or dark print on a light one); the print is the same
; when no more marks differ than four in ten of the letters' marks.
TextMaskSame(a, b) {
    if (a = "" || StrLen(a) != StrLen(b))
        return -1
    ones := 0, zeros := 0, diff := 0
    Loop, Parse, a
    {
        if (A_LoopField = "1")
            ones += 1
        else if (A_LoopField = "0")
            zeros += 1
        if (A_LoopField != SubStr(b, A_Index, 1))
            diff += 1
    }
    ink := Min(ones, zeros)
    if (ink < 4)
        return -1
    return (diff <= Max(2, ink * 0.4)) ? 1 : 0
}

; One copy of the screen around some word boxes ([{x, y, w, h}]).
; srcDC (tests): a DC holding a screenshot.
TextBlock(boxes, srcDC := 0) {
    x0 := "", y0 := "", x1 := "", y1 := ""
    for i, o in boxes {
        x0 := (x0 = "") ? o.x : Min(x0, o.x), x1 := (x1 = "") ? o.x + o.w : Max(x1, o.x + o.w)
        y0 := (y0 = "") ? o.y : Min(y0, o.y), y1 := (y1 = "") ? o.y + o.h : Max(y1, o.y + o.h)
    }
    if (x0 = "" || x1 - x0 < 2 || y1 - y0 < 2 || (x1 - x0 + 4) * (y1 - y0 + 4) > 6000000)
        return ""
    return ScreenBlock(Floor(x0) - 2, Floor(y0) - 2, Ceil(x1 - x0) + 4, Ceil(y1 - y0) + 4, srcDC)
}

; Remember the print of each word box as it is on screen now.
TextStamp(boxes, srcDC := 0) {
    blk := TextBlock(boxes, srcDC)
    if (!IsObject(blk))
        return false
    if (blk.ok) {
        for i, o in boxes
            o.mask := TextMask(blk, o.x, o.y, o.w, o.h)
    }
    ok := blk.ok
    ScreenRowsFree(blk)
    return ok
}

; Are the remembered words still there?  1 yes (half of them or more),
; 0 no, -1 cannot tell (nothing remembered, no copy).
TextStillThere(boxes, srcDC := 0) {
    known := 0
    for i, o in boxes {
        if (o.HasKey("mask") && o.mask != "")
            known += 1
    }
    if (!known)
        return -1
    blk := TextBlock(boxes, srcDC)
    if (!IsObject(blk))
        return -1
    same := 0, told := 0
    if (blk.ok) {
        for i, o in boxes {
            if (!o.HasKey("mask") || o.mask = "")
                continue
            v := TextMaskSame(o.mask, TextMask(blk, o.x, o.y, o.w, o.h))
            if (v >= 0)
                told += 1, same += v
        }
    }
    ScreenRowsFree(blk)
    return told ? (same * 2 >= told ? 1 : 0) : -1
}

; For support (v5.4.0): how long one look keeps the program busy on
; this PC.  While it copies the screen the program answers nothing -
; box keys wait that long.  The first three looks are written to the
; trace, then any look of 50 ms or more, once a minute at most.
ScreenWatchNoteTime(a, b) {
    static f := 0, n := 0, last := 0
    if (!f)
        DllCall("QueryPerformanceFrequency", "Int64*", f)
    if (!f || !a || !b)
        return
    ms := (b - a) * 1000 / f
    n += 1
    if (n <= 3 || (ms >= 50 && A_TickCount - last >= 60000)) {
        last := A_TickCount
        OcrTrace("screen watch: this look took " . Round(ms) . " ms")
    }
}

; A press just changed the screen: look quickly for the next 1.5 s.
ScreenWatchHurry() {
    global ScreenWatchFast, ScreenWatchOn
    if (!ScreenWatchOn)
        return
    ScreenWatchFast := 10
    SetTimer, ScreenWatchTick, 150
}

; The screen watch timer (ScreenWatchTick, every 400 ms).
ScreenWatchStep() {
    global RemapActive, ReliefAutoSheet, ReliefNoFn, ReliefWatchHits, ScrambleBoxCards, CheatVisible, FnIsDown, ReliefWatchUp
    if (!RemapActive || (!ReliefAutoSheet && !ReliefNoFn)) {
        ReliefWatchSet(false)
        ScoutSet(false)
        ScrambleBoxCards := ""
        CheatWatchCheck()
        return
    }
    global WatchSeenHwnd, WatchSeenTick
    win := ReliefWatchWin()
    if (!win.found) {
        ; GSPro's picture is not on screen (closed, minimized or
        ; covered): nothing to watch until it is back
        WatchSeenHwnd := 0
        ReliefWatchHits := 0
        ReliefWatchSet(false)
        ScoutSet(false)
        ScrambleBoxCards := ""
        CheatWatchCheck()
        return
    }
    static notedWin := ""
    if (notedWin != win.hwnd . "|" . win.w . "x" . win.h) {
        notedWin := win.hwnd . "|" . win.w . "x" . win.h
        OcrTrace("screen watch: GSPro window " . WinNote(win.hwnd) . ", picture " . win.w . " x " . win.h . " at " . win.x . ", " . win.y . (win.front ? "" : " (another program in front)"))
    }
    WatchSeenHwnd := win.hwnd, WatchSeenTick := A_TickCount
    ; v5.4.3: while GSPro's SCOUT bar is up there is no relief list and
    ; no scramble screen, so nothing is read for them (the player board in
    ; the corner was read every few seconds; a box press during a read
    ; waited up to half a second on the test PC).
    global ScoutUp
    if (!ScoutUp || ReliefWatchUp || IsObject(ScrambleBoxCardsNow())) {
        ReliefWatchLook(win)
        ScrambleBoxWatchStep(win)
    }
    ScoutWatchStep(win)
    global ScrambleLearnedId, ScrambleBoxDeepId, ScrambleBoxDeepHow, OcrBusy, ScrambleBusy
    lc := ScrambleBoxCardsNow()
    ; Auto-Pick on, a picture under 2000 px high: a read can leave out
    ; the highlighted card (see ScrambleBoxRead).  The box reads the
    ; enlarged card strip itself, once for these cards, so its card
    ; numbers are right from the start.
    if (IsObject(lc) && lc.auto && ReliefNoFn && ScrambleBoxDeepId != lc.id && lc.n < 4 && win.h < 2000 && !OcrBusy && !ScrambleBusy) {
        ScrambleBoxDeepId := lc.id
        OcrLockTake()
        try {
            rd := ScrambleBoxRead(win)
            ScrambleBoxKeepBest(rd.uses, rd.lines)
            ScrambleBoxDeepHow := rd.how
            OcrTrace("scramble (Auto-Pick on): the box read " . rd.n . " cards (" . rd.how . "; picture " . win.w . " x " . win.h . ")")
        } catch appErr {
            LogAppError("ScrambleBoxDeep", appErr)
        }
        OcrBusy := false
        lc := ScrambleBoxCardsNow()
    }
    if (IsObject(lc) && lc.auto && ScrambleLearnedId != lc.id) {
        ScrambleLearnedId := lc.id
        ScrambleLearn(lc, win)
    }
    ; Auto-Pick reads every 2 s; when the cards are taken with the
    ; mouse, the watch sees them go sooner: the Select words that were
    ; read are remembered once for these cards, and two looks without
    ; them hide the sheet, the frame and the countdown.  Auto-Pick's
    ; next read decides the rest.
    global ScrambleAutoStamp, ScrambleAutoGoneId, ScrambleAutoMiss, ScramblePreviewRead
    if (IsObject(lc) && lc.auto && !CheatCovers(win.x + Round(win.w * 0.15), win.y + Round(win.h * 0.50), Round(win.w * 0.70), Round(win.h * 0.38))) {
        if (!IsObject(ScrambleAutoStamp) || ScrambleAutoStamp.id != lc.id || ScrambleAutoStamp.n != lc.n) {
            boxes := []
            for i, u in lc.uses
                boxes.Push({x: u.x, y: u.y, w: u.w, h: u.h})
            TextStamp(boxes)
            ScrambleAutoStamp := {id: lc.id, n: lc.n, uses: boxes}
            ScrambleAutoMiss := 0
        } else if (TextStillThere(ScrambleAutoStamp.uses) = 0) {
            ScrambleAutoMiss += 1
            if (ScrambleAutoMiss = 1)
                ScreenWatchHurry()      ; the second look in 150 ms
            if (ScrambleAutoMiss >= 2 && ScrambleAutoGoneId != lc.id) {
                ScrambleAutoGoneId := lc.id
                ScramblePreviewRead := ""
                ScrambleHidePreview()
                OcrTrace("scramble: cards gone (picked by hand) - sheet and frame hidden")
            }
        } else {
            ScrambleAutoMiss := 0
        }
    }
    if (CheatAutoWanted() && !CheatVisible && !FnIsDown)
        CheatAutoShow()
    CheatWatchCheck()
}

ReliefWatchLook(win) {
    global ReliefWatchUp, ReliefWatchHits, ReliefWatchMiss, ReliefWatchRetry, ReliefWatchWait, ReliefLast, ReliefLastActTick, OcrBusy
    global ReliefWatchSeen, ReliefWatchHold, ReliefWatchFails, ReliefWatchConfirm, ReliefLastAct, CheatVisible, CheatExcluded
    global ReliefWatchUpRun, ReliefWatchUpTried
    ; Old Windows (no capture exclusion): the sheet itself would be in
    ; the look if it sits over the panel corner - keep what was seen.
    if (CheatCovers(win.x, win.y + Round(win.h * 0.06), Round(win.h * 0.50), Round(win.h * 0.24)))
        return
    ; The list that was read: are its words still where they were?
    ; (Not a matter of colours - GSPro 4's player board has the panel's
    ; colours and stands in the same corner once the list has gone.)
    ; This is also how the list is seen to close after Rehit, Mulligan
    ; or Enter (v5.3.1): the read that was used is kept and its words
    ; are watched, so the sheet goes as soon as GSPro takes the list
    ; away - no waiting for a new read.
    mustRead := false, still := -1, check := false
    if (ReliefWatchUp && IsObject(ReliefLast) && ReliefLast.found) {
        still := TextStillThere(ReliefLast.opts)
        if (still = 0) {
            ; Rehit and Mulligan close the list for certain: its words
            ; going is the list going.  Enter may only move it (Lateral
            ; Drop and Flag Line show the lie with the list still up),
            ; so while GSPro is taking an Enter the watch waits before
            ; it believes the words are gone - the sheet never blinks.
            if (ReliefLast.used && (A_TickCount - ReliefLastActTick) < 900 && ReliefLastAct != "Rehit" && ReliefLastAct != "ReliefMulligan")
                return
            ReliefWatchMiss += 1
            if (ReliefWatchMiss >= 2) {
                ReliefWatchHits := 0
                ReliefWatchSet(false, "its words are gone")
            } else {
                ScreenWatchHurry()      ; the second look in 150 ms, not 400
            }
            return
        }
        if (still = 1) {
            ReliefWatchMiss := 0
            if (!ReliefLast.used) {
                ReliefLast.at := A_TickCount
                ; v5.4.0, belt and braces: the marks say the words are
                ; there.  Every 8 s a read makes sure (two reads in a
                ; row without the list take the sheet away), so nothing
                ; the marks could ever get wrong keeps the sheet up or
                ; the buttons on their relief jobs for long.
                ; (Not on a Windows that cannot leave the sheet out of
                ; a screen copy: a read hides the sheet for a moment
                ; there, and it must not blink every 8 s.)
                ra := ReliefLast.HasKey("readAt") ? ReliefLast.readAt : A_TickCount
                if ((A_TickCount - ra < 8000 && !ReliefLast.doubt) || (CheatVisible && !CheatExcluded))
                    return
                ; v5.4.3: not right after a press - a read would hold up
                ; the next one (after 30 s it is made all the same)
                if (A_TickCount - ra < 30000 && A_TickCount - ReliefLastActTick < 1500)
                    return
                check := true
            }
            ; Enter was pressed and the list is still up (Lateral Drop
            ; and Flag Line show the lie with the list up): it is read
            ; again for the sheet, below
        }
        ; a used read whose words are still there, or words that cannot
        ; be checked: a read decides
        mustRead := true
    } else if (ReliefWatchUp) {
        ; a read at a press just found no list: gone
        if (IsObject(ReliefLast) && !ReliefLast.found && (A_TickCount - ReliefLast.at) < 1500) {
            ReliefWatchHits := 0
            ReliefWatchSet(false, "a read at a press saw no list")
            return
        }
        mustRead := true
    }
    look := ReliefLook(win)
    ; v5.4.1: how long GSPro 4's own panel colours have been in the
    ; corner (looks in a row), and whether that run has had a read
    if (look.up) {
        ReliefWatchUpRun += 1
    } else {
        ReliefWatchUpRun := 0
        ReliefWatchUpTried := false
    }
    ; (words that are still there outrank the look: then the read below
    ; decides, whatever the corner's paint)
    if (!look.any && !(mustRead && still = 1)) {
        ReliefWatchSeen := ""
        ReliefWatchHits := 0
        ReliefWatchMiss += 1
        ReliefWatchRetry := 0
        ReliefWatchWait := 0
        ReliefWatchHold := 0
        if (ReliefWatchUp && ReliefWatchMiss >= 2)
            ReliefWatchSet(false, "nothing dark in the corner")
        return
    }
    if (!mustRead)
        ReliefWatchMiss := 0
    ReliefWatchHits += 1
    byChange := false
    if (mustRead) {
        ; The watch has the list up but nothing to check it by.  A read
        ; decides, as soon as GSPro has taken the press - NEVER held
        ; back by the wait of a picture that was read before the list
        ; came up.  (v5.3.0 did hold it back: after a Mulligan on a
        ; hazard the sheet stayed up over the tee for up to two
        ; minutes, because GSPro 4's player board is dark paint in this
        ; corner too - Bruce, 2026-11-28.)
        if (OcrBusy || (A_TickCount - ReliefLastActTick) < 900 || A_TickCount < ReliefWatchConfirm)
            return
        ReliefWatchConfirm := A_TickCount + 1500
    } else {
        ; Something dark that was read and was not the list is still
        ; there (GSPro 4's player board in the top left corner; a dark
        ; sky).  While that picture stays as it is, it is left alone.
        ; The moment it changes - the list coming up over it - it is
        ; read again.  The wait belongs to that remembered picture
        ; only.
        changed := false
        if (IsObject(ReliefWatchSeen)) {
            ReliefWatchSeen.changed := (LookChanged(look, ReliefWatchSeen.look, true) >= 3) ? ReliefWatchSeen.changed + 1 : 0
            changed := (ReliefWatchSeen.changed >= 2)
        }
        ; v5.4.1 (Bruce on the bay, 2026-12-01: out of bounds over
        ; GSPro's red tint, "the cheat sheet did not come up. i moved
        ; left a littel and it came up"): the red ground's shadows are
        ; dark flat paint in the corner, so the watch read the scene
        ; while GSPro flew to the ball, found no list, and each read in
        ; vain made it wait longer - the list came up while it waited.
        ; GSPro 4's own panel colours coming into the corner (two looks
        ; in a row, after looks without them) are read at once, whatever
        ; those waits say.  Once per run of such looks, so the player
        ; board standing there costs one read each time it comes up.
        fresh := (look.up && ReliefWatchUpRun >= 2 && !ReliefWatchUpTried)
        if (!fresh) {
            if (ReliefWatchHits < 2 || OcrBusy || A_TickCount < ReliefWatchHold)
                return
            if (IsObject(ReliefWatchSeen) && A_TickCount < ReliefWatchRetry && !changed)
                return
        } else if (OcrBusy) {
            return
        } else if (A_TickCount < ReliefWatchHold || (IsObject(ReliefWatchSeen) && A_TickCount < ReliefWatchRetry && !changed)) {
            ; (for support: a wait this read did not keep)
            OcrTrace("relief watch: GSPro's panel colours came into the corner - read now (a wait of " . Round(Max(ReliefWatchHold, ReliefWatchRetry) - A_TickCount) . " ms not kept)")
        }
        byChange := (!fresh && IsObject(ReliefWatchSeen) && A_TickCount < ReliefWatchRetry)   ; read because the picture changed, not because its wait is over
    }
    if (look.up)
        ReliefWatchUpTried := true
    prev := ReliefLast
    OcrLockTake()
    rel := ""
    try {
        rel := ReliefProbe()
    } catch appErr {
        LogAppError("ReliefWatch", appErr)
    }
    OcrBusy := false
    if (IsObject(rel) && rel.found && !rel.gone) {
        ReliefWatchSet(true)
        ReliefWatchWait := 0
        ReliefWatchRetry := 0
        ReliefWatchHold := 0
        ReliefWatchSeen := ""
        ReliefWatchFails := {n: 0, at: 0}
    } else if (IsObject(rel) && rel.found) {
        ; The list was read as it closed (v5.4.0): it is not taken as
        ; a list that is up.  No wait is set - the corner is read again
        ; after two more looks, which settles it either way.
        ReliefWatchSet(false, "it closed while it was read")
        ReliefLast := ""
        ReliefWatchSeen := ""
        ReliefWatchHits := 0
        ReliefWatchRetry := 0
        ReliefWatchWait := 0
        ReliefWatchHold := A_TickCount + 400
    } else if (check && IsObject(prev) && !prev.doubt) {
        ; The marks say the words are there, the check read saw no
        ; list (a label passing over it, say): the list stays up and is
        ; read once more before the sheet goes.
        prev.doubt := true
        ReliefLast := prev
        ReliefWatchConfirm := A_TickCount + 700
        OcrTrace("relief watch: a check read did not see the list while its words are in place - reading once more")
    } else {
        ; not the list: the same picture is read again less and less
        ; often (3, 6, 12 ... 120 s); a changed picture at once, a
        ; picture that keeps changing at most every 12 s (WatchHold
        ; counts only the reads a change asked for).  Dark paint in
        ; colours the program does not know is read at most every 3 s.
        ReliefWatchSet(false, check ? "two check reads saw no list" : "a read saw no list")
        same := IsObject(ReliefWatchSeen) && LookChanged(look, ReliefWatchSeen.look, true) < 3
        ReliefWatchWait := (same && ReliefWatchWait) ? Min(120000, ReliefWatchWait * 2) : 3000
        ReliefWatchRetry := A_TickCount + ReliefWatchWait
        ReliefWatchSeen := {look: look, changed: 0}
        ReliefWatchHold := A_TickCount + Max(byChange ? WatchHold(ReliefWatchFails) : 0, look.up ? 0 : 3000)
        ; (for support: how often the corner is read in vain, and how
        ; long a list would wait if this read missed it)
        OcrTrace("relief watch: the corner was read, no list (dark flat paint " . Round(look.flat * 100) . "%, panel colours " . (look.up ? "yes" : "no") . "; next read after " . Round(Max(ReliefWatchHold - A_TickCount, 0) / 1000, 1) . " s if the picture changes, else in " . Round(ReliefWatchWait / 1000) . " s)")
        ; v5.4.1 (for support): with GSPro's panel colours there a list
        ; was likely - what the read saw, so a trace shows why it was
        ; not taken for one (Bruce's OB list over the red tint,
        ; 2026-12-01, was not caught by any test).
        if (look.up && IsObject(rel))
            OcrTrace("  read: " . SubStr(ReliefLinesText(rel), 1, 400))
    }
}

ReliefWatchSet(up, why := "") {
    global ReliefWatchUp, ReliefLast, ReliefExpectSel, CheatAuto, FnIsDown
    if ((up ? true : false) = (ReliefWatchUp ? true : false))
        return
    ReliefWatchUp := up ? true : false
    if (up) {
        OcrTrace("relief watch: list on screen - " . ReliefNote(ReliefLast))
        return
    }
    OcrTrace("relief watch: list gone" . (why != "" ? " (" . why . ")" : ""))
    ReliefLast := ""
    ReliefExpectSel := 0
    if (!FnIsDown)
        CheatHide()
}

; The sheet may only be up by itself while its screen is.  The
; screen watch checks that at every look, whatever became of the
; sheet's own timer, so a sheet can never be left standing.
CheatWatchCheck() {
    global CheatVisible, CheatHwnd, FnIsDown, CheatAdjusting, CheatTickLast
    if (FnIsDown || CheatAdjusting)
        return
    if (!CheatVisible && !(CheatHwnd && DllCall("IsWindowVisible", "Ptr", CheatHwnd)))
        return
    if (!CheatAutoWanted())
        CheatHide()
    else if (A_TickCount - CheatTickLast > 1500)
        SetTimer, CheatTick, 250
}

ReliefNoFnActive() {
    global ReliefNoFn, ReliefWatchUp
    return ReliefNoFn && ReliefWatchUp
}

; The FN jobs that mean something on the relief list.
ReliefNoFnAction(a) {
    return (a = "DropRehit" || a = "NextOption" || a = "Rehit" || a = "MoveForward" || a = "MoveBack" || ReliefOnlyAction(a))
}

; ============================================================
;  GSPRO'S SCOUT BAR  (v5.4.0, Bruce 2026-11-30)
;
;  Shot Cam (J) now opens SCOUT in GSPro: a target on the hole that
;  the arrows move, and a bar at the bottom of the picture -
;      SCOUT  Arrows move the target . Click to place it . Scroll
;      zoom . Q / E or right-drag rotate . G grid . D balls
;      CANCEL Esc   -  +   CLUBS M   RESET A   GO TO PIN W   AIM HERE J
;  The box as printed already does the main things there: the aim
;  arrows move the target, Reset Aim (A) is RESET, Shot Cam (J) is
;  AIM HERE, Club Up / Down change the club, Heat Map stays Heat Map.
;  Bruce's ruling: those stay as they are; Putt, Flyover, Tee Left
;  and Tee Right get the bar's other jobs while the bar is on screen,
;  no FN needed -
;      Putt        GO TO PIN (W)
;      Flyover     GRID (G, GSPro's Green Grid)
;      Tee Left    CLUBS (M)
;      Tee Right   CANCEL (Esc)
;  and with FN held the aim arrows turn and zoom the view -
;      FN + Aim Left / Right   TURN (Q / E)
;      FN + Aim Up / Down      ZOOM in / out (one notch of the wheel)
;  The cheat sheet comes up by itself with these on it (top right, as
;  on the scramble cards).  Both follow the two screen-watch settings.
;
;  How the bar is known: the screen watch reads the bottom middle of
;  the picture - one small read - after a Shot Cam press, and when
;  something dark and flat shows up there by itself.  The bar's words
;  are then looked for where they were at every look, as on the
;  relief list (marks taken from a copy made before the read; a check
;  read every 8 s).  Nothing goes by colours.  Sizes are shares of the
;  picture's height, measured on Bruce's screenshots of 2026-11-30
;  (3412 x 2128): the bar stands 0.888 to 0.983 heights down, 0.766
;  heights wide, centred; its hint line 0.903 to 0.920, its buttons
;  0.934 to 0.975 down.
; ============================================================

; ============================================================
;  SCREEN LAYOUTS  (v5.4.1)
;
;  Bruce, 2026-11-30: "lets allow someone to build the layout they
;  want per screen as well if they dont want our basic layout".
;  On three GSPro screens the box's buttons do that screen's jobs
;  without FN: the relief list, the scramble cards and SCOUT.  On each
;  of them a button has a job of that screen, "own" (it keeps its own
;  key) or "none" (it does nothing there).  A profile that never
;  changed a screen uses that screen's Basic layout; a profile file
;  with a [Relief], [Scramble] or [Scout] section uses the section,
;  one line per button (a button not in it keeps its own key).  Basic
;  Secondary always has the Basic layouts.
;    Relief list: each button's FN Smart Click when it is a relief job
;      (Basic Secondary: Tee Left Rehit, Aim Up / Down Closer / Further
;      Back on Flag Line, Aim Left next choice, Aim Right Enter).
;    Scramble cards: Reset Aim card 1, Tee Left 2, Tee Right 3, Shot
;      Cam 4, Aim Right takes it.
;    SCOUT (Bruce's choice, "option 2"): Tee Left / Tee Right turn the
;      view (Q / E), Club Up / Club Down zoom (wheel), Putt Go To Pin
;      (W), Flyover Grid (G), Heat Map Cancel (Esc); Reset Aim (A) and
;      Shot Cam (J, Aim Here) as printed; the aim arrows move the target.
;      No FN needed for any of it; FN keeps the profile's FN functions.
;  The FN button's job on a screen is done by its tap.
; ============================================================
ScreenIds() {
    static s := ["relief", "scramble", "scout"]
    return s
}

ScreenTitle(scr) {
    static t := {relief: "Relief list (water / OB)", scramble: "Scramble cards", scout: "SCOUT (Shot Cam)"}
    return t.HasKey(scr) ? t[scr] : scr
}

; The jobs of a screen, in the Builder's order: [id, sheet name, key].
; Relief jobs are the Smart Click relief actions (their names follow
; the list on the sheet); scramble jobs are cards and the take.
ScreenJobList(scr) {
    static scout := [["TurnLeft", "TURN LEFT", "q"], ["TurnRight", "TURN RIGHT", "e"], ["ZoomIn", "ZOOM IN", "@wheelup"], ["ZoomOut", "ZOOM OUT", "@wheeldown"]
        , ["GoToPin", "GO TO PIN", "w"], ["Grid", "GRID", "g"], ["Clubs", "CLUBS", "m"], ["Cancel", "CANCEL", "{Esc}"]
        , ["Reset", "RESET", "a"], ["AimHere", "AIM HERE", "j"], ["Balls", "BALLS", "d"]]
    static scramble := [["Card1", "CARD 1"], ["Card2", "CARD 2"], ["Card3", "CARD 3"], ["Card4", "CARD 4"], ["Take", "TAKE CARD"]]
    static relief := ""
    if (scr = "scout")
        return scout
    if (scr = "scramble")
        return scramble
    if (!IsObject(relief)) {
        relief := []
        for i, a in ["DropRehit", "NextOption", "Rehit", "MoveForward", "MoveBack", "ReliefMulligan", "ReliefLateral", "ReliefFlagLine"
            , "ReliefChoice1", "ReliefChoice2", "ReliefChoice3", "ReliefRotateLeft", "ReliefRotateRight", "ReliefZoomIn", "ReliefZoomOut", "ReliefRecenter"] {
            if (ReliefNoFnAction(a))
                relief.Push([a, YellowReliefName(a)])
        }
    }
    return relief
}

; One job's [id, name, key] (or "" when the screen has no such job).
ScreenJobInfo(scr, job) {
    for i, j in ScreenJobList(scr) {
        if (j[1] = job)
            return j
    }
    return ""
}

ScreenJobValid(scr, job) {
    return (job = "own" || job = "none" || IsObject(ScreenJobInfo(scr, job)))
}

; What a button does on a screen right now: a job id, "own" or "none".
ScreenJob(scr, btnId) {
    global ProfScreen
    if (IsObject(ProfScreen) && ProfScreen.HasKey(scr)) {
        m := ProfScreen[scr]
        return m.HasKey(btnId) ? m[btnId] : "own"
    }
    return ScreenBasicJob(scr, btnId)
}

ScreenBasicJob(scr, btnId) {
    global SecType, SecValue
    static scramble := {resetaim: "Card1", teeleft: "Card2", teeright: "Card3", shotcam: "Card4", right: "Take"}
    static scout := {teeleft: "TurnLeft", teeright: "TurnRight", clubup: "ZoomIn", clubdown: "ZoomOut", putt: "GoToPin", flyover: "Grid", heatmap: "Cancel"}
    if (scr = "relief")
        return (SecType[btnId] = "ocr" && ReliefNoFnAction(SecValue[btnId])) ? SecValue[btnId] : "own"
    t := (scr = "scramble") ? scramble : scout
    return t.HasKey(btnId) ? t[btnId] : "own"
}

; The ini section of a screen's layout in a profile file.
ScreenSection(scr) {
    static t := {relief: "Relief", scramble: "Scramble", scout: "Scout"}
    return t[scr]
}

; A screen layout read from a profile (or import) file: {map, bad}.
; Only known buttons with a job of that screen (or own / none) count;
; anything else is left out (the button keeps its own key) and noted.
ScreenReadSection(file, scr) {
    global AllBtnIds, BtnNames
    IniRead, sec, %file%, % ScreenSection(scr)
    if (sec = "" || sec = "ERROR")
        return ""
    known := {}
    for i, id in AllBtnIds
        known[id] := true
    m := {}, bad := []
    Loop, Parse, sec, `n, `r
    {
        if (!RegExMatch(A_LoopField, "^\s*([A-Za-z]+)\s*=\s*([A-Za-z0-9]*)\s*$", kv)) {
            if (Trim(A_LoopField) != "")
                bad.Push(ScreenTitle(scr) . ": a line was not a button and a job")
            continue
        }
        if (!known.HasKey(kv1)) {
            bad.Push(ScreenTitle(scr) . ": " . kv1 . " is not a box button")
            continue
        }
        if (!ScreenJobValid(scr, kv2)) {
            bad.Push(ScreenTitle(scr) . ": " . BtnNames[kv1] . "'s job was not known - it keeps its own key")
            continue
        }
        m[kv1] := kv2
    }
    return {map: m, bad: bad}
}

; Write a screen layout (every button) into a profile file, or take it
; out (lay = "").  A file without one is not touched.
ScreenWriteSection(file, scr, lay) {
    global AllBtnIds
    sect := ScreenSection(scr)
    IniRead, had, %file%, %sect%
    if (had != "" && had != "ERROR")
        IniDelete, %file%, %sect%
    if (!IsObject(lay))
        return
    for i, id in AllBtnIds {
        job := lay.HasKey(id) ? lay[id] : "own"
        IniWrite, %job%, %file%, %sect%, %id%
    }
}

; ---- v5.4.1: OWN LABELS (Bruce, 2026-11-30: "add new labels to each
; button and how they want"; his pick: an optional label box for the
; FN job and for each screen job).  The text is shown on the cheat
; sheet, in the Builder and in the Screen Guide instead of the
; automatic name; blank = the automatic name.  A label only names a
; job, it never changes what is sent.  Saved in the profile's [Labels]
; section (play_<button> = the FN job, relief_ / scramble_ / scout_
; <button> = the job on that screen), only when there are any.
LabelModes() {
    return ["play", "relief", "scramble", "scout"]
}

; Plain printable text, one space between words, 17 characters at most
; (the sheet's print under a button).
LabelClean(t) {
    t := RegExReplace(t, "[^\x20-\x7E]", "")
    t := Trim(RegExReplace(t, " {2,}", " "))
    return Trim(SubStr(t, 1, 17))
}

LabelGet(mode, btnId) {
    global ProfLabel
    k := mode . "_" . btnId
    return (IsObject(ProfLabel) && ProfLabel.HasKey(k)) ? ProfLabel[k] : ""
}

; Set (or with "" clear) a label in memory; SaveProfile writes it.
LabelSet(mode, btnId, text) {
    global ProfLabel, AllBtnIds
    ok := false
    for i, m in LabelModes()
        ok := ok || (m = mode)
    known := false
    for i, id in AllBtnIds
        known := known || (id = btnId)
    if (!ok || !known || btnId = "mulligan")
        return ""
    if (!IsObject(ProfLabel))
        ProfLabel := {}
    t := LabelClean(text)
    k := mode . "_" . btnId
    if (t = "")
        ProfLabel.Delete(k)
    else
        ProfLabel[k] := t
    return t
}

; The [Labels] section of a profile file: {map, bad} or "" (none).
LabelsRead(file) {
    global AllBtnIds
    IniRead, sec, %file%, Labels
    if (sec = "" || sec = "ERROR")
        return ""
    known := {}
    for i, id in AllBtnIds
        known[id] := true
    m := {}, bad := []
    Loop, Parse, sec, `n, `r
    {
        if (!RegExMatch(A_LoopField, "^\s*(play|relief|scramble|scout)_([A-Za-z]+)\s*=(.*)$", kv) || !known.HasKey(kv2) || kv2 = "mulligan") {
            if (Trim(A_LoopField) != "")
                bad.Push("Labels: a line was not a button's label")
            continue
        }
        t := LabelClean(kv3)
        if (t != "")
            m[kv1 . "_" . kv2] := t
    }
    return {map: m, bad: bad}
}

; Write the labels into a profile file (the section only when there
; are any; an old one is taken out first).
LabelsWrite(file, lab) {
    IniRead, had, %file%, Labels
    if (had != "" && had != "ERROR")
        IniDelete, %file%, Labels
    if (!IsObject(lab))
        return
    for k, t in lab {
        if (t != "")
            IniWrite, %t%, %file%, Labels, %k%
    }
}

; Has this profile its own layout for the screen?
ScreenCustom(scr) {
    global ProfScreen
    return IsObject(ProfScreen) && ProfScreen.HasKey(scr)
}

; The whole Basic layout of a screen, every button (to start editing).
ScreenBasicMap(scr) {
    global AllBtnIds
    m := {}
    for i, id in AllBtnIds
        m[id] := ScreenBasicJob(scr, id)
    return m
}

; Words for the Builder and the trace: "Turn Left", "Card 2", ...
ScreenJobText(scr, job) {
    if (job = "own")
        return "Own key"
    if (job = "none")
        return "Nothing"
    j := ScreenJobInfo(scr, job)
    if (!IsObject(j))
        return job
    t := j[2]
    StringLower, t, t, T
    return RegExReplace(t, " \((F|B)\)$")
}

; The card hint on the scramble screen: "Reset Aim 1, Tee Left 2, ..."
ScreenCardHint() {
    global AllBtnIds, BtnNames
    out := ""
    Loop, 4 {
        k := A_Index
        for i, id in AllBtnIds {
            if (ScreenJob("scramble", id) = "Card" . k) {
                out .= (out = "" ? "" : ", ") . BtnNames[id] . " " . k
                break
            }
        }
    }
    return out
}

; The part of the picture the bar is read in: the bottom fifth, 1.3
; heights wide in the middle.
ScoutRegion(win) {
    w := Min(win.w, Round(win.h * 1.3))
    y := win.y + Round(win.h * 0.80)
    return {x: win.x + (win.w - w) // 2, y: y, w: w, h: win.y + win.h - y}
}

; One look at the bar's place: three rows inside the bar (0.897,
; 0.928 and 0.966 heights down - above its hint line, between the hint
; line and the buttons, and through the buttons under their print)
; across 1.1 heights in the middle of the picture.  The middle half
; height lies inside the bar (8 parts of 8 samples on each row: bins /
; lum, for LookChanged); the outer 0.15 heights on either side lie
; beyond its ends.  sign: dark flat paint on 72% or more of the samples
; asked inside AND 45 points more than beyond the ends - a dark band
; that ends.  On Bruce's screenshots of 2026-11-30, as captured and
; shrunk to 1600, 1200, 1000, 800 and 638 lines: the SCOUT bar 77 to
; 97% inside and 0 to 12% beside it; rounds and scramble cards up to
; 84% inside with as much or more beside it (a dark fairway); the
; relief list's own bottom bar up to 87% inside with 41 to 54% beside
; it (Flag Line's wide bar) or under 72% inside.  The sign only asks
; for a read, and the read's words decide.  A bar this look does not
; see (another picture shape, a GSPro that moves it) is still found by
; the reads after a Shot Cam press, which do not ask this look.
; srcDC (tests): a DC holding a screenshot.
ScoutLook(win, srcDC := 0) {
    res := {sign: false, flat: 0, out: 0, bins: [], lum: []}
    w := Round(win.h * 1.10)
    if (w > win.w || win.h < 100)
        return res
    wi := Round(win.h * 0.50), xi0 := (w - wi) // 2, wo := Round(win.h * 0.15)
    ys := [win.y + Round(win.h * 0.897), win.y + Round(win.h * 0.928), win.y + Round(win.h * 0.966)]
    o := ScreenRows(srcDC, win.x + (win.w - w) // 2, w, ys)
    flat := 0, n := 0, oflat := 0, osn := 0
    if (o.ok) {
        Loop, 3 {
            ri := A_Index
            row := o.off[ri]
            vert := (ri = 3) ? -2 * w * 4 : 2 * w * 4
            Loop, 8 {
                gi := A_Index, ls := 0, fl := 0
                Loop, 8 {
                    xi := xi0 + Floor(((gi - 1) * 8 + A_Index - 0.5) * wi / 64)
                    at := row + xi * 4
                    c := NumGet(o.bits + 0, at, "UInt")
                    b := c & 0xFF, g := (c >> 8) & 0xFF, r := (c >> 16) & 0xFF
                    lum := r * 77 + g * 150 + b * 29
                    ls += lum
                    if ((A_Index & 1) && lum <= 25600) {
                        c2 := NumGet(o.bits + 0, at + vert + 8, "UInt")
                        if (Abs((c2 & 0xFF) - b) <= 8 && Abs(((c2 >> 8) & 0xFF) - g) <= 8 && Abs(((c2 >> 16) & 0xFF) - r) <= 8)
                            fl += 1
                    }
                }
                res.bins.Push(fl), res.lum.Push(ls >> 8)
                flat += fl
            }
            ; beyond the bar's ends: 8 samples on either side
            Loop, 16 {
                xi := (A_Index <= 8) ? Floor((A_Index - 0.5) * wo / 8) : w - wo + Floor((A_Index - 8.5) * wo / 8)
                xi := Min(xi, w - 4)
                at := row + xi * 4
                c := NumGet(o.bits + 0, at, "UInt")
                b := c & 0xFF, g := (c >> 8) & 0xFF, r := (c >> 16) & 0xFF
                osn += 1
                if (r * 77 + g * 150 + b * 29 <= 25600) {
                    c2 := NumGet(o.bits + 0, at + vert + 8, "UInt")
                    if (Abs((c2 & 0xFF) - b) <= 8 && Abs(((c2 >> 8) & 0xFF) - g) <= 8 && Abs(((c2 >> 16) & 0xFF) - r) <= 8)
                        oflat += 1
                }
            }
        }
        n := 3 * 64
    }
    ScreenRowsFree(o)
    if (n && osn) {
        res.flat := flat * 2 / n
        res.out := oflat / osn
        res.sign := (res.flat >= 0.72 && res.flat - res.out >= 0.45)
    }
    return res
}

; The bar's own words in what was read.  It is the SCOUT bar when
; three of them are there, one of them a button (Cancel, Go to pin,
; Aim here) and one of them a word no other GSPro bar has (SCOUT,
; "Arrows move", Aim here).  lines: [{text, x, y, w, h}].
ScoutParse(lines) {
    static words := ["scout", "arrowsmove", "clicktoplace", "scrollzoom", "cancel", "clubs", "reset", "gotopin", "aimhere"]
    res := {found: false, boxes: [], n: 0, hits: "", at: A_TickCount}
    seen := {}
    btn := false, own := false
    for i, ln in lines {
        t := OcrNorm(ln.text)
        hit := false
        for k, w in words {
            if (!InStr(t, w))
                continue
            hit := true
            if (!seen.HasKey(w)) {
                seen[w] := true
                res.n += 1
                res.hits .= (res.hits = "" ? "" : " ") . w
            }
            if (w = "cancel" || w = "gotopin" || w = "aimhere")
                btn := true
            if (w = "scout" || w = "arrowsmove" || w = "aimhere")
                own := true
        }
        if (hit)
            res.boxes.Push({x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text})
    }
    res.found := (res.n >= 3 && btn && own)
    return res
}

; Read the bar's place.  The buttons' capitals are 1% of the picture's
; height (21 px on Bruce's 2128-line screenshots): read enlarged below
; 2000 lines, so they are 20 px or more.  reader (tests): a Func
; called (x, y, w, h, scale) returning {lines: [...]} in real pixels.
ScoutRead(win, reader := "") {
    r := ScoutRegion(win)
    sc := (win.h >= 2000) ? 1 : (win.h >= 1300) ? 2 : 3
    res := ScoutReadPart(r, sc, reader)
    ; Not read although dark flat paint stands where the bar would be
    ; (a small picture): once more, one step larger - as the relief
    ; list is read.  Not on a 4K picture, whose print is large enough.
    if (!res.found && sc > 1 && sc < 4 && (IsObject(reader) || ScoutLook(win).flat >= 0.5)) {
        resB := ScoutReadPart(r, sc + 1, reader)
        if (resB.found)
            res := resB
    }
    return res
}

ScoutReadPart(r, sc, reader := "") {
    if (IsObject(reader))
        o := reader.Call(r.x, r.y, r.w, r.h, sc)
    else
        o := (sc > 1) ? OcrRegionScaled(r.x, r.y, r.w, r.h, sc) : OcrRegion(r.x, r.y, r.w, r.h)
    res := ScoutParse(o.lines)
    res.lines := o.lines
    res.scale := sc
    return res
}

; The same with the words' marks taken from a copy made before the
; read (see ReliefProbe); gone = the bar went while it was read.
; Caller holds the OCR lock.
ScoutProbe(win) {
    r := ScoutRegion(win)
    pre := ScreenBlock(r.x, r.y, r.w, r.h)
    res := ScoutRead(win)
    if (res.found) {
        res.readAt := A_TickCount
        if (IsObject(pre) && pre.ok) {
            for i, o in res.boxes
                o.mask := TextMask(pre, o.x, o.y, o.w, o.h)
            res.gone := (TextStillThere(res.boxes) = 0)
        } else {
            TextStamp(res.boxes)
            res.gone := false
        }
    }
    if (IsObject(pre))
        ScreenRowsFree(pre)
    return res
}

ScoutSet(up, why := "") {
    global ScoutUp, ScoutLast, ScoutMiss, FnIsDown
    if ((up ? true : false) = (ScoutUp ? true : false))
        return
    ScoutUp := up ? true : false
    ScoutMiss := 0
    if (up) {
        OcrTrace("scout watch: GSPro's SCOUT bar on screen (read: " . ScoutLast.hits . ")")
        return
    }
    OcrTrace("scout watch: bar gone" . (why != "" ? " (" . why . ")" : ""))
    ScoutLast := ""
    if (!FnIsDown && !CheatAutoWanted())
        CheatHide()
}

; Shot Cam's key (J) was just sent: GSPro may be opening SCOUT.  The
; bar's place is read in a moment, and again while it is not there yet
; (GSPro may fly the view to the target first).
; (With the bar up, J is AIM HERE and closes it: quick looks see it go.)
ScoutAskNow() {
    global ReliefNoFn, ScoutUp, ScoutAsk, ScoutHold
    if (!ReliefNoFn)
        return
    ScreenWatchHurry()
    if (ScoutUp)
        return
    ScoutAsk := A_TickCount + 2700     ; up to four reads, 0.6 s apart, until the bar is read
    ScoutHold := A_TickCount + 300
}

; The screen watch's step for the SCOUT bar (after the relief list
; and the scramble cards, which come first - neither has this bar).
ScoutWatchStep(win) {
    global ReliefNoFn, ReliefWatchUp, ScoutUp, ScoutLast, ScoutMiss, ScoutSeen, ScoutWait, ScoutNext, ScoutAsk, ScoutHold, ScoutTicks
    global OcrBusy, CheatVisible, CheatExcluded, ScoutFails, ScoutHeld, ScoutPressAt
    if (!ReliefNoFn || ReliefWatchUp || IsObject(ScrambleBoxCardsNow())) {
        ScoutSet(false, "another screen is up")
        ScoutAsk := 0
        return
    }
    ; Old Windows (no capture exclusion): the sheet itself over the
    ; bar's place would be in the look - keep what was seen.
    r := ScoutRegion(win)
    if (CheatCovers(r.x, r.y, r.w, r.h))
        return
    check := false, ask := false, look := ""
    if (ScoutUp && IsObject(ScoutLast) && ScoutLast.found) {
        still := TextStillThere(ScoutLast.boxes)
        if (still = 0) {
            ScoutMiss += 1
            if (ScoutMiss >= 2)
                ScoutSet(false, "its words are gone")
            else
                ScreenWatchHurry()      ; the second look in 150 ms
            return
        }
        if (still = 1) {
            ScoutMiss := 0
            ScoutLast.at := A_TickCount
            ; the same check read as on the relief list
            if ((A_TickCount - ScoutLast.readAt < 8000 && !ScoutLast.doubt) || (CheatVisible && !CheatExcluded))
                return
            ; v5.4.3: not while the box is being used here (a button held,
            ; or pressed in the last 1.5 s) - a read would hold up the next
            ; press; after 30 s without a read it is made all the same
            if (A_TickCount - ScoutLast.readAt < 30000 && (ScoutHeld.Count() || A_TickCount - ScoutPressAt < 1500))
                return
            check := true
        }
        ; (words that cannot be checked: a read decides)
    } else {
        if (ScoutUp)
            ScoutSet(false, "nothing to check it by")
        ask := (A_TickCount < ScoutAsk)
        if (!ask) {
            ; by itself: every third look, the bar's place is looked at
            ScoutTicks += 1
            if (Mod(ScoutTicks, 3))
                return
            look := ScoutLook(win)
            if (!look.sign) {
                ScoutSeen := "", ScoutWait := 0, ScoutNext := 0
                return
            }
            ; something dark and flat that was read and was not the
            ; bar: left alone while it stays as it is (3, 6 ... 60 s)
            if (IsObject(ScoutSeen) && A_TickCount < ScoutNext && LookChanged(look, ScoutSeen, false) < 2)
                return
        }
    }
    if (OcrBusy || A_TickCount < ScoutHold)
        return
    ScoutHold := A_TickCount + 600
    prev := ScoutLast
    OcrLockTake()
    res := ""
    try {
        res := ScoutProbe(win)
    } catch appErr {
        LogAppError("ScoutWatch", appErr)
    }
    OcrBusy := false
    if (IsObject(res) && res.found && !res.gone) {
        ScoutLast := res
        ScoutSeen := "", ScoutWait := 0, ScoutNext := 0, ScoutAsk := 0
        ScoutSet(true)
        return
    }
    if (check && IsObject(prev) && !prev.doubt && !(IsObject(res) && res.found)) {
        ; its words are in place, the check read saw no bar: once more
        prev.doubt := true
        OcrTrace("scout watch: a check read did not see the bar while its words are in place - reading once more")
        return
    }
    ScoutSet(false, check ? "two check reads saw no bar" : ((IsObject(res) && res.found) ? "it closed while it was read" : "a read saw no bar"))
    ScoutLast := ""
    if (IsObject(look)) {
        ; not the bar: the same look waits 3, 6 ... 60 s; a look that
        ; keeps changing (a dark scene with the camera moving) is read
        ; at most every 12 s (WatchHold)
        same := IsObject(ScoutSeen) && LookChanged(look, ScoutSeen, false) < 2
        ScoutWait := (same && ScoutWait) ? Min(60000, ScoutWait * 2) : 3000
        ScoutNext := A_TickCount + ScoutWait
        ScoutHold := A_TickCount + Max(600, IsObject(ScoutSeen) && !same ? WatchHold(ScoutFails) : 0)
        ScoutSeen := look
    }
}

; A box press while the SCOUT bar is up: true = handled here.  Only
; the buttons with a job in this profile's SCOUT layout (or "none"),
; only while the bar's words are in place right now; every other
; button, and every button off the bar, does its own job.  No FN form
; (option 2): FN on SCOUT does the profile's FN jobs.
;   v5.4.3 (Bruce, 2026-12-22: "zoom in or out in scout. And left
; right ... not smoth", "Not like they would be on a keyboard"):
; turning, zooming and the aim arrows go on for as long as the button
; is held, as a key does (ScoutHoldStart).
ScoutPress(btnId, ups := "") {
    global ReliefNoFn, ScoutUp, ScoutLast, ScoutLastJob, ScoutPressAt
    if (!ReliefNoFn || !ScoutUp)
        return false
    ScoutPressAt := A_TickCount
    job := ScreenJob("scout", btnId)
    hk := ScoutHoldKey(btnId, job)
    if (job = "own") {
        ; an aim arrow keeps its own key, held down like a key; every
        ; other button with its own key is not SCOUT's business
        if (hk = "" || !ScoutInPlace() || !ScoutHoldStart(btnId, hk, ups))
            return false
        OcrTrace("key " . btnId . " on GSPro's SCOUT bar -> its own key, held as the button is ({" . hk . "})")
        ScreenWatchHurry()
        return true
    }
    if (!ScoutInPlace()) {
        ScoutSet(false, "its words were not in place at a press")
        return false
    }
    if (job = "none") {
        OcrTrace("key " . btnId . " on GSPro's SCOUT bar -> nothing (this profile's layout)")
        return true
    }
    j := ScreenJobInfo("scout", job)
    if (!IsObject(j))
        return false
    ok := (hk != "") ? ScoutHoldStart(btnId, hk, ups) : SendSecondaryKey(j[3])
    ScoutLastJob := btnId . ":" . j[3]
    OcrTrace("key " . btnId . " on GSPro's SCOUT bar -> " . j[2] . " (" . j[3] . ")" . (ok ? "" : " NOT sent - GSPro did not come to the front"))
    ScreenWatchHurry()
    return true
}

; Are the bar's words where they were read, right now?  As the screen
; watch does, one look without them is not taken for the bar gone: a
; second look 40 ms later decides.
ScoutInPlace() {
    global ScoutLast
    if (!IsObject(ScoutLast) || !ReliefWatchWin().found)
        return false
    if (TextStillThere(ScoutLast.boxes) = 1)
        return true
    Sleep, 40
    return (IsObject(ScoutLast) && TextStillThere(ScoutLast.boxes) = 1)
}

; ---- A held button is a held key (v5.4.3) ----
; GSPro turns the view and moves the target for as long as a key is
; down.  Up to v5.4.2 a held button gave it one 60 ms press (turn),
; one wheel step (zoom), or a row of presses that were over in the
; same instant (the arrows).  Now GSPro's key goes down with the
; button and comes up with it - 60 ms at least, so that the game sees
; a quick tap - and the button's repeats go on to it as a keyboard's
; do.  The wheel has nothing to hold: one step at the press, then a
; step every 70 ms from 0.3 s on.
;   A key never stays down: it is let go when the button is (also when
; its release got lost on the way: the hook knows the button is up, or
; a button whose press was seen late does not repeat for 1.1 s - Windows
; waits 1 s at most before it repeats a held key), when the bar goes, GSPro is no longer in front or the mapping is
; switched off, and after 20 s at the latest (ScoutHoldStep).
;
; The key a button holds down on the SCOUT bar: turning, zooming, an
; aim arrow with its own key; "" = one press per push (Go To Pin ...).
ScoutHoldKey(btnId, job) {
    if (job = "own")
        return RegExMatch(BoxTapKey(btnId), "^\{(Left|Right|Up|Down)\}$", hm) ? hm1 : ""
    j := ScreenJobInfo("scout", job)
    k := IsObject(j) ? j[3] : ""
    return (k = "q" || k = "e" || k = "@wheelup" || k = "@wheeldown") ? k : ""
}

ScoutHoldIsDown(btnId) {
    global ScoutHeld
    return (ScoutHeld.HasKey(btnId) && ScoutHeld[btnId].ups = BoxUps(btnId))
}

ScoutHoldStart(btnId, key, ups := "") {
    global ScoutHeld, KeyToBtnId
    if (ups = "")
        ups := BoxUps(btnId)
    if (ScoutHeld.HasKey(btnId)) {
        if (ScoutHeld[btnId].ups > ups)
            return true         ; presses piled up: a newer one of this button is on already
        ; a quick second tap: the first one's key comes up first, and
        ; GSPro gets a moment to see it up
        ScoutHoldEnd(btnId)
        Sleep, 20
    }
    if (!GsproToFront())
        return false
    wheel := (key = "@wheelup") ? 1 : (key = "@wheeldown") ? -1 : 0
    if (wheel && !ScoutWheelAim())
        return false
    box := ""
    for k, id in KeyToBtnId {
        if (id = btnId)
            box := k
    }
    if (ScoutHeld.HasKey(btnId))
        return true             ; (a newer press went first, in one of the waits above)
    h := {key: key, at: A_TickCount, ups: ups, box: box, phys: GetKeyState(box, "P") ? 1 : 0, rep: A_TickCount, last: 0, wheel: wheel, n: 0}
    ScoutHeld[btnId] := h
    if (wheel)
        ScoutWheelTurn(h)
    else
        ScoutKeySend(key, "down")
    SetTimer, ScoutHoldTick, 15
    return true
}

; The box button repeats (Windows repeats a held key): so does its key.
ScoutHoldRepeat(btnId) {
    global ScoutHeld
    if (!ScoutHoldIsDown(btnId))
        return
    ScoutHeld[btnId].rep := A_TickCount
    if (!ScoutHeld[btnId].wheel)
        ScoutKeySend(ScoutHeld[btnId].key, "down")
}

ScoutHoldEnd(btnId) {
    global ScoutHeld, ScoutPressAt
    if (!ScoutHeld.HasKey(btnId))
        return
    h := ScoutHeld.Delete(btnId)
    ScoutPressAt := A_TickCount
    if (!h.wheel)
        ScoutKeySend(h.key, "up")
    ms := A_TickCount - h.at
    if (ms >= 300)
        OcrTrace("key " . btnId . " on GSPro's SCOUT bar: held " . ms . " ms" . (h.wheel ? ", " . h.n . " wheel steps" : ""))
}

ScoutKeySend(key, how) {
    SetKeyDelay, -1, -1
    SendEvent, {%key% %how%}
}

; Every 15 ms while a button is held (ScoutHoldTick), and when a box
; button comes up.  A key is let go when the button has come up since
; its press began - whichever way the presses and key-ups were handled
; in between (they pile up while the program reads the screen).
ScoutHoldStep() {
    global ScoutHeld, ScoutUp, RemapActive, ScoutWheelBack
    front := GsproIsGame(DllCall("GetForegroundWindow", "Ptr"))
    ids := []
    for id, h in ScoutHeld
        ids.Push(id)
    for i, id in ids {
        if (!ScoutHeld.HasKey(id))
            continue
        h := ScoutHeld[id], t := A_TickCount - h.at
        if (h.ups != BoxUps(id) || !front || !ScoutUp || !RemapActive || t > 20000 || (h.phys ? !GetKeyState(h.box, "P") : A_TickCount - h.rep > 1100)) {
            if (t >= 60 || !front)
                ScoutHoldEnd(id)
        } else if (h.wheel && t >= 300 && A_TickCount - h.last >= 70)
            ScoutWheelTurn(h)
    }
    if (ScoutHeld.Count())
        return
    ; the zoom's pointer goes back 0.4 s after the last wheel step -
    ; unless the player has moved the mouse meanwhile
    if (IsObject(ScoutWheelBack)) {
        if (A_TickCount - ScoutWheelBack.at < 400)
            return
        DpiGetCursor(cx, cy)
        if (Abs(cx - ScoutWheelBack.tx) <= 2 && Abs(cy - ScoutWheelBack.ty) <= 2)
            DpiSetCursor(ScoutWheelBack.x, ScoutWheelBack.y)
        ScoutWheelBack := ""
    }
    SetTimer, ScoutHoldTick, Off
}

; The wheel goes to what is under the pointer: onto the middle of
; GSPro's picture with it, once for a row of zoom steps.
ScoutWheelAim() {
    global GSProWinNeedle, GSProWinExclude, ScoutWheelBack
    win := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
    if (!win.found)
        return false
    tx := win.x + win.w // 2, ty := win.y + win.h // 2
    DpiGetCursor(cx, cy)
    if (Abs(cx - tx) > 2 || Abs(cy - ty) > 2) {
        if (!IsObject(ScoutWheelBack))
            ScoutWheelBack := {x: cx, y: cy}
        DpiSetCursor(tx, ty)
        Sleep, 40
    }
    if (IsObject(ScoutWheelBack))
        ScoutWheelBack.tx := tx, ScoutWheelBack.ty := ty, ScoutWheelBack.at := A_TickCount
    return true
}

ScoutWheelTurn(h) {
    global ScoutWheelBack
    if (h.wheel > 0)
        Send, {WheelUp}
    else
        Send, {WheelDown}
    h.last := A_TickCount
    h.n += 1
    if (IsObject(ScoutWheelBack))
        ScoutWheelBack.at := A_TickCount
}

; The sheet's labels while the SCOUT bar is up: each button's job in
; this profile's SCOUT layout; Reset Aim and Shot Cam keeping their own
; keys show what those do on the bar (RESET, AIM HERE) when their taps
; are the printed keys.
CheatScoutLabels(model) {
    out := []
    for i, m in model {
        job := ScreenJob("scout", m.id)
        t := ""
        if (job != "own" && job != "none") {
            j := ScreenJobInfo("scout", job)
            t := IsObject(j) ? j[2] : ""
        } else if (job = "own" && BoxTapKey(m.id) = "a") {
            t := "RESET"
        } else if (job = "own" && BoxTapKey(m.id) = "j") {
            t := "AIM HERE"
        }
        lb := (job != "none") ? LabelGet("scout", m.id) : ""   ; v5.4.1: its own label
        if (lb != "")
            t := lb
        out.Push({id: m.id, text: t, dim: false, fn: false})
    }
    return out
}

; A box press on the relief list without FN: true = handled here.
; Only buttons with a relief job in the profile's relief layout (the
; Basic one: their FN job, when it is a relief action; v5.4.1: or the
; profile's own), only while the watch has the list and its panel is
; on screen right now (a fresh look); every other button, and every
; button off the list, sends its own key exactly as before.  A held
; button counts once (ScreenJobHeld).
ReliefNoFnPress(btnId) {
    global ReliefNoFn, ReliefWatchUp
    if (!ReliefNoFn || !ReliefWatchUp)
        return false
    ; v5.4.1: the job comes from the profile's relief layout (the Basic
    ; one is each button's FN Smart Click when that is a relief job)
    job := ScreenJob("relief", btnId)
    if (job != "none" && !ReliefNoFnAction(job))
        return false
    ; a fresh look at press time: the list's words still there
    global ReliefLast, OcrBusy
    win := ReliefWatchWin()
    still := (win.found && IsObject(ReliefLast) && ReliefLast.found) ? TextStillThere(ReliefLast.opts) : -1
    if (!win.found || still = 0) {
        ReliefWatchSet(false, "its words were gone at a press")
        return false
    }
    if (still = -1) {
        ; No read to check the list by (Enter, Rehit or Mulligan used
        ; it up, or its words cannot be checked): the list is read now.
        ; No list - the watch stands down and the button does its own
        ; job.  (v5.3.0 went by "dark paint is still in the corner",
        ; and GSPro 4's player board is: after a Mulligan the aim
        ; buttons stayed on their relief jobs over the tee.)
        OcrStaleCheck()
        if (OcrBusy) {
            if (!ReliefLook(win).any) {
                ReliefWatchSet(false, "nothing dark in the corner at a press")
                return false
            }
        } else {
            OcrLockTake()
            rel := ""
            try {
                rel := ReliefProbe()
            } catch appErr {
                LogAppError("ReliefNoFnPress", appErr)
            }
            OcrBusy := false
            if (!IsObject(rel) || !rel.found || rel.gone) {
                OcrTrace("key " . btnId . ": no relief list on screen any more - the button does its own job")
                ReliefWatchSet(false, "a read at a press saw no list")
                ReliefLast := ""
                return false
            }
        }
    }
    if (job = "none") {
        OcrTrace("key " . btnId . " on the relief list -> nothing (this profile's layout)")
        return true
    }
    OcrTrace("key " . btnId . " on the relief list, no FN needed -> " . job)
    ; v5.4.3: a held button's repeats do not get here (ScreenJobHeld), so
    ; this is a new press, however quick: ReliefRun's 120 ms rule against
    ; repeats dropped quick Next Option taps.  (Its 0.9 s rule for a press
    ; that takes a choice and closes the list stays.)
    global ReliefLastAct
    if (!ReliefCloses(job))
        ReliefLastAct := ""
    SmartAction(job)
    return true
}

; What the sheet should show now, as a key (redraw when it changes).
CheatStateKey() {
    global ReliefNoFn
    global ScoutUp, FnIsDown
    st := CheatReliefState()
    if (!st.on && ReliefNoFn) {
        c := ScrambleBoxCardsNow()
        if (IsObject(c))
            return "s|" . c.id . "|" . ScrambleBoxTakeCard(c)
        if (ScoutUp)
            return "c|" . (FnIsDown ? 1 : 0)
    }
    return st.key
}

; True when the sheet is on screen over (x, y, w, h) and could be in
; a screen capture (Windows before 10 2004 cannot leave it out).
CheatCovers(x, y, w, h) {
    global CheatVisible, CheatExcluded, CheatHwnd
    if (!CheatVisible || CheatExcluded || !CheatHwnd)
        return false
    WinGetPos, sx, sy, sw, sh, ahk_id %CheatHwnd%
    return (sx != "" && sx < x + w && sx + sw > x && sy < y + h && sy + sh > y)
}

CheatAutoWanted() {
    global ReliefWatchUp, ReliefAutoSheet, ReliefNoFn, RemapActive, CheatAdjusting
    if (!ReliefAutoSheet || !RemapActive || CheatAdjusting)
        return false
    global ScoutUp
    return ReliefWatchUp || (ReliefNoFn && (IsObject(ScrambleBoxCardsNow()) || ScoutUp))
}

CheatAutoShow() {
    global CheatVisible, FnIsDown
    if (!CheatAutoWanted() || FnIsDown)
        return
    CheatDraw()
    if (CheatVisible)
        SetTimer, CheatTick, 250
}

; FN let go: the sheet goes, unless the relief list keeps it up.
CheatFnReleased() {
    if (CheatAutoWanted()) {
        SetTimer, CheatAfterFn, -1
        return
    }
    CheatHide()
}

; ------------------------------------------------------------
;  SCRAMBLE CARDS FROM THE BOX  (v5.3.0, Bruce 2026-11-27)
;
;  While a scramble shot-select screen is up, the bottom row picks a
;  card: Reset Aim (tapped) 1, Tee Left 2, Tee Right 3, Shot Cam 4.
;  The Remapper frames that card and left-clicks the player's name
;  on it, so GSPro shows where that ball lies; AIM right takes it -
;  the card's number, the same key Auto-Pick sends.  Auto-Pick keeps
;  counting down; a card picked on the box is the one it takes at
;  zero (the box choice outvotes every read).  The cheat sheet shows
;  CARD 1-4 on the bottom row and TAKE CARD on AIM right.
;
;  How the screen is known: with Auto-Pick on, from its own reads
;  (nothing extra runs).  With Auto-Pick off, a cheap colour check
;  of the card strip in the screen watch - the chosen card is a
;  solid teal-navy (R2 G39 B58) with a blue button (R27 G128 B198)
;  on Bruce's screenshots - and one read when the cards show up.
; ------------------------------------------------------------

; The cards on screen now: {uses, n, hwnd, auto, id} or "".
ScrambleBoxCardsNow() {
    global RemapActive, ScrambleAutoPick, ScrambleArmedTick, ScrambleCoolDown, ScrambleMissTicks
    global ScrambleLastUses, ScrambleLastHwnd, ScrambleBoxCards
    if (!RemapActive)
        return ""
    if (ScrambleAutoPick) {
        u := ScrambleLastUses
        global ScrambleAutoGoneId, ScrambleBoxBest
        if (ScrambleArmedTick > 0 && !ScrambleCoolDown && ScrambleMissTicks = 0 && IsObject(u) && u.MaxIndex() >= 2 && ScrambleAutoGoneId != "a" . ScrambleArmedTick) {
            ; The fullest read of these cards counts and stays (a later
            ; read can leave out the card whose button turned blue when
            ; the box picked it - the numbers must not shift).
            id := "a" . ScrambleArmedTick, ln := ""
            bb := ScrambleBoxBest
            if (IsObject(bb) && bb.id = id && bb.uses.Length() >= u.Length())
                u := bb.uses, ln := bb.lines
            return {uses: u, n: Min(u.Length(), 4), hwnd: ScrambleLastHwnd, auto: true, id: id, lines: ln}
        }
        return ""
    }
    c := ScrambleBoxCards
    return (IsObject(c) && c.n >= 2) ? c : ""
}

; Auto-Pick on: the fullest read of the cards now on screen, for the
; box (never fewer cards than an earlier read of the same cards).
ScrambleBoxKeepBest(uses, lines) {
    global ScrambleBoxBest, ScrambleArmedTick
    if (!ScrambleArmedTick || !IsObject(uses) || uses.Length() < 2 || uses.Length() > 4)
        return
    id := "a" . ScrambleArmedTick
    uses := ScrambleFillGaps(uses)
    if (!IsObject(ScrambleBoxBest) || ScrambleBoxBest.id != id || uses.Length() > ScrambleBoxBest.uses.Length())
        ScrambleBoxBest := {id: id, uses: uses, lines: lines}
}

; The card picked on the box for these cards (0 = none yet).
ScrambleBoxPickNow(c) {
    global ScrambleBoxPick, ScrambleBoxFor
    return (IsObject(c) && ScrambleBoxPick && ScrambleBoxFor = c.id && ScrambleBoxPick <= c.n) ? ScrambleBoxPick : 0
}

; The card AIM right would take: the box pick, else Auto-Pick's choice.
ScrambleBoxTakeCard(c) {
    k := ScrambleBoxPickNow(c)
    if (!k && c.auto)
        k := ScrambleVoteLeader()
    return (k >= 1 && k <= c.n) ? k : 0
}

; A box press on the scramble screen: true = handled here.
ScrambleBoxPress(btnId) {
    global ReliefNoFn, ScrambleBoxPick, ScrambleBoxFor, ScrambleBusy, ScrambleBoxPending
    if (!ReliefNoFn)
        return false
    ; v5.4.1: the job comes from the profile's scramble layout
    job := ScreenJob("scramble", btnId)
    if (job = "own")
        return false
    c := ScrambleBoxCardsNow()
    if (!IsObject(c) || (c.hwnd && !GsproShown(c.hwnd)))
        return false
    ; The colour check alone never moves a tee button's job: before a
    ; press counts, one small read proves the cards are still there.
    if (!ScrambleBoxConfirm(c))
        return false
    ; Another program was clicked last: GSPro first, so the click on
    ; the name and the card's number land in the game.
    if (c.hwnd && !WinActive("ahk_id " . c.hwnd))
        GsproToFront()
    if (job = "none")
        return true
    if (job = "Take") {
        k := ScrambleBoxTakeCard(c)
        if (!k) {
            ShowGsproTip("Pick a card first: " . ScreenCardHint(), 2200)
            return true
        }
        if (c.auto && ScrambleBusy) {
            ; Auto-Pick is reading the cards right now: take it the
            ; moment that read is done (it may have picked already)
            ScrambleBoxPending := k
            SetTimer, ScrambleBoxTakeLater, -60
            return true
        }
        ScrambleBoxTake(k, c)
        return true
    }
    if (!RegExMatch(job, "^Card([1-4])$", cm))
        return false
    k := cm1 + 0
    if (k > c.n) {
        ShowGsproTip("Only " . c.n . " cards on this screen", 1500)
        return true
    }
    ScrambleBoxPick := k
    ScrambleBoxFor := c.id
    if (c.auto)
        ScrambleBoxVote(k, c.n)
    OcrTrace("scramble: card " . k . " picked on the box (" . c.n . " cards)")
    ; Left-click the player's name: GSPro shows where that ball is.
    ; The name sits 7.8 USE-text heights above the top of its USE /
    ; Select text, centred over it (Bruce's real screens).
    pt := ScrambleNamePoint(c, k)
    if (IsObject(pt)) {
        DpiClickAt(pt[1], pt[2])
        ParkMouse()
    }
    return true
}

; Auto-Pick off: the cards were found by colours and one read; a
; fairway could look alike later.  So a box press first reads the
; thin strip around the USE / Select words (enlarged on small
; screens) - good for 3 s.  No button word there: the cards are
; gone, the press is the button's own key.  Auto-Pick on: its own
; read every 2 s is the proof.  A read already running: trust it.
ScrambleBoxConfirm(c) {
    global ScrambleBoxCards, ScrambleBoxRetry, ScrambleBoxPause, ScrambleBoxOkTick, ScrambleBoxOkId, OcrBusy
    if (c.auto)
        return true
    if (ScrambleBoxOkId = c.id && A_TickCount - ScrambleBoxOkTick < 3000)
        return true
    if (OcrBusy)
        return true
    x0 := 999999, x1 := -999999, y0 := 999999, y1 := -999999, hh := 0
    for i, u in c.uses
        x0 := Min(x0, u.x), x1 := Max(x1, u.x + u.w), y0 := Min(y0, u.y), y1 := Max(y1, u.y + u.h), hh := Max(hh, u.h)
    if (hh <= 0)
        return false
    rx := Round(x0 - 3 * hh), ry := Round(y0 - 1.5 * hh), rw := Round(x1 - x0 + 6 * hh), rh := Round(y1 - y0 + 3 * hh)
    found := 0
    OcrLockTake()
    try {
        ; The animated green grid can spoil one frame (as it did for
        ; Auto-Pick): two sizes, then both again a moment later.
        for i, f in (hh < 24 ? [2, 3, 0, 2, 3] : [1, 2, 0, 1, 2]) {
            if (!f) {
                Sleep, 150
                continue
            }
            o := (f > 1) ? OcrRegionScaled(rx, ry, rw, rh, f) : OcrRegion(rx, ry, rw, rh)
            found := ScrambleButtons({lines: o.lines}).MaxIndex()
            if (found)
                break
        }
    } catch appErr {
        LogAppError("ScrambleBoxConfirm", appErr)
        found := 1      ; the reader failed, not the screen
    }
    OcrBusy := false
    if (found) {
        ScrambleBoxOkId := c.id, ScrambleBoxOkTick := A_TickCount
        return true
    }
    OcrTrace("scramble watch: no cards at the press - the button keeps its own job")
    ScrambleBoxCards := ""
    ScrambleBoxPause := A_TickCount + 3000
    CheatHide()
    return false
}

; Auto-Pick takes the box's card at zero: the box choice gets 1000
; votes on top of the reads (ScrambleVoteLeader is unchanged).
ScrambleBoxVote(k, n) {
    global ScrambleVotes, ScrambleReadsN, ScrambleVoteLast, ScrambleBoxBoost
    cn := 0
    for key, v in ScrambleReadsN
        cn := Max(cn, key + 0)
    if (!cn)
        cn := n
    if (ScrambleBoxBoost != "" && ScrambleVotes.HasKey(ScrambleBoxBoost))
        ScrambleVotes[ScrambleBoxBoost] -= 1000
    key := cn . "-" . k
    ScrambleVotes[key] := (ScrambleVotes.HasKey(key) ? ScrambleVotes[key] : 0) + 1000
    ScrambleVoteLast := key
    ScrambleBoxBoost := key
}

; AIM right: the card's number goes to GSPro, as Auto-Pick sends it.
ScrambleBoxTake(k, c) {
    global ScrambleCoolDown, ScrambleArmedTick, ScrambleTries, ScrambleLastRead, ScrambleBoxCards
    global ScrambleBoxPick, ScrambleBoxRetry, ScrambleBoxPause
    ScrambleHidePreview()
    ; A held keypress into the game window, like every box key GSPro
    ; must not miss between frames (SendSecondaryKey).
    if (!SendSecondaryKey(k . ""))
        return
    if (c.auto) {
        ScrambleCoolDown := true
        ScrambleArmedTick := 0
        ScrambleTries := 0
        SetTimer, ScrambleZero, Off
        lr := ScrambleLastRead
        if (IsObject(lr))
            ScrambleLogDecision(lr.n, lr.cards, lr.minShot, k, "OK - PICKED " . k . " on the box (AIM right)")
    } else {
        ScrambleBoxCards := ""
        ScrambleBoxPause := A_TickCount + 3000   ; the cards are going away
    }
    ScrambleBoxPick := 0
    global FnIsDown
    if (!FnIsDown)
        CheatHide()
    ScreenWatchHurry()
    OcrTrace("scramble: card " . k . " taken on the box (AIM right)")
}

; Auto-Pick off: the cheap look for the cards, one read when they
; show up, gone after two looks without them.
ScrambleBoxWatchStep(win) {
    global ScrambleAutoPick, ScrambleBoxCards, ScrambleBoxHits, ScrambleBoxMiss, ScrambleBoxRetry, ScrambleBoxPause
    global ReliefNoFn, ReliefWatchUp, OcrBusy, GSProWinNeedle, GSProWinExclude, FnIsDown
    global ScrambleBoxWait, ScrambleBoxTick
    if (ScrambleAutoPick || ReliefWatchUp || !ReliefNoFn) {
        ScrambleBoxCards := ""
        ScrambleBoxHits := 0
        return
    }
    ; Looking for cards: every other tick (0.8 s) is plenty.  Cards
    ; that are up: their words are checked at every tick (one small
    ; copy), so the sheet goes sooner when they are taken (v5.3.1).
    ScrambleBoxTick := !ScrambleBoxTick
    if (ScrambleBoxTick && !IsObject(ScrambleBoxCards))
        return
    if (CheatCovers(win.x + Round(win.w * 0.15), win.y + Round(win.h * 0.50), Round(win.w * 0.70), Round(win.h * 0.38)))
        return
    global ScrambleBoxSeen, ScrambleBoxHold, ScrambleBoxFails, ScrambleBoxPrev, ScrambleBoxWeakNext, ScrambleBoxWeakTries
    look := ""
    still := IsObject(ScrambleBoxCards) ? TextStillThere(ScrambleBoxCards.uses) : -1
    if (still < 0)
        look := ScrambleBandLook(win)
    if (IsObject(ScrambleBoxCards)) {
        ; Cards that were read: are their Select words still where
        ; they were?  (Not a matter of colours.)  Words that cannot be
        ; checked: the sign the cards were found by - or, for cards
        ; found without one, the strip as it was when they were read.
        if (still < 0)
            still := ScrambleBoxCards.weak ? (LookChanged(look, ScrambleBoxCards.look, false) < 2) : look.strong
        if (!still) {
            ScrambleBoxMiss += 1
            if (ScrambleBoxMiss >= 2) {
                ScrambleBoxCards := ""
                ScrambleBoxHits := 0
                ScrambleBoxPrev := ""
                OcrTrace("scramble watch: cards gone")
                if (!FnIsDown)
                    CheatHide()
            } else {
                ScreenWatchHurry()      ; the second look in 150 ms
            }
            return
        }
    }
    ScrambleBoxMiss := 0
    ; A second opinion (v5.3.0): fewer than four cards were read and
    ; nothing has been picked yet - one more read about a second and a
    ; half later.  The green's moving grid can spoil a single read (as
    ; it once did for Auto-Pick); the cards only ever become more.
    global ScrambleBoxPick, ScrambleBoxFor
    sc := ScrambleBoxCards
    if (IsObject(sc) && sc.n < 4 && !sc.again && A_TickCount - sc.at >= 1500 && !OcrBusy && !(ScrambleBoxPick && ScrambleBoxFor = sc.id)) {
        sc.again := true
        OcrLockTake()
        rd := ""
        try {
            rd := ScrambleBoxRead(win)
        } catch appErr {
            LogAppError("ScrambleBoxWatch", appErr)
        }
        OcrBusy := false
        if (IsObject(rd) && rd.n > sc.n && rd.n <= 4) {
            ScrambleBoxCards := {uses: rd.uses, n: rd.n, hwnd: win.hwnd, auto: false, id: "b" . A_TickCount, lines: rd.lines, how: sc.how . "; again " . rd.how, at: A_TickCount, again: true, weak: sc.weak, look: sc.look}
            TextStamp(ScrambleBoxCards.uses)
            ScrambleLearn(ScrambleBoxCards, win)
            OcrTrace("scramble watch: " . rd.n . " cards on a second read (" . rd.how . ")")
        }
        return
    }
    if (IsObject(ScrambleBoxCards) || !IsObject(look) || A_TickCount < ScrambleBoxPause)
        return
    ; No cards known.  Does the strip stand still (as at the last
    ; look), and has it changed since a read that found no cards in it?
    stands := IsObject(ScrambleBoxPrev) && LookChanged(look, ScrambleBoxPrev, false) < 2
    ScrambleBoxPrev := look
    changed := false
    if (IsObject(ScrambleBoxSeen)) {
        ScrambleBoxSeen.changed := (LookChanged(look, ScrambleBoxSeen.look, false) >= 2) ? ScrambleBoxSeen.changed + 1 : 0
        changed := (ScrambleBoxSeen.changed >= 2)
    }
    if (look.strong) {
        ; a sign of the cards: read once the picture stands still (or
        ; at the second look with the sign, over moving scenery); a
        ; picture that was read and held no cards is left alone while
        ; it stays as it is and read again the moment it changes
        ScrambleBoxHits += 1
        if ((ScrambleBoxHits < 2 && !stands) || A_TickCount < ScrambleBoxHold)
            return
    } else {
        ; No sign the program knows.  Cards in a look it has never
        ; seen are still found: one small read of the strip when the
        ; picture has changed and stands still - at most every 5 s,
        ; and once a minute after 20 such reads without cards, or when
        ; this PC has learned its cards on this picture shape (then
        ; its own sign is the one to go by).
        ScrambleBoxHits := 0
        if (!stands || A_TickCount < ScrambleBoxWeakNext)
            return
    }
    ; The wait after a read that found no cards belongs to that
    ; remembered picture only (v5.3.0 kept it after cards had been
    ; found and taken, so the next cards could wait up to two minutes
    ; for their read).  A sign showing up on a picture that only had a
    ; small read is read in full at once.
    waiting := IsObject(ScrambleBoxSeen) && A_TickCount < ScrambleBoxRetry
    if (OcrBusy || (waiting && !changed && !(look.strong && !ScrambleBoxSeen.strong)))
        return
    byChange := waiting     ; read because the picture changed, not because its wait is over
    OcrLockTake()
    uses := "", readLines := "", readHow := ""
    try {
        if (look.strong || ScrambleStripProbe(win)) {
            rd := ScrambleBoxRead(win)
            uses := rd.uses, readLines := rd.lines, readHow := rd.how
        }
    } catch appErr {
        LogAppError("ScrambleBoxWatch", appErr)
    }
    OcrBusy := false
    if (IsObject(uses) && uses.Length() >= 2) {
        ScrambleBoxCards := {uses: uses, n: Min(uses.Length(), 4), hwnd: win.hwnd, auto: false, id: "b" . A_TickCount, lines: readLines, how: readHow, at: A_TickCount, again: false, weak: !look.strong, look: look}
        ScrambleBoxWait := 0
        ScrambleBoxRetry := 0
        ScrambleBoxHold := 0
        ScrambleBoxSeen := ""
        ScrambleBoxFails := {n: 0, at: 0}
        ScrambleBoxWeakTries := 0
        TextStamp(ScrambleBoxCards.uses)      ; the Select words as they stand, for "still there?"
        ScrambleLearn(ScrambleBoxCards, win)
        OcrTrace("scramble watch: " . uses.Length() . " cards on screen (" . readHow . "; picture " . win.w . " x " . win.h . (look.strong ? "" : "; no sign known - found by the small read") . ")")
    } else {
        ; No cards in this picture.  While it stays as it is, it is
        ; read again less and less often (after a sign: 3, 6, 12, 24,
        ; 30 s; without one: 30, 60, 120 s).  A changed picture is read
        ; at once after a sign, one that keeps changing at most every
        ; 12 s (WatchHold).
        same := IsObject(ScrambleBoxSeen) && LookChanged(look, ScrambleBoxSeen.look, false) < 2
        if (look.strong) {
            ScrambleBoxWait := (same && ScrambleBoxWait) ? Min(30000, ScrambleBoxWait * 2) : 3000
            ScrambleBoxHold := byChange ? A_TickCount + WatchHold(ScrambleBoxFails) : 0
        } else {
            ScrambleBoxWait := (same && ScrambleBoxWait) ? Min(120000, ScrambleBoxWait * 2) : 30000
            ScrambleBoxWeakTries += 1
            ScrambleBoxWeakNext := A_TickCount + ((ScrambleBoxWeakTries >= 20 || ScrambleLearnedShape(win)) ? 60000 : 5000)
        }
        ScrambleBoxRetry := A_TickCount + ScrambleBoxWait
        ScrambleBoxSeen := {look: look, changed: 0, strong: look.strong}
    }
}

; One small read of the card strip (0.56 to 0.86 heights down, the
; middle 1.7 heights - a third of what a full read of a 4K picture
; takes), at the size the reader needs for this picture: the number
; of USE / Select words in it.
ScrambleStripProbe(win) {
    w := Min(win.w, Round(win.h * 1.7))
    x := win.x + (win.w - w) // 2, y := win.y + Round(win.h * 0.56), h := Round(win.h * 0.30)
    f := (win.h >= 1300) ? 1 : (win.h >= 850) ? 2 : 3
    o := (f = 1) ? OcrRegion(x, y, w, h) : OcrRegionScaled(x, y, w, h, f)
    n := ScrambleButtons({lines: o.lines}).Length()
    if (n)
        OcrTrace("scramble watch: small read of the strip (" . f . "x) - " . n . " Select words")
    return n
}

; The card buttons for the box, every one of them (v5.3.0).  One read
; can leave a card out: Windows' reader loses small white print on the
; highlighted card's blue button first (1641 x 1020: 2 of 3 and 3 of 4
; cards; 1280 x 796: 2 of 4).  A card left out would shift the numbers,
; so on a picture under 2000 px high (in the Windows tests a 1440-line
; picture lost a card too; 4K reads every card) the card strip is read
; again enlarged (2x; 2x and 3x under 1300 px; 3x and 4x under 850 px)
; and the read with the most buttons in one row counts.  Once, when
; the cards show up.
; {uses: [left to right], lines, n, how}
ScrambleBoxRead(win) {
    global GSProWinNeedle, GSProWinExclude
    best := [], bestLines := "", how := ""
    scan := ScanWinClient(GSProWinNeedle, GSProWinExclude)
    if (!scan.found)
        return {uses: best, lines: "", n: 0, how: "no window"}
    rscan := ScrambleRecoverCards(scan)
    best := ScrambleRowButtons(rscan.lines), bestLines := rscan.lines
    how := "1x: " . best.Length()
    if (best.Length() < 4 && win.h < 2000) {
        band := ScrambleCardStrip(scan.win)
        for i, f in (win.h < 850 ? [3, 4] : win.h < 1300 ? [2, 3] : [2]) {
            o := OcrRegionScaled(band.x, band.y, band.w, band.h, f)
            u2 := ScrambleRowButtons(o.lines)
            how .= ", " . f . "x: " . u2.Length()
            if (u2.Length() > best.Length() && u2.Length() <= 4)
                best := u2, bestLines := o.lines
            if (best.Length() >= 4)
                break
        }
    }
    else if (best.Length() >= 1 && best.Length() < 4) {
        ; a 4K picture: every card is read as it is; one more look at
        ; the strip a moment later, in case this one caught a bad frame
        Sleep, 150
        band := ScrambleCardStrip(scan.win)
        o := OcrRegion(band.x, band.y, band.w, band.h)
        u2 := ScrambleRowButtons(o.lines)
        how .= ", strip: " . u2.Length()
        if (u2.Length() > best.Length() && u2.Length() <= 4)
            best := u2, bestLines := o.lines
    }
    best := ScrambleFillGaps(best)
    return {uses: best, lines: bestLines, n: best.Length(), how: how}
}

; The card strip for an enlarged read: the cards' band (0.45 to 0.92
; heights down), 1.7 heights wide around the middle - the full width
; on a 16:10 picture, the middle of a wider one (an ultrawide strip
; enlarged whole would be too big for Windows' reader).
ScrambleCardStrip(win) {
    band := ScrambleCardBand(win)
    w := Min(win.w, Round(win.h * 1.7))
    return {x: win.x + (win.w - w) // 2, y: band.y, w: w, h: band.h}
}

; The USE / Select words of one read that share a row, left to right.
; A stray word elsewhere on the screen is not a card; a word read
; twice counts once.
ScrambleRowButtons(lines) {
    all := ScrambleButtons({lines: lines})
    row := []
    for i, a in all {
        r := []
        for j, b in all {
            if (Abs((b.y + b.h / 2) - (a.y + a.h / 2)) <= 1.2 * Max(a.h, 1))
                r.Push(b)
        }
        if (r.Length() > row.Length())
            row := r
    }
    out := []
    Loop, % row.Length() {
        pick := 0
        for i, b in row {
            if (!pick || b.x < row[pick].x)
                pick := i
        }
        b := row.RemoveAt(pick)
        last := out.Length() ? out[out.Length()] : ""
        if (IsObject(last) && Abs((b.x + b.w / 2) - (last.x + last.w / 2)) < Max(b.h, last.h))
            continue
        out.Push(b)
    }
    return out
}

; Cards stand in an even row.  Three buttons with one double-wide gap
; mean a card between them was not read: it gets its place.
ScrambleFillGaps(uses) {
    n := uses.Length()
    if (n < 3 || n >= 4)
        return uses
    pitch := 0
    Loop, % n - 1 {
        d := (uses[A_Index + 1].x + uses[A_Index + 1].w / 2) - (uses[A_Index].x + uses[A_Index].w / 2)
        pitch := pitch ? Min(pitch, d) : d
    }
    if (pitch <= 0)
        return uses
    out := []
    for i, u in uses {
        out.Push(u)
        if (i < n) {
            gap := (uses[i + 1].x + uses[i + 1].w / 2) - (u.x + u.w / 2)
            m := Round(gap / pitch)
            if (m = 2 && Abs(gap - 2 * pitch) <= 0.15 * pitch)
                out.Push({x: Round(u.x + gap / 2), y: u.y, w: u.w, h: u.h, text: "(between)"})
        }
    }
    return (out.Length() <= 4) ? out : uses
}

; The scramble cards in the card strip, 0.56 to 0.86 heights down,
; across the middle, in ONE copy.  Bruce, 2026-11-28: "people may
; change there colors and there scenary so id rather not rely heavily
; on exact colors".  The signs that say "cards" are therefore several,
; and none of them is one fixed shade for every PC:
;   - this PC's own learned cards (the colours GSPro really draws
;     here, learned from every read that found cards);
;   - a flat, strongly coloured button inside a darker card (the
;     highlighted card's Select / USE button - blue on Bruce's
;     screens, any colour will do; on his six screenshots it is found
;     at every size and in every recolouring that keeps any colour);
;   - the older look's chosen card (R2 G39 B58), kept for it.
; With one of these the strip is read in full at once.  Without any
; (a look the program has never seen, a display without colour) the
; watch still finds the cards, more slowly: see ScrambleBoxWatchStep.
; The words read decide in every case.
; lum: the strip's brightness in 70 parts, for LookChanged.
; srcDC (tests): a DC holding a screenshot.  {strong, lum}
ScrambleBandLook(win, srcDC := 0) {
    res := {strong: false, lum: ""}
    learned := ScrambleLearnedLook(win, srcDC) ? true : false
    res.strong := learned
    ; The middle 70% of Bruce's 16:10 pictures is 1.13 heights wide.
    ; On a wider picture (16:9, ultrawide) the cards still stand in the
    ; middle, so the look keeps that width there instead of thinning
    ; out across the extra width.
    w := Min(Round(win.w * 0.70), Round(win.h * 1.13))
    if (w < 80 || win.h < 100)
        return res
    ys := []
    for i, f in [0.56, 0.61, 0.66, 0.71, 0.76, 0.81, 0.86]
        ys.Push(win.y + Round(win.h * f))
    o := ScreenRows(srcDC, win.x + (win.w - w) // 2, w, ys)
    if (o.ok) {
        navy := 0, n := o.rows * 80
        lums := []
        Loop, % o.rows {
            row := o.off[A_Index]
            ; each row in 10 parts of 8 samples
            Loop, 10 {
                gi := A_Index, ls := 0
                Loop, 8 {
                    c := NumGet(o.bits + 0, row + Floor(((gi - 1) * 8 + A_Index - 0.5) * w / 80) * 4, "UInt")
                    b := c & 0xFF, g := (c >> 8) & 0xFF, r := (c >> 16) & 0xFF
                    if (r <= 20 && g >= 26 && g <= 56 && b >= 40 && b <= 80 && b - g >= 8 && g - r >= 18)
                        navy += 1       ; the older look's chosen card (R2 G39 B58)
                    ls += r * 77 + g * 150 + b * 29
                }
                lums.Push(ls >> 8)
            }
        }
        res.lum := lums
        res.strong := learned || (n && navy / n >= 0.007) || ScrambleAccentButton(o, w, ys[ys.MaxIndex()] - ys[1] + 1, win.h)
    }
    ScreenRowsFree(o)
    return res
}

; A strong sign of the cards in the strip (see ScrambleBandLook)?
ScrambleBoxLook(win, srcDC := 0) {
    return ScrambleBandLook(win, srcDC).strong
}

; Has this PC learned its cards on a picture of this shape?
ScrambleLearnedShape(win) {
    global ScrambleLearned
    asp := Round(win.w * 1000 / win.h)
    for n, pat in ScrambleLearned {
        if (IsObject(pat) && Abs(pat.aspect - asp) <= 20)
            return true
    }
    return false
}

; A flat, strongly coloured button inside a darker card, anywhere in
; the copied band (o: ScreenRows, w x bandH pixels, the picture is winH
; high).  No fixed colour: the button is one even colour, strong (any
; hue), a few times wider than high, 4% to 17% of the picture's height
; wide, with clearly darker paint on at least two of its sides.  Tried
; on Bruce's six scramble screenshots at three sizes, as they are and
; with the colours turned, swapped, halved, dimmed, washed and
; brightened (16 ways that keep colour): found every time; on the
; same views with the cards taken out (972 looks): never.  Grass has grain and a fairway or the sky is far wider
; than a button; if scenery ever passes, the read that follows finds
; no Select word and the watch leaves that picture alone.
; The work has a ceiling: paint that goes on above or below (a button
; is low) or sideways (a button is short) is skipped after two
; pixels, and one look measures at most 8 patches (it starts on
; another row each time, so nothing is passed over for long).  On
; Bruce's screenshots a look reads about 2,400 pixels, as the blue-
; only look before it did.
ScrambleAccentButton(o, w, bandH, winH) {
    static turn := 0
    stepY := Max(2, Round(winH * 0.008)), stepX := Max(2, Round(winH * 0.015))
    px := Max(1, winH // 360)          ; a patch is measured in steps of this many pixels
    minW := winH * 0.04, maxW := Round(winH * 0.17)
    maxH := winH * 0.055, low := Round(winH * 0.06)
    tol := Max(2, Round(winH * 0.005))         ; a letter's edge inside the button, a soft pixel
    y0 := Round(winH * 0.04)                   ; the band starts 0.56 down: rows from 0.60
    nRows := (bandH - 3 - y0) // stepY
    if (nRows < 1)
        return false
    turn := Mod(turn + 1, 3)
    budget := 8
    Loop, % nRows {
        y := y0 + Mod(A_Index - 1 + turn * (nRows // 3), nRows) * stepY
        x := 0, wide := -1
        while (x < w - 3) {
            c := NumGet(o.bits + 0, (y * w + x) * 4, "UInt")
            b := c & 0xFF, g := (c >> 8) & 0xFF, r := (c >> 16) & 0xFF
            ; strongly coloured: bright with clear colour, or less bright
            ; with vivid colour (a green or a dimmed button is as vivid
            ; as a blue one but its strongest channel is lower)
            mx := Max(r, g, b), vivid := mx - Min(r, g, b)
            if (vivid < 70 || (mx < 140 && (mx < 100 || vivid < 100))) {
                x += stepX
                wide := -1
                continue
            }
            ; still inside a stretch already found too wide (sky, a fairway)
            if (wide >= 0 && ScrambleSameColour(c, wide, 26)) {
                x += stepX
                continue
            }
            ; even paint: the same two pixels across and two rows down
            if (!ScrambleSameColour(c, NumGet(o.bits + 0, (y * w + x + 2) * 4, "UInt"), 10)
                || !ScrambleSameColour(c, NumGet(o.bits + 0, ((y + 2) * w + x) * 4, "UInt"), 10)) {
                x += stepX
                continue
            }
            ; the same paint a little way above or below: taller than
            ; any button (the edge of the band counts as other paint)
            if ((y - low >= 0 && ScrambleSameColour(c, NumGet(o.bits + 0, ((y - low) * w + x) * 4, "UInt"), 26))
                || (y + low < bandH && ScrambleSameColour(c, NumGet(o.bits + 0, ((y + low) * w + x) * 4, "UInt"), 26))) {
                x += stepX
                continue
            }
            ; the same paint half a button and a whole button further on:
            ; wider than any button
            if (x + maxW < w && ScrambleSameColour(c, NumGet(o.bits + 0, (y * w + x + maxW) * 4, "UInt"), 26)
                && ScrambleSameColour(c, NumGet(o.bits + 0, (y * w + x + maxW // 2) * 4, "UInt"), 26)) {
                wide := c
                x += stepX
                continue
            }
            budget -= 1
            if (budget < 0)
                return false
            ; the button's width on this row (its white word may cut through)
            xl := ScrambleRunEnd(o, w, y, x, -px, tol, 0, c, maxW)
            xr := ScrambleRunEnd(o, w, y, x, px, tol, w - 1, c, maxW)
            runW := xr - xl + 1
            if (runW > maxW) {
                wide := c
                x += stepX
                continue
            }
            if (runW >= minW) {
                ; its height, in the button's left margin (clear of the word)
                cx := xl + Round(runW * 0.08)
                yt := y
                while (yt - 1 >= 0 && y - yt <= maxH && ScrambleSameColour(c, NumGet(o.bits + 0, ((yt - 1) * w + cx) * 4, "UInt"), 26))
                    yt -= 1
                yb := y
                while (yb + 1 < bandH && yb - yt <= maxH && ScrambleSameColour(c, NumGet(o.bits + 0, ((yb + 1) * w + cx) * 4, "UInt"), 26))
                    yb += 1
                bh := yb - yt + 1
                if (bh >= winH * 0.010 && bh <= maxH && runW >= bh * 1.8 && runW <= bh * 7.5) {
                    ; clearly darker paint just beside and above the button
                    lumB := r * 77 + g * 150 + b * 29
                    dark := 0, my := (yt + yb) // 2
                    for i, pt in [[xl - tol - px, my], [xr + tol + px, my], [(xl + xr) // 2, yt - tol - px]] {
                        if (pt[1] < 0 || pt[1] >= w || pt[2] < 0 || pt[2] >= bandH)
                            continue
                        c3 := NumGet(o.bits + 0, (pt[2] * w + pt[1]) * 4, "UInt")
                        if (((c3 >> 16) & 0xFF) * 77 + ((c3 >> 8) & 0xFF) * 150 + (c3 & 0xFF) * 29 <= lumB * 0.6)
                            dark += 1
                    }
                    if (dark >= 2)
                        return true
                }
            }
            x := Max(xr, x) + stepX
        }
    }
    return false
}

; Two pixels of one colour (each channel within t)?
ScrambleSameColour(a, b, t) {
    return (Abs((a & 0xFF) - (b & 0xFF)) <= t && Abs(((a >> 8) & 0xFF) - ((b >> 8) & 0xFF)) <= t && Abs(((a >> 16) & 0xFF) - ((b >> 16) & 0xFF)) <= t)
}

; Where the colour c0 (or the white of the word on it) ends on row y,
; going from x in steps of dir; up to tol pixels of anything else are
; stepped over.  Gives up once it is more than maxW from the start.
ScrambleRunEnd(o, w, y, x, dir, tol, limit, c0, maxW) {
    x0 := x, last := x, miss := 0
    b0 := c0 & 0xFF, g0 := (c0 >> 8) & 0xFF, r0 := (c0 >> 16) & 0xFF
    Loop {
        x += dir
        if ((dir < 0 && x < limit) || (dir > 0 && x > limit))
            break
        c := NumGet(o.bits + 0, (y * w + x) * 4, "UInt")
        b := c & 0xFF, g := (c >> 8) & 0xFF, r := (c >> 16) & 0xFF
        if ((Abs(b - b0) <= 26 && Abs(g - g0) <= 26 && Abs(r - r0) <= 26) || (b >= 185 && g >= 185 && r >= 185)) {
            last := x, miss := 0
            if (Abs(last - x0) > maxW)
                break
        } else {
            miss += Abs(dir)
            if (miss > tol)
                break
        }
    }
    return last
}

; ---- Learned scramble cards (v5.3.0, "make it smarter to work every
; time") ----
; Every confirmed read of the cards teaches the cheap look what THIS
; PC's GSPro draws: the colour just left and right of each USE /
; Select word (inside its button) at that spot, as shares of the
; game picture.  Kept in settings.ini per number of cards, so any
; GSPro look, theme or display is recognised with a handful of pixels
; from then on.  A spot matches any button colour learned with it, so
; the highlight moving to another card does not hide the cards.
ScrambleLearn(c, win, srcDC := 0) {
    global ScrambleLearned, ConfigFile
    n := c.n
    if (n < 2 || n > 4 || win.w <= 0 || win.h <= 0)
        return false
    spots := []
    for k, u in c.uses {
        if (k > 4)
            break
        yy := Round(u.y + u.h / 2)
        spots.Push([Round(u.x - 0.6 * u.h), yy, Round(u.x + u.w + 0.6 * u.h)])
    }
    x0 := 999999, x1 := -999999, y0 := 999999, y1 := -999999
    for i, sp in spots
        x0 := Min(x0, sp[1]), x1 := Max(x1, sp[3]), y0 := Min(y0, sp[2]), y1 := Max(y1, sp[2])
    if (x1 - x0 > 8000 || y1 - y0 > 2000)
        return false
    blk := ScreenBlock(x0, y0, x1 - x0 + 1, y1 - y0 + 1, srcDC)
    pts := [], good := 0
    for i, sp in spots {
        cl := ScreenBlockPixel(blk, sp[1], sp[2]), cr := ScreenBlockPixel(blk, sp[3], sp[2])
        if (cl < 0 || cr < 0 || ColorGap(cl, cr) > 24)
            continue        ; not inside a solid button there
        pts.Push([sp[1], sp[2], cl], [sp[3], sp[2], cr])
        good += 1
    }
    ScreenRowsFree(blk)
    if (good < 2)
        return false
    str := Round(win.w * 1000 / win.h) . "|"
    for i, p in pts
        str .= (i > 1 ? ";" : "") . Round((p[1] - win.x) * 100000 / win.w) . "," . Round((p[2] - win.y) * 100000 / win.h) . "," . p[3]
    pat := ScrambleParsePattern(str)
    if (!IsObject(pat))
        return false
    ScrambleLearned[n] := pat
    if (!srcDC)
        IniWrite, %str%, %ConfigFile%, Scramble, Cards%n%
    OcrTrace("scramble cards learned: " . n . " cards, " . good . " buttons")
    return true
}

; "aspect|x,y,colour;..." (x, y in 1/100000 of the game picture,
; colour 0x00BBGGRR) -> {aspect, pts, palette} or "" if malformed.
ScrambleParsePattern(str) {
    p := StrSplit(str, "|")
    if (p.MaxIndex() != 2 || !RegExMatch(p[1], "^\d{3,5}$"))
        return ""
    pts := [], palette := []
    for i, q in StrSplit(p[2], ";") {
        v := StrSplit(q, ",")
        if (v.MaxIndex() != 3 || !RegExMatch(v[1], "^\d{1,6}$") || !RegExMatch(v[2], "^\d{1,6}$") || !RegExMatch(v[3], "^\d{1,8}$"))
            return ""
        if (v[1] > 100000 || v[2] > 100000 || v[3] > 0xFFFFFF)
            return ""
        pts.Push([v[1] / 100000, v[2] / 100000, v[3] + 0])
        known := false
        for j, pc in palette {
            if (ColorGap(pc, v[3] + 0) <= 24)
                known := true
        }
        if (!known)
            palette.Push(v[3] + 0)
    }
    return (pts.MaxIndex() >= 4 && pts.MaxIndex() <= 8) ? {aspect: p[1] + 0, pts: pts, palette: palette} : ""
}

; Largest channel difference of two colours (either byte order).
ColorGap(a, b) {
    return Max(Abs((a & 0xFF) - (b & 0xFF)), Abs(((a >> 8) & 0xFF) - ((b >> 8) & 0xFF)), Abs(((a >> 16) & 0xFF) - ((b >> 16) & 0xFF)))
}

; The learned spots for this picture shape: number of cards seen, or 0.
ScrambleLearnedLook(win, srcDC := 0) {
    global ScrambleLearned
    asp := Round(win.w * 1000 / win.h)
    for n, pat in ScrambleLearned {
        if (!IsObject(pat) || Abs(pat.aspect - asp) > 20)
            continue
        x0 := 999999, x1 := -999999, y0 := 999999, y1 := -999999, xy := []
        for i, pt in pat.pts {
            x := win.x + Round(pt[1] * win.w), y := win.y + Round(pt[2] * win.h)
            xy.Push([x, y])
            x0 := Min(x0, x), x1 := Max(x1, x), y0 := Min(y0, y), y1 := Max(y1, y)
        }
        blk := ScreenBlock(x0, y0, x1 - x0 + 1, y1 - y0 + 1, srcDC)
        hits := 0
        for i, q in xy {
            c := ScreenBlockPixel(blk, q[1], q[2])
            if (c < 0)
                continue
            for j, pc in pat.palette {
                if (ColorGap(c, pc) <= 30) {
                    hits += 1
                    break
                }
            }
        }
        ScreenRowsFree(blk)
        if (hits >= Ceil(xy.MaxIndex() * 0.75))
            return n
    }
    return 0
}

; Where to click card k's player name: over the card's Select button,
; on the row the names stand on (found from the read), else 6.4
; Select-heights above the Select word (Bruce's GSPro 4 bay photos:
; the names stand about 6.2 up).  [x, y] or "".
ScrambleNamePoint(c, k) {
    global ScrambleLastLines
    u := c.uses[k]
    if (!IsObject(u))
        return ""
    lines := IsObject(c.lines) ? c.lines : ScrambleLastLines
    pt := ScrambleNameFromLines(lines, c.uses, k)
    return IsObject(pt) ? pt : [Round(u.x + u.w / 2), Round(u.y - 6.4 * u.h)]
}

; Every card's name stands on one row: the top row of words on the
; cards, 4.3 to 11 Select-heights above the Select row (the names are
; 5 to 8 up depending on how tall the reader boxes the word Select;
; the yards, 3 to 3.7 up, are digits only; the lie line is 2.5 up).  One
; name read on any card gives the row for all of them - a two-letter
; name the reader skipped, or names it ran together into one line
; across the cards, do not send the click to the lie line.  [x, y] or
; "" (no name row read).
ScrambleNameFromLines(lines, uses, k) {
    u := uses[k]
    if (!IsObject(lines) || !IsObject(u) || u.h <= 0)
        return ""
    minX := "", maxX := "", rowY := 0, rowH := 0, n := 0
    for i, o in uses {
        c := o.x + o.w / 2
        minX := (minX = "" || c < minX) ? c : minX
        maxX := (maxX = "" || c > maxX) ? c : maxX
        rowY += o.y, rowH += o.h, n += 1
    }
    if (!n || rowH <= 0)
        return ""
    rowY /= n, rowH /= n
    pitch := (n >= 2 && maxX > minX) ? (maxX - minX) / (n - 1) : rowH * 9
    left := minX - pitch * 0.5, right := maxX + pitch * 0.5
    best := ""
    for i, ln in lines {
        if (ln.x + ln.w < left || ln.x > right || ln.h > 4 * rowH)
            continue        ; not on the cards
        cy := ln.y + ln.h / 2
        up := (rowY - cy) / rowH
        if (up < 4.3 || up > 11)
            continue
        t := Trim(ln.text)
        if (StrLen(t) < 2 || !RegExMatch(t, "[A-Za-z]"))
            continue        ; a card's number badge, the yards
        if (best = "" || cy < best)
            best := cy
    }
    return (best = "") ? "" : [Round(u.x + u.w / 2), Round(best)]
}

; The sheet's labels on the scramble screen: only the cards there are
; (bottom row) and AIM right to take one - nothing else, no FN ring.
CheatScrambleLabels(model, c) {
    k := ScrambleBoxTakeCard(c)
    out := []
    for i, m in model {
        t := ""
        job := ScreenJob("scramble", m.id)     ; (v5.4.1: the profile's layout)
        lb := LabelGet("scramble", m.id)       ; (v5.4.1: its own label)
        if (RegExMatch(job, "^Card([1-4])$", cm)) {
            if (cm1 <= c.n)
                t := (lb != "") ? lb : "CARD " . cm1
        } else if (job = "Take") {
            t := (lb != "") ? lb : (k ? "TAKE CARD " . k : "TAKE CARD")
        } else if (job = "own" && lb != "") {
            t := lb
        }
        out.Push({id: m.id, text: t, dim: false, fn: false})
    }
    return out
}

; FN-down prefetch: read the panel corner (lock must be free).
; True when the GSPro 4 relief panel is up.
ReliefPrefetch() {
    global OcrBusy, FnIsDown
    OcrStaleCheck()
    if (OcrBusy)
        return false
    OcrLockTake()
    rel := ""
    try {
        rel := ReliefProbe()
    } catch appErr {
        LogAppError("ReliefPrefetch", appErr)
    }
    OcrBusy := false
    if (IsObject(rel) && rel.found) {
        if (FnIsDown)
            SetTimer, OcrPrefetch, -1500   ; keep it fresh while FN is held
        return true
    }
    return false
}

; Read the GSPro window's panel corner (caller holds the OCR lock).
ReliefProbe() {
    global GSProWinNeedle, GSProWinExclude, ReliefLast
    wr := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
    if (!wr.found) {
        ReliefLast := {found: false, opts: [], at: A_TickCount}
        return ReliefLast
    }
    ; v5.4.0: the corner is copied BEFORE the read and the words'
    ; marks are taken from that copy.  A read takes 0.2 to 1 s.  GSPro
    ; does not take the list away in the instant of an Enter, Rehit or
    ; Mulligan.  v5.3.1 took the
    ; marks AFTER the read: a read that caught the list as it closed
    ; remembered the tee picture instead of the words, the tee picture
    ; then matched itself at every look, and the sheet stayed up with
    ; the buttons on their relief jobs (Bruce, 2026-11-30).
    r := ReliefRegion(wr)
    pre := ScreenBlock(r.x, r.y, r.w, r.h)
    rel := ReliefRead(wr)
    if (rel.found) {
        rel.readAt := A_TickCount
        if (IsObject(pre) && pre.ok) {
            for i, o in rel.opts
                o.mask := TextMask(pre, o.x, o.y, o.w, o.h)
            ; ... and looked for once more now: words that went while
            ; they were being read are a list that is closing (gone).
            rel.gone := (TextStillThere(rel.opts) = 0)
        } else {
            TextStamp(rel.opts)
            rel.gone := false
        }
        OcrTrace("  GSPro 4 relief panel: " . ReliefNote(rel) . (rel.gone ? " - closing (its words went while it was read)" : ""))
    }
    if (IsObject(pre))
        ScreenRowsFree(pre)
    ReliefLast := rel
    return ReliefLast
}

; The panel corner of a GSPro client rect.  reader (tests): a Func
; called (x, y, w, h, scale) returning {lines: [...]} in real pixels.
ReliefRegion(win) {
    return {x: win.x, y: win.y, w: Round(win.w * 0.30), h: Round(win.h * 0.50)}
}

ReliefRead(win, reader := "") {
    r := ReliefRegion(win)
    ; The titles are about 1.5% of the picture's height: read them at
    ; 30 px or more (v5.3.0: 3x under 950 px - at 1280 x 800 a 2x read
    ; lost the second word of FLAG LINE).
    sc := (win.h >= 1300) ? 1 : (win.h >= 950) ? 2 : 3
    o := ReliefReadPart(r, sc, reader)
    rel := ReliefParse(o.lines)
    ; Nothing read although something dark and flat stands in the
    ; corner (a very small picture: 1024 x 637 in the Windows tests):
    ; once more, one step larger.  Not when the corner is scenery - an
    ; FN press during play costs one read, as before - and not on a 4K
    ; picture, whose print is large enough as it is (GSPro 4's player
    ; board stands in this corner all round long).
    if (!rel.found && sc < 4 && (IsObject(reader) || (win.h < 2000 && ReliefLook(win).any))) {
        oB := ReliefReadPart(r, sc + 1, reader)
        relB := ReliefParse(oB.lines)
        if (relB.found)
            rel := relB, o := oB, sc += 1
    }
    ; Small print (a picture between sizes, or a shape on which GSPro
    ; draws the panel smaller): titles read at under 34 px are read once
    ; more, one step larger; that read counts unless it finds fewer
    ; choices.  (At 1280 x 796 a 30 px read lost the second word of
    ; FLAG LINE.)
    if (rel.found && sc < 4) {
        th := 0
        for i, op in rel.opts
            th := Max(th, op.h)
        if (th > 0 && th * sc < 34) {
            oB := ReliefReadPart(r, sc + 1, reader)
            relB := ReliefParse(oB.lines)
            if (relB.found && relB.opts.MaxIndex() >= rel.opts.MaxIndex())
                rel := relB, o := oB, sc += 1
        }
    }
    ; Any picture shape (v5.3.0): on Bruce's screens the whole panel
    ; sits well inside this corner (it ends 0.365 heights across and,
    ; with four choices, 0.447 down).  On a wider picture GSPro may
    ; draw it bigger.  A list that runs to the edge of what was read -
    ; no room left for one more choice - is read again with more room;
    ; the read with more choices counts.
    rr := r
    if (rel.found && ReliefAtEdge(rel, r)) {
        r2 := {x: win.x, y: win.y, w: Round(win.w * 0.48), h: Round(win.h * 0.88)}
        o2 := ReliefReadPart(r2, sc, reader)
        rel2 := ReliefParse(o2.lines)
        if (rel2.found && rel2.opts.MaxIndex() > rel.opts.MaxIndex())
            rel := rel2, o := o2, rr := r2
    }
    ; A choice missed in the middle of the list keeps its place (see
    ; ReliefFillGaps); the list is then read once more, one step
    ; larger, and that read counts when it has the missing choice.
    if (rel.found && ReliefFillGaps(rel, win.h) && sc < 4) {
        oB := ReliefReadPart(rr, sc + 1, reader)
        relB := ReliefParse(oB.lines)
        gB := relB.found ? ReliefFillGaps(relB, win.h) : 0
        if (relB.found && gB < rel.gaps && relB.opts.MaxIndex() >= rel.opts.MaxIndex())
            rel := relB, o := oB
    }
    if (rel.found) {
        ReliefNumberFromCircles(rel, o.lines)
        ReliefNamesFromDetails(rel, o.lines)
    }
    rel.win := win
    rel.lines := o.lines     ; kept for the trace when a read surprises
    rel.at := A_TickCount
    return rel
}

ReliefReadPart(r, sc, reader := "") {
    if (IsObject(reader))
        return reader.Call(r.x, r.y, r.w, r.h, sc)
    return (sc > 1) ? OcrRegionScaled(r.x, r.y, r.w, r.h, sc) : OcrRegion(r.x, r.y, r.w, r.h)
}

; Does the list run to the bottom or the right edge of the part that
; was read?  (No room below the last choice for another one, or a
; title ending at the right edge.)
ReliefAtEdge(rel, r) {
    n := rel.opts.MaxIndex()
    if (!n)
        return false
    last := rel.opts[n]
    pitch := (n >= 2) ? (last.y - rel.opts[1].y) / (n - 1) : last.h * 3.7
    if (last.y + pitch + last.h > r.y + r.h)
        return true
    for i, o in rel.opts {
        if (o.x + o.w + o.h > r.x + r.w)
            return true
    }
    return false
}

; A choice's title: capitals only once the number badge ("1 ")
; and the stroke badge ("+1", "NO STROKE") read on the same line
; are removed.  "" when the line is not a title.
; The known name a title's last word(s) belong to ("" = none).
ReliefTailName(t) {
    static tails := {"DROP": "LATERAL DROP", "LINE": "FLAG LINE", "ZONE": "DROP ZONE", "LIES": "PLAY IT AS IT LIES", "IT LIES": "PLAY IT AS IT LIES", "AS IT LIES": "PLAY IT AS IT LIES"}
    u := Trim(t)
    StringUpper, u, u
    return tails.HasKey(u) ? tails[u] : ""
}

ReliefTitleText(text) {
    ; A title is the run of capital words at the start of its line.
    ; Anything after it is dropped: GSPro's callout for the picked
    ; choice ("MULLIGAN / From your last spot ... / No stroke, replay
    ; the shot") and the map's labels sit at the ball's last spot, which
    ; can be right beside the panel; when one of their lines shares a
    ; title's row the reader returns both as one line ("MULLIGAN NO
    ; STROKE No stroke, re").  v5.2.1 then lost the title, so the
    ; Mulligan button saw no Mulligan on water until the map was moved
    ; (Bruce, 2026-11-24).  Leading 1-2 character pieces (the choice's
    ; number circle, a speck) are skipped first.
    run := "", started := false
    Loop, Parse, text, %A_Space%%A_Tab%
    {
        w := A_LoopField
        if (w = "")
            continue
        if (!started && StrLen(w) <= 2)
            continue
        started := true
        ; Capitals; one small letter per word (from 3 letters) is
        ; allowed: the reader turns a capital I into l now and then.
        if (!RegExMatch(w, "^[A-Za-z]+$"))
            break
        up := StrLen(RegExReplace(w, "[^A-Z]", ""))
        low := StrLen(w) - up
        if (up < 1 || low > ((StrLen(w) >= 3) ? Max(1, StrLen(w) // 5) : 0))
            break
        run .= (run = "" ? "" : " ") . w
    }
    ; Mulligan's green badge reads as part of its title row.
    t := Trim(RegExReplace(run, "i)\s+no(\s*stroke)?$", ""))
    up := StrLen(RegExReplace(t, "[^A-Z]", ""))
    low := StrLen(RegExReplace(t, "[^a-z]", ""))
    if (up < 4 || low > Max(1, up // 5))
        return ""
    n := OcrNorm(t)
    if (n = "nostroke" || n = "stroke" || LevDist(n, "reliefoptions") <= 2 || LevDist(n, "youroptions") <= 2)
        return ""
    return t
}

ReliefParse(lines) {
    rel := {found: false, opts: [], header: false}
    cands := []
    for i, ln in lines {
        n := OcrNorm(ln.text)
        if (n = "")
            continue
        ; The older relief menu's own words: never this screen.
        if (InStr(n, "moveforward") || InStr(n, "nextoption") || InStr(n, "moveback"))
            return rel
        if (LevDist(n, "reliefoptions") <= 2 || LevDist(n, "youroptions") <= 2)
            rel.header := true
        t := ReliefTitleText(ln.text)
        if (t != "") {
            ; lead: the line starts with the choice's number circle.  The
            ; highlighted card's white-on-blue number is read far more
            ; often than the grey ones, and it starts its line about
            ; 1.6 title heights left of the title (v5.2.1 then dropped
            ; that card as off-column: on water the highlighted Mulligan,
            ; card 4 - Bruce's log, 2026-11-24).  ax = the title's column.
            lead := RegExMatch(Trim(ln.text), "^\S{1,2}\s") ? true : false
            ; (v5.4.2) the number itself, when the circle read as a digit
            num := RegExMatch(Trim(ln.text), "^([1-9])\s", nm) ? nm1 + 0 : 0
            cands.Push({x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: t, lead: lead, ax: ln.x + (lead ? Round(ln.h * 1.6) : 0), num: num})
        }
    }
    ; v5.4.0: a title read in part.  On Bruce's penalty-area screenshots
    ; of 2026-11-30 shrunk to 1280 wide the reader gave "DROP" for LATERAL
    ; DROP (three of four pictures): the title then starts right of its
    ; detail line, was dropped, and every choice under it moved up one
    ; number - Rehit would have pressed Flag Line's.  The last word(s)
    ; of a known name, alone on its row, with a detail line under it
    ; that starts to its LEFT: the whole name, from that line's edge.
    for i, c in cands {
        full := ReliefTailName(c.text)
        if (full = "")
            continue
        alone := true
        for j, q in cands {
            if (j != i && Abs(q.y - c.y) < c.h * 0.5)
                alone := false
        }
        if (!alone)
            continue
        for j, ln in lines {
            if (ln.y <= c.y + c.h * 0.6 || ln.y > c.y + c.h * 2.8)
                continue
            if (ln.x >= c.x - c.h * 1.5 || ln.x < c.x - c.h * 9)
                continue
            if (RegExMatch(OcrNorm(ln.text), "ydtopin|topin|lastspot|replaytheshot|doesntcount")) {
                c.w := c.x + c.w - ln.x, c.x := ln.x, c.ax := ln.x, c.lead := false, c.text := full
                break
            }
        }
    }
    ; A title counts only with its detail line right under it.
    ; v5.4.2: the picked card's number circle can be read into the start
    ; of its detail line ("V Rough - 62 yd to pin", Windows tests of a
    ; five-choice list at 1280 x 800): that line starts in the circle's
    ; column, up to 3.5 title heights left of the title.
    rows := []
    for i, c in cands {
        for j, ln in lines {
            if (ln.y <= c.y + c.h * 0.6 || ln.y > c.y + c.h * 2.8)
                continue
            if (ln.x < c.x - c.h * (RegExMatch(Trim(ln.text), "^\S{1,2}\s") ? 3.5 : 1.5) || ln.x > c.x + c.h * 14)
                continue
            if (RegExMatch(OcrNorm(ln.text), "ydtopin|topin|lastspot|replaytheshot|doesntcount")) {
                rows.Push(c)
                break
            }
        }
    }
    if (!rows.MaxIndex())
        return rel
    ; Top to bottom; a title read in two pieces on one row is joined.
    sorted := []
    for i, c in rows {
        k := sorted.MaxIndex() ? sorted.MaxIndex() + 1 : 1
        while (k > 1 && sorted[k - 1].y > c.y) {
            sorted[k] := sorted[k - 1]
            k -= 1
        }
        sorted[k] := c
    }
    opts := []
    for i, c in sorted {
        last := opts.MaxIndex() ? opts[opts.MaxIndex()] : ""
        ; (only pieces next to each other: a callout title on the same
        ; row further right stays apart, and the column check drops it)
        gap := (c.x < last.x) ? last.x - (c.x + c.w) : c.x - (last.x + last.w)
        if (IsObject(last) && Abs(c.y - last.y) < last.h * 0.5 && gap <= Max(c.h, last.h) * 2) {
            if (c.x < last.x) {
                last.text := c.text . " " . last.text
                last.w := last.x + last.w - c.x
                last.x := c.x
                last.lead := c.lead, last.ax := c.ax, last.num := c.num
            } else {
                last.text := last.text . " " . c.text
                last.w := c.x + c.w - last.x
            }
            continue
        }
        opts.Push({x: c.x, y: c.y, w: c.w, h: c.h, text: c.text, lead: c.lead, ax: c.ax, num: c.num})
    }
    ; One column: the panel's titles share their left edge.  The
    ; column is the largest group of titles lined up; on a tie the
    ; leftmost, since the panel sits at the screen's left edge and a
    ; callout or map label beside it is further right.
    ; (Compared by ax, the title's own column.)
    mx := "", best := -1
    for i, o in opts {
        cnt := 0
        for j, q in opts {
            if (Abs(q.ax - o.ax) <= o.h * 1.5)
                cnt += 1
        }
        if (cnt > best || (cnt = best && o.ax < mx))
            best := cnt, mx := o.ax
    }
    for i, o in opts {
        if (Abs(o.ax - mx) <= o.h * 1.5)
            rel.opts.Push(o)
    }
    ; The card under the last one may have lost its detail line (cut
    ; or run together with text beside the list): a title in the
    ; column one card spacing lower is the next choice.
    n := rel.opts.MaxIndex()
    if (n >= 2) {
        first := rel.opts[1], last := rel.opts[n]
        pitch := (last.y - first.y) / (n - 1)
        for i, c in cands {
            dy := c.y - last.y
            if (pitch > 0 && dy >= pitch * 0.7 && dy <= pitch * 1.3 && Abs(c.ax - mx) <= c.h * 1.5) {
                rel.opts.Push({x: c.x, y: c.y, w: c.w, h: c.h, text: c.text, lead: c.lead, ax: c.ax, num: c.num})
                break
            }
        }
        ; v5.4.2: the same one card spacing ABOVE the first one.  (A
        ; five-choice list at 1280 x 800 in the Windows tests: the picked
        ; card's detail line was read with its number circle in it, the
        ; card was left out, and every choice under it moved up a number.)
        for i, c in cands {
            dy := first.y - c.y
            if (pitch > 0 && dy >= pitch * 0.7 && dy <= pitch * 1.3 && Abs(c.ax - mx) <= c.h * 1.5) {
                rel.opts.InsertAt(1, {x: c.x, y: c.y, w: c.w, h: c.h, text: c.text, lead: c.lead, ax: c.ax, num: c.num})
                break
            }
        }
    }
    ; A title in the column BETWEEN two choices that lost its detail
    ; line (v5.3.0: the reader's work changes with the colours on
    ; screen) is a choice too - leaving it out would shift the number
    ; of every choice after it.
    n := rel.opts.MaxIndex()
    if (n >= 2) {
        more := []
        for i, c in cands {
            if (Abs(c.ax - mx) > c.h * 1.5 || c.y <= rel.opts[1].y || c.y >= rel.opts[n].y)
                continue
            near := false
            for j, o in rel.opts {
                if (Abs(o.y - c.y) < Max(o.h, c.h) * 2.5)
                    near := true
            }
            for j, o in more {
                if (Abs(o.y - c.y) < Max(o.h, c.h) * 2.5)
                    near := true
            }
            if (!near)
                more.Push({x: c.x, y: c.y, w: c.w, h: c.h, text: c.text, lead: c.lead, ax: c.ax, num: c.num})
        }
        if (more.Length()) {
            for i, c in more
                rel.opts.Push(c)
            rel.opts := ReliefByRow(rel.opts)
        }
    }
    ; (v5.4.0) A two-word name whose second word was read apart, right
    ; of the title's place, is a choice by its first word: it gets its
    ; whole name, so the button made for it finds it.
    for i, o in rel.opts {
        if (o.text = "LATERAL")
            o.text := "LATERAL DROP"
        else if (o.text = "FLAG")
            o.text := "FLAG LINE"
    }
    rel.found := (rel.opts.MaxIndex() >= 1)
    return rel
}

; Choices top to bottom.
ReliefByRow(opts) {
    out := []
    for i, c in opts {
        k := out.Length() + 1
        while (k > 1 && out[k - 1].y > c.y) {
            out[k] := out[k - 1]
            k -= 1
        }
        out[k] := c
    }
    return out
}

; The choices stand at even steps, and the box presses a choice by
; its number.  A choice the reader missed in the middle of the list
; (v5.3.0: in one recolouring of Bruce's Flag Line screenshot it lost
; FLAG LINE, and REHIT became choice 2) keeps its place as "(not
; read)", so every choice after it keeps its number.  A gap counts
; when it is two to four steps of the list's own smallest step; with
; nothing but gaps (choices 1 and 3 read) a step is taken as what it
; is on Bruce's screens - about 4.4 title heights and 7% of the
; picture's height - and both must say "two steps".  Returns the
; number of places filled (also rel.gaps).
ReliefFillGaps(rel, winH) {
    rel.gaps := 0
    n := rel.opts.MaxIndex()
    if (!n || n < 2)
        return 0
    h := 0, step := 0
    for i, o in rel.opts
        h := Max(h, o.h)
    Loop, % n - 1 {
        d := rel.opts[A_Index + 1].y - rel.opts[A_Index].y
        if (d > 0 && (!step || d < step))
            step := d
    }
    if (h <= 0 || step <= 0)
        return 0
    if (step > h * 6.5 && step > winH * 0.105) {
        m0 := Round(step / (h * 4.4))
        if (m0 < 2 || m0 > 3 || Abs(step - m0 * winH * 0.0696) > winH * 0.03 * m0)
            return 0
        step := step / m0
    }
    out := []
    for i, o in rel.opts {
        out.Push(o)
        if (i < n) {
            d := rel.opts[i + 1].y - o.y
            m := Round(d / step)
            if (m >= 2 && m <= 4 && Abs(d - m * step) <= 0.3 * step) {
                Loop, % m - 1 {
                    out.Push({x: o.ax, y: Round(o.y + d * A_Index / m), w: o.w, h: o.h, text: "(not read)", lead: false, ax: o.ax, gap: true})
                    rel.gaps += 1
                }
            }
        }
    }
    if (rel.gaps && out.Length() <= 6)
        rel.opts := out
    else
        rel.gaps := 0
    return rel.gaps
}

; v5.4.2: GSPro takes a choice by its number, so each choice must keep
; GSPro's number.  The choices are numbered top to bottom as read, so a
; title the reader missed at the TOP of the list moved every choice
; under it up (Windows tests of a five-choice list - PENALTY AREA, NO
; PENALTY - at 1280 x 800 and 1152 x 720: LATERAL DROP's title was not
; returned while its number circle and detail line were; Rehit's button
; would have pressed Play It As It Lies).  The number circles are read
; too - as lines of their own ("3") or at the start of a title ("1
; LATERAL DROP").  When every circle read says the same - each choice k
; places further down than read - the k places above are kept as "(not
; read)", each only where something was read on that row.  Circles that
; do not agree change nothing.  Returns k (also added to rel.gaps).
ReliefNumberFromCircles(rel, lines) {
    n := rel.opts.MaxIndex()
    if (!n || !IsObject(lines))
        return 0
    k := "", seen := 0
    for i, o in rel.opts {
        if (o.gap)
            continue
        d := o.num ? o.num : ReliefCircleDigit(o, lines)
        if (!d)
            continue
        if (k = "")
            k := d - i
        else if (d - i != k)
            return 0
        seen += 1
    }
    if (!seen || k < 1 || k > 3 || n + k > 6)
        return 0
    first := rel.opts[1]
    step := 0
    Loop, % n - 1 {
        dd := rel.opts[A_Index + 1].y - rel.opts[A_Index].y
        if (dd > 0 && (!step || dd < step))
            step := dd
    }
    if (!step)
        step := first.h * 4.4
    out := []
    Loop, %k% {
        py := Round(first.y - step * (k - A_Index + 1))
        ; something read on that row of the panel (a circle, a title or
        ; a detail line): never a place made up from nothing
        found := false
        for j, ln in lines {
            if (ln.y + ln.h >= py - first.h * 0.5 && ln.y <= py + first.h * 2.5 && ln.x <= first.ax + first.h * 14 && ln.x + ln.w >= first.ax - first.h * 4.5)
                found := true
        }
        if (!found)
            return 0
        out.Push({x: first.ax, y: py, w: first.w, h: first.h, text: "(not read)", lead: false, ax: first.ax, gap: true})
    }
    for i, o in rel.opts
        out.Push(o)
    rel.opts := out
    rel.gaps := (rel.gaps ? rel.gaps : 0) + k
    return k
}

; The digit of a choice's number circle, read as a line of its own just
; left of the title, between the title's top and its detail line (0 =
; not read).
ReliefCircleDigit(o, lines) {
    for i, ln in lines {
        t := Trim(ln.text)
        if (!RegExMatch(t, "^[1-9]$"))
            continue
        cy := ln.y + ln.h / 2
        if (ln.x + ln.w > o.ax - o.h * 0.3 || ln.x < o.ax - o.h * 4.5)
            continue
        if (cy < o.y - o.h * 0.3 || cy > o.y + o.h * 2.2)
            continue
        return t + 0
    }
    return 0
}

; v5.4.2: Rehit and Mulligan by their detail lines.  Their second lines
; are GSPro's own fixed words - "From your last spot" and "Replay the
; shot, it doesn't count" - and are often read when the title above is
; not (Windows tests of the five-choice list: at 1152 x 716 REHIT's
; title was not returned while its detail line was, so the Rehit button
; had no choice to press; at 1024 x 637 MULLIGAN came back as
; "UUIIIGAN", and on the list with Mulligan picked not at all).  A choice
; kept as "(not read)", or one whose title is no known name, takes the
; name its detail line gives; a title read as a known name is never
; changed, and a name already on the list is not given twice.  Such a
; detail line one card spacing below the last choice, with no title
; read above it, adds that choice at the end (six at most).  Returns
; how many choices were named or added.
ReliefNamesFromDetails(rel, lines) {
    n := rel.opts.MaxIndex()
    if (!n || !IsObject(lines))
        return 0
    step := 0
    Loop, % n - 1 {
        dd := rel.opts[A_Index + 1].y - rel.opts[A_Index].y
        if (dd > 0 && (!step || dd < step))
            step := dd
    }
    done := 0
    for j, ln in lines {
        t := OcrNorm(ln.text)
        name := InStr(t, "lastspot") ? "REHIT" : RegExMatch(t, "replaytheshot|doesntcount") ? "MULLIGAN" : ""
        if (name = "" || ReliefFind(rel, name))
            continue
        ; the choice whose title row this detail line sits under
        hit := 0
        for i, o in rel.opts {
            if (ln.y > o.y + o.h * 0.6 && ln.y <= o.y + o.h * 2.8 && ln.x >= o.ax - o.h * 4.5 && ln.x <= o.ax + o.h * 14)
                hit := i
        }
        if (hit) {
            o := rel.opts[hit]
            if (!o.gap && ReliefKnownName(o.text))
                continue
            if (o.gap)
                rel.gaps -= 1
            o.text := name, o.gap := false
            done += 1
            continue
        }
        ; under no title: one card spacing below the last choice
        last := rel.opts[rel.opts.MaxIndex()]
        if (!step || rel.opts.MaxIndex() >= 6)
            continue
        py := last.y + step
        if (ln.y > py + last.h * 0.6 && ln.y <= py + last.h * 2.8 && ln.x >= last.ax - last.h * 4.5 && ln.x <= last.ax + last.h * 14) {
            rel.opts.Push({x: last.ax, y: py, w: last.w, h: last.h, text: name, lead: false, ax: last.ax, num: 0})
            done += 1
        }
    }
    return done
}

; A title GSPro's relief list is known to have.
ReliefKnownName(t) {
    for i, name in ["LATERAL DROP", "FLAG LINE", "REHIT", "MULLIGAN", "DROP ZONE", "PLAY IT AS IT LIES"] {
        if (FuzzyIs(t, name))
            return true
    }
    return false
}

ReliefMedian(vals) {
    a := []
    for i, v in vals {
        k := a.MaxIndex() ? a.MaxIndex() + 1 : 1
        while (k > 1 && a[k - 1] > v) {
            a[k] := a[k - 1]
            k -= 1
        }
        a[k] := v
    }
    n := a.MaxIndex()
    if (!n)
        return 0
    return (n & 1) ? a[(n + 1) // 2] : (a[n // 2] + a[n // 2 + 1]) / 2
}

; Which choice is highlighted.  On Bruce's screens its card is blue
; (about R9 G52 B99 against R24 G33 B53), but no colour is expected
; (Bruce, 2026-11-28: "id rather not rely heavily on exact colors"):
; the highlighted card is the one that stands out from the others -
; more colourful and lighter than every other card, or, with three
; or more cards, simply the one card that is not like the rest.
; Samples just left of the title and in the gap under it.  0 when no
; single card stands out.
; pixFn (tests): a Func called (x, y) returning a 0x00BBGGRR colour.
ReliefSelected(rel, pixFn := "") {
    if (!IsObject(rel) || !rel.found)
        return 0
    if (IsObject(pixFn))
        return ReliefSelectedBy(rel, pixFn)
    ; v5.4.0: one copy of the screen for all the sample points.  Until
    ; now every press on the list read its 20 points off the screen one
    ; by one - and while the sheet is up (a window left out of screen
    ; copies) Windows takes about a screen frame for each such read:
    ; a third of a second before the keys went out, and more on a busy
    ; graphics card.
    blk := ReliefCardsBlock(rel)
    if (IsObject(blk) && blk.ok) {
        sel := ReliefSelectedBy(rel, Func("ScreenBlockPixel").Bind(blk))
        ScreenRowsFree(blk)
        return sel
    }
    if (IsObject(blk))
        ScreenRowsFree(blk)
    return ReliefSelectedBy(rel, Func("ReliefScreenPixel"))
}

ReliefSelectedBy(rel, pixFn) {
    best := 0
    bestV := -999
    secondV := -999
    cards := []
    for i, o in rel.opts {
        h := o.h
        pts := [[o.x - h * 0.45, o.y + h * 0.3], [o.x - h * 0.45, o.y + h * 0.7]
            , [o.x + h * 0.6, o.y + h * 1.25], [o.x + h * 1.6, o.y + h * 1.25], [o.x + h * 2.6, o.y + h * 1.25]]
        rs := [], gs := [], bs := []
        for k, p in pts {
            c := pixFn.Call(Round(p[1]), Round(p[2]))
            if (c = "" || c < 0 || c > 0xFFFFFF)
                continue
            rs.Push(c & 0xFF), gs.Push((c >> 8) & 0xFF), bs.Push((c >> 16) & 0xFF)
        }
        if (rs.MaxIndex() < 3)
            continue
        cr := ReliefMedian(rs), cg := ReliefMedian(gs), cb := ReliefMedian(bs)
        cards.Push({i: i, r: cr, g: cg, b: cb})
        ; how much the card stands out: its colourfulness plus its
        ; lightness
        m := Max(cr, cg, cb) - Min(cr, cg, cb) + (cr * 77 + cg * 150 + cb * 29) / 256
        if (m > bestV) {
            secondV := bestV
            bestV := m
            best := i
        } else if (m > secondV) {
            secondV := m
        }
    }
    if (best && bestV - secondV >= 25)
        return best
    ; Three or more cards and none lighter or more colourful: the one
    ; card unlike the rest (a highlight that is darker, say)
    if (cards.Length() < 3)
        return 0
    rs := [], gs := [], bs := []
    for k, cd in cards
        rs.Push(cd.r), gs.Push(cd.g), bs.Push(cd.b)
    mr := ReliefMedian(rs), mg := ReliefMedian(gs), mb := ReliefMedian(bs)
    best := 0, bestV := -1, secondV := -1
    for k, cd in cards {
        d := Max(Abs(cd.r - mr), Abs(cd.g - mg), Abs(cd.b - mb))
        if (d > bestV) {
            secondV := bestV
            bestV := d
            best := cd.i
        } else if (d > secondV) {
            secondV := d
        }
    }
    return (bestV >= 20 && secondV * 2 <= bestV) ? best : 0
}

; One copy of the screen under every point ReliefSelected samples.
ReliefCardsBlock(rel) {
    x0 := "", y0 := "", x1 := "", y1 := ""
    for i, o in rel.opts {
        h := o.h
        ax := Floor(o.x - h * 0.45) - 1, bx := Ceil(o.x + h * 2.6) + 2
        ay := Floor(o.y + h * 0.3) - 1, by := Ceil(o.y + h * 1.25) + 2
        x0 := (x0 = "") ? ax : Min(x0, ax), x1 := (x1 = "") ? bx : Max(x1, bx)
        y0 := (y0 = "") ? ay : Min(y0, ay), y1 := (y1 = "") ? by : Max(y1, by)
    }
    if (x0 = "" || x1 - x0 < 2 || y1 - y0 < 2 || (x1 - x0) * (y1 - y0) > 4000000)
        return ""
    return ScreenBlock(x0, y0, x1 - x0, y1 - y0)
}

ReliefScreenPixel(x, y) {
    hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
    c := DllCall("GetPixel", "Ptr", hdc, "Int", x, "Int", y, "UInt")
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
    return c
}

ReliefFind(rel, word) {
    for i, o in rel.opts {
        if (FuzzyIs(o.text, word))
            return i
    }
    return 0
}

; The keys a box action sends on this screen.  sel: the highlighted
; choice (0 = unknown).  {keys: [...], why: "..."} - why says what
; is missing when there are no keys.
ReliefPlan(actionId, rel, sel) {
    n := rel.opts.MaxIndex()
    keys := []
    why := ""
    if (actionId = "Rehit") {
        k := ReliefFind(rel, "rehit")
        if (k) {
            keys.Push(k . "")
            keys.Push("{Enter}")
        } else {
            why := "OB Rehit - no Rehit choice on this screen"
        }
    } else if (actionId = "DropRehit") {
        keys.Push("{Enter}")
    } else if (actionId = "NextOption") {
        if (n >= 2)
            keys.Push(((sel >= 1 && sel < n) ? sel + 1 : (sel = n ? 1 : 2)) . "")
        else
            why := "Next Option - only one choice on this screen"
    } else if (actionId = "MoveForward" || actionId = "MoveBack") {
        flag := ReliefFind(rel, "flag line")
        if (flag && (sel = flag || sel = 0))
            keys.Push(actionId = "MoveForward" ? "f" : "b")
        else
            why := (actionId = "MoveForward" ? "Move Forward" : "Move Back") . (flag ? " - pick Flag Line first (Next Option)" : " - no Flag Line on this screen")
    } else if (RegExMatch(actionId, "^ReliefChoice(\d)$", cm)) {
        if (cm1 <= n) {
            keys.Push(cm1 . "")
            keys.Push("{Enter}")
        } else {
            why := "Choice " . cm1 . " - this screen has " . n . (n = 1 ? " choice" : " choices")
        }
    } else if (actionId = "ReliefLateral" || actionId = "ReliefFlagLine" || actionId = "ReliefMulligan") {
        word := (actionId = "ReliefLateral") ? "lateral drop" : (actionId = "ReliefFlagLine" ? "flag line" : "mulligan")
        k := ReliefFind(rel, word)
        if (k) {
            keys.Push(k . "")
            keys.Push("{Enter}")
        } else {
            why := YellowOcrName(actionId) . " - not a choice on this screen"
        }
    } else if (actionId = "ReliefRotateLeft") {
        keys.Push("q")
    } else if (actionId = "ReliefRotateRight") {
        keys.Push("e")
    } else if (actionId = "ReliefZoomIn") {
        keys.Push("@wheelup")
    } else if (actionId = "ReliefZoomOut") {
        keys.Push("@wheeldown")
    } else if (actionId = "ReliefRecenter") {
        keys.Push("@recenter")
    }
    return {keys: keys, why: why}
}

; Zoom: GSPro 4's hint is "Scroll zoom" - one wheel notch over the
; middle of the map, then the pointer goes back where it was.
ReliefWheel(dir) {
    global GSProWinNeedle, GSProWinExclude
    win := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
    if (!win.found)
        return false
    if (!WinActive("ahk_id " . win.hwnd)) {
        WinActivate, % "ahk_id " . win.hwnd
        Loop, 12 {
            if (WinActive("ahk_id " . win.hwnd))
                break
            Sleep, 50
        }
    }
    if (!WinActive("ahk_id " . win.hwnd))
        return false
    DpiGetCursor(ox, oy)
    DpiSetCursor(win.x + win.w // 2, win.y + win.h // 2)
    Sleep, 40
    if (dir > 0)
        Send, {WheelUp}
    else
        Send, {WheelDown}
    Sleep, 40
    DpiSetCursor(ox, oy)
    return true
}

; Recenter has no key: read the bottom bar and click its RECENTER.
; reader (tests): as ReliefRead.  Returns the button line or "".
ReliefFindRecenter(win, reader := "") {
    rx := win.x + Round(win.w * 0.15), ry := win.y + Round(win.h * 0.82)
    rw := Round(win.w * 0.75), rh := win.h - Round(win.h * 0.82)
    sc := (win.h >= 1300) ? 1 : (win.h >= 950) ? 2 : 3   ; as ReliefRead: small pictures read larger
    ; v5.4.1: not found - once more, one step larger.  (Bruce's OB list
    ; over the red tint, 2026-12-01, on screen at 1641 x 1020: the word
    ; was not read at 2x; at the four sizes of the picture test it was.)
    Loop, % (sc < 3) ? 2 : 1 {
        s2 := sc + A_Index - 1
        if (IsObject(reader))
            o := reader.Call(rx, ry, rw, rh, s2)
        else if (s2 > 1)
            o := OcrRegionScaled(rx, ry, rw, rh, s2)
        else
            o := OcrRegion(rx, ry, rw, rh)
        for i, ln in o.lines {
            if (OcrNorm(ln.text) = "recenter" || LevDist(OcrNorm(ln.text), "recenter") <= 1)
                return ln
        }
    }
    return ""
}

ReliefClickRecenter() {
    global GSProWinNeedle, GSProWinExclude, OcrBusy
    win := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
    if (!win.found)
        return false
    OcrStaleCheck()
    if (OcrBusy)
        return false
    OcrLockTake()
    ln := ""
    try {
        ln := ReliefFindRecenter(win)
    } catch appErr {
        LogAppError("ReliefRecenter", appErr)
    }
    OcrBusy := false
    if (!IsObject(ln)) {
        ShowGsproTip("Recenter - button not found on screen", 1800)
        return false
    }
    pt := ReliefRecenterPoint(ln)
    DpiClickAt(pt[1], pt[2])
    Sleep, 80
    ParkMouse()
    return true
}

; Where Recenter is clicked: the middle of its BUTTON.  On two of
; Bruce's screenshots of 2026-11-30 the reader's box for the word
; stood one line too low (its top where the word ends; its middle up
; to 34 px under the word's at 2131 lines, 4 px from the button's edge
; at 797).  The button is flat paint: one column of the screen just
; left of the word is followed up and down from the box's middle for
; as long as the paint stays the same, and the click goes half way
; between.  Anything that is not a button's height around this word
; (2.5 to 7 times the word's own, taken from its width: RECENTER is
; 7.5 times as wide as tall) - the box's middle, as before.
; pixFn (tests): a Func called (x, y) returning a 0x00BBGGRR colour.
ReliefRecenterPoint(ln, pixFn := "") {
    cx := ln.x + ln.w // 2, cy := ln.y + ln.h // 2
    h0 := ln.w / 7.5
    x := Round(ln.x - h0 * 1.2)
    span := Round(h0 * 7)
    if (span < 8)
        return [cx, cy]
    blk := ""
    if (!IsObject(pixFn)) {
        blk := ScreenBlock(x, cy - span, 1, span * 2 + 1)
        if (!blk.ok) {
            ScreenRowsFree(blk)
            return [cx, cy]
        }
    }
    c0 := IsObject(pixFn) ? pixFn.Call(x, cy) : ScreenBlockPixel(blk, x, cy)
    top := cy, bot := cy
    for i, dir in [-1, 1] {
        Loop, % span {
            y := cy + dir * A_Index
            c := IsObject(pixFn) ? pixFn.Call(x, y) : ScreenBlockPixel(blk, x, y)
            if (c = -1 || c = "" || Abs((c & 0xFF) - (c0 & 0xFF)) > 12 || Abs(((c >> 8) & 0xFF) - ((c0 >> 8) & 0xFF)) > 12 || Abs(((c >> 16) & 0xFF) - ((c0 >> 16) & 0xFF)) > 12)
                break
            if (dir < 0)
                top := y
            else
                bot := y
        }
    }
    if (IsObject(blk))
        ScreenRowsFree(blk)
    hgt := bot - top + 1
    if (c0 != -1 && c0 != "" && hgt >= h0 * 2.5 && hgt <= h0 * 7)
        return [cx, (top + bot) // 2]
    return [cx, cy]
}

ReliefNote(rel) {
    t := (rel.opts.MaxIndex() ? rel.opts.MaxIndex() : 0) . " choices"
    for i, o in rel.opts
        t .= (i = 1 ? ": " : ", ") . i . " " . o.text
    return t . (rel.header ? "" : " (panel title not read)")
}

; The panel corner's lines as read, for the trace: text@x,y,w,h.
ReliefLinesText(rel) {
    t := ""
    if (!IsObject(rel.lines))
        return t
    for i, ln in rel.lines
        t .= (i > 1 ? " | " : "") . ln.text . "@" . ln.x . "," . ln.y . "," . ln.w . "," . ln.h
    return t
}

ReliefKeysText(keys) {
    t := ""
    for i, k in keys
        t .= (i > 1 ? " " : "") . k
    return t
}

; Does this job take a choice (Enter), after which GSPro closes the list?
ReliefCloses(actionId) {
    return (actionId = "Rehit" || actionId = "DropRehit" || RegExMatch(actionId, "^Relief(Choice\d|Lateral|FlagLine|Mulligan)$")) ? true : false
}

ReliefRun(actionId, rel) {
    global ReliefLast, ReliefLastAct, ReliefLastActTick, ReliefExpectSel, ReliefExpectTick
    closes := ReliefCloses(actionId)
    ; Same timing rules as the older menu: OS auto-repeat is not a
    ; new request, and a closing action never repeats into the fade.
    if (actionId = ReliefLastAct && (A_TickCount - ReliefLastActTick) < (closes ? 900 : 120)) {
        if (closes)
            OcrTrace("press " . actionId . ": " . (A_TickCount - ReliefLastActTick) . " ms after the last one - not sent twice")
        return
    }
    sel := ReliefSelected(rel)
    if (ReliefExpectSel && (A_TickCount - ReliefExpectTick) < 700)
        sel := ReliefExpectSel
    plan := ReliefPlan(actionId, rel, sel)
    OcrTrace("press " . actionId . " on the GSPro 4 relief panel (" . ReliefNote(rel) . "; highlighted " . sel . ") -> " . (plan.keys.MaxIndex() ? "keys " . ReliefKeysText(plan.keys) : plan.why))
    if (!plan.keys.MaxIndex()) {
        ShowGsproTip(plan.why, 1800)
        return
    }
    ReliefLastAct := actionId
    for i, k in plan.keys {
        if (i > 1)
            Sleep, 180   ; GSPro takes the pick before Enter
        if (k = "@wheelup" || k = "@wheeldown")
            ok := ReliefWheel(k = "@wheelup" ? 1 : -1)
        else if (k = "@recenter")
            ok := ReliefClickRecenter()
        else
            ok := SendSecondaryKey(k)
        if (!ok)
            break
    }
    ReliefLastActTick := A_TickCount
    ScreenWatchHurry()
    if (closes) {
        ; The read is used up: the next press reads the screen anew.
        ; It is kept all the same (v5.3.1), so the screen watch can see
        ; its words go when GSPro closes the list - that is what takes
        ; the sheet away, within half a second of the list.
        rel.used := true
        if (IsObject(ReliefLast))
            ReliefLast.used := true
        ReliefExpectSel := 0
    } else {
        if (actionId = "NextOption") {
            ReliefExpectSel := plan.keys[1] + 0
            ReliefExpectTick := A_TickCount
        }
        rel.at := A_TickCount   ; same screen: the read stays good
    }
}

; Fuzzy word match and OCR text normalising (kept from the older
; relief menu's reading, removed in v5.3.0; the relief list uses them).
; ============================================================
;  MENU LATTICE  (no click without verified geometry)
;
;  The relief menu is always the same five-slot stack:
;    slot 1  Move Forward
;    slot 2  Drop Ball  OR  Rehit   (the only changing word)
;    slot 3  Move Back
;    slot 4  Next Option
;    slot 5  Mulligan
;  The four UNIQUE words are anchors.  A click is authorized
;  only when 3+ anchors read, share one column, and sit on one
;  consistent pitch - that lattice then gives every slot's
;  position, so a target whose own word misread still clicks
;  correctly (slot inference), and clicking the wrong spot is
;  structurally impossible: a lone matched word, a menu mid-
;  animation, or a stray word elsewhere never forms a lattice.
;  The popup title (Lateral / Rehit / Flag Line) sits a full
;  slot above Move Forward, outside every slot band - ignored
;  by construction.
; ============================================================
FuzzyIs(t, needle) {
    nn := OcrNorm(needle)
    ll := OcrNorm(t)
    if (ll = "")
        return false
    if (InStr(ll, nn))
        return true
    tol := StrLen(nn) >= 8 ? 2 : 1
    return (LevDist(ll, nn) <= tol)
}

; Normalize OCR text for matching: lowercase, strip everything
; except letters and digits (spaces, punctuation, misread marks).
OcrNorm(t) {
    return RegExReplace(LowerStr(t), "[^a-z0-9]", "")
}

; v5.4.2, for support: the Windows scale (percent) of the screen at
; a point, "?" when Windows cannot say.
ScreenScaleAt(x, y) {
    hm := DllCall("MonitorFromPoint", "Int64", (x & 0xFFFFFFFF) | (y << 32), "UInt", 2, "Ptr")
    dx := 0, dy := 0
    if (!hm || DllCall("shcore\GetDpiForMonitor", "Ptr", hm, "Int", 0, "UInt*", dx, "UInt*", dy) != 0 || !dx)
        return "?"
    return Round(dx * 100 / 96)
}

; Every screen: "1: 3840x2160 at 150% (main); 2: ..."
ScreensNote() {
    SysGet, mCount, MonitorCount
    SysGet, mMain, MonitorPrimary
    out := ""
    Loop, %mCount% {
        SysGet, m, Monitor, %A_Index%
        out .= (out = "" ? "" : "; ") . A_Index . ": " . (mRight - mLeft) . "x" . (mBottom - mTop) . " at " . ScreenScaleAt((mLeft + mRight) // 2, (mTop + mBottom) // 2) . "%" . (A_Index = mMain ? " (main)" : "")
    }
    return out
}

; ============================================================
;  SINGLE-SPACE CLICK LAYER  (the closed-loop rule)
;
;  Everything here lives in ONE coordinate space: the process's
;  screen space (v5.4.2: each screen's real pixels - see the top of
;  the script).  AHK v1.1 declares DPI awareness, so capture
;  (BitBlt), OCR boxes (+origin), WinGetPos, SysGet and AHK
;  mouse commands under CoordMode Screen all speak the same
;  physical pixels: screen -> bitmap -> text box -> +origin ->
;  click, with no transform anywhere.  Nothing resolution- or
;  scale-dependent can drift, because nothing converts.
;  (Proven in ProTee AutoStart at every screen and scale.)
;
;  An earlier build switched the click thread into a different
;  DPI awareness context - that introduced a SECOND coordinate
;  space into a closed loop, the one way this design can break.
;  Reverted: clicks are instant-move (no glide), hover, click,
;  all native.
; ============================================================
DpiSetCursor(x, y) {
    CoordMode, Mouse, Screen
    MouseMove, %x%, %y%, 0
}

DpiGetCursor(ByRef px, ByRef py) {
    CoordMode, Mouse, Screen
    MouseGetPos, px, py
}

DpiClickAt(x, y) {
    global ClickDelayMs
    d := ClickDelayMs ? ClickDelayMs : 1000
    CoordMode, Mouse, Screen
    MouseMove, %x%, %y%, 0
    Sleep, %d%
    Click
    Sleep, 250
}

DpiClickLine(ln) {
    DpiClickAt(ln.x + ln.w // 2, ln.y + ln.h // 2)
}

; The GSPro GAME window: among all windows whose title contains
; the needle (minus the exclude), pick the LARGEST.  GSPro's
; launch-monitor connector app also carries "GSPro" in its
; title; the library's first-match lookup could hand us that
; small window on some PCs and every scan would read the wrong
; thing.  The game is always the biggest window on the machine.
GsproWinRect(include, exclude := "") {
    incL := LowerStr(include)
    excL := LowerStr(exclude)
    best := {found: false}
    bestArea := 0
    WinGet, idList, List
    Loop, %idList% {
        id := idList%A_Index%
        WinGetTitle, t, ahk_id %id%
        if (t = "")
            continue
        tl := LowerStr(t)
        if (!InStr(tl, incL))
            continue
        if (exclude != "" && InStr(tl, excL))
            continue
        ; v5.3.0: another program can carry the word too (a GSPro
        ; video in a browser, the GSPro Discord, a folder): not the game.
        if (GsproLookAlike(id))
            continue
        WinGetPos, wx, wy, ww, wh, ahk_id %id%
        if (ww <= 0 || wh <= 0)
            continue
        ; Size floor: a real game window is large.  A browser tab
        ; or an open folder titled "GSPro" never comes close.
        ; (Fixed pixel floor rather than a monitor lookup - fewer
        ; moving parts in the scan path.)
        if (ww < 640 || wh < 480)
            continue
        if (ww * wh > bestArea) {
            bestArea := ww * wh
            best := {found: true, x: wx, y: wy, w: ww, h: wh, hwnd: id, title: t}
        }
    }
    return best
}

; ------------------------------------------------------------
;  WHICH WINDOW IS GSPRO  (v5.3.0, Bruce 2026-11-27: "how does the
;  software know what gspro is? all the time every time")
;
;  The game is known by its window title: it has "GSPro" in it and
;  is not the Configuration window; of several, the largest (the
;  rule since v5.0 - no screen number, no mouse position).  Other
;  programs can carry that word too: a YouTube tab or forum page
;  about GSPro, the GSPro Discord, a folder or a note named GSPro.
;  Those are never the game: the windows of a web browser or a
;  browser-built app (Discord, Teams ...), File Explorer, Notepad
;  and Windows Store apps are left out - unless the program is
;  GSPro.exe itself, which is never left out.
; ------------------------------------------------------------
GsproLookAlike(h) {
    static classes := {"Chrome_WidgetWin_1": 1, "MozillaWindowClass": 1, "CabinetWClass": 1, "ExploreWClass": 1, "ApplicationFrameWindow": 1, "Notepad": 1}
    static exes := {"chrome.exe": 1, "msedge.exe": 1, "firefox.exe": 1, "brave.exe": 1, "opera.exe": 1, "vivaldi.exe": 1, "discord.exe": 1, "explorer.exe": 1, "notepad.exe": 1, "applicationframehost.exe": 1}
    WinGet, pn, ProcessName, ahk_id %h%
    if (pn = "GSPro.exe")
        return false
    WinGetClass, cls, ahk_id %h%
    return (classes.HasKey(cls) || (pn != "" && exes.HasKey(LowerStr(pn)))) ? true : false
}

; Is this window the GSPro game?  (Title rule, look-alikes left out.)
GsproIsGame(h) {
    global GSProWinNeedle, GSProWinExclude
    if (!h)
        return false
    WinGetTitle, t, ahk_id %h%
    if (t = "" || !InStr(t, GSProWinNeedle) || (GSProWinExclude != "" && InStr(t, GSProWinExclude)))
        return false
    return !GsproLookAlike(h)
}

; A window for the trace: title [window class, program file].
WinNote(h, withTitle := true) {
    WinGetClass, c, ahk_id %h%
    WinGet, p, ProcessName, ahk_id %h%
    t := ""
    if (withTitle)
        WinGetTitle, t, ahk_id %h%
    return (withTitle ? SubStr(t, 1, 40) . " " : "") . "[" . c . ", " . p . "]"
}

; Client-area rect of a window: excludes the title bar, borders
; and minimize/X caption entirely.  Fullscreen GSPro: identical
; to the window rect.  Windowed GSPro: the caption can never
; enter the OCR image.  Falls back to the full window rect if
; the API calls fail.
ClientRectByTitle(include, exclude := "") {
    wr := GsproWinRect(include, exclude)
    if (!wr.found)
        return wr
    VarSetCapacity(rc, 16, 0)
    if (!DllCall("GetClientRect", "Ptr", wr.hwnd, "Ptr", &rc))
        return wr
    cw := NumGet(rc, 8, "Int")
    ch := NumGet(rc, 12, "Int")
    if (cw <= 0 || ch <= 0)
        return wr
    VarSetCapacity(pt, 8, 0)
    if (!DllCall("ClientToScreen", "Ptr", wr.hwnd, "Ptr", &pt))
        return wr
    wr.x := NumGet(pt, 0, "Int")
    wr.y := NumGet(pt, 4, "Int")
    wr.w := cw
    wr.h := ch
    return wr
}

; Capture a screen rectangle UPSCALED by an integer factor
; (HALFTONE stretch), OCR it, and map the boxes back to real
; screen pixels.  Same closed loop - one explicit, reversible
; transform - used only where text would otherwise be at the
; engine's size floor (scramble cards on 1080p projectors).
OcrRegionScaled(x, y, w, h, scale) {
    o := {lines: [], text: ""}
    if (w <= 0 || h <= 0)
        return o
    if (scale <= 1)
        return OcrRegion(x, y, w, h)
    sw := w * scale
    sh := h * scale
    HDC := DllCall("GetDC", "Ptr", 0, "UPtr")
    HBM := DllCall("CreateCompatibleBitmap", "Ptr", HDC, "Int", sw, "Int", sh, "UPtr")
    PDC := DllCall("CreateCompatibleDC", "Ptr", HDC, "UPtr")
    DllCall("SelectObject", "Ptr", PDC, "Ptr", HBM)
    DllCall("SetStretchBltMode", "Ptr", PDC, "Int", 4)
    DllCall("SetBrushOrgEx", "Ptr", PDC, "Int", 0, "Int", 0, "Ptr", 0)
    DllCall("StretchBlt", "Ptr", PDC, "Int", 0, "Int", 0, "Int", sw, "Int", sh
                        , "Ptr", HDC, "Int", x, "Int", y, "Int", w, "Int", h, "UInt", 0x00CC0020)
    DllCall("DeleteDC", "Ptr", PDC)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", HDC)
    stream := HBitmapToRandomAccessStream(HBM)
    DllCall("DeleteObject", "Ptr", HBM)
    res := ocr_words(stream)
    for i, ln in res.lines {
        ln.x := Round(ln.x / scale) + x
        ln.y := Round(ln.y / scale) + y
        ln.w := Round(ln.w / scale)
        ln.h := Round(ln.h / scale)
        o.lines.Push(ln)
    }
    o.text := res.text
    return o
}

; Capture a screen rectangle, keep only BRIGHT, colorless pixels
; (white text) as black on a white page, enlarge it by `scale`,
; OCR it, and map the boxes back to real screen pixels - the same
; closed loop as OcrRegionScaled.  For card text over the busy
; putting-green grid, where the plain read can skip a line.
;   isolate: keep only the text in the middle of the area (the
;            distance) - card edges, grid specks and the rows
;            above/below are blanked.
;   marker:  write this word just left of that text on a widened
;            white page.  Windows' reader skips a LONE character -
;            a single-digit distance like "8" (field dump 4 Oct
;            18:46: the "8" and the name "AL" missing, every
;            two-digit number read) - but reads "DIST 8".  The
;            caller strips the marker.
;   savePath (optional) keeps the captured area as a .bmp.
OcrRegionEnhanced(x, y, w, h, scale, thr, savePath := "", marker := "", isolate := false) {
    o := {lines: [], text: ""}
    if (w <= 0 || h <= 0)
        return o
    VarSetCapacity(bi, 40, 0)
    NumPut(40, bi, 0, "UInt")
    NumPut(w, bi, 4, "Int")
    NumPut(-h, bi, 8, "Int")
    NumPut(1, bi, 12, "UShort")
    NumPut(32, bi, 14, "UShort")
    scr := DllCall("GetDC", "Ptr", 0, "Ptr")
    mdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    pBits := 0
    dib := DllCall("CreateDIBSection", "Ptr", mdc, "Ptr", &bi, "UInt", 0, "Ptr*", pBits, "Ptr", 0, "UInt", 0, "Ptr")
    if (!dib || !pBits) {
        DllCall("DeleteDC", "Ptr", mdc)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
        return o
    }
    oldm := DllCall("SelectObject", "Ptr", mdc, "Ptr", dib, "Ptr")
    DllCall("BitBlt", "Ptr", mdc, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", scr, "Int", x, "Int", y, "UInt", 0x00CC0020)
    DllCall("GdiFlush")
    if (savePath != "")
        SaveDibBmp(savePath, pBits, w, h)
    n := w * h
    Loop, %n% {
        off := (A_Index - 1) * 4
        px := NumGet(pBits + 0, off, "UInt")
        b := px & 0xFF
        g := (px >> 8) & 0xFF
        r := (px >> 16) & 0xFF
        mn := (r < g) ? r : g
        if (b < mn)
            mn := b
        NumPut((mn >= thr) ? 0xFF000000 : 0xFFFFFFFF, pBits + 0, off, "UInt")
    }
    box := ""
    if (isolate || marker != "") {
        box := FindTextCluster(pBits, w, h)
        if (IsObject(box)) {
            m := Round((box.bot - box.top + 1) * 0.3)
            BlankOutside(pBits, w, h, box.left - m, box.top - m, box.right + m, box.bot + m)
        } else {
            marker := ""
        }
    }
    sw := w * scale
    sh := h * scale
    bdc := DllCall("CreateCompatibleDC", "Ptr", scr, "Ptr")
    ; marker font, and the white margin it needs on the left
    pad := 0
    font := 0
    if (marker != "") {
        bandH := box.bot - box.top + 1
        font := DllCall("CreateFont", "Int", -Round(bandH * scale / 0.72), "Int", 0, "Int", 0, "Int", 0, "Int", 700
            , "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 3, "UInt", 0
            , "Str", "Arial", "Ptr")
        if (!font) {
            marker := ""
        } else {
            gapBig := Round(bandH * scale * 0.45)
            oldf := DllCall("SelectObject", "Ptr", bdc, "Ptr", font, "Ptr")
            VarSetCapacity(sz, 8, 0)
            DllCall("GetTextExtentPoint32", "Ptr", bdc, "Str", marker, "Int", StrLen(marker), "Ptr", &sz)
            twBig := NumGet(sz, 0, "Int")
            DllCall("SelectObject", "Ptr", bdc, "Ptr", oldf)
            need := twBig + gapBig + 8
            if (box.left * scale < need)
                pad := need - box.left * scale
        }
    }
    big := DllCall("CreateCompatibleBitmap", "Ptr", scr, "Int", sw + pad, "Int", sh, "Ptr")
    oldb := DllCall("SelectObject", "Ptr", bdc, "Ptr", big, "Ptr")
    DllCall("PatBlt", "Ptr", bdc, "Int", 0, "Int", 0, "Int", sw + pad, "Int", sh, "UInt", 0x00FF0062)
    DllCall("SetStretchBltMode", "Ptr", bdc, "Int", 4)
    DllCall("SetBrushOrgEx", "Ptr", bdc, "Int", 0, "Int", 0, "Ptr", 0)
    DllCall("StretchBlt", "Ptr", bdc, "Int", pad, "Int", 0, "Int", sw, "Int", sh
                        , "Ptr", mdc, "Int", 0, "Int", 0, "Int", w, "Int", h, "UInt", 0x00CC0020)
    if (marker != "") {
        oldf := DllCall("SelectObject", "Ptr", bdc, "Ptr", font, "Ptr")
        DllCall("SetBkMode", "Ptr", bdc, "Int", 1)
        DllCall("SetTextColor", "Ptr", bdc, "UInt", 0)
        VarSetCapacity(tm, 64, 0)
        DllCall("GetTextMetrics", "Ptr", bdc, "Ptr", &tm)
        ascent := NumGet(tm, 4, "Int")
        tx := pad + box.left * scale - gapBig - twBig
        ty := (box.bot + 1) * scale - ascent
        DllCall("TextOut", "Ptr", bdc, "Int", tx, "Int", ty, "Str", marker, "Int", StrLen(marker))
        DllCall("SelectObject", "Ptr", bdc, "Ptr", oldf)
    }
    if (font)
        DllCall("DeleteObject", "Ptr", font)
    DllCall("SelectObject", "Ptr", bdc, "Ptr", oldb)
    DllCall("DeleteDC", "Ptr", bdc)
    DllCall("SelectObject", "Ptr", mdc, "Ptr", oldm)
    DllCall("DeleteDC", "Ptr", mdc)
    DllCall("DeleteObject", "Ptr", dib)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", scr)
    stream := HBitmapToRandomAccessStream(big)
    DllCall("DeleteObject", "Ptr", big)
    res := ocr_words(stream)
    for i, ln in res.lines {
        ln.x := Round((ln.x - pad) / scale) + x
        ln.y := Round(ln.y / scale) + y
        ln.w := Round(ln.w / scale)
        ln.h := Round(ln.h / scale)
        o.lines.Push(ln)
    }
    o.text := res.text
    return o
}

; The text cluster nearest the middle of a black-on-white image:
; the tallest run of text rows (middle 60% of the width, below
; the top 12%), then the run of text columns in that band that
; holds - or sits nearest - the center, gaps up to 0.8 x text
; height allowed (28' 0" stays one piece; a card edge or a grid
; line off to the side does not join it).  "" if none.
FindTextCluster(pBits, w, h) {
    cx0 := Round(w * 0.2)
    cx1 := Round(w * 0.8)
    ry0 := Round(h * 0.12)
    top := -1
    bot := -1
    curTop := -1
    lastOn := -100
    yy := ry0
    while (yy < h) {
        cnt := 0
        xx := cx0
        while (xx < cx1) {
            if (NumGet(pBits + 0, (yy * w + xx) * 4, "UInt") = 0xFF000000)
                cnt += 1
            xx += 1
        }
        if (cnt >= 2) {
            if (curTop < 0 || yy - lastOn > 3)
                curTop := yy
            lastOn := yy
            if (lastOn - curTop > bot - top) {
                top := curTop
                bot := lastOn
            }
        }
        yy += 1
    }
    if (top < 0 || bot - top + 1 < 6)
        return ""
    bandH := bot - top + 1
    maxGap := Round(bandH * 0.8)
    if (maxGap < 3)
        maxGap := 3
    mid := w // 2
    best := ""
    bestDist := 999999
    cl := -1
    cr := -1
    xx := 0
    while (xx <= w) {
        on := false
        if (xx < w) {
            yy := top
            while (yy <= bot) {
                if (NumGet(pBits + 0, (yy * w + xx) * 4, "UInt") = 0xFF000000) {
                    on := true
                    break
                }
                yy += 1
            }
        }
        if (on) {
            if (cl >= 0 && xx - cr > maxGap) {
                d := (mid < cl) ? cl - mid : ((mid > cr) ? mid - cr : 0)
                if (d < bestDist) {
                    bestDist := d
                    best := {left: cl, right: cr}
                }
                cl := -1
            }
            if (cl < 0)
                cl := xx
            cr := xx
        }
        xx += 1
    }
    if (cl >= 0) {
        d := (mid < cl) ? cl - mid : ((mid > cr) ? mid - cr : 0)
        if (d < bestDist)
            best := {left: cl, right: cr}
    }
    if (!IsObject(best))
        return ""
    best.top := top
    best.bot := bot
    return best
}

; White out every pixel outside a box (black-on-white image).
BlankOutside(pBits, w, h, x0, y0, x1, y1) {
    yy := 0
    while (yy < h) {
        rowOut := (yy < y0 || yy > y1)
        xx := 0
        while (xx < w) {
            if (rowOut || xx < x0 || xx > x1)
                NumPut(0xFFFFFFFF, pBits + 0, (yy * w + xx) * 4, "UInt")
            xx += 1
        }
        yy += 1
    }
}

; Write 32-bit top-down pixels as a .bmp (diagnostics only).
SaveDibBmp(path, pBits, w, h) {
    try {
        size := w * h * 4
        f := FileOpen(path, "w")
        if (!IsObject(f))
            return
        f.WriteUShort(0x4D42)
        f.WriteUInt(54 + size)
        f.WriteUInt(0)
        f.WriteUInt(54)
        f.WriteUInt(40)
        f.WriteInt(w)
        f.WriteInt(-h)
        f.WriteUShort(1)
        f.WriteUShort(32)
        f.WriteUInt(0)
        f.WriteUInt(size)
        f.WriteInt(2835)
        f.WriteInt(2835)
        f.WriteUInt(0)
        f.WriteUInt(0)
        f.RawWrite(pBits + 0, size)
        f.Close()
    } catch bmpErr {
    }
}

; Scramble-watcher scan: client area, upscaled 2x when the
; window is under 1300px tall (1080p and below), where the
; cards' USE and lie text sits at the OCR engine's size floor.
; At 1440p/4K this is the identical full-resolution path.
ScanWinClientAuto(include, exclude := "") {
    r := {found: false, lines: [], text: "", lc: ""}
    wr := ClientRectByTitle(include, exclude)
    if (!wr.found)
        return r
    r.found := true
    r.win := wr
    ; Low resolution (under 1300px tall): the cards' text sits at
    ; the OCR engine's size floor, so read the CARD BAND (center
    ; of the lower half) at 2x - proportional to the window, and
    ; kept under the engine's max image dimension.  If that band
    ; shows no cards, fall through to the normal full scan, so
    ; this can never do worse than the plain path.
    if (wr.h < 1300 && wr.w * 0.6 * 2 <= 2500) {
        bx := wr.x + Round(wr.w * 0.20)
        by := wr.y + Round(wr.h * 0.45)
        bw := Round(wr.w * 0.60)
        bh := Round(wr.h * 0.45)
        o := OcrRegionScaled(bx, by, bw, bh, 2)
        band := {lines: o.lines, text: o.text}
        if (ScrambleButtons(band).MaxIndex() >= 2) {
            r.lines := o.lines
            r.text  := o.text
            r.lc    := LowerStr(o.text)
            return r
        }
    }
    o := OcrRegion(wr.x, wr.y, wr.w, wr.h)
    r.lines := o.lines
    r.text  := o.text
    r.lc    := LowerStr(o.text)
    return r
}

; ScanWin, but on the client area (see ClientRectByTitle).
; Same return shape as the library's ScanWin.
ScanWinClient(include, exclude := "") {
    r := {found: false, lines: [], text: "", lc: ""}
    wr := ClientRectByTitle(include, exclude)
    if (!wr.found)
        return r
    o := OcrRegion(wr.x, wr.y, wr.w, wr.h)
    r.found := true
    r.lines := o.lines
    r.text  := o.text
    r.lc    := LowerStr(o.text)
    r.win   := wr
    return r
}

; Levenshtein edit distance, iterative two-row DP.  Menu words
; are short (< 20 chars) so this is instant.
LevDist(a, b) {
    la := StrLen(a)
    lb := StrLen(b)
    if (la = 0)
        return lb
    if (lb = 0)
        return la
    prev := []
    Loop, % lb + 1
        prev[A_Index] := A_Index - 1
    Loop, %la% {
        i := A_Index
        curr := []
        curr[1] := i
        ca := SubStr(a, i, 1)
        Loop, %lb% {
            j := A_Index
            cb := SubStr(b, j, 1)
            cost := (ca = cb) ? 0 : 1
            m := prev[j] + cost                 ; substitute
            d := prev[j + 1] + 1                ; delete
            if (d < m)
                m := d
            ins := curr[j] + 1                  ; insert
            if (ins < m)
                m := ins
            curr[j + 1] := m
        }
        prev := curr
    }
    return prev[lb + 1]
}

; Lightweight trace of every Smart Click press: received,
; deferred, resolved, clicked or missed.  Self-wrapped like all
; diagnostics.  ocr_trace.txt answers "did the press even reach
; the engine" without guesswork.
OcrTrace(msg) {
    global ConfigDir
    try {
        f := ConfigDir . "\ocr_trace.txt"
        if (SafeFileSize(f) > 60000) {
            ; v5.4.0: the full file becomes ocr_trace_old.txt, so the
            ; lines before a fresh start are never lost
            SafeFileDelete(ConfigDir . "\ocr_trace_old.txt")
            try {
                FileMove, %f%, %ConfigDir%\ocr_trace_old.txt, 1
            } catch mvErr {
            }
            SafeFileDelete(f)
        }
        b := A_Hour . ":" . A_Min . ":" . A_Sec . "." . A_MSec . "  " . msg . "`n"
        FileAppend, %b%, %f%
    } catch tErr {
    }
}

; ---- file helpers that can never throw ----
; Inside any try block (and every function called from one),
; AutoHotkey turns a command's ErrorLevel failure into a thrown
; exception.  FileDelete of a file that does not exist yet sets
; ErrorLevel 1, so "delete the old dump, write the new one"
; threw on every PC where the dump had never been written - the
; OCR Test failed, and ocr_trace / ocr_last_miss / error_log
; were silently never created on a fresh install (v5.0.4 field
; log: [OcrTest] 1 | what=FileDelete).  Check first, always.
SafeFileDelete(f) {
    if (!FileExist(f))
        return
    try {
        FileDelete, %f%
    } catch sfdErr {
    }
}
SafeFileSize(f) {
    if (!FileExist(f))
        return 0
    sz := 0
    try {
        FileGetSize, sz, %f%
    } catch sfsErr {
        sz := 0
    }
    return sz + 0
}

; Show a message ON the GSPro window (any monitor), not the
; primary monitor's corner where a player at a projector would
; never see it.  Falls back to the primary corner if no window.
ShowGsproTip(msg, ms) {
    global GSProWinNeedle, GSProWinExclude
    wr := GsproWinRect(GSProWinNeedle, GSProWinExclude)
    tx := 20
    ty := 20
    if (wr.found) {
        tx := wr.x + 30
        ty := wr.y + 30
    }
    CoordMode, ToolTip, Screen
    ToolTip, %msg%, %tx%, %ty%
    SetTimer, ClearOcrTip, % -ms
}

; Park the cursor at the GSPro window's own top-left corner
; (stays on the sim screen on multi-monitor rigs); primary
; corner if the window isn't known.
ParkMouse() {
    global LastScanObj
    if (IsObject(LastScanObj) && LastScanObj.HasKey("win") && LastScanObj.win.found)
        DpiSetCursor(LastScanObj.win.x, LastScanObj.win.y)
    else
        DpiSetCursor(0, 0)
}

; OCR lock watchdog.  AHK runs one thread at a time: a keypress
; that interrupts a scanning timer FREEZES that timer until the
; keypress code returns, so nothing may ever wait on OcrBusy in
; place.  Presses are deferred to a timer instead (OcrDeferred),
; and any lock older than 6s is treated as stale and cleared so
; no glitch can starve the watcher, the clicks, or the prefetch.
OcrLockTake() {
    global OcrBusy, OcrBusySince, ScramblePreviewExcluded, CdVisible, ScrambleFrameVisible
    OcrBusy := true
    OcrBusySince := A_TickCount
    if (!ScramblePreviewExcluded && (CdVisible || ScrambleFrameVisible)) { ; preview only
        ScrambleHidePreview() ; preview only
        DllCall("dwmapi\DwmFlush") ; preview only
    } ; preview only
    global CheatVisible, CheatExcluded ; preview only
    if (CheatVisible && !CheatExcluded) { ; preview only
        CheatHide() ; preview only
        DllCall("dwmapi\DwmFlush") ; preview only
    } ; preview only
}
OcrStaleCheck() {
    global OcrBusy, OcrBusySince, ScrambleBusy
    if (OcrBusy && (A_TickCount - OcrBusySince) > 6000) {
        OcrBusy := false
        ScrambleBusy := false
        LogAppError("OcrLock", {Message: "stale OCR lock cleared by watchdog", Line: 0})
    }
}

; Does the active profile map any Smart Click at all?
AnyOcrSecondary() {
    global SecType
    for id, t in SecType {
        if (t = "ocr")
            return true
    }
    return false
}

; Background-failure logger: any runtime error inside a timer
; or the Smart Click engine lands here instead of showing a raw
; error dialog, and the guarding flags always release so one
; glitch can never silently kill a subsystem.
LogAppError(where, e) {
    global ConfigDir, AppVersion
    try {
        f := ConfigDir . "\error_log.txt"
        if (SafeFileSize(f) > 30000)
            SafeFileDelete(f)
        msg := "unknown error"
        try {
            ; What/Extra name the actual command or function that
            ; raised it - the reported Line alone can point at the
            ; wrong statement when the error crosses a call.
            msg := e.Message . " | what=" . e.What . " | extra=" . e.Extra . " | line " . e.Line
        } catch dummy {
        }
        b := A_YYYY . "-" . A_MM . "-" . A_DD . " " . A_Hour . ":" . A_Min . ":" . A_Sec
        b .= "  v" . AppVersion . "  [" . where . "]  " . msg . "`n"
        FileAppend, %b%, %f%
    } catch outerErr {
    }
}

; Write the full text of a failed scan for diagnosis.  Every
; "OCR missed it" report is really "the wording was different
; on that machine" - this file shows the exact wording seen.
OcrDumpMiss(context, scan, fname := "ocr_last_miss.txt") {
    global ConfigDir, AppVersion
    try {
    f := ConfigDir . "\" . fname
    SafeFileDelete(f)
    body := "BARemapper OCR diagnostic  (v" . AppVersion . ")`n"
    body .= "Time: " . A_YYYY . "-" . A_MM . "-" . A_DD . " " . A_Hour . ":" . A_Min . ":" . A_Sec . "`n"
    body .= "Context: " . context . "`n"
    body .= "------------------------------------------`n"
    ; Every line with its position and size, so a miss shows
    ; exactly what sat where.
    for i, ln in scan.lines
        body .= ln.x . "," . ln.y . "  " . ln.w . "x" . ln.h . "  |" . ln.text . "|`n"
    FileAppend, %body%, %f%
    } catch logErr {
    }
}

; ============================================================
;  AUTO-PICK SCRAMBLE WATCHER
;
;  Global option (all profiles), armed only while mapping is
;  ON.  Every 2s it scans the GSPro window for the scramble
;  shot-select cards (trigger: 2+ lines reading exactly "USE",
;  or "Select" since GSPro's late-2026 update).
;  Once seen, a countdown starts (5/10/15/20s, user setting).
;  If the players pick manually, the cards vanish and the
;  countdown cancels silently.  The cards are read on EVERY
;  look from the first sighting on, so the pick is decided
;  before zero; each read votes and at zero the card most reads
;  agree on gets its key (after a quick look that the cards are
;  still up).  Each read parses the cards:
;
;    - Column per USE/Select button (left to right = shot key 1-4,
;      matching GSPro's keyboard shortcuts)
;    - Lie line per column (FAIRWAY 2ND, GREEN 2ND, ...)
;    - Distance per column: the tallest digits-only line
;      (feet+inches on the green, yards elsewhere)
;
;  Decision (Ba's rule): FEWEST STROKES first; among those a
;  ball on the GREEN always wins; then the SHORTEST distance;
;  tie -> first card.  The lie is otherwise ignored - a group
;  that wants the longer ball out of the woods picks it.  Then
;  it SENDS THE KEYSTROKE (1-4) - no clicking involved.
;
;  Stands down (tooltip + diagnostic dump, the players choose)
;  only when a contender's distance cannot be read, when only
;  some shot numbers read, or when a lie word may be a misread
;  GREEN.
; ============================================================
; Letters-only exact match.  GSPro's animated green grid runs
; right up to the card edges, and a moving grid dot absorbed
; into a text line turns "USE" into "USE ." for one frame -
; which used to read as "cards gone" and reset the countdown.
; Stripping non-letters before comparing makes the trigger
; immune to that noise, while real words (HOUSE, MOUSE) still
; cannot false-match.
; GSPro's scramble card button: "USE" until its late-2026 update,
; "Select" after it (same card layout).  Letters only, like
; FindAllLinesExact, so grid-dot noise ("Select .") still matches.
ScrambleIsButtonWord(text) {
    w := RegExReplace(LowerStr(text), "[^a-z]", "")
    return (w = "use" || w = "select")
}

; Every OCR line that is exactly a scramble card button word.
ScrambleButtons(scan) {
    out := []
    for i, ln in scan.lines {
        if (ScrambleIsButtonWord(ln.text))
            out.Push({x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text})
    }
    return out
}

FindAllLinesExact(scan, needle) {
    nl := RegExReplace(LowerStr(needle), "[^a-z]", "")
    out := []
    for i, ln in scan.lines {
        if (RegExReplace(LowerStr(ln.text), "[^a-z]", "") = nl)
            out.Push({x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text})
    }
    return out
}

; The Windows reader can miss every card when 3-4 columns are in
; a full-window image, yet read them in a smaller strip. Keep the
; normal full read when it sees cards; otherwise retry only the
; card strip of this GSPro client area. All coordinates remain
; physical desktop pixels, including negative origins on another
; monitor.
ScrambleRecoverCards(scan) {
    global ScrambleArmedTick, ScrambleFullFor, ScrambleFullN, ScrambleSmallRetry
    if (!IsObject(scan) || !scan.HasKey("win") || !scan.win.found)
        return scan
    uses := ScrambleButtons(scan)
    n := uses.MaxIndex() ? uses.MaxIndex() : 0
    best := scan
    if (n < 2) {
        band := ScrambleCardBand(scan.win)
        if (band.w <= 0 || band.h <= 0)
            return scan
        o := OcrRegion(band.x, band.y, band.w, band.h)
        recovered := {found: true, win: scan.win, lines: o.lines, text: o.text, lc: LowerStr(o.text)}
        recoveredUses := ScrambleButtons(recovered)
        rn := recoveredUses.MaxIndex() ? recoveredUses.MaxIndex() : 0
        if (rn >= 2 && rn <= 4)
            best := recovered, n := rn
        else if (rn = 1)
            n := 1
    }
    ; v5.3.0 (Bruce, 2026-11-27: "if you found something that didnt
    ; work try it again and make it work"): on a picture under 2000 px
    ; high one read can leave a card out - Windows' reader loses the
    ; small white word on the highlighted card's blue button first
    ; (Windows tests: 3 of 4 cards at 1641 x 1020, 1738 x 1080 and on
    ; 1440-line pictures, so Auto-Pick took the second-best shot; 1 of
    ; 2 on a 2-player screen, so it never started).  When a button word
    ; is on screen and fewer than four were read, the card strip is
    ; read once more, enlarged, and the read with more buttons counts.
    ; Not on a 4K picture (every card is read as before), not while no
    ; button word is on screen (nothing extra during play), and not
    ; again for cards whose full count the plain read already gives.
    if (scan.win.h < 2000 && n >= 1 && n < 4 && A_TickCount >= ScrambleSmallRetry
        && !(ScrambleArmedTick && ScrambleFullFor = ScrambleArmedTick && n >= ScrambleFullN)) {
        strip := ScrambleCardStrip(scan.win)
        o := OcrRegionScaled(strip.x, strip.y, strip.w, strip.h, (scan.win.h < 850) ? 3 : 2)
        bn := ScrambleRowButtons(o.lines).Length()
        if (bn >= 2 && bn <= 4) {
            if (bn > n)
                best := {found: true, win: scan.win, lines: o.lines, text: o.text, lc: LowerStr(o.text)}
            if (ScrambleArmedTick)
                ScrambleFullFor := ScrambleArmedTick, ScrambleFullN := Max(n, bn)
        } else if (n < 2) {
            ScrambleSmallRetry := A_TickCount + 10000   ; a stray word, no cards: not again for 10 s
        }
    }
    return best
}


; Where GSPro draws the scramble cards: on Bruce's real 2/3/4-player
; screens (3397-3438 x 2097-2137) the cards span 63%-78% of the game
; height and the USE text sits at 73.5%-76.3%.  v5.1.2 read 25%-75%,
; which cut through the USE row and found 1/2, 0/3 and 0/4 buttons
; with the real Windows reader; 45%-92% found all of them.
ScrambleCardBand(win) {
    top := Floor(win.h * 0.45)
    bottom := Ceil(win.h * 0.92)
    return {x: win.x, y: win.y + top, w: win.w, h: bottom - top}
}

ScrambleDecide(scan, uses, ctx := "", quiet := false) {
    global ScrambleMemo
    ; Sort USE buttons left-to-right (position = shot key number)
    n := uses.MaxIndex()
    if (n > 4)
        return 0
    Loop, % n - 1 {
        i := A_Index + 1
        j := i
        while (j > 1 && uses[j-1].x > uses[j].x) {
            tmp := uses[j-1]
            uses[j-1] := uses[j]
            uses[j] := tmp
            j--
        }
    }
    ; Column geometry: centers + half-width from adjacent gaps
    centers := []
    Loop, %n%
        centers.Push(uses[A_Index].x + uses[A_Index].w // 2)
    colHalf := uses[1].w * 17 // 10
    if (n >= 2) {
        minGap := 999999
        Loop, % n - 1 {
            g := centers[A_Index + 1] - centers[A_Index]
            if (g < minGap)
                minGap := g
        }
        if (minGap // 2 < colHalf)
            colHalf := minGap // 2
    }
    ; Parse each card: lie row (lie + shot number) and distance
    cards := []
    Loop, %n% {
        c := A_Index
        cx := centers[c]
        useY := uses[c].y
        useH := uses[c].h
        useW := uses[c].w
        topY := useY - useH * 9
        card := {lie: "", green: false, shot: 0, dist: -1, row: "", distRaw: ""}
        ; Every OCR line in this card's column, above its USE
        colLines := []
        for i, ln in scan.lines {
            lcx := ln.x + ln.w // 2
            if (Abs(lcx - cx) > colHalf)
                continue
            if (ln.y >= useY || ln.y < topY)
                continue
            colLines.Push(ln)
        }
        ; ---- Step 1: THE LIE ROW ----
        ; A card reads NAME / DISTANCE / LIE + SHOT / USE.  The
        ; row is anchored on the shot ordinal ("4TH") nearest
        ; above USE - names never carry a whole-word ordinal - or,
        ; when the ordinal misread, on the line closest above USE.
        ; Then EVERY line on that row is joined, left to right:
        ; the OCR engine may return "ROUGH 4TH" as one line or as
        ; two ("ROUGH" | "4TH") depending on the screen size.
        ; v5.0.4 read only the ordinal's own line, so on screens
        ; where the engine split the row it saw "4TH" with no lie
        ; word and stood down (field log: lie unreadable, shot=4,
        ; distances fine).  The joined row handles both forms.
        anchor := ""
        anchorY := -999999
        for i, ln in colLines {
            if (ScrambleOrdinal(ln.text) > 0 && ln.y > anchorY) {
                anchorY := ln.y
                anchor := ln
            }
        }
        ; An ordinal proves this is the lie row; without one the
        ; row is a best guess, so only a known lie word counts.
        anchorProven := IsObject(anchor)
        if (!IsObject(anchor)) {
            for i, ln in colLines {
                if (ln.y > anchorY) {
                    anchorY := ln.y
                    anchor := ln
                }
            }
        }
        rowCy := 0
        rowBand := 0
        if (IsObject(anchor)) {
            rowCy := anchor.y + anchor.h / 2
            rowBand := anchor.h * 0.6
            rowParts := []
            for i, ln in colLines {
                if (Abs((ln.y + ln.h / 2) - rowCy) <= rowBand)
                    rowParts.Push(ln)
            }
            Loop, % rowParts.MaxIndex() - 1 {
                i := A_Index + 1
                j := i
                while (j > 1 && rowParts[j-1].x > rowParts[j].x) {
                    tmp := rowParts[j-1]
                    rowParts[j-1] := rowParts[j]
                    rowParts[j] := tmp
                    j--
                }
            }
            rowText := ""
            for i, p in rowParts
                rowText .= (rowText = "" ? "" : " ") . Trim(p.text)
            card.row := rowText
            lieWord := ScrambleLieWord(rowText, anchorProven)
            if (lieWord != "") {
                card.lie := lieWord
                card.green := (lieWord = "green")
            }
            card.shot := ScrambleShotNumber(rowText)
        }
        ; ---- Earlier frames ----
        ; The cards do not change while they are up, so anything an
        ; earlier frame read clearly fills in what this frame
        ; missed.  On the putting green the animated grid spoils a
        ; different card in each frame (field log 4 Oct: one card's
        ; distance read in frame 1, the other's never in the same
        ; frame) - together the frames read every card.
        mk := n . "-" . c
        mm := ScrambleMemo.HasKey(mk) ? ScrambleMemo[mk] : {dist: -1, distRaw: "", shot: 0, lie: "", green: false}
        if ((card.lie = "" || card.lie = "?green") && mm.lie != "") {
            card.lie := mm.lie
            card.green := mm.green
        }
        if (card.shot = 0 && mm.shot > 0)
            card.shot := mm.shot
        ; ---- Step 2: DISTANCE ----
        ; The tallest line ABOVE the lie row, centered on the card
        ; (the corner badge digit sits far off-center), taller than
        ; the USE text, that parses as a distance (see
        ; ScrambleParseDistance).
        distH := 0
        for i, ln in colLines {
            lcx := ln.x + ln.w // 2
            if (Abs(lcx - cx) > useW * 0.8)
                continue
            if (IsObject(anchor) && (ln.y + ln.h / 2) >= rowCy - rowBand)
                continue
            if (ln.h <= useH || ln.h <= distH)
                continue
            dv := ScrambleParseDistance(ln.text, card.green)
            if (dv >= 0) {
                distH := ln.h
                card.dist := dv
                card.distRaw := ScrambleStripMarks(ln.text)
            }
        }
        ; CLOSE-UP READ.  Windows' reader sometimes skips a card's
        ; distance in the full-window read altogether - on the
        ; putting green, CARTER's 28' 0" was missing from all six
        ; reads while AL's 29' 7" read every time (field dump
        ; 4 Oct 18:40).  Read just that card's distance area again,
        ; enlarged, then enlarged with the white text isolated.
        if (card.dist < 0 && IsObject(anchor)) {
            rr := ScrambleRereadDistance(c, cx, useW, useH, anchor.y, card.green)
            if (rr.dist >= 0) {
                card.dist := rr.dist
                card.distRaw := rr.raw . " (close-up read)"
            } else {
                card.distRaw := "(close-up read found nothing)"
            }
        }
        if (card.dist < 0 && mm.dist >= 0) {
            card.dist := mm.dist
            card.distRaw := mm.distRaw . " (earlier frame)"
        }
        ; Remember what this frame read clearly.
        if (card.dist >= 0 && !InStr(card.distRaw, "(earlier frame)")) {
            mm.dist := card.dist
            mm.distRaw := card.distRaw
        }
        if (card.shot > 0)
            mm.shot := card.shot
        if (card.lie != "" && card.lie != "?green") {
            mm.lie := card.lie
            mm.green := card.green
        }
        ScrambleMemo[mk] := mm
        cards.Push(card)
    }
    ; The lie itself never blocks a pick (rough, concrete, woods
    ; - players who want the longer ball from a bad lie choose it
    ; themselves).  The ONE lie that changes the decision is
    ; GREEN, so a word that may be a badly misread GREEN stands
    ; down rather than risk breaking the green rule.
    Loop, %n% {
        if (cards[A_Index].lie = "?green") {
            ScrambleKeepRead(n, cards, 0, 0, "GATE: card " . A_Index . " lie may be a misread GREEN" . ctx, quiet)
            return 0
        }
    }
    ; Shot numbers: if NONE were readable, everyone is treated
    ; as equal (the original behavior, proven live).  If only
    ; SOME read, the comparison would be a guess - stand down.
    knownShots := 0
    Loop, %n% {
        if (cards[A_Index].shot >= 1)
            knownShots += 1
    }
    if (knownShots = 0) {
        Loop, %n%
            cards[A_Index].shot := 1
    } else if (knownShots < n) {
        ScrambleKeepRead(n, cards, 0, 0, "GATE: shot numbers partial" . ctx, quiet)
        return 0
    }
    ; PENALTY RULE: the fewest-strokes balls are considered
    ; FIRST, absolutely.  A 2nd-shot ball always beats a closer
    ; 3rd-shot ball (someone who took a penalty drop may sit
    ; closer, but choosing them costs the group a stroke).
    minShot := 99
    Loop, %n% {
        if (cards[A_Index].shot < minShot)
            minShot := cards[A_Index].shot
    }
    ; Green check runs among the eligible (fewest-shot) balls
    anyGreen := false
    Loop, %n% {
        if (cards[A_Index].shot = minShot && cards[A_Index].green)
            anyGreen := true
    }
    ; Decision within eligible: green first, then lowest
    ; distance; tie -> first card
    bestIdx := 0
    bestVal := 0x7FFFFFFF
    Loop, %n% {
        c := A_Index
        if (cards[c].shot != minShot)
            continue
        if (anyGreen && !cards[c].green)
            continue
        ; Gate 2: contender distances must parse
        if (cards[c].dist < 0) {
            ScrambleKeepRead(n, cards, minShot, 0, "GATE: contender distance unreadable" . ctx, quiet)
            return 0
        }
        if (cards[c].dist < bestVal) {
            bestVal := cards[c].dist
            bestIdx := c
        }
    }
    ScrambleKeepRead(n, cards, minShot, bestIdx, "OK" . ctx, quiet)
    return bestIdx
}

; ---- READ ALL THROUGH THE COUNTDOWN, PICK AT ZERO ----
; The cards are read on every look while the countdown runs, so
; the pick is decided before it reaches zero (Ba: "it has the
; decision before the count down is even over").  Each read
; votes for the card it would pick; at zero the card most reads
; agree on gets the key, so one bad frame cannot swing it.

; Keep a read's cards for the decision log; log it now unless
; it is a countdown read (those are logged once, with the pick).
ScrambleKeepRead(n, cards, minShot, winner, note, quiet) {
    global ScrambleLastRead
    ScrambleLastRead := {n: n, cards: cards, minShot: minShot, winner: winner, note: note}
    if (!quiet)
        ScrambleLogDecision(n, cards, minShot, winner, note)
}

; Count one read.  Votes are kept per number of cards seen: a
; frame that missed one card's USE button numbers the cards
; differently, so its vote never mixes with the full set.
ScrambleCountRead(n, winner) {
    global ScrambleVotes, ScrambleReadsN, ScrambleVoteLast
    if (n = "" || n < 2)
        return
    ScrambleReadsN[n] := (ScrambleReadsN.HasKey(n) ? ScrambleReadsN[n] : 0) + 1
    if (winner > 0) {
        k := n . "-" . winner
        ScrambleVotes[k] := (ScrambleVotes.HasKey(k) ? ScrambleVotes[k] : 0) + 1
        ScrambleVoteLast := k
    }
}

; The card the reads agree on (0 = none decided yet): among the
; reads that saw the MOST cards (the grid can hide a USE button,
; it never adds one - a "USE" must read exactly), the pick with
; the most votes; a tie goes to the latest read.
ScrambleVoteLeader() {
    global ScrambleVotes, ScrambleReadsN, ScrambleVoteLast
    cn := 0
    for k, v in ScrambleReadsN {
        if (k > cn)
            cn := k
    }
    best := 0
    bestV := 0
    for k, v in ScrambleVotes {
        p := StrSplit(k, "-")
        if (p[1] != cn)
            continue
        if (v > bestV || (v = bestV && k = ScrambleVoteLast)) {
            best := p[2] + 0
            bestV := v
        }
    }
    return best
}

; "7 reads: card 2 x6, card 1 x1" for the decision log.
ScrambleVoteSummary() {
    global ScrambleVotes, ScrambleReadsN
    tot := 0
    multi := 0
    for k, v in ScrambleReadsN {
        tot += v
        multi += 1
    }
    s := tot . " read" . (tot = 1 ? "" : "s")
    sep := ": "
    for k, v in ScrambleVotes {
        p := StrSplit(k, "-")
        s .= sep . "card " . p[2] . (multi > 1 ? " of " . p[1] : "") . " x" . v
        sep := ", "
    }
    return s
}

; Fresh start for a new set of cards.
ScrambleResetReads() {
    global ScrambleVotes, ScrambleReadsN, ScrambleVoteLast, ScrambleLastRead, ScrambleLastUses, ScrambleMemo, ScrambleTries
    global ScramblePreviewRead ; preview only
    ScramblePreviewRead := "" ; preview only
    ScrambleHidePreview() ; preview only
    ScrambleVotes := {}
    ScrambleReadsN := {}
    ScrambleVoteLast := ""
    ScrambleLastRead := ""
    ScrambleLastUses := ""
    ScrambleMemo := {}
    ScrambleTries := 0
    SetTimer, ScrambleZero, Off
}

; Quick look at zero: are the USE buttons still up?  Reads only
; the strip they sit in (tens of ms, not a full-window read), so
; a pick the players made in the last second is never overridden.
ScrambleCardsStillUp() {
    global ScrambleLastUses
    u := ScrambleLastUses
    if (!IsObject(u) || u.MaxIndex() = "")
        return false
    x0 := 999999
    y0 := 999999
    x1 := -999999
    y1 := -999999
    for i, b in u {
        if (b.x < x0)
            x0 := b.x
        if (b.y < y0)
            y0 := b.y
        if (b.x + b.w > x1)
            x1 := b.x + b.w
        if (b.y + b.h > y1)
            y1 := b.y + b.h
    }
    pw := u[1].w
    ph := u[1].h
    o := OcrRegionScaled(x0 - pw, y0 - ph, (x1 - x0) + pw * 2, (y1 - y0) + ph * 2, 2)
    ; Count USE/Select words, not lines: in a strip this small the
    ; reader may join two buttons on one baseline into "USE USE".
    k := 0
    for i, ln in o.lines {
        t := RegExReplace(LowerStr(ln.text), "[^a-z ]", "")
        Loop, Parse, t, %A_Space%
        {
            if (ScrambleIsButtonWord(A_LoopField))
                k += 1
        }
    }
    return (k >= 2)
}

; Press the chosen card's shot key (GSPro's own 1-4 shortcut)
; and log the pick with every read that led to it.
ScrambleSendPick(pick, when) {
    global ScrambleCoolDown, ScrambleArmedTick, ScrambleTries, ScrambleLastHwnd, ScrambleLastRead
    h := ScrambleLastHwnd
    if (h && !WinActive("ahk_id " . h)) {
        WinActivate, ahk_id %h%
        Sleep, 150
    }
    Send, %pick%
    ScrambleCoolDown := true
    ScrambleArmedTick := 0
    ScrambleTries := 0
    SetTimer, ScrambleZero, Off
    lr := ScrambleLastRead
    note := "OK - PICKED " . pick . " " . when . " (" . ScrambleVoteSummary() . ")"
    if (IsObject(lr)) {
        if (lr.note != "OK")
            note .= "   last read: " . lr.note
        ScrambleLogDecision(lr.n, lr.cards, lr.minShot, pick, note)
    }
    TrayTip, BA Remapper, Auto-picked scramble shot %pick%, 3, 1
}

; Visual feedback only: the decision, votes, countdown deadline and
; shot-key delivery are unchanged. Coordinates are physical desktop
; pixels from the same GSPro client/USE read, never monitor 1.
ScrambleRememberPreview(scan, uses) {
    global ScramblePreviewRead, ScrambleLastRead, ScrambleLastLines
    ScrambleLastLines := scan.lines   ; v5.3.0: where the names are (box picks)
    ScrambleBoxKeepBest(ScrambleRowButtons(scan.lines), scan.lines)
    ScramblePreviewRead := ""
    lr := ScrambleLastRead
    if (!scan.HasKey("win") || !scan.win.found || !IsObject(lr) || lr.winner <= 0)
        return
    ScramblePreviewRead := {win: scan.win, uses: uses, cards: lr.cards, n: lr.n, at: A_TickCount}
}

; Frame the chosen card, sized from its USE text (height h) and the
; spacing of the cards.  Measured on Bruce's real GSPro screens: the
; card runs from 10.1h above the top of the USE text to 3.2h below
; it, and 0.48 x the card spacing either side of its center; the
; frame sits just outside that (10.4h / 3.5h / 0.49).  Neighbor
; centers bound the width so a frame cannot spill onto another card.
; This rectangle never drives a click.
ScramblePreviewRect(uses, pick, win) {
    n := uses.MaxIndex()
    if (n < 2 || n > 4 || pick < 1 || pick > n || !win.found)
        return ""
    gap := win.w
    for i, u in uses {
        if (u.w <= 0 || u.h <= 0 || u.x < win.x || u.y < win.y
            || u.x + u.w > win.x + win.w || u.y + u.h > win.y + win.h)
            return ""
        if (Abs(u.y - uses[1].y) > uses[1].h * 2)
            return ""
        if (i > 1) {
            d := (u.x + u.w / 2) - (uses[i-1].x + uses[i-1].w / 2)
            if (d <= Max(u.w, uses[i-1].w) * 2)
                return ""
            gap := Min(gap, d)
        }
    }
    u := uses[pick]
    cx := u.x + u.w / 2
    half := Min(gap * 0.49, u.h * 6.2)
    x := Max(win.x + 2, Floor(cx - half))
    y := Max(win.y + 2, Floor(u.y - u.h * 10.4))
    right := Min(win.x + win.w - 2, Ceil(cx + half))
    bottom := Min(win.y + win.h - 2, Ceil(u.y + u.h * 3.5))
    return {x: x, y: y, w: right - x, h: bottom - y}
}

ScramblePreviewModel(win) {
    global ScramblePreviewRead, ScrambleReadsN
    r := ScramblePreviewRead
    if (!IsObject(r) || A_TickCount - r.at > 4500)
        return ""
    ; Moving/resizing the game invalidates the old rectangles. Wait
    ; for its next normal read rather than projecting stale positions.
    if (win.hwnd != r.win.hwnd || win.x != r.win.x || win.y != r.win.y
        || win.w != r.win.w || win.h != r.win.h)
        return ""
    most := 0
    for n, count in ScrambleReadsN
        most := Max(most, n)
    pick := ScrambleVoteLeader()
    if (r.n != most || pick <= 0 || pick > r.n)
        return ""
    rect := ScramblePreviewRect(r.uses, pick, win)
    card := r.cards[pick]
    if (!IsObject(rect) || !IsObject(card) || card.dist < 0)
        return ""
    reason := "Shortest distance"
    for i, other in r.cards {
        if (other.shot > card.shot) {
            reason := "Fewest strokes"
            break
        }
        if (card.green && !other.green && other.shot = card.shot)
            reason := "Green preferred"
    }
    boxCards := ScrambleBoxCardsNow()
    if (IsObject(boxCards) && ScrambleBoxPickNow(boxCards) = pick)
        reason := "Picked on the box"   ; v5.3.0
    ; Format parsed units, not raw OCR (291 71' must never appear
    ; as 29,171 feet). Explicit feet marks off-green stay feet too.
    markedFeet := InStr(ScrambleNormQuotes(card.distRaw), "'")
        || InStr(ScrambleNormQuotes(card.distRaw), Chr(34))
    if (card.green || markedFeet)
        distance := (card.dist // 12) . Chr(0x2032) . " " . Mod(card.dist, 12) . Chr(0x2033)
    else
        distance := (Mod(card.dist, 36) = 0 ? card.dist // 36 : Round(card.dist / 36, 1)) . " yd"
    lie := card.lie
    StringUpper, lie, lie
    return {pick: pick, rect: rect, detail: distance . "  |  " . lie . "  |  Shot " . card.shot, reason: reason}
}

ScrambleHidePreview() {
    global CdVisible, ScrambleFrameVisible
    Gui, Countdown:Hide
    Loop, 4
        Gui, ScrambleEdge%A_Index%:Hide
    CdVisible := false
    ScrambleFrameVisible := false
}

; Both layered + transparent and NOACTIVATE: clicks/keys keep
; reaching GSPro, including the USE button under the open frame.
; Not owned by the GSPro window: a window owned by another program
; ties the two programs' input together (Windows attaches their input
; queues), so a busy game could stall the remapper.  Always-on-top is
; enough to sit over GSPro, as the 5.0.x countdown did; the draw code
; hides everything whenever GSPro is not the active window.
ScramblePreviewWindow(name, color) {
    Gui, %name%:New, +AlwaysOnTop -Caption +ToolWindow -DPIScale +E0x08080020 +Hwndh
    Gui, %name%:Color, %color%
    DllCall("SetLayeredWindowAttributes", "Ptr", h, "UInt", 0, "UChar", 255, "UInt", 2)
    DllCall("SetWindowDisplayAffinity", "Ptr", h, "UInt", 0x11)
    affinity := 0
    DllCall("GetWindowDisplayAffinity", "Ptr", h, "UInt*", affinity)
    return {hwnd: h, excluded: affinity = 0x11}
}

ScrambleDrawPreview() {
    global ScrambleCountdown, ScrambleAutoPick, ScrambleArmedTick, ScrambleCoolDown
    global GSProWinNeedle, GSProWinExclude, OcrBusy, ScrambleMissTicks
    global CdVisible, CdHwndVar, ScrambleFrameVisible, ScramblePreviewWindows, ScramblePreviewOwner
    global ScramblePreviewExcluded, ScrambleDelaySec, CdText, CdDetails, CdReason
    elapsed := A_TickCount - ScrambleArmedTick
    if (!ScrambleCountdown || !ScrambleAutoPick || !ScrambleArmedTick || ScrambleCoolDown
        || ScrambleMissTicks || elapsed > ScrambleDelaySec * 1000 + 8000) {
        ScrambleHidePreview()
        return
    }
    win := ClientRectByTitle(GSProWinNeedle, GSProWinExclude)
    if (!win.found || !WinActive("ahk_id " . win.hwnd)) {
        ScrambleHidePreview()
        return
    }
    ; Older Windows may return WDA_MONITOR instead of true capture
    ; exclusion. In that case OcrLockTake hides us before every scan.
    if (OcrBusy && !ScramblePreviewExcluded) {
        ScrambleHidePreview()
        return
    }
    if (ScramblePreviewOwner != win.hwnd) {
        ScrambleHidePreview()
        Gui, Countdown:Destroy
        Loop, 4
            Gui, ScrambleEdge%A_Index%:Destroy
        ScramblePreviewWindows := []
        ScramblePreviewExcluded := true
        Loop, 5 {
            name := A_Index = 1 ? "Countdown" : "ScrambleEdge" . (A_Index - 1)
            overlay := ScramblePreviewWindow(name, A_Index = 1 ? "111C25" : "41F0A0")
            ScramblePreviewWindows.Push(overlay.hwnd)
            ScramblePreviewExcluded := ScramblePreviewExcluded && overlay.excluded
        }
        CdHwndVar := ScramblePreviewWindows[1]
        ScramblePreviewOwner := win.hwnd
        Gui, Countdown:Margin, 0, 0
        Gui, Countdown:Add, Text, x16 y10 h30 vCdText c41F0A0 BackgroundTrans,
        Gui, Countdown:Add, Text, x16 y42 h24 vCdDetails cFFFFFF BackgroundTrans,
        Gui, Countdown:Add, Text, x16 y70 h24 vCdReason cD3DDE3 BackgroundTrans,
    }
    model := ScramblePreviewModel(win)
    remain := Max(0, ScrambleDelaySec - elapsed // 1000)
    title := IsObject(model) ? "AUTO-PICK: CARD " . model.pick : "AUTO-PICK: READING CARDS"
    title .= remain > 0 ? "  |  " . remain . "s" : "  |  Checking..."
    detail := IsObject(model) ? model.detail : "Waiting for a readable decision"
    reason := IsObject(model) ? model.reason . "  -  Pick another card any time" : "You can still choose a card yourself"
    panelW := Min(win.w - 24, Max(480, Round(win.w * 0.46)))
    ; Font size follows game resolution in physical pixels, independent
    ; of the settings GUI's Windows DPI scaling.
    fontPt := Max(12, Min(24, Round(win.h / 38))) * 96 / A_ScreenDPI
    Gui, Countdown:Font, s%fontPt% c41F0A0 Bold, Segoe UI
    GuiControl, Countdown:Font, CdText
    smallPt := fontPt * 0.74
    Gui, Countdown:Font, s%smallPt% cFFFFFF Norm, Segoe UI
    GuiControl, Countdown:Font, CdDetails
    Gui, Countdown:Font, s%smallPt% cD3DDE3 Norm, Segoe UI
    GuiControl, Countdown:Font, CdReason
    scale := Max(1, win.h / 720)
    panelH := Round(104 * scale)
    textW := panelW - 32
    for i, control in ["CdText", "CdDetails", "CdReason"] {
        ty := Round((i = 1 ? 10 : (i = 2 ? 42 : 70)) * scale)
        th := Round(30 * scale)
        GuiControl, Countdown:Move, %control%, x16 y%ty% w%textW% h%th%
    }
    GuiControl, Countdown:, CdText, %title%
    GuiControl, Countdown:, CdDetails, %detail%
    GuiControl, Countdown:, CdReason, %reason%
    px := win.x + (win.w - panelW) // 2
    py := win.y + win.h - panelH - Round(20 * scale)
    if (IsObject(model)) {
        r := model.rect
        ; Prefer beneath all card text/buttons. If space is tight,
        ; put the panel above the frame, clamped inside the game.
        py := r.y + r.h + Round(12 * scale)
        if (py + panelH > win.y + win.h - 8)
            py := Max(win.y + 8, r.y - panelH - Round(12 * scale))
        stroke := Max(3, Round(win.h / 240))
        edges := [[r.x, r.y, r.w, stroke], [r.x, r.y + r.h - stroke, r.w, stroke]
            , [r.x, r.y + stroke, stroke, r.h - stroke * 2], [r.x + r.w - stroke, r.y + stroke, stroke, r.h - stroke * 2]]
        for i, e in edges {
            ex := e[1], ey := e[2], ew := e[3], eh := e[4]
            Gui, ScrambleEdge%i%:Show, x%ex% y%ey% w%ew% h%eh% NoActivate
        }
        ScrambleFrameVisible := true
    } else {
        Loop, 4
            Gui, ScrambleEdge%A_Index%:Hide
        ScrambleFrameVisible := false
    }
    Gui, Countdown:Show, x%px% y%py% w%panelW% h%panelH% NoActivate
    CdVisible := true
}

; One OCR line -> distance in inches, or -1.
;   No letters: plain yards ("189"), or feet + inches when the
;   card is on the green or the text carries ' / " marks - the '
;   mark often reads as "1" ("291 7"" is 29' 7", see FeetInches).
;   Letters: refused off the green - a mangled "143" read as "!4E"
;   must never strip down to "4".  On the GREEN the text is always
;   feet + inches, so a letter can only be a misread mark ("9l 7u"
;   is 9' 7") or a zero read as the letter O ("28' O"" is 28' 0").
ScrambleParseDistance(text, isGreen) {
    t := ScrambleStripMarks(ScrambleNormQuotes(text))
    if (t = "")
        return -1
    if (!RegExMatch(t, "i)[a-z]")) {
        clean := Trim(RegExReplace(RegExReplace(t, "[^0-9 ]", " "), " +", " "))
        if (clean = "" || !RegExMatch(clean, "^\d+( \d+){0,2}$"))
            return -1
        feetMarks := "['" . Chr(34) . Chr(145) . Chr(146) . Chr(147) . Chr(148) . "``]"
        if (isGreen || RegExMatch(t, feetMarks) || InStr(clean, " "))
            return FeetInches(t)
        return clean * 36
    }
    if (!isGreen)
        return -1
    if (RegExMatch(t, "^\D{0,2}(\d{1,3})\D{1,3}(\d{1,2})\D{0,3}$", fm) && fm2 <= 11)
        return ScrambleFtIn(fm1, fm2)
    t2 := RegExReplace(t, "[oO]", "0")
    if (!RegExMatch(t2, "i)[a-z]"))
        return FeetInches(t2)
    if (RegExMatch(t2, "^\D{0,2}(\d{1,3})\D{1,3}(\d{1,2})\D{0,3}$", fm) && fm2 <= 11)
        return ScrambleFtIn(fm1, fm2)
    return -1
}

; Close-up re-read of one card's distance area (between the name
; and the lie row): first enlarged 2x, then enlarged 3x with only
; the bright white text kept (two brightness cut-offs).  Returns
; {dist, raw}; dist -1 if nothing usable.  When nothing reads, the
; area is saved as scramble_card<N>.bmp so a miss can be seen.
ScrambleRereadDistance(cardN, cx, useW, useH, rowTop, isGreen) {
    global ConfigDir
    out := {dist: -1, raw: ""}
    x1 := Round(cx - useW * 2.4)
    y1 := Round(rowTop - useH * 4.6)
    w := Round(useW * 4.8)
    h := Round(useH * 4.45)
    if (w < 20 || h < 20)
        return out
    passes := [[2, 0, ""], [3, 170, ""], [3, 215, ""], [3, 170, "DIST"]]
    for p, ps in passes {
        if (ps[2] = 0)
            o := OcrRegionScaled(x1, y1, w, h, ps[1])
        else
            o := OcrRegionEnhanced(x1, y1, w, h, ps[1], ps[2], (p = passes.MaxIndex()) ? ConfigDir . "\scramble_card" . cardN . ".bmp" : "", ps[3], true)
        bestH := 0
        for i, ln in o.lines {
            t := ln.text
            if (ps[3] != "") {
                ; our own marker: keep only what follows it
                if (!RegExMatch(t, "\d"))
                    continue
                t := RegExReplace(t, "^[^\d]*", "")
            } else if (Abs((ln.x + ln.w / 2) - cx) > useW * 0.9) {
                continue
            }
            if (ln.h < useH * 0.9 || ln.h <= bestH)
                continue
            dv := ScrambleParseDistance(t, isGreen)
            if (dv >= 0) {
                bestH := ln.h
                out.dist := dv
                out.raw := ScrambleStripMarks(t)
            }
        }
        if (out.dist >= 0)
            return out
    }
    return out
}

; Typographic feet/inch marks -> plain ' and ".  Windows' reader
; can return a curly or prime mark (right single/double quote,
; prime, double prime) for the marks on a green distance.  The
; 32-bit ANSI build received those as cp1252 bytes 145-148, which
; the parser handled; the 64-bit Unicode build (v5.1.0 on) gets
; the real Unicode characters, so "141 7" with a curly inch mark
; (14' 7" with the ' misread as 1) was taken as 141 ft.  Every
; quote-like mark is mapped first, in either build.
ScrambleNormQuotes(t) {
    static sq := "", dq := ""
    if (!IsObject(sq)) {
        if (A_IsUnicode) {
            sq := [0x2018, 0x2019, 0x201A, 0x201B, 0x2032, 0x2035, 0x00B4, 0x02B9, 0x02BC]
            dq := [0x201C, 0x201D, 0x201E, 0x201F, 0x2033, 0x2036, 0x02BA]
        } else {
            sq := [145, 146, 130, 180]
            dq := [147, 148, 132]
        }
    }
    for i, c in sq
        t := StrReplace(t, Chr(c), "'")
    for i, c in dq
        t := StrReplace(t, Chr(c), Chr(34))
    return t
}

; Drop stand-alone marks that are not part of a number: a grid
; line on the putting green crossing a card reads as "l", "I",
; "|", "!" or a dot.
ScrambleStripMarks(t) {
    t := " " . t . " "
    t := RegExReplace(t, "(?<=\s)[lIi|!.:;,]+(?=\s)", " ")
    return Trim(RegExReplace(t, "\s+", " "))
}

; Shot number from a whole-word ordinal ("2ND", "3RD", "4TH").
; Whole word only: a badge digit merged into a name ("2 THOMAS",
; "1 STEVE") must not read as an ordinal.  Returns 0 if none.
ScrambleOrdinal(t) {
    if (RegExMatch(t, "i)(?:^|[^a-z0-9])([1-9])\s?(st|nd|rd|th)(?![a-z])", m))
        return m1 + 0
    return 0
}

; Green distance (feet + inches, e.g. 14' 7") to inches.  The
; OCR engine often reads the ' mark as a "1" (field log 4 Oct:
; 14' 7" -> "141 7"" and 33' 10" -> "33110""), which v5.0.5 took
; as 141 ft and 33110 ft.  With an inch mark present, a trailing
; 1 on the feet is that misread mark; inches are 0-11, so in a
; run with no space the last digit (or a final 10/11) is inches.
; Returns -1 if nothing usable.
FeetInches(raw) {
    q := Chr(34)
    t := ScrambleNormQuotes(raw)
    t := StrReplace(t, Chr(147), q)
    t := StrReplace(t, Chr(148), q)
    t := StrReplace(t, "''", q)
    t := StrReplace(t, Chr(145), "'")
    t := StrReplace(t, Chr(146), "'")
    t := StrReplace(t, "``", "'")
    ; A trailing tick after TWO numbers can be the inch mark read
    ; as one tick (Windows: 29' 7" -> "291 71'"). After just ONE
    ; number it is a real feet mark: 100' must remain 100 feet,
    ; even when OCR has dropped the trailing zero-inch field.
    if (!InStr(t, q) && RegExMatch(t, "^\s*\d+\s+\d+\s*'\s*$"))
        t := RegExReplace(t, "\s*'\s*$", q)
    ; An explicit feet mark: split on it.
    ap := InStr(t, "'")
    if (ap) {
        ft := RegExReplace(SubStr(t, 1, ap - 1), "[^0-9]", "")
        inch := RegExReplace(SubStr(t, ap + 1), "[^0-9]", "")
        if (ft = "")
            return -1
        return ScrambleFtIn(ft, inch)
    }
    hasQ := InStr(t, q)
    d := Trim(RegExReplace(RegExReplace(t, "[^0-9 ]", " "), " +", " "))
    if (d = "")
        return -1
    if (InStr(d, " ")) {
        parts := StrSplit(d, " ")
        a := parts[1]
        inch := parts[parts.MaxIndex()]
        if (hasQ && StrLen(a) >= 2 && SubStr(a, 0) = "1")
            a := SubStr(a, 1, StrLen(a) - 1)
        return ScrambleFtIn(a, inch)
    }
    if (!hasQ || StrLen(d) < 3)
        return ScrambleFtIn(d, 0)
    last2 := SubStr(d, -1)
    if (last2 = "10" || last2 = "11") {
        inch := last2 + 0
        a := SubStr(d, 1, StrLen(d) - 2)
    } else {
        inch := SubStr(d, 0) + 0
        a := SubStr(d, 1, StrLen(d) - 1)
    }
    if (StrLen(a) >= 2 && SubStr(a, 0) = "1")
        a := SubStr(a, 1, StrLen(a) - 1)
    if (a = "")
        return -1
    return ScrambleFtIn(a, inch)
}

; Feet + inches -> inches, or -1 when the read cannot be a green
; distance.  Inches run 0-11: a trailing 1 above that is a misread
; stroke of the inch mark (29' 71" is 29' 7"). The existing 199 ft
; validation limit is a conservative OCR guard, not a conversion
; rule. Larger reads stand down for a fresh/close-up read instead
; of silently winning or losing a pick.
ScrambleFtIn(ft, inch) {
    if (inch = "")
        inch := 0
    if (inch + 0 > 11 && StrLen(inch) >= 2 && SubStr(inch, 0) = "1")
        inch := SubStr(inch, 1, StrLen(inch) - 1)
    ft += 0
    inch += 0
    if (inch > 11 || ft > 199)
        return -1
    return ft * 12 + inch
}

; Shot number from the joined lie row.  The clean ordinal first;
; then a digit with a misread suffix ("4IH"); then a suffix whose
; digit misread ("ZND" -> 2, "IST" -> 1, "3RO" keeps its 3).
ScrambleShotNumber(rowText) {
    s := ScrambleOrdinal(rowText)
    if (s > 0)
        return s
    if (RegExMatch(rowText, "i)(?:^|[^a-z0-9])([1-9])[a-z]{1,2}(?![a-z])", m))
        return m1 + 0
    if (RegExMatch(rowText, "i)(?:^|[^a-z0-9])[a-z0-9](nd|rd|st)(?![a-z])", m)) {
        sfx := LowerStr(m1)
        if (sfx = "nd")
            return 2
        if (sfx = "rd")
            return 3
        if (sfx = "st")
            return 1
    }
    return 0
}

; The lie, read from the joined row.  Only GREEN changes the
; decision, so the rules are built around it:
;   1. a word that reads as GREEN (one misread letter allowed)
;      -> "green"
;   2. a known lie word (one misread letter allowed on long ones)
;   3. a word that could be a BADLY misread GREEN (two letters
;      off) -> "" : stand down rather than score it as rough
;   4. any other real word is accepted as an ordinary lie.
; v5.0.5 stopped at step 2, so a lie GSPro has that was not on
; the list - CONCRETE, in the field log, read perfectly - counted
; as unreadable and the pick stood down.  GSPro adds surfaces
; with course designers' choices; the list can never be complete,
; and it does not need to be: only "is it green" matters.
ScrambleLieWord(rowText, allowUnknown := true) {
    static words := ["fairway", "rough", "deep", "fringe", "collar", "apron", "tee"
        , "sand", "bunker", "waste", "native", "pine", "straw", "recovery", "fescue"
        , "path", "cart", "cartpath", "dirt", "mulch", "hardpan", "gravel", "rock", "rocks"
        , "wood", "woods", "leaves", "grass", "heather", "gorse", "tree", "trees", "hazard"
        , "water", "drop", "desert", "mud", "first", "cut", "area", "concrete", "asphalt"
        , "bridge", "stone", "brick", "pavement", "deck", "boardwalk", "chips", "bark"]
    t := LowerStr(rowText)
    ; A digit misread INSIDE a word splits it ("R0UGH" would read
    ; as "r" + "ugh"): map the usual look-alikes back to letters,
    ; and drop any other digit that sits between two letters.
    t := RegExReplace(t, "(?<=[a-z])0(?=[a-z])", "o")
    t := RegExReplace(t, "(?<=[a-z])1(?=[a-z])", "i")
    t := RegExReplace(t, "(?<=[a-z])5(?=[a-z])", "s")
    t := RegExReplace(t, "(?<=[a-z])[0-9](?=[a-z])", "")
    t := RegExReplace(t, "[^a-z]+", " ")
    ; Word tokens, minus what is left of the shot ordinal after the
    ; digit is stripped ("2ND" -> "nd", a misread "ZND" -> "znd").
    toks := []
    Loop, Parse, t, %A_Space%
    {
        tok := A_LoopField
        if (StrLen(tok) < 3)
            continue
        if (RegExMatch(tok, "^[a-z](st|nd|rd|th)$"))
            continue
        toks.Push(tok)
    }
    ; 1. GREEN
    for i, tok in toks {
        if (tok = "green")
            return "green"
        if (Abs(StrLen(tok) - 5) <= 1 && LevDist(tok, "green") <= 1)
            return "green"
    }
    ; 2. a known lie word
    for i, tok in toks {
        for k, w in words {
            if (tok = w)
                return w
            if (StrLen(w) >= 5 && Abs(StrLen(tok) - StrLen(w)) <= 1 && LevDist(tok, w) <= 1)
                return w
        }
    }
    ; 3. possibly a mangled GREEN: never guess
    for i, tok in toks {
        if (Abs(StrLen(tok) - 5) <= 2 && LevDist(tok, "green") <= 2)
            return "?green"
    }
    ; 4. any other real word (has a vowel - "XQZT" is noise), but
    ;    only on a row the shot ordinal proved is the lie row: a
    ;    guessed row could be a player's name.
    if (!allowUnknown)
        return ""
    for i, tok in toks {
        if (RegExMatch(tok, "[aeiouy]"))
            return tok
    }
    return ""
}

; ---- diagnostics must never break the feature ----
; Every writer below is self-contained: any failure inside is
; swallowed, so a logging problem can never abort a pick, a
; click, or a scan.  (v5.0.2 shipped the scramble logger
; UNPROTECTED inside the decision path: when it threw,
; ScrambleDecide never returned and the keystroke was never
; sent - the countdown finished and nothing happened.)

; Written on EVERY pick attempt, success or stand-down, so any
; wrong or missing pick arrives with its own explanation:
; Documents\BA Custom Products\Remapper\scramble_last_decision.txt
; and appended to scramble_log.txt (the last ~100 attempts), so
; an earlier failure is not lost when a later pick succeeds.
ScrambleLogDecision(n, cards, minShot, winner, note) {
    global ConfigDir, AppVersion
    try {
        b := "BARemapper scramble decision  (v" . AppVersion . ")`n"
        b .= "Time: " . A_YYYY . "-" . A_MM . "-" . A_DD . " " . A_Hour . ":" . A_Min . ":" . A_Sec . "`n"
        b .= "Cards: " . n . "   MinShot: " . minShot . "   Winner: " . winner . "   " . note . "`n"
        Loop, %n% {
            cd := cards[A_Index]
            b .= "  card " . A_Index . ": lie=" . cd.lie . "  green=" . (cd.green ? 1 : 0)
            b .= "  shot=" . cd.shot . "  dist_inches=" . cd.dist
            b .= "   read: row=|" . cd.row . "|  distance=|" . cd.distRaw . "|`n"
        }
        f := ConfigDir . "\scramble_last_decision.txt"
        SafeFileDelete(f)
        FileAppend, %b%, %f%
        lf := ConfigDir . "\scramble_log.txt"
        if (SafeFileSize(lf) > 60000)
            SafeFileDelete(lf)
        lb := b . "`n"
        FileAppend, %lb%, %lf%
    } catch logErr {
    }
}

; ============================================================
;  TOGGLE
; ============================================================
; Mapping ON without ever turning it off (startup, reopen signals).
TurnMappingOn() {
    global RemapActive
    if (!RemapActive)
        ToggleRemap()
}

; How this launch should behave:
;   "startup" - Windows Startup shortcut (/startup)
;   "show"    - /show (installer's Launch box)
;   "hand"    - no argument, opened from explorer.exe by a person
;   "program" - no argument, opened by any other program
LaunchMode(args, parentName) {
    for i, a in args {
        if (a = "/startup")
            return "startup"
    }
    for i, a in args {
        if (a = "/show")
            return "show"
    }
    return (parentName = "explorer.exe") ? "hand" : "program"
}

; File name of the process that started this one ("" if unknown).
; PROCESSENTRY32W: parent PID at 32 and exe name at 44 on 64-bit,
; 24 and 36 on 32-bit (th32DefaultHeapID is pointer-sized).
LaunchParentName() {
    snap := DllCall("CreateToolhelp32Snapshot", "UInt", 0x2, "UInt", 0, "Ptr")
    if (snap = -1 || snap = 0)
        return ""
    size := (A_PtrSize = 8) ? 568 : 556
    offParent := (A_PtrSize = 8) ? 32 : 24
    offName := (A_PtrSize = 8) ? 44 : 36
    VarSetCapacity(pe, size, 0)
    NumPut(size, pe, 0, "UInt")
    names := {}, parents := {}
    ok := DllCall("Process32FirstW", "Ptr", snap, "Ptr", &pe)
    while (ok) {
        id := NumGet(pe, 8, "UInt")
        parents[id] := NumGet(pe, offParent, "UInt")
        names[id] := StrGet(&pe + offName, 260, "UTF-16")
        ok := DllCall("Process32NextW", "Ptr", snap, "Ptr", &pe)
    }
    DllCall("CloseHandle", "Ptr", snap)
    me := DllCall("GetCurrentProcessId", "UInt")
    if (!parents.HasKey(me))
        return ""
    ppid := parents[me]
    return names.HasKey(ppid) ? names[ppid] : ""
}

ToggleRemap() {
    global RemapActive, FnIsDown, FnUsedAsModifier, FnLastDownTime, ActiveProfile, AppVersion
    RemapActive := !RemapActive
    MulliganHotkeySync()
    if (!RemapActive) {
        FnIsDown := false
        FnUsedAsModifier := false
        FnLastDownTime := 0
        CheatHide()
    }
    UpdateMainStatus()
}

UpdateMainStatus() {
    global RemapActive, ScrambleAutoPick, ScrambleDelaySec, ActiveProfile, AppVersion
    Gui, Main:Default
    if (RemapActive) {
        GuiControl,, StatusText, Button Mapping: ON
        Gui, Main:Font, s20 c00FF00 Bold
        GuiControl, Font, StatusText
        GuiControl,, ToggleBtn, Turn Mapping OFF
    } else {
        GuiControl,, StatusText, Button Mapping: OFF
        Gui, Main:Font, s20 cFF4444 Bold
        GuiControl, Font, StatusText
        GuiControl,, ToggleBtn, Turn Mapping ON
    }
    scrambleStatus := ScrambleAutoPick ? "ON - " . ScrambleDelaySec . " second delay" : "OFF"
    GuiControl, Main:, ScrambleStatusText, % "Scramble Auto-Pick: " . scrambleStatus . " (independent of mapping)"
    GuiControl, Main:Enable%ScrambleAutoPick%, ScrambleDelayChoice
    GuiControl, Main:Enable%ScrambleAutoPick%, ScrambleCdCheck
    mappingStatus := RemapActive ? "ON" : "OFF"
    Menu, Tray, Tip, BA Remapper v%AppVersion% - Mapping %mappingStatus% (%ActiveProfile%) - Auto-Pick %scrambleStatus%
}

; ============================================================
;  INIT  -  call order matters
; ============================================================
LoadSettings()
RefreshAutoStartPath()
ScanProfileList()
SeedPresetProfiles()
if (MigrateBlankDefault())
    SaveSettings()
LoadProfile(ActiveProfile)

; ============================================================
;  TRAY MENU
; ============================================================
Menu, Tray, NoStandard
Menu, Tray, Add, Show Window,      ShowMainFromTray
Menu, Tray, Add, Open Builder,     ShowBuilder
Menu, Tray, Add, Toggle Mapping,   ToggleFromTray
Menu, Tray, Add,
Menu, Tray, Add, Open Settings Folder, OpenSettingsFolder
Menu, Tray, Add, OCR Test (dump screen text), TrayOcrDump
Menu, Tray, Add, Key Test (last keys received), KeyTestShow
Menu, Tray, Add,
Menu, Tray, Add, Exit,             ExitLabel
Menu, Tray, Tip, BA Custom Control Box Remapper v%AppVersion%
Menu, Tray, Default, Show Window

; ============================================================
;  MAIN WINDOW
;
 ;  Mapping and Auto-Pick are independent; show both explicitly.
; ============================================================
Gui, Main:New, +HwndMainHwnd +Resize +MinSize360x280 +0x300000, %MainWinTitle%
Gui, Main:Color, 1a1a2e
Gui, Main:Font, s18 cWhite Bold, Segoe UI
Gui, Main:Add, Text, x20 y12 w520 Center, BA Custom Products
Gui, Main:Font, s10 cSilver Normal, Segoe UI
Gui, Main:Add, Text, x20 y42 w520 Center, Golf Simulator Control Box Remapper v%AppVersion%
Gui, Main:Add, Text, x25 y65 w510 0x10

Gui, Main:Font, s20 cFF4444 Bold, Segoe UI
Gui, Main:Add, Text, x20 y76 w520 h34 Center vStatusText, Button Mapping: OFF
Gui, Main:Font, s10 cCCCCCC Normal, Segoe UI
Gui, Main:Add, Text, x20 y112 w520 h24 Center vScrambleStatusText,
Gui, Main:Font, s12 c000000 Bold, Segoe UI
Gui, Main:Add, Button, x135 y142 w290 h38 gToggleFromMain vToggleBtn, Turn Mapping ON
Gui, Main:Add, Text, x25 y194 w510 0x10

Gui, Main:Font, s10 cFFFF00 Bold, Segoe UI
Gui, Main:Add, Text, x25 y208 w130, Current Profile:
Gui, Main:Font, s10 c000000 Normal, Segoe UI
profDDL := BuildProfileDropdownString()
Gui, Main:Add, DropDownList, x160 y204 w375 vProfileChoice gOnProfileChange, %profDDL%
SelectProfileInDropdown()
Gui, Main:Font, s9 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x160 y238 w80 h27 gOnNewProfile, New Blank
Gui, Main:Add, Button, x247 y238 w140 h27 gOnCopyProfile, Customize a Copy
Gui, Main:Add, Button, x394 y238 w65 h27 gOnRenameProfile vRenameProfileBtn, Rename
Gui, Main:Add, Button, x466 y238 w69 h27 gOnDeleteProfile vDeleteProfileBtn, Delete
Gui, Main:Font, s9 cCCCCCC Normal, Segoe UI
Gui, Main:Add, Text, x25 y277 w510 h32 vProfileNote,
Gui, Main:Add, Text, x25 y316 w175, Windows Startup Profile:
Gui, Main:Font, s10 cFFFF00 Bold, Segoe UI
Gui, Main:Add, Text, x205 y314 w330 h24 vBootProfileLabel, %StartupProfile%
Gui, Main:Font, s9 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x205 y342 w330 h26 gOnSetBootProfile, Use Current Profile at Windows Startup
Gui, Main:Font, s9 cAAAAAA Normal, Segoe UI
Gui, Main:Add, Text, x25 y378 w510 h30, Windows startup and programs that open it (like BayLauncher) load this profile. Mapping turns ON every time it opens.
Gui, Main:Add, Text, x25 y416 w510 0x10

Gui, Main:Font, s12 c000000 Bold, Segoe UI
Gui, Main:Add, Button, x25 y429 w320 h38 gShowBuilder, Open Button Builder
Gui, Main:Font, s10 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x355 y429 w180 h38 gShowQuickStart, Quick Start
Gui, Main:Font, s10 cCCCCCC Normal, Segoe UI
autoStartChecked := IsAutoStart()
swapChecked := SwapIK ? 1 : 0
Gui, Main:Add, Checkbox, x25 y484 w220 vAutoStartCheck gOnAutoStartToggle Checked%autoStartChecked%, Start with Windows
Gui, Main:Add, Checkbox, x265 y484 w270 vSwapIKCheck gOnSwapIKToggle Checked%swapChecked%, Swap Club Up/Down (I/K)
scramChecked := ScrambleAutoPick ? 1 : 0
Gui, Main:Add, Checkbox, x25 y516 w320 vScramblePickCheck gOnScrambleToggle Checked%scramChecked%, Auto-Pick Scramble Shot (all profiles)
Gui, Main:Font, s9 cCCCCCC Normal, Segoe UI
Gui, Main:Add, Text, x353 y518 w60, Delay:
Gui, Main:Font, s9 c000000 Normal, Segoe UI
Gui, Main:Add, DropDownList, x415 y512 w120 vScrambleDelayChoice gOnScrambleDelayChange, 5 seconds|10 seconds|15 seconds|20 seconds
GuiControl, Main:ChooseString, ScrambleDelayChoice, %ScrambleDelaySec% seconds
Gui, Main:Font, s10 cCCCCCC Normal, Segoe UI
cdChecked := ScrambleCountdown ? 1 : 0
Gui, Main:Add, Checkbox, x25 y548 w300 vScrambleCdCheck gOnScrambleCdToggle Checked%cdChecked%, Show chosen card highlight and countdown
cheatChecked := ShowFnCheat ? 1 : 0
Gui, Main:Add, Checkbox, x25 y580 w320 vFnCheatCheck gOnFnCheatToggle Checked%cheatChecked%, Show FN cheat sheet (hold FN in GSPro)
Gui, Main:Font, s9 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x355 y575 w180 h28 gOnCheatAdjust, Size and Place...
Gui, Main:Font, s10 cCCCCCC Normal, Segoe UI
; v5.3.0: the screen watch (relief list and scramble cards)
autoSheetChecked := ReliefAutoSheet ? 1 : 0
Gui, Main:Add, Checkbox, x25 y612 w510 vReliefSheetCheck gOnReliefSheetToggle Checked%autoSheetChecked%, Show it by itself on the relief list, scramble cards and SCOUT
noFnChecked := ReliefNoFn ? 1 : 0
Gui, Main:Add, Checkbox, x25 y644 w320 vReliefNoFnCheck gOnReliefNoFnToggle Checked%noFnChecked%, There the buttons work without FN
Gui, Main:Font, s9 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x355 y639 w180 h28 gShowScreenGuide, Screen Guide...
Gui, Main:Font, s10 cCCCCCC Normal, Segoe UI
Gui, Main:Add, Text, x25 y676 w510 0x10
Gui, Main:Font, s9 c999999 Normal, Segoe UI
Gui, Main:Add, Text, x25 y688 w510, Files are saved at:
Gui, Main:Font, s9 cWhite Normal, Consolas
Gui, Main:Add, Text, x25 y707 w510 h34, %ConfigDir%
Gui, Main:Font, s9 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x25 y750 w150 h29 gOnOpenFolder, Open Folder
Gui, Main:Add, Button, x185 y750 w150 h29 gTrayOcrDump, OCR Test
Gui, Main:Add, Button, x345 y750 w190 h29 gShowHelp, Help / Guide
Gui, Main:Font, s9 cAAAAAA Normal, Segoe UI
Gui, Main:Add, Text, x25 y788 w345 h30, OCR Test saves what Windows reads on the GSPro screen (for support).
Gui, Main:Font, s9 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x385 y786 w150 h27 gShowFactoryReset, Factory Reset...
Gui, Main:Font, s9 cAAAAAA Normal, Segoe UI
Gui, Main:Add, Text, x20 y826 w520 h32 Center, With mapping ON the box always goes to GSPro, even after you click another screen.`nTo type in another program, turn mapping OFF first (Ctrl+F12).
Gui, Main:Font, s10 c000000 Normal, Segoe UI
Gui, Main:Add, Button, x125 y866 w150 h35 gMinimizeMain, Minimize to Tray
Gui, Main:Add, Button, x285 y866 w150 h35 gDoFullExit, Exit
; v5.3.0 (Bruce): no tip jar here - the box is the product.  One quiet
; line to pass it on; it only opens the website in the browser.
Gui, Main:Font, s9 c7FB8FF Underline, Segoe UI
Gui, Main:Add, Text, x20 y910 w520 Center gOnShareLink, Know another sim golfer?  Share bacustomproducts.com
Gui, Main:Font, s10 c000000 Normal, Segoe UI
RefreshProfileActions()
UpdateMainStatus()
LoadWindowPos(wx, wy)
ShowSettingsWindow("Main", MainHwnd, 560, 940, launchHidden, wx, wy)

; ============================================================
;  STARTUP-LAUNCH FLOW
;  Windows startup or another program (BayLauncher): switch to
;  the startup profile if different, stay hidden in the tray.
;  Opened by hand or /show: window already visible above.
;  Every launch turns mapping ON (v5.1.4).
; ============================================================
if (launchHidden) {
    if (isStartupLaunch)
        Sleep, 1500   ; USB enumeration delay at boot
    if (StartupProfile != "" && StartupProfile != ActiveProfile) {
        ActiveProfile := StartupProfile
        LoadProfile(ActiveProfile)
        SaveSettings()
        RefreshMainGuiFromState()
    }
}
TurnMappingOn()
if (launchHidden)
    TrayTip, BA Remapper, Mapping is ACTIVE  (profile: %ActiveProfile%)  -  double-click the tray icon to open, 10, 1

; Trigger-file polling for reopen
SetTimer, CheckTriggerFile, 500

; Auto-Pick Scramble watcher (independent of the mapping toggle)
SetTimer, ScrambleTick, 2000

; Countdown overlay updater (light, no OCR)
SetTimer, CdTick, 500

; v5.3.0 screen watch: GSPro 4's relief list and the scramble cards
; (a few pixels, no OCR until something shows up)
SetTimer, ScreenWatchTick, 400

; One-shot OCR engine warm-up in the background
SetTimer, OcrWarmup, -3000
Return

; ============================================================
;  MAIN GUI HELPERS  (called from build + event handlers)
; ============================================================

; Build pipe-separated string of profile names, with [BOOT] prefix
; on the boot profile so it's visually distinguished.
BuildProfileDropdownString() {
    global ProfileList, StartupProfile
    out := ""
    for i, p in ProfileList
    {
        if (i > 1)
            out .= "|"
        if (p = StartupProfile)
            out .= "[BOOT] " . p
        else
            out .= p
    }
    return out
}

; Profile dropdown items prefix the boot profile with "[BOOT] "
; so when we select the active profile we need to look for either
; "Active" or "[BOOT] Active" depending on which one is boot.
SelectProfileInDropdown() {
    global ActiveProfile, StartupProfile
    if (ActiveProfile = StartupProfile)
        target := "[BOOT] " . ActiveProfile
    else
        target := ActiveProfile
    GuiControl, Main:ChooseString, ProfileChoice, %target%
}

; Strip a leading "[BOOT] " from a dropdown selection to get the
; underlying profile name.
StripBootMarker(s) {
    marker := "[BOOT] "
    if (SubStr(s, 1, StrLen(marker)) = marker)
        return SubStr(s, StrLen(marker) + 1)
    return s
}

RefreshProfileDropdown() {
    out := BuildProfileDropdownString()
    GuiControl, Main:, ProfileChoice, |%out%
    SelectProfileInDropdown()
    RefreshProfileActions()
    UpdateMainStatus()
}

RefreshProfileActions() {
    global ActiveProfile
    preset := IsPresetProfile(ActiveProfile)
    canRename := !preset
    GuiControl, Main:Enable%canRename%, RenameProfileBtn
    GuiControl, Main:, DeleteProfileBtn, % preset ? "Restore" : "Delete"
    note := preset ? "Built-in preset - read only. Customize a Copy to keep these functions and change just what you need."
        : "Changes save automatically. Customize a Copy keeps this profile intact while you experiment."
    GuiControl, Main:, ProfileNote, %note%
}

RefreshBootProfileLabel() {
    global StartupProfile
    GuiControl, Main:, BootProfileLabel, %StartupProfile%
    RefreshProfileDropdown()  ; [BOOT] marker needs to move
}

; Pull values from state vars back into main GUI controls
RefreshMainGuiFromState() {
    global SwapIK
    GuiControl, Main:, SwapIKCheck, % (SwapIK ? 1 : 0)
    RefreshProfileDropdown()
    RefreshBootProfileLabel()
    UpdateMainStatus()
}

; ============================================================
;  MAIN GUI EVENT HANDLERS
; ============================================================
ToggleFromMain:
    ToggleRemap()
Return

OnProfileChange:
    if (IsConfigDialogOpen())
        Return
    Gui, Main:Submit, NoHide
    selected := StripBootMarker(ProfileChoice)
    if (selected = "" || selected = ActiveProfile)
        Return
    ; Auto-save current, switch to new
    SaveProfile(ActiveProfile)
    ActiveProfile := selected
    LoadProfile(ActiveProfile)
    SaveSettings()
    RefreshProfileActions()
    UpdateMainStatus()
    RefreshBuilderIfOpen()
Return

OnNewProfile:
    if (IsConfigDialogOpen())
        Return
    Gui, Main:+OwnDialogs
    InputBox, newName, New Profile, Enter a name for the new profile:, , 320, 150
    if (ErrorLevel || newName = "")
        Return
    newName := Trim(newName)
    if (!ValidNewProfileName(newName))
        Return
    ; Save current, then create new
    SaveProfile(ActiveProfile)
    ActiveProfile := newName
    ResetProfile()
    SaveProfile(newName)
    ProfileList.Push(newName)
    SaveSettings()
    RefreshProfileDropdown()
    RefreshBuilderIfOpen()
Return

OnCopyProfile:
    if (IsConfigDialogOpen())
        Return
    sourceName := ActiveProfile
    sourceFn := FnButtonId
    sourceType := SecType.Clone()
    sourceValue := SecValue.Clone()
    sourceX := SecX.Clone()
    sourceY := SecY.Clone()
    sourcePrimary := ProfPrimary.Clone()
    ; Own the dialog to the active window, including the Builder.
    copyOwner := (A_Gui = "Builder") ? "Builder" : "Main"
    Gui, %copyOwner%:+OwnDialogs
    InputBox, newName, Customize a Copy, Name your editable copy of "%sourceName%":, , 390, 160, , , , , %sourceName% Custom
    if (ErrorLevel)
        Return
    newName := Trim(newName)
    if (!ValidNewProfileName(newName))
        Return
    ; Write before switching: a failed copy must not replace the
    ; current profile or modify the startup profile.
    copyFile := ProfilesDir . "\" . newName . ".ini"
    try {
        IniWrite, %sourceFn%, %copyFile%, Profile, FnButtonId
        for i, id in AllBtnIds {
            st := sourceType.HasKey(id) ? sourceType[id] : "none"
            sv := sourceValue.HasKey(id) ? sourceValue[id] : ""
            sx := sourceX.HasKey(id) ? sourceX[id] : 0
            sy := sourceY.HasKey(id) ? sourceY[id] : 0
            sp := sourcePrimary.HasKey(id) ? sourcePrimary[id] : ""
            IniWrite, %st%, %copyFile%, Profile, %id%_Type
            IniWrite, %sv%, %copyFile%, Profile, %id%_Value
            IniWrite, %sx%, %copyFile%, Profile, %id%_X
            IniWrite, %sy%, %copyFile%, Profile, %id%_Y
            IniWrite, %sp%, %copyFile%, Profile, %id%_Primary
        }
    } catch copyError {
        SafeFileDelete(copyFile)
        MsgBox, 48, Copy Failed, The profile could not be copied. Your current profile is unchanged.
        Return
    }
    SaveProfile(ActiveProfile)
    ProfileList.Push(newName)
    ActiveProfile := newName
    LoadProfile(ActiveProfile)
    SaveSettings()
    RefreshProfileDropdown()
    RefreshBuilderIfOpen()
Return

IsConfigDialogOpen() {
    global ConfiguringProfile
    if (ConfiguringProfile = "")
        return false
    Gui, Cfg:Show
    return true
}

ValidNewProfileName(name) {
    global ProfileList
    if (name = "" || StrLen(name) > 80 || RegExMatch(name, "[\\/:*?""<>|\x00-\x1F]")
        || RegExMatch(name, "[. ]$") || RegExMatch(name, "i)^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])(\.|$)")) {
        MsgBox, 48, Invalid Name, Enter a name up to 80 characters without Windows filename symbols or a trailing dot. Reserved device names cannot be used.
        return false
    }
    for i, existing in ProfileList {
        if (existing = name) {
            MsgBox, 48, Already Exists, A profile named "%name%" already exists.
            return false
        }
    }
    return true
}

OnRenameProfile:
    if (IsConfigDialogOpen())
        Return
    if (IsPresetProfile(ActiveProfile)) {
        MsgBox, 64, Built-In Preset, "%ActiveProfile%" is a built-in preset and cannot be renamed.
        Return
    }
    Gui, Main:+OwnDialogs
    oldName := ActiveProfile
    InputBox, newName, Rename Profile, Rename "%oldName%" to:, , 320, 150
    if (ErrorLevel || newName = "" || newName = oldName)
        Return
    newName := Trim(newName)
    if (!ValidNewProfileName(newName))
        Return
    oldFile := ProfilesDir . "\" . oldName . ".ini"
    newFile := ProfilesDir . "\" . newName . ".ini"
    FileMove, %oldFile%, %newFile%
    for i, p in ProfileList
    {
        if (p = oldName) {
            ProfileList[i] := newName
            break
        }
    }
    ActiveProfile := newName
    if (StartupProfile = oldName)
        StartupProfile := newName
    SaveSettings()
    RefreshBootProfileLabel()
    RefreshProfileDropdown()
    RefreshBuilderIfOpen()
Return

OnDeleteProfile:
    if (IsConfigDialogOpen())
        Return
    if (IsPresetProfile(ActiveProfile)) {
        MsgBox, 4, Built-In Preset, "%ActiveProfile%" is a built-in preset.`n`nRestore it to factory defaults?
        IfMsgBox, Yes
        {
            SeedPresetProfiles()
            LoadProfile(ActiveProfile)
            RefreshBuilderIfOpen()
            TrayTip, BA Remapper, Basic Secondary restored to factory defaults, 3, 1
        }
        Return
    }
    if (ProfileList.MaxIndex() <= 1) {
        MsgBox, 48, Cannot Delete, You must have at least one profile.
        Return
    }
    MsgBox, 4, Delete Profile, Delete "%ActiveProfile%"?`n`nThis cannot be undone.
    IfMsgBox, No
        Return
    delFile := ProfilesDir . "\" . ActiveProfile . ".ini"
    FileDelete, %delFile%
    deletedName := ActiveProfile
    newList := []
    for i, p in ProfileList
    {
        if (p != deletedName)
            newList.Push(p)
    }
    ProfileList := newList
    ActiveProfile := ProfileList[1]
    if (StartupProfile = deletedName)
        StartupProfile := ActiveProfile
    LoadProfile(ActiveProfile)
    SaveSettings()
    RefreshBootProfileLabel()
    RefreshProfileDropdown()
    RefreshBuilderIfOpen()
Return

OnSetBootProfile:
    StartupProfile := ActiveProfile
    SaveSettings()
    RefreshBootProfileLabel()
    TrayTip, BA Remapper, Boot profile set to: %ActiveProfile%, 2, 1
Return

OnAutoStartToggle:
    Gui, Main:Submit, NoHide
    SetAutoStart(AutoStartCheck)
    link := StartupLink()
    if (AutoStartCheck) {
        if FileExist(link)
            TrayTip, BA Remapper, Start with Windows ENABLED`nShortcut: %link%, 6, 1
        else
            TrayTip, BA Remapper, START WITH WINDOWS FAILED to create shortcut, 5, 3
    } else {
        TrayTip, BA Remapper, Start with Windows DISABLED, 3, 1
    }
Return

OnSwapIKToggle:
    Gui, Main:Submit, NoHide
    SwapIK := SwapIKCheck ? true : false
    SaveSettings()
Return

OnScrambleToggle:
    Gui, Main:Submit, NoHide
    ScrambleAutoPick := ScramblePickCheck ? true : false
    ScramblePreviewRead := "" ; preview only
    ScrambleHidePreview() ; preview only
    ScrambleArmedTick := 0
    ScrambleCoolDown := false
    SaveSettings()
    UpdateMainStatus()
    if (ScrambleAutoPick)
        TrayTip, BA Remapper, Auto-Pick Scramble ON (%ScrambleDelaySec%s delay) - watching while the app runs, 3, 1
Return

OnScrambleCdToggle:
    Gui, Main:Submit, NoHide
    ScrambleCountdown := ScrambleCdCheck ? true : false
    SaveSettings()
    if (!ScrambleCountdown)
        ScrambleHidePreview()
Return

; v5.2.0: the control-box picture shown while FN is held in GSPro
OnFnCheatToggle:
    Gui, Main:Submit, NoHide
    ShowFnCheat := FnCheatCheck ? true : false
    SaveSettings()
    if (!ShowFnCheat)
        CheatHide()
Return

; v5.3.0: the sheet comes up by itself on the relief list and the
; scramble cards; the buttons work there without FN.
OnShareLink:
    Run, https://www.bacustomproducts.com/
Return

OnReliefSheetToggle:
    Gui, Main:Submit, NoHide
    ReliefAutoSheet := ReliefSheetCheck ? true : false
    SaveSettings()
    if (!ReliefAutoSheet && CheatAuto && !FnIsDown)
        CheatHide()
Return

OnReliefNoFnToggle:
    Gui, Main:Submit, NoHide
    ReliefNoFn := ReliefNoFnCheck ? true : false
    SaveSettings()
    ScreenGuideRefresh()
Return

; ------------------------------------------------------------
;  Size and place the FN cheat sheet (main window button).  The
;  sheet is drawn over GSPro, live: the slider sizes it, dragging
;  places it, Lock it in saves both to settings.ini (kept through
;  updates).  Cancel or closing the box puts back what was saved.
; ------------------------------------------------------------
OnCheatAdjust:
    if (CheatAdjusting) {
        WinActivate, ahk_id %CheatAdjHwnd%
        Return
    }
    CheatHide()
    CheatAdjOrig := {size: CheatSizePct, x: CheatPosX, y: CheatPosY}
    CheatAdjusting := true
    adjArea := CheatArea(true)
    Gui, CheatAdj:New, +AlwaysOnTop +ToolWindow +HwndCheatAdjHwnd, FN Cheat Sheet - Size and Place
    Gui, CheatAdj:Color, 1C1C1C
    Gui, CheatAdj:Margin, 16, 12
    Gui, CheatAdj:Font, s10 cWhite Bold, Segoe UI
    Gui, CheatAdj:Add, Text, x16 y12 w420, Drag the cheat sheet to where you want it.
    Gui, CheatAdj:Font, s9 cCCCCCC Normal, Segoe UI
    adjNote := adjArea.screen ? "GSPro is not open: shown on the main screen. Open GSPro first to see it on the game." : "It is shown over GSPro, the size it will be when FN is held or it comes up by itself."
    Gui, CheatAdj:Add, Text, x16 y36 w420 h34 vCheatAdjNote, %adjNote%
    Gui, CheatAdj:Font, s10 cWhite Normal, Segoe UI
    Gui, CheatAdj:Add, Text, x16 y80 w50, Size:
    Gui, CheatAdj:Add, Slider, x66 y76 w300 h30 vCheatAdjSize gCheatAdjSizeMove AltSubmit Range20-80 TickInterval10 Line1 Page5 ToolTip, %CheatSizePct%
    Gui, CheatAdj:Add, Text, x372 y80 w64 vCheatAdjSizeText, %CheatSizePct%`%
    Gui, CheatAdj:Font, s10 c000000 Normal, Segoe UI
    Gui, CheatAdj:Add, Button, x16 y120 w140 h32 Default gCheatAdjLock, Lock it in
    Gui, CheatAdj:Add, Button, x164 y120 w160 h32 gCheatAdjReset, Back to bottom left
    Gui, CheatAdj:Add, Button, x332 y120 w104 h32 gCheatAdjCancel, Cancel
    adjX := adjArea.x + adjArea.w // 2 - 230
    adjY := adjArea.y + Round(adjArea.h * 0.12)
    Gui, CheatAdj:Show, x%adjX% y%adjY% w452 h166
    CheatDraw(true)
Return

CheatAdjSizeMove:
    Gui, CheatAdj:Submit, NoHide
    if (CheatSizeValid(CheatAdjSize)) {
        CheatSizePct := CheatAdjSize + 0
        GuiControl, CheatAdj:, CheatAdjSizeText, %CheatSizePct%`%
        ; redraw once the slider pauses, not on every pixel
        SetTimer, CheatAdjRedraw, -60
    }
Return

CheatAdjRedraw:
    if (CheatAdjusting)
        CheatDraw(true)
Return

CheatAdjReset:
    CheatPosX := 0, CheatPosY := 1000
    CheatDraw(true)
Return

CheatAdjLock:
    CheatAdjEnd(true)
Return

CheatAdjCancel:
CheatAdjGuiClose:
CheatAdjGuiEscape:
    CheatAdjEnd(false)
Return

CheatAdjEnd(keep) {
    global CheatAdjusting, CheatAdjOrig, CheatSizePct, CheatPosX, CheatPosY, CheatDrag
    SetTimer, CheatAdjRedraw, Off
    SetTimer, CheatDragTick, Off
    CheatDrag := ""
    if (!keep && IsObject(CheatAdjOrig))
        CheatSizePct := CheatAdjOrig.size, CheatPosX := CheatAdjOrig.x, CheatPosY := CheatAdjOrig.y
    CheatAdjusting := false
    CheatAdjOrig := ""
    CheatHide(true)
    Gui, CheatAdj:Destroy
    if (keep) {
        SaveSettings()
        ShowGsproTip("FN cheat sheet: size and spot saved", 1800)
    }
}

; Dragging the sheet being placed: the press is noted here and a
; short timer moves the sheet while the button stays down, so no
; other thread (box keys, timers) waits on the drag.
CheatAdjMouseDown(wParam, lParam, msg, hwnd) {
    global CheatAdjusting, CheatHwnd, CheatVisible, CheatDrag
    if (!CheatAdjusting || !CheatVisible || !CheatHwnd)
        return
    if (DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr") != CheatHwnd)
        return
    CoordMode, Mouse, Screen
    MouseGetPos, mx, my
    WinGetPos, wx, wy, , , ahk_id %CheatHwnd%
    win := CheatArea(true)
    if (!win.found)
        return
    g := CheatGeom(win)
    ; the sheet stays inside the game picture
    CheatDrag := {mx: mx, my: my, wx: wx, wy: wy
        , minX: win.x + g.pad, maxX: win.x + win.w - g.pw - g.pad
        , minY: win.y + g.pad, maxY: win.y + win.h - g.ph - g.pad}
    SetTimer, CheatDragTick, 15
    return 0
}

CheatDragTick:
    CheatDragStep()
Return

CheatDragStep() {
    global CheatDrag, CheatHwnd, CheatAdjusting
    if (!IsObject(CheatDrag) || !CheatAdjusting) {
        SetTimer, CheatDragTick, Off
        return
    }
    CoordMode, Mouse, Screen
    MouseGetPos, mx, my
    d := CheatDrag
    nx := Max(d.minX, Min(d.wx + mx - d.mx, d.maxX))
    ny := Max(d.minY, Min(d.wy + my - d.my, d.maxY))
    WinMove, ahk_id %CheatHwnd%, , %nx%, %ny%
    if (!GetKeyState("LButton")) {
        SetTimer, CheatDragTick, Off
        CheatDrag := ""
        CheatTakeSpot(nx, ny)
    }
}

; Turn the sheet's screen spot into the saved share of free space.
CheatTakeSpot(x, y) {
    global CheatPosX, CheatPosY
    win := CheatArea(true)
    if (!win.found)
        return
    g := CheatGeom(win)
    CheatPosX := g.freeW > 0 ? Max(0, Min(1000, Round((x - win.x - g.pad) * 1000 / g.freeW))) : 0
    CheatPosY := g.freeH > 0 ? Max(0, Min(1000, Round((y - win.y - g.pad) * 1000 / g.freeH))) : 0
}

OnScrambleDelayChange:
    Gui, Main:Submit, NoHide
    newDelay := ScrambleDelayChoice
    StringReplace, newDelay, newDelay, %A_Space%seconds
    newDelay += 0
    if (newDelay = 5 || newDelay = 10 || newDelay = 15 || newDelay = 20)
        ScrambleDelaySec := newDelay
    SaveSettings()
    UpdateMainStatus()
Return

; ============================================================
;  OCR / SCRAMBLE TIMER LABELS
;  (Labels live BELOW the auto-execute section - top-level
;  label code would otherwise run at launch and its Return
;  would kill the init.  Functions are safe anywhere.)
; ============================================================
ClearOcrTip:
    ToolTip
Return

; FN-hold prefetch: one background scan into the shared cache.
OcrPrefetch:
    ; GSPro 4's relief panel first: one small read of its corner,
    ; so the arrow that follows knows which screen is up.
    ; (v5.3.0: no full-screen prefetch for the older menu any more)
    if (ReliefPrefetch())
        Return
    if (OcrBusy && FnIsDown)
        SetTimer, OcrPrefetch, -300   ; keep the FN-held chain alive
Return

; Deferred Smart Click: fires the queued press as soon as the
; OCR lock is free (up to 3s), from a timer thread so the scan
; holding the lock is never frozen underneath a waiting press.
OcrDeferred:
    if (PendingOcrAction = "")
        Return
    OcrStaleCheck()
    if (OcrBusy) {
        ; The scan holding the lock is a single read (well under
        ; a second); this timer returns between checks so that
        ; read keeps running.  Forcing the lock open used to start
        ; a second recognition on top of the first - both could
        ; fail together (field log: SmartClick + ClickVerify in
        ; the same second).  A genuinely stuck lock is cleared by
        ; OcrStaleCheck after 6s, and the press then runs.
        SetTimer, OcrDeferred, -60
        Return
    }
    dfAct := PendingOcrAction
    PendingOcrAction := ""
    SmartAction(dfAct)
Return

; Mulligan button (see MULLIGAN BUTTON): the read runs from a timer
; a moment after the press, so GSPro has taken the Ctrl+M and the
; hotkey thread never waits on OCR.
MulliganCheck:
    MulliganFollowUp()
Return

; A Ctrl+M whose M was still held when its press went out: the next
; one counts once that M has come up (a held key repeats).
MulliganUpCheck:
    ; (never longer than 3 s: a key Windows keeps reporting as down
    ; must not switch the button off)
    if (!GetKeyState("m", "P") || A_TickCount - MulliganWaitUp > 3000) {
        MulliganWaitUp := 0
        SetTimer, MulliganUpCheck, Off
    }
Return

; Cheap check run by the hook on every Ctrl+M: is GSPro in front?
; GSPro in front - or (v5.2.2) open with another program's window in
; front: GSPro can take the box's Ctrl+M (it highlights Mulligan)
; while another window has the focus; the follow-up brings GSPro to
; the front before it presses anything.  Never from the Remapper's
; own windows.
GsproIsFront() {
    return GsproIsGame(WinExist("A"))
}

; The Mulligan button's hotkey is on only while Button Mapping is ON
; (v5.4.1).  Mapping OFF means a normal keyboard: Ctrl+M is then the
; keyboard's own, at its own time, as before v5.4.0 - not taken and
; given out again (v5.4.0 did, a quarter second late in another
; program, and dropped a second Ctrl+M within 0.3 s).  A hotkey that
; is switched off costs nothing at a key press: no #If question.
MulliganHotkeySync() {
    global RemapActive
    Hotkey, $^m, % RemapActive ? "On" : "Off"
}

; Every Ctrl+M while the Remapper runs.  The key itself was kept back
; (see MULLIGAN BUTTON): GSPro gets a whole, normal press instead.
MulliganKey() {
    global RemapActive, MulliganWaitUp
    static busy := false, seen := 0, dropped := 0
    ; One press for one press of the button.  Not while one is going
    ; out; not a held key's repeats (MulliganWaitUp); and not a burst:
    ; a Ctrl+M that follows another within 0.3 s belongs to the same
    ; press of the button (a box that sends its keys over and over
    ; while it is held; a bounce).  A second mulligan is a new press
    ; 0.3 s or more after the last key of the first.
    quiet := A_TickCount - seen
    seen := A_TickCount
    if (busy || MulliganWaitUp || quiet < 300) {
        dropped += 1
        return
    }
    busy := true
    ; The whole press must be this program's: a Ctrl of the box's that
    ; comes up half way through would leave GSPro a bare M.  So the
    ; press goes out when the box has let go of its keys - at once for
    ; a box that lets go in the same instant, at the end of a tap
    ; otherwise (a tap is about a tenth of a second).  A button that
    ; is still held after a quarter second gets its press then, under
    ; the box's own Ctrl (that Ctrl has been down all that time).
    t0 := A_TickCount
    while ((GetKeyState("m", "P") || GetKeyState("Ctrl", "P") || GetKeyState("Ctrl")) && A_TickCount - t0 < 250)
        Sleep, 5
    held := A_TickCount - t0
    ; Keys that were let go in the same instant may come again and
    ; again while the button is held (each with a Ctrl of its own that
    ; would cut this press's Ctrl short): the press goes out when 60 ms
    ; have passed without another one - 1.5 s at most.
    if (held < 15) {
        while (A_TickCount - seen < 60 && A_TickCount - t0 < 1500)
            Sleep, 5
    }
    mHeld := GetKeyState("m", "P"), cHeld := (GetKeyState("Ctrl", "P") || GetKeyState("Ctrl"))
    if (mHeld) {
        MulliganWaitUp := A_TickCount
        SetTimer, MulliganUpCheck, 40
    }
    if (!RemapActive || !MulliganWatchWanted()) {
        SendNormalPress("^m")
    } else {
        at := MulliganPress()
        how := ((mHeld || cHeld) ? "still held after 250 ms" : "let go after " . held . " ms") . (dropped ? "; " . dropped . " more Ctrl+M with it were dropped" : "")
        if (at) {
            OcrTrace("Mulligan button: Ctrl+M taken (its own keys " . how . ") and given to GSPro as a normal press, M held 60 ms under Ctrl")
            MulliganPressed(at)
        } else {
            OcrTrace("Mulligan button: Ctrl+M taken (its own keys " . how . "), but GSPro did not come to the front - nothing sent")
        }
    }
    dropped := 0
    busy := false
}

; A whole Ctrl+M for GSPro, as a hand makes it and as SendSecondaryKey
; sends it (measured in the Windows tests: Ctrl down 62 ms before M, M
; held 62 ms): GSPro to the front, Ctrl down, 60 ms, M down, 60 ms, both
; up.  Its own, because the M may only go down under a Ctrl that is
; still down: a box that sends its key once more in those 60 ms brings
; its own Ctrl up and with it this one (the burst test: GSPro's
; stand-in got a bare M) - then Ctrl goes down again and its 60 ms
; start over, for 1.5 s at most.  A Ctrl that is held at the keyboard
; is left alone: the M goes down under it and it is not let go here.
; Returns the tick at which the M went down; 0 when GSPro is not
; there or did not come to the front.
MulliganPress() {
    global GSProWinNeedle, GSProWinExclude
    game := GsproWinRect(GSProWinNeedle, GSProWinExclude)
    if (!game.found)
        return 0
    h := game.hwnd
    if (!WinActive("ahk_id " . h)) {
        WinActivate, ahk_id %h%
        t0 := A_TickCount
        while (!WinActive("ahk_id " . h) && A_TickCount - t0 < 600)
            Sleep, 20
    }
    if (!WinActive("ahk_id " . h))
        return 0
    oldDelay := A_KeyDelay
    oldDuration := A_KeyDuration
    SetKeyDelay, -1, -1
    own := !GetKeyState("Ctrl")
    if (own) {
        t2 := A_TickCount
        Loop {
            SendEvent, {Ctrl down}
            t1 := A_TickCount
            while (A_TickCount - t1 < 60 && GetKeyState("Ctrl"))
                Sleep, 5
            if (GetKeyState("Ctrl") || A_TickCount - t2 > 1500)
                break
        }
    }
    at := A_TickCount
    SendEvent, {m down}
    Sleep, 60
    SendEvent, {m up}
    if (own)
        SendEvent, {Ctrl up}
    SetKeyDelay, %oldDelay%, %oldDuration%
    return at
}

; A normal press of keys (Ctrl / Alt / Shift down, the key held 60 ms,
; both up) into whatever is in front - the press SendSecondaryKey gives
; GSPro, without bringing GSPro forward.  The Mulligan button when
; GSPro is not there or the Remapper's own window is in front, and a
; tap key with a modifier in it (SendTapKey).
SendNormalPress(keys) {
    oldDelay := A_KeyDelay
    oldDuration := A_KeyDuration
    SetKeyDelay, 15, 60
    SendEvent, %keys%
    SetKeyDelay, %oldDelay%, %oldDuration%
}

; A box button's own key (its tap).  A plain key keeps the quick tap
; it has had since v5.0 (field-proven; the aim arrows repeat with it
; when held).  A key with Ctrl, Alt or Shift in it - a custom tap key
; such as Ctrl+M or Shift+C - goes out as a normal press (v5.4.1): GSPro
; looks at the modifier while it handles the key, and a combo sent in
; one instant can come and go between two of its frames (the Mulligan
; button, Bruce's bay, Nov 30 2026).
SendTapKey(pk) {
    if (RegExMatch(pk, "^[\^!+]"))
        SendNormalPress(pk)
    else
        Send, %pk%
}

; For support: an M without Ctrl that Ctrl joins within 40 ms came
; from something that sent the two the wrong way round.  GSPro has
; had a bare M and no Ctrl+M.  Written down (at most every 2 s);
; the key is not touched and nothing is sent.
MulliganLoneM() {
    global RemapActive
    static last := 0
    if (!RemapActive || GetKeyState("Ctrl") || A_TickCount - last < 2000)
        return
    t0 := A_TickCount
    while (A_TickCount - t0 < 40) {
        if (GetKeyState("Ctrl", "P")) {
            last := A_TickCount
            OcrTrace("Mulligan button: M arrived " . (A_TickCount - t0) . " ms BEFORE Ctrl - GSPro has had a bare M, not Ctrl+M (the two keys came the wrong way round)")
            return
        }
        Sleep, 5
    }
}

MulliganWatchWanted() {
    global GSProWinNeedle, GSProWinExclude
    if (GsproIsGame(WinExist("A")))
        return true
    WinGet, apid, PID, A
    if (apid = DllCall("GetCurrentProcessId"))
        return false
    return ClientRectByTitle(GSProWinNeedle, GSProWinExclude).found
}

; GSPro has the Mulligan button's Ctrl+M (at: when its M went down);
; the relief list's follow-up is looked for a moment later.
MulliganPressed(at := 0) {
    global MulliganPressTick
    MulliganPressTick := at ? at : A_TickCount
    SetTimer, MulliganCheck, -150
}

; The keys the Mulligan button adds after its Ctrl+M on this screen:
; the Mulligan choice's number and Enter when the relief list offers
; a Mulligan, otherwise none.
; sel: the highlighted choice.  GSPro's Ctrl+M already highlights
; Mulligan; then Enter alone takes it (TAKE MULLIGAN), as Bruce asked.
; If the highlight is elsewhere (or not seen yet) its number goes first.
MulliganFollowKeys(rel, sel := 0) {
    if (!IsObject(rel) || !rel.found)
        return []
    n := ReliefFind(rel, "mulligan")
    if (!n)
        return []
    return (sel = n) ? ["{Enter}"] : [n . "", "{Enter}"]
}

; v5.4.0 (Bruce's bay, 2026-11-30: "Nothing happens when I hit the
; mulligan button" on the hazard list, while the sheet showed MULLIGAN
; + ENTER and the other relief buttons worked): when the screen watch
; has the list up, the Mulligan button goes by the watch's read - the
; one the sheet and the other relief buttons go by.  No second read,
; no waiting for a scan in flight.  The highlight is looked at 0.35 s
; after the press, so a GSPro that highlights Mulligan on Ctrl+M has
; done so (then Enter alone takes it); a GSPro that does not gets
; Mulligan's number first.  False: the watch has no such list - the
; read below decides, as before.
MulliganFromWatch() {
    global ReliefWatchUp, ReliefLast, MulliganPressTick, MulliganHow
    if (!MulliganWatchHas())
        return false
    ; the box's Ctrl must be up before a number key goes out
    t0 := A_TickCount
    while ((GetKeyState("Ctrl") && (A_TickCount - t0) < 500) || (A_TickCount - MulliganPressTick) < 350)
        Sleep, 15
    if (!MulliganWatchHas())
        return false
    rel := ReliefLast
    sel := ReliefSelected(rel)
    keys := MulliganFollowKeys(rel, sel)
    if (!keys.MaxIndex())
        return false
    MulliganHow := "watch"
    OcrTrace("Mulligan button on the relief list the screen watch has up (" . ReliefNote(rel) . "; highlighted " . sel . "): Ctrl+M, then " . ReliefKeysText(keys))
    MulliganSend(keys)
    return true
}

; The screen watch has GSPro 4's relief list up, Mulligan is a choice
; on it and its words are in place right now.
MulliganWatchHas() {
    global ReliefWatchUp, ReliefLast
    if (!ReliefWatchUp || !IsObject(ReliefLast) || !ReliefLast.found || ReliefLast.used || ReliefLast.gone)
        return false
    return ReliefFind(ReliefLast, "mulligan") && TextStillThere(ReliefLast.opts) = 1
}

MulliganFollowUp() {
    global OcrBusy, MulliganPressTick, MulliganHow
    if (MulliganFromWatch())
        return
    ; Up to 1.5 s after the press for a scan in flight to finish;
    ; this timer returns between checks so that scan keeps running.
    OcrStaleCheck()
    if (OcrBusy) {
        if ((A_TickCount - MulliganPressTick) < 1500)
            SetTimer, MulliganCheck, -60
        else
            OcrTrace("Mulligan button: OCR busy, Ctrl+M only")
        return
    }
    ; the box's Ctrl must be up before a number key goes out
    t0 := A_TickCount
    while (GetKeyState("Ctrl") && (A_TickCount - t0) < 500)
        Sleep, 15
    ; Up to three reads, 0.35 s apart, while the list is seen without
    ; Mulligan: after Ctrl+M GSPro flies the map to the last spot and
    ; its callout and labels pass beside the list (the box missed on
    ; water until the map was moved - Bruce, 2026-11-24).  No list at
    ; all (a mulligan in normal play): one read.
    OcrLockTake()
    rel := "", keys := [], sel := 0
    Loop, 3 {
        if (A_Index > 1)
            Sleep, 350
        try {
            rel := ReliefProbe()
        } catch appErr {
            LogAppError("MulliganProbe", appErr)
        }
        if (!IsObject(rel) || (!rel.found && !rel.header))
            break
        sel := rel.found ? ReliefSelected(rel) : 0
        keys := MulliganFollowKeys(rel, sel)
        if (keys.MaxIndex())
            break
        OcrTrace("Mulligan button: read " . A_Index . " sees " . (rel.found ? "the list without Mulligan: " . ReliefNote(rel) : "the panel title only"))
        OcrTrace("  read: " . ReliefLinesText(rel))
    }
    OcrBusy := false
    if (!keys.MaxIndex()) {
        OcrTrace("Mulligan button: Ctrl+M only (" . ((IsObject(rel) && (rel.found || rel.header)) ? "no Mulligan on the relief list" : "no GSPro 4 relief list") . ")")
        return
    }
    MulliganHow := "read"
    OcrTrace("Mulligan button on the GSPro 4 relief list (" . ReliefNote(rel) . "; highlighted " . sel . "): Ctrl+M, then " . ReliefKeysText(keys))
    MulliganSend(keys)
}

; Mulligan's number (when needed) and Enter, held and delivered to
; GSPro (SendSecondaryKey brings it to the front first).
MulliganSend(keys) {
    global ReliefLast, ReliefExpectSel, ReliefLastAct, ReliefLastActTick
    if (ReliefLastAct = "ReliefMulligan" && (A_TickCount - ReliefLastActTick) < 900) {
        OcrTrace("Mulligan button: pressed again within a second - nothing more sent")
        return
    }
    ReliefLastAct := "ReliefMulligan"
    for i, k in keys {
        if (i > 1)
            Sleep, 180   ; GSPro takes the pick before Enter
        if (!SendSecondaryKey(k)) {
            OcrTrace("Mulligan button: " . k . " NOT sent - GSPro did not come to the front")
            break
        }
    }
    ReliefLastActTick := A_TickCount
    ScreenWatchHurry()
    if (IsObject(ReliefLast))
        ReliefLast.used := true     ; kept for the screen watch: its words going is the list closing (see ReliefRun)
    ReliefExpectSel := 0
}

; Parks the cursor at the corner once a click burst ends (kept
; hovering between rapid repeats so repeat clicks are instant).
ParkTick:
    try {
        if (A_TickCount - LastFireTick >= 1100 && !OcrBusy) {
            ParkMouse()
            LastActionId := ""
            LastClickX := 0
            LastClickY := 0
        } else {
            SetTimer, ParkTick, -400
        }
    } catch appErr {
        LogAppError("Park", appErr)
    }
Return

; Countdown/selection feedback: no OCR, no key sends, no focus change.
CdTick:
    try {
        ScrambleDrawPreview()
    } catch appErr {
        ScrambleHidePreview()
        LogAppError("ScramblePreview", appErr)
    }
Return

; Tray-menu diagnostic: dump exactly what the OCR reads right
; now (GSPro window if found, else all monitors) with line
; coordinates.  This is the tuning loop for needles and the
; scramble trigger on any machine.
TrayOcrDump:
    ; One OCR engine is shared by the watcher, the Smart Clicks
    ; and this test: wait for any scan in flight instead of
    ; starting a second recognition underneath it.
    OcrStaleCheck()
    if (OcrBusy) {
        SetTimer, TrayOcrDump, -150
        Return
    }
    OcrLockTake()
    dOk := false
    dFile := ConfigDir . "\ocr_last_scan.txt"
    try {
        dScan := ScanWinClient(GSProWinNeedle, GSProWinExclude)
        dMode := "GSPro window client area (title contains 'gspro')"
        if (dScan.found)
            dMode := "GSPro window '" . dScan.win.title . "' client area " . dScan.win.w . "x" . dScan.win.h . " at " . dScan.win.x . "," . dScan.win.y
        if (!dScan.found) {
            dScan := ScanScreen()
            dMode := "FULL SCREEN (no window title containing 'gspro' was found!)"
        }
        SafeFileDelete(dFile)
        dBody := "BARemapper OCR test dump  (v" . AppVersion . ")`n"
        dBody .= "Time: " . A_YYYY . "-" . A_MM . "-" . A_DD . " " . A_Hour . ":" . A_Min . ":" . A_Sec . "`n"
        dBody .= "Scanned: " . dMode . "`n"
        dBody .= "Lines found: " . (dScan.lines.MaxIndex() = "" ? 0 : dScan.lines.MaxIndex()) . "`n"
        dBody .= "------------------------------------------`n"
        for dI, dLn in dScan.lines
            dBody .= dLn.x . "," . dLn.y . "  " . dLn.w . "x" . dLn.h . "  |" . dLn.text . "|`n"
        ; Scramble cards on screen: show what the picker would
        ; choose from this exact frame (no key is sent).
        dUses := ScrambleButtons(dScan)
        if (dUses.MaxIndex() >= 2) {
            dWin := ScrambleDecide(dScan, dUses, " (OCR Test, no key sent)")
            dBody .= "------------------------------------------`n"
            dBody .= "Scramble cards seen: " . dUses.MaxIndex() . "   would pick: " . (dWin > 0 ? dWin : "NONE - see scramble_last_decision.txt") . "`n"
        }
        FileAppend, %dBody%, %dFile%
        dOk := true
    } catch appErr {
        LogAppError("OcrTest", appErr)
    }
    OcrBusy := false
    if (dOk) {
        TrayTip, BA Remapper, OCR dump written to ocr_last_scan.txt, 4, 1
        Run, notepad.exe "%dFile%"
    } else {
        TrayTip, BA Remapper, OCR Test failed - see error_log.txt, 4, 2
    }
Return

; Key Test: the last keys this PC received, with their codes -
; shows at a glance what each box button sends (a button that
; never appears here is not reaching the PC at all).
KeyTestShow:
    KeyHistory
Return

; One-time OCR engine warm-up (first call pays ~1s engine
; init; do it in the background at launch, not on the first
; real button press at the tee).
OcrWarmup:
    OcrStaleCheck()
    if (OcrBusy) {
        SetTimer, OcrWarmup, -500
        Return
    }
    OcrLockTake()
    try {
        OcrRegion(0, 0, 48, 48)
    } catch appErr {
        LogAppError("OcrWarmup", appErr)
    }
    OcrWarmedUp := true
    OcrBusy := false
Return

ScrambleTick:
    ; One OCR call at a time: if a Smart Click scan is in flight
    ; this tick is skipped (the next comes in 2s); while the
    ; watcher scans, a press waits on OcrBusy instead of
    ; interleaving two engine calls.  While FN is held a Smart
    ; Click is coming: the watcher stands aside so the press
    ; never waits behind a full-window read.
    ; v5.4.3: nor while GSPro's SCOUT bar or relief list is up - no
    ; cards then (a running countdown is never held up).
    if (FnIsDown || ((ScoutUp || ReliefWatchUp) && !ScrambleArmedTick))
        Return
    OcrStaleCheck()
    if (ScrambleBusy || OcrBusy)
        Return
    ScrambleBusy := true
    OcrLockTake()
    try {
        Gosub, ScrambleWork
    } catch appErr {
        LogAppError("ScrambleWatcher", appErr)
    }
    OcrBusy := false
    ScrambleBusy := false
Return

ScrambleWork:
    ; Watches whenever the checkbox is ON and the app is running
    ; (not tied to the mapping toggle - the cards themselves are
    ; the safety: nothing happens unless 2+ USE buttons are seen).
    if (!ScrambleAutoPick) {
        ScrambleArmedTick := 0
        ScrambleCoolDown := false
        Return
    }
    scrScan := ScanWinClient(GSProWinNeedle, GSProWinExclude)
    if (!scrScan.found) {
        ; GSPro window title not matched - fall back to a full
        ; screen scan, throttled to every 3rd tick (6s) since
        ; whole-screen OCR is heavier.
        ScrambleFbTick += 1
        if (Mod(ScrambleFbTick, 3) != 0)
            Return
        scrScan := ScanScreen()
    } else {
        ScrambleFbTick := 0
    }
    scrScan := ScrambleRecoverCards(scrScan)
    scrUses := ScrambleButtons(scrScan)
    useCount := scrUses.MaxIndex()
    if (useCount = "" || useCount < 2) {
        ; Cards not seen THIS scan.  The animated green grid can
        ; spoil a single frame, so require TWO consecutive empty
        ; scans (~4s) before treating the screen as really gone -
        ; a one-frame flicker can no longer reset the countdown,
        ; while a genuine manual pick still cancels cleanly.
        ScrambleMissTicks += 1
        ScramblePreviewRead := "" ; preview only
        ScrambleHidePreview() ; preview only
        if (ScrambleMissTicks < 2)
            Return
        ScrambleArmedTick := 0
        ScrambleCoolDown := false
        ScrambleDumped := false
        ScrambleMissTicks := 0
        ScrambleResetReads()
        Return
    }
    ScrambleMissTicks := 0
    if (ScrambleCoolDown)
        Return   ; already acted on this appearance; wait for it to clear
    if (ScrambleArmedTick = 0) {
        ScrambleArmedTick := A_TickCount
        ScrambleResetReads()
    }
    ; Read the cards on EVERY look - from the first sighting, all
    ; through the countdown - so the pick is decided before zero.
    ; Earlier frames fill in what a frame missed (ScrambleMemo)
    ; and every read votes; the log is written once, at the pick.
    scrWin := ScrambleDecide(scrScan, scrUses, "", true)
    ScrambleCountRead(useCount, scrWin)
    ScrambleLastUses := scrUses
    ScrambleRememberPreview(scrScan, scrUses) ; preview only
    ScrambleLastHwnd := (scrScan.HasKey("win") && scrScan.win.hwnd) ? scrScan.win.hwnd : 0
    scrLeft := ScrambleDelaySec * 1000 - (A_TickCount - ScrambleArmedTick)
    if (scrLeft > 0) {
        ; Land exactly on zero, not on the next 2s look.
        SetTimer, ScrambleZero, % -scrLeft
        Return
    }
    ; At or past zero, and this full read just saw the cards up.
    scrPick := ScrambleVoteLeader()
    if (scrPick > 0) {
        ScrambleHidePreview() ; preview only
        ScrambleSendPick(scrPick, "at zero +" . Round(-scrLeft / 1000, 1) . "s")
        Return
    }
    ; Nothing decided yet (every read so far hit a gate).  Keep
    ; reading a few more looks (~4-6s) before standing down.
    ScrambleTries += 1
    if (ScrambleTries < 3)
        Return
    lr := ScrambleLastRead
    if (IsObject(lr))
        ScrambleLogDecision(lr.n, lr.cards, lr.minShot, 0, lr.note . " - stood down (" . ScrambleVoteSummary() . ")")
    if (!ScrambleDumped) {
        OcrDumpMiss("Scramble parse failure", scrScan, "ocr_last_scramble_miss.txt")
        ShowGsproTip("Auto-pick: could not read all cards - please pick manually", 2500)
        ScrambleDumped := true
    }
    ScrambleCoolDown := true
    ScrambleArmedTick := 0
    ScrambleTries := 0
    SetTimer, ScrambleZero, Off
Return

; The moment the countdown hits zero.  The cards were read all
; through the countdown, so the pick is already decided: one quick
; look at the USE strip confirms the cards are still up (nobody
; picked in the last second) and the key goes out.  If nothing is
; decided yet, or the quick look misses, the watcher's next full
; read carries on (it picks as soon as it can, or stands down).
ScrambleZero:
    if (!ScrambleAutoPick || ScrambleCoolDown || ScrambleArmedTick = 0)
        Return
    zLeft := ScrambleDelaySec * 1000 - (A_TickCount - ScrambleArmedTick)
    if (zLeft > 30) {
        SetTimer, ScrambleZero, % -zLeft
        Return
    }
    zPick := ScrambleVoteLeader()
    if (zPick <= 0)
        Return
    OcrStaleCheck()
    if (ScrambleBusy || OcrBusy) {
        SetTimer, ScrambleZero, -100
        Return
    }
    ScrambleBusy := true
    OcrLockTake()
    try {
        if (ScrambleCardsStillUp()) { ; preview only
            ScrambleHidePreview() ; preview only
            ScrambleSendPick(zPick, "at zero")
        } ; preview only
    } catch appErr {
        LogAppError("ScrambleZero", appErr)
    }
    OcrBusy := false
    ScrambleBusy := false
Return


OnOpenFolder:
    global ConfigDir
    Run, %ConfigDir%
Return

MainGuiSize:
BuilderGuiSize:
CfgGuiSize:
    if (A_EventInfo != 1)
        UpdateSettingsScroll(A_Gui = "Main" ? MainHwnd : (A_Gui = "Builder" ? BuilderHwnd : CfgHwnd))
Return

MinimizeMain:
    SaveWindowPos()
    Gui, Main:Hide
Return

MainGuiClose:
    SaveWindowPos()
    Gui, Main:Hide
Return

; ============================================================
;  TRAY HANDLERS
; ============================================================
ShowMainFromTray:
    Gui, Main:Show
    KeepWindowOnScreen(MainHwnd)
    WinActivate, BA Custom Control Box Remapper
Return

ToggleFromTray:
    ToggleRemap()
Return

OpenSettingsFolder:
    global ConfigDir
    Run, %ConfigDir%
Return

; ============================================================
;  TRIGGER FILE POLL  (reopen backup channel)
; ============================================================
CheckTriggerFile:
    if FileExist(TriggerFile) {
        FileRead, trigSignal, %TriggerFile%
        FileDelete, %TriggerFile%
        if (InStr(trigSignal, "on"))     ; reopened by a program
            TurnMappingOn()
        if (InStr(trigSignal, "show") || !InStr(trigSignal, "on")) {
            Gui, Main:Show
            KeepWindowOnScreen(MainHwnd)
            WinActivate, BA Custom Control Box Remapper
        }
    }
Return

; ============================================================
;  TOGGLE HOTKEY
; ============================================================
^F12::
    ToggleRemap()
Return

; ============================================================
;  MULLIGAN BUTTON  (v5.2.1)
;
;  The box's Mulligan button sends Ctrl+M itself.  On GSPro 4's
;  relief list (OB "YOUR OPTIONS", water "RELIEF OPTIONS") Ctrl+M
;  only highlights the Mulligan choice; the player still had to
;  press Enter (FN + Drop Ball).  Bruce's ruling (2026-11-23), the
;  safe version: Ctrl+M still goes to GSPro untouched and at once
;  (~ = pass-through), then one read of the panel corner; only when
;  Mulligan is a choice on that list does the box press its number
;  and Enter.  No list, or no Mulligan on it (mulligans off): nothing
;  more is sent, so Enter never takes a drop or rehit by mistake.
;  Mapping OFF, or GSPro not the active window: not watched at all.
;
;  v5.4.0 (Bruce on the bay, 2026-11-30).  "When the code is running
;  its like i have to hold or hit the mulligan alot of times even
;  when not in a hazard"; Ctrl+M on a keyboard "did work right away";
;  with the Remapper closed GSPro took the button "more often", not
;  always.  His box sends Ctrl and M in the same instant.  His ruling
;  that day, which replaces "untouched" above: the Remapper takes the
;  box's Ctrl+M and gives GSPro "a normal press that a normal person
;  would, so the game can see it - but it also can't take forever".
;    $^m (no ~): the box's own M is kept back; MulliganKey sends
;  GSPro a whole Ctrl+M (MulliganPress) - Ctrl down, 60 ms, M held
;  60 ms, both up - the press SendSecondaryKey has given every FN key
;  since v5.0, with a look at Ctrl before the M goes down.  It
;  goes out when the box has let go of its keys, so that the whole
;  press is this program's: at the end of a tap, after a quarter
;  second for a button that is held ("when I hold Mulligan, it seems
;  to work" - Bruce, on v5.3.1), and 60 ms after the last one for a
;  box that lets go in the same instant (it may send the key again
;  and again while held).  Ctrl first, then M, as a hand does it.
;  One press for one press: a held key's repeats and a burst of
;  Ctrl+M within 0.3 s are dropped.
;    NO #If on this hotkey (v5.3.0 had two): a hotkey under #If makes
;  Windows wait for the program's answer at every Ctrl+M, and the
;  program cannot answer while it copies the screen.  Whether that
;  cost the box its key was not shown - a test's key waits for that
;  answer, a box's does not - but nothing on this key waits now.
;    Mapping OFF (v5.4.1): the hotkey is switched off with the
;  mapping (MulliganHotkeySync) - Ctrl+M is the keyboard's own.
;    No GSPro, or the Remapper's own window in front: the key goes on
;  to whatever is in front, as the same normal press.
;    Another program in front (v5.3.0, a video on another screen):
;  GSPro is brought forward and gets the press; that program does not.
;    For support: the trace says how long the box held its keys, and
;  an M that arrives BEFORE its Ctrl (MulliganLoneM, ~*m: the key is
;  not touched, only written down) - a press no program can mend.
; ============================================================
#If
$^m::MulliganKey()
~*m::MulliganLoneM()

; ============================================================
;  BOX KEY HOTKEYS  (active only when RemapActive)
; ============================================================
#If (RemapActive)

$y::HandleBoxKeyDown("y")
$y Up::HandleBoxKeyUp("y")
$u::HandleBoxKeyDown("u")
$u Up::HandleBoxKeyUp("u")
$o::HandleBoxKeyDown("o")
$o Up::HandleBoxKeyUp("o")
$i::HandleBoxKeyDown("i")
$i Up::HandleBoxKeyUp("i")
$k::HandleBoxKeyDown("k")
$k Up::HandleBoxKeyUp("k")
$a::HandleBoxKeyDown("a")
$a Up::HandleBoxKeyUp("a")
$c::HandleBoxKeyDown("c")
$c Up::HandleBoxKeyUp("c")
$v::HandleBoxKeyDown("v")
$v Up::HandleBoxKeyUp("v")
$j::HandleBoxKeyDown("j")
$j Up::HandleBoxKeyUp("j")
$Left::HandleBoxKeyDown("Left")
$Left Up::HandleBoxKeyUp("Left")
$Right::HandleBoxKeyDown("Right")
$Right Up::HandleBoxKeyUp("Right")
$Up::HandleBoxKeyDown("Up")
$Up Up::HandleBoxKeyUp("Up")
$Down::HandleBoxKeyDown("Down")
$Down Up::HandleBoxKeyUp("Down")

LWin::return
RWin::return
Pause::return
#p::return
#u::return
#d::return

#If

; ============================================================
;  HELP WINDOW
; ============================================================
ShowQuickStart:
    Gui, Main:+OwnDialogs
    MsgBox, 64, BA Remapper - Quick Start, 1. Select Basic Secondary for the yellow functions printed on your box.`n`n2. Button Mapping turns ON by itself each time BA Remapper opens (the status above shows it).`n`n3. Tap a button for its white function. Hold Reset Aim (A) and press another button for its yellow function. FN + either club button gives Clear View (B).`n`n4. Want a different function? Choose Customize a Copy, open the Builder, click a button, choose its tap and FN actions, and Save. Test mode in the Builder shows what each button does. Export / Import copies a layout to another PC.`n`n5. Optional: use Current Profile at Windows Startup and check Start with Windows.`n`n6. For scramble play, check Auto-Pick Scramble Shot, choose a delay (start with 15 seconds), and check Show chosen card highlight and countdown. Return to GSPro: the green outline shows the planned pick. You can still use any GSPro Select (older GSPro: USE) button yourself.`n`nOn GSPro 4's water / OB relief list, the scramble cards and SCOUT (Shot Cam) the cheat sheet comes up by itself and the buttons work without FN. Screen Guide... shows those three screens with a picture and what each button does there; most people keep the Basic layout.`n`nCtrl+F12 turns button mapping on/off. Scramble Auto-Pick has its own checkbox. Exit fully quits; closing the window keeps the app in the tray.
Return

ShowHelp:
    if WinExist(HelpWinTitle) {
        WinActivate
        Return
    }
    Gui, Help:Destroy
    Gui, Help:New, +AlwaysOnTop, %HelpWinTitle%
    Gui, Help:Color, 1a1a2e
    Gui, Help:Font, s14 cWhite Bold, Segoe UI
    Gui, Help:Add, Text, x20 y10 w460 Center, BA Custom Control Box Remapper

    Gui, Help:Font, s10 cCCCCCC Normal, Segoe UI

    helpText =
    (LTrim
    HOW IT WORKS
    Your control box sends keystrokes (y, u, i, etc) like a
    normal keyboard.  When mapping is ON, BARemapper intercepts
    those keystrokes and can replace them with anything you
    configure - a different key, a mouse click, or a "secondary"
    action when you hold the FN button.

    FN BUTTON (default: Reset Aim / A)
    - Tap A alone -> sends Aim Reset (normal)
    - Hold A + press another button -> secondary action
    - You can change which button is FN in the Builder

    SECONDARY FUNCTIONS (set in Builder)
    GSPro Hotkey: FN + button sends a keyboard key
      (includes Select Shot 1-4 for scrambles)
    Smart Click (OCR): for GSPro 4's relief list - the box
      reads the list and presses GSPro's own keys.  Actions:
      Move Forward, Move Back, Next Option, Drop Ball / Rehit
      OB Rehit.  Needs Windows 10 or 11 and GSPro 4.
    Taught Screen Click: FN + button clicks a fixed spot
      you captured (the old way - still available).
    GSPro 4 relief list (RELIEF OPTIONS / YOUR OPTIONS at
      the top left): the same buttons press GSPro's own
      keys - OB Rehit = Rehit's number + Enter, Drop Ball /
      Rehit = Enter, Next Option = the next number, Move
      Forward / Back = F / B (Flag Line picked).  Anything
      else: use the mouse or keyboard.

    YOUR OWN LAYOUT (v5.2.0, Customize a Copy first)
    Click a button in the Builder:
      Tap alone: keep the box print, pick a key, or a
        custom key / combo.  A * on the button = custom tap.
      Hold FN: GSPro Hotkey (list or custom key / combo),
        Smart Click, Key Sequence (up to 4 keys with a
        pause), Taught Screen Click or None.
      Smart Click also has GSPro 4 relief-list actions:
        Choice 1 / 2 / 3 + Enter, Lateral Drop / Flag Line /
        Mulligan + Enter, Rotate Left / Right, Zoom In / Out,
        Recenter.
    Test mode (Builder): press box buttons, the Builder
      shows what each one does - nothing is sent.
    Layout check (Builder, bottom line): anything worth a
      look; click it for details.
    Export / Import Profile (Builder): a .baprofile file to
      copy a layout to another PC.  Imports are checked: a
      profile can only press keys, anything else is off.
    FN cheat sheet (main window checkbox): hold FN in GSPro
      and a picture of the box with each button's yellow
      function for the current profile shows.  Size and
      Place... (main window) shows it over GSPro: slide the
      size, drag it where you want it, then Lock it in.
      On GSPro 4's relief list it follows the screen: the
      top line shows the choice picked and each button says
      what it does for it (ENTER: FLAG LINE, NEXT: 3 REHIT,
      CLOSER / FURTHER BACK with Flag Line picked).
    Screen watch (5.3.0, main window checkboxes): on GSPro 4's
      relief list (water / OB) and on the scramble cards the
      sheet comes up by itself and the buttons work WITHOUT
      FN.  Relief: Aim Right takes the choice, Aim Left goes to
      the next, Tee Left rehits, Aim Up / Down move a Flag Line
      drop.  Scramble: Reset Aim (tap) / Tee Left / Tee Right /
      Shot Cam pick card 1-4 (GSPro shows that ball), Aim Right
      takes it; Auto-Pick takes the box's card at zero.  FN +
      Club is still Clear View.  A quick pixel look finds the
      screen (no screen reading until it shows up).
    SCOUT (press Shot Cam / J in GSPro): GSPro's SCOUT bar works
      from the box WITHOUT FN.  Tee Left / Right turn (Q / E),
      Club Up / Down zoom (mouse wheel), Putt goes to the pin
      (W), Flyover = Grid (G), Heat Map = Cancel (Esc), Reset
      Aim = Reset (A), Shot Cam = Aim Here (J), the arrows move
      the target.  Hold FN and the buttons do their FN jobs.

    SCREEN GUIDE (main window button, or the Builder)
    Shows a real GSPro picture of each screen the box follows
    (relief list, scramble cards, SCOUT), when it comes up and
    what each button does there right now.  Most people keep
    the Basic layout - nothing to set.

    YOUR OWN LAYOUT PER SCREEN (Customize a Copy first)
    In the Builder pick a screen in SCREEN: under the box
      picture.  The Screen Guide opens beside it with that
      screen's picture.  Click a button and pick its job there
      from the list, "Own key" to send its normal key, or
      "Nothing on this screen".
    Use Basic Layout puts that screen back to the Basic layout.
    Back on "Play: tap and FN" the Builder shows the normal
      tap and FN jobs again.

    YOUR OWN LABELS (Customize a Copy first)
    The cheat sheet names each job by itself.  To use your own
      words (up to 17 letters): for an FN job, type it in "Label
      on the cheat sheet" in the button's window; on a screen,
      click the button and pick "Label on the sheet ..." at the
      bottom of the list.  Empty = the automatic name again.  A
      label only names the job - what is sent stays the same.
      A new job for the button takes its old label off.
    The layout check warns if a screen loses something it
      needs (a scramble card, taking the card, Enter on the
      relief list).  Export / Import Profile carries screens.

    BUILT-IN PRESET: "Basic Secondary"
    QUICK START: pick "Basic Secondary" in the profile dropdown and the
    yellow print on your control box just works - zero
    programming: Clear View on Club Down (and Club Up), OB
    Rehit on Tee Left, Move Forward/Back on Aim Up/Down, Next Option on
    Aim Left, Drop Ball / Rehit on Aim Right.  Not printed on the
    box, shown on the cheat sheet: Green Grid on Tee Right and
    Club Throw (Shift+C) on Heat Map.
    Basic Secondary is locked - it cannot be edited, reset,
    or renamed, so it always works exactly like the print on
    the box. To customize, choose Customize a Copy. This keeps
    every working function in your own editable profile.
    New Blank starts with no secondary functions.
    Restore resets the built-in preset only.

    AUTO-PICK SCRAMBLE
    Turn on the checkbox on the main window and BARemapper
    watches for GSPro's scramble shot-select cards the whole
    time it is running.  After your chosen delay (5-20s) it picks
    the best ball automatically by pressing its shot key.
    It reads the cards over and over while the countdown runs,
    so the pick is ready the moment it reaches zero.
    Balls hitting the FEWEST strokes are considered first -
    a 2nd-shot ball always beats a closer 3rd-shot ball from
    a penalty drop.  Among those, a ball on the GREEN always
    wins; otherwise the shortest distance.  The lie is not
    judged: if the group wants a longer ball from a better
    lie than one in the woods, pick it yourself before the
    countdown ends.  Pick manually any time - if the cards close,
    the countdown just cancels.  If the cards cannot be
    read, it does nothing and lets you choose.
    HOW TO SHOW THE CHOICE
    Check "Auto-Pick Scramble Shot", choose a delay (start
    with 15 seconds), and check "Show chosen card highlight
    and countdown". Return to GSPro and keep it active.
    A green outline shows the planned card. The panel below
    shows card number, distance, lie, shot, reason and time.
    The choice can update as additional reads vote.
    ' or prime means feet; " or double-prime means inches.
    14' 7" is fourteen feet, seven inches. Unmarked numbers
    are feet on GREEN and yards elsewhere; FRINGE is not GREEN.
    Click any GSPro Select (USE) button to choose differently
    before zero. The outline/panel let clicks pass through.
    "Reading Cards" means no readable preview; "Checking"
    means it is confirming or reading again at zero.
    No readable decision? Pick manually.
    Moving/resizing GSPro hides an old outline until a new
    read. An inactive/minimized game also hides the preview.
    Turn this feedback off with the
    "Show chosen card highlight and countdown" checkbox if you prefer.
    These settings apply to ALL profiles.
    Auto-Pick runs independently of Button Mapping ON/OFF.
    Turning off the highlight hides visuals; uncheck Auto-Pick
    itself to stop automatic choices.
    Full offline guide: Start menu -> BA Remapper How To
    (portable users: HOW_TO_USE.txt beside the EXE).

    PROFILES
    Each profile is its own .ini file in the profiles folder.
    Use the dropdown to switch.  Every change auto-saves.
    The [BOOT] tag marks your Windows Startup Profile - auto-loaded
    when "Start with Windows" is checked.

    "START WITH WINDOWS"
    When checked, a shortcut named BARemapper.lnk is placed
    in your Windows Startup folder.  See it yourself: press
    Win+R, type  shell:startup  and press Enter.  On login,
    Windows runs the shortcut, which loads your Boot Profile,
    turns mapping ON, and hides to the tray.  The shortcut
    re-points itself to the current .exe location on every
    launch, so moving the app never breaks boot.

    OPENED BY ANOTHER PROGRAM (e.g. a BayLauncher game card)
    Same as Windows startup: Boot Profile, mapping ON, tray
    only.  Opened by you from the desktop or Start menu, the
    window shows - also with mapping ON.

    FACTORY RESET / REMOVAL
    Factory Reset is a separate, advanced action that removes
    profiles, settings and Start with Windows, then exits.
    It offers a backup first. Use the Windows uninstaller to
    remove an installed app; for a portable copy, uncheck
    Start with Windows before deleting its exe.

    WHERE ARE MY FILES?
    The "Files are saved at" line on the main window shows the
    exact path.  Click "Open Folder" to open it in Explorer.

    TIPS
    - Ctrl+F12 toggles mapping ON/OFF system-wide
    - Ctrl+M (Mulligan) works as normal; on GSPro 4's relief
      list it also takes the Mulligan (its number, then Enter)
      when Mulligan is one of the choices
    - Double-click the .exe anytime to reopen the GUI
    - Click the tray icon to reopen the GUI
    - Minimize to Tray keeps mapping running; Exit fully quits
    )

    Gui, Help:Add, Edit, x20 y40 w460 h450 ReadOnly -WantReturn, %helpText%
    Gui, Help:Font, s10 c000000 Normal, Segoe UI
    Gui, Help:Add, Button, x180 y500 w140 h35 gHelpClose, Got It
    Gui, Help:Show, w500 h550
Return

HelpClose:
HelpGuiClose:
    Gui, Help:Destroy
Return

ShowFactoryReset:
    if (IsConfigDialogOpen())
        Return
    Gui, Main:+Disabled
    Gui, Factory:New, +OwnerMain +AlwaysOnTop, BA Remapper - Factory Reset
    Gui, Factory:Font, s10, Segoe UI
    Gui, Factory:Add, Text, x20 y15 w420 h120, Factory reset removes all profiles, preferences and the Start with Windows shortcut, then exits the app. The program itself and diagnostic logs stay.`n`nTo correct an OCR click position, Cancel and use Reset Smart Click Spots instead.
    Gui, Factory:Add, Checkbox, x20 y145 w420 h40 vFactoryBackup Checked, Back up profiles and settings before factory reset
    Gui, Factory:Add, Button, x20 y202 w195 h32 gFactoryConfirm, Factory Reset and Exit
    Gui, Factory:Add, Button, x240 y202 w195 h32 gFactoryCancel Default, Cancel
    Gui, Factory:Show, w455 h255
Return

FactoryConfirm:
    Gui, Factory:Submit, NoHide
    if (FactoryBackup) {
        backupRoot := ConfigDir . " Backups"
        backupDir := backupRoot . "\" . A_Now . "-" . A_TickCount
        try {
            FileCreateDir, %backupRoot%
            FileCopyDir, %ConfigDir%, %backupDir%, 0
            if (ErrorLevel)
                throw Exception("Backup failed")
        } catch backupError {
            Gui, Factory:+OwnDialogs
            MsgBox, 48, Backup Failed, Could not back up the settings. Nothing has been reset. Choose Cancel to keep using the app.
            Return
        }
    }
    DoCleanup()
Return

FactoryCancel:
FactoryGuiClose:
FactoryGuiEscape:
    Gui, Main:-Disabled
    Gui, Factory:Destroy
Return

; ============================================================
;  BUILDER GUI
;
;  All changes auto-save the moment you make them.  No
;  "Save & Close" needed.  Just configure and close.
; ============================================================
; ------------------------------------------------------------
;  v5.2.0 subroutines (kept after the auto-execute section so
;  startup never runs into them)
; ------------------------------------------------------------
BuilderCheckDetails:
    notes := ProfileCheck()
    if (!notes.MaxIndex())
        Return
    t := ""
    for i, n in notes
        t .= "- " . n . "`n"
    Gui, Builder:+OwnDialogs
    MsgBox, 64, Layout Check - %ActiveProfile%, %t%
Return

CheatShow:
    if (FnIsDown) {
        CheatDraw()
        if (CheatVisible)
            SetTimer, CheatTick, 250
    }
Return

BuilderRepaint:
    if (BuilderHwnd && DllCall("IsWindow", "Ptr", BuilderHwnd))
        DllCall("RedrawWindow", "Ptr", BuilderHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185)
Return

; A SCOUT button is held (see ScoutHoldStart).
ScoutHoldTick:
    ScoutHoldStep()
Return

ScreenWatchTick:
    swBusy0 := OcrBusySince, swT0 := 0, swT1 := 0
    DllCall("QueryPerformanceCounter", "Int64*", swT0)
    try {
        ScreenWatchStep()
    } catch appErr {
        LogAppError("ScreenWatch", appErr)
    }
    DllCall("QueryPerformanceCounter", "Int64*", swT1)
    if (OcrBusySince = swBusy0)     ; (a look that made a read is long by design)
        ScreenWatchNoteTime(swT0, swT1)
    ; Right after a choice was taken the screen is about to close:
    ; look every 150 ms for a moment (two looks without it and the
    ; sheet is gone), then back to the easy pace.
    if (ScreenWatchFast > 0) {
        ScreenWatchFast -= 1
        SetTimer, ScreenWatchTick, % ScreenWatchFast > 0 ? 150 : 400
    }
Return

; FN let go on a screen that keeps the sheet up: same sheet, now
; saying what the buttons do without FN.
CheatAfterFn:
    if (FnIsDown)
        Return
    if (CheatAutoWanted()) {
        CheatDraw()
        if (CheatVisible)
            SetTimer, CheatTick, 250
    } else {
        CheatHide()
    }
Return

; AIM right while Auto-Pick was reading the cards: take the box's
; card once that read is done, unless Auto-Pick already picked.
ScrambleBoxTakeLater:
    if (ScrambleBusy) {
        SetTimer, ScrambleBoxTakeLater, -60
        Return
    }
    sbtCards := ScrambleBoxCardsNow()
    if (ScrambleBoxPending && IsObject(sbtCards))
        ScrambleBoxTake(ScrambleBoxPending, sbtCards)
    ScrambleBoxPending := 0
Return

CheatTick:
    CheatTickLast := A_TickCount
    if (!CheatVisible || !(FnIsDown || CheatAutoWanted())) {
        CheatHide()
        Return
    }
    if (!GsproShown(CheatShownFor)) {
        CheatHide()
        Return
    }
    ; Follow GSPro 4's relief list: the FN-down read lands after the
    ; sheet was drawn, the player picks another choice (box, number
    ; key or mouse), or the list closes - redraw for what is up now.
    ; (A new state must be seen on two ticks in a row, so a frame of
    ; GSPro's own redraw never makes the sheet flicker.)
    if (CheatAdjusting)
        Return
    cheatNowKey := CheatStateKey()
    ; The watch has the relief list up but its read is being renewed
    ; (after Enter): keep what is shown instead of a flash of the
    ; normal sheet.
    if (cheatNowKey = "off" && !FnIsDown && CheatAutoWanted()) {
        CheatPendingKey := ""
        Return
    }
    if (cheatNowKey = CheatShownKey) {
        CheatPendingKey := ""
    } else if (cheatNowKey = CheatPendingKey) {
        CheatPendingKey := ""
        CheatDraw()
        if (CheatVisible)
            SetTimer, CheatTick, 250
    } else {
        CheatPendingKey := cheatNowKey
    }
Return

BuilderExport:
    if (IsConfigDialogOpen())
        Return
    Gui, Builder:+OwnDialogs
    expDefault := A_Desktop . "\" . ActiveProfile . ".baprofile"
    FileSelectFile, expFile, S16, %expDefault%, Export "%ActiveProfile%", BA Remapper profile (*.baprofile)
    if (ErrorLevel || expFile = "")
        Return
    if (!RegExMatch(expFile, "i)\.baprofile$"))
        expFile .= ".baprofile"
    if (ExportProfile(ActiveProfile, expFile))
        GuiControl, Builder:, BuilderStatus, % "Exported """ . ActiveProfile . """ to " . expFile
    else
        MsgBox, 48, Export Failed, The profile could not be written to that file.
Return

BuilderImport:
    if (IsConfigDialogOpen())
        Return
    Gui, Builder:+OwnDialogs
    FileSelectFile, impFile, 3, %A_Desktop%, Import a BA Remapper profile, BA Remapper profile (*.baprofile; *.ini)
    if (ErrorLevel || impFile = "")
        Return
    impRes := ImportProfileFile(impFile)
    if (impRes.HasKey("error")) {
        MsgBox, 48, Import Failed, % impRes.error
        Return
    }
    SaveProfile(ActiveProfile)
    ActiveProfile := impRes.name
    LoadProfile(ActiveProfile)
    SaveSettings()
    RefreshProfileDropdown()
    RefreshBuilderIfOpen()
    impMsg := "Imported as """ . impRes.name . """ and switched to it."
    for i, n in impRes.notes
        impMsg .= (i = 1 ? "`n`nChecked and changed:`n" : "`n") . "- " . n
    MsgBox, 64, Profile Imported, %impMsg%
Return

ShowBuilder:
    if (IsConfigDialogOpen())
        Return
    if WinExist(BuilderWinTitle) {
        KeepWindowOnScreen(BuilderHwnd)
        WinActivate
        Return
    }
    Gui, Builder:Destroy
    Gui, Builder:New, +AlwaysOnTop +HwndBuilderHwnd +Resize +MinSize480x300 +0x300000, %BuilderWinTitle%
    Gui, Builder:Color, 1c1c1c   ; near-black, like the physical box

    Gui, Builder:Font, s16 cWhite Bold, Segoe UI
    Gui, Builder:Add, Text, x20 y10 w940 Center, BA CUSTOM PRODUCTS
    Gui, Builder:Font, s10 cC8E6C2 Normal, Segoe UI
    Gui, Builder:Add, Text, x20 y40 w940 Center vBuilderSubtitle, Button Builder  -  Profile: %ActiveProfile%  (auto-saves)

    ; FN selector row
    Gui, Builder:Font, s10 cFFFF00 Bold, Segoe UI
    Gui, Builder:Add, Text, x280 y68 w110 Right, FN BUTTON:
    Gui, Builder:Font, s10 c000000 Normal, Segoe UI
    fnList := "Reset Aim (A)|Heat Map (Y)|Putt (U)|Flyover (O)|Club Up (I)|Club Down (K)|Tee Left (C)|Tee Right (V)|Shot Cam (J)"
    fnDefault := "Reset Aim (A)"
    for dispName, bId in FnChoiceMap {
        if (bId = FnButtonId)
            fnDefault := dispName
    }
    Gui, Builder:Add, DropDownList, x400 y65 w200 vFnChoice gOnFnChange, %fnList%
    GuiControl, Builder:ChooseString, FnChoice, %fnDefault%
    Gui, Builder:Font, s9 cFFD400 Normal, Segoe UI
    Gui, Builder:Add, Text, x20 y65 w250 h30 vBuilderLockNote,
    Gui, Builder:Font, s9 c000000 Normal, Segoe UI
    Gui, Builder:Add, Button, x710 y62 w240 h29 gOnCopyProfile, Customize a Copy

    Gui, Builder:Add, Text, x30 y98 w920 0x10

    ; --------------------------------------------------------
    ;  v5.3.0: the Builder is the box itself - the same top-down
    ;  picture of the V2.5 as the cheat sheet.  Each round button
    ;  is a click spot (its tap key printed on it), and its job
    ;  with FN is printed in yellow where the sheet prints it.
    ; --------------------------------------------------------
    BldPicX := 80, BldPicY := 104, BldPicW := 800, BldPicH := 552
    if (FileExist(BoxPicPath))
        Gui, Builder:Add, Picture, x%BldPicX% y%BldPicY% w%BldPicW% h%BldPicH% vBuilderBoxPic, %BoxPicPath%
    else
        Gui, Builder:Add, Progress, x%BldPicX% y%BldPicY% w%BldPicW% h%BldPicH% Background26283F Disabled vBuilderBoxPic
    bldLay := CheatPicLayout()
    bldBtns := [["mulligan", "BtnMulligan", "", "Ctrl+M"], ["heatmap", "BtnHeatmap", "SecHeatmap", "Y"], ["putt", "BtnPutt", "SecPutt", "U"]
        , ["flyover", "BtnFlyover", "SecFlyover", "O"], ["clubup", "BtnClubup", "SecClubup", "I"], ["up", "BtnUp", "SecUp", "Up"]
        , ["left", "BtnLeft", "SecLeft", "Left"], ["right", "BtnRight", "SecRight", "Right"], ["clubdown", "BtnClubdown", "SecClubdown", "K"]
        , ["down", "BtnDown", "SecDown", "Down"], ["resetaim", "BtnResetaim", "SecResetaim", "A"], ["teeleft", "BtnTeeleft", "SecTeeleft", "C"]
        , ["teeright", "BtnTeeright", "SecTeeright", "V"], ["shotcam", "BtnShotcam", "SecShotcam", "J"]]
    bldR := Round(BldPicW * 0.0557)
    for i, bb in bldBtns {
        t := bldLay[bb[1]]
        bx := BldPicX + Round(BldPicW * t[1] / 1000) - bldR, by := BldPicY + Round(BldPicH * t[2] / 1000) - bldR, bd := 2 * bldR
        Gui, Builder:Font, s10 c303030 Bold, Segoe UI
        ctl := bb[2], lbl := bb[1]
        if (lbl = "mulligan")
            Gui, Builder:Add, Text, x%bx% y%by% w%bd% h%bd% Center +0x200 BackgroundTrans Disabled v%ctl%, % bb[4]
        else
            Gui, Builder:Add, Text, x%bx% y%by% w%bd% h%bd% Center +0x200 BackgroundTrans g%ctl% v%ctl%, % bb[4]
        if (bb[3] != "") {
            sw := Round(BldPicW * t[6] / 1000), sh := 20
            ax := BldPicX + Round(BldPicW * t[3] / 1000), ay := BldPicY + Round(BldPicH * t[4] / 1000) - sh // 2
            sx := (t[5] = "l") ? ax : (t[5] = "r") ? ax - sw : ax - sw // 2
            sal := (t[5] = "l") ? "Left" : (t[5] = "r") ? "Right" : "Center"
            Gui, Builder:Font, s9 cFFD400 Bold, Segoe UI
            sc := bb[3]
            Gui, Builder:Add, Text, x%sx% y%ay% w%sw% h%sh% %sal% BackgroundTrans v%sc%,
        }
    }
    ; v5.4.1: which screen the box shows - play (tap and FN) or the
    ; jobs on the relief list, the scramble cards or SCOUT
    BuilderScreen := "play"
    Gui, Builder:Font, s10 cFFFF00 Bold, Segoe UI
    Gui, Builder:Add, Text, x80 y663 w70, SCREEN:
    Gui, Builder:Font, s9 c000000 Normal, Segoe UI
    Gui, Builder:Add, DropDownList, x152 y659 w250 vBuilderScreenChoice gOnBuilderScreen, % BuilderScreenList()
    GuiControl, Builder:Choose, BuilderScreenChoice, 1
    Gui, Builder:Add, Button, x410 y658 w150 h26 vBuilderScreenBasic gOnBuilderScreenBasic, Use Basic Layout
    Gui, Builder:Add, Button, x568 y658 w120 h26 gShowScreenGuide, Screen Guide
    Gui, Builder:Font, s8 cAAAAAA Normal, Segoe UI
    Gui, Builder:Add, Text, x696 y657 w270 h30 vBuilderScreenHint, % BuilderScreenHintText()

    ; Bottom action buttons
    Gui, Builder:Font, s10 c000000 Bold, Segoe UI
    Gui, Builder:Add, Button, x40 y684 w150 h40 gBuilderImport, Import Profile...
    Gui, Builder:Add, Button, x200 y684 w150 h40 gBuilderExport, Export Profile...
    Gui, Builder:Font, s9 cFFFFFF Normal, Segoe UI
    BuilderTestMode := false
    Gui, Builder:Add, Checkbox, x370 y690 w230 h30 vBuilderTest gOnBuilderTest, Test mode: press box buttons, see what they do (nothing sent)
    Gui, Builder:Font, s10 c000000 Bold, Segoe UI
    Gui, Builder:Add, Button, x620 y684 w150 h40 gBuilderReset vBuilderResetBtn, Reset Profile
    Gui, Builder:Add, Button, x780 y684 w150 h40 gBuilderClose, Close

    Gui, Builder:Font, s9 cC8E6C2 Normal, Segoe UI
    Gui, Builder:Add, Text, x20 y734 w940 Center vBuilderStatus, Click a button on the box to set its jobs  -  yellow = its FN job  -  auto-saves
    Gui, Builder:Font, s9 cFFD400 Normal, Segoe UI
    Gui, Builder:Add, Text, x20 y758 w940 Center vBuilderCheck gBuilderCheckDetails, Layout check: OK

    UpdateBuilderLabels()
    RefreshBuilderPresetControls()
    WinGetPos, bx, by, , , ahk_id %MainHwnd%
    ShowSettingsWindow("Builder", BuilderHwnd, 980, 794, false, bx, by)
Return

; v5.4.1: the Builder's screen choice
OnBuilderScreen:
    Gui, Builder:Submit, NoHide
    BuilderScreen := BuilderScreenFromChoice(BuilderScreenChoice)
    UpdateBuilderLabels()
    RefreshBuilderPresetControls()
    GuiControl, Builder:, BuilderScreenHint, % BuilderScreenHintText()
    ; the screen itself, so it is clear where this layout comes up
    if (BuilderScreen != "play")
        ScreenGuideShow(BuilderScreen)
    else if (ScrGuideHwnd)
        Gosub, ScrGuideClose
Return

OnBuilderScreenBasic:
    if (BuilderScreen = "play" || IsPresetProfile(ActiveProfile))
        Return
    ScreenUseBasic(BuilderScreen)
    GuiControl, Builder:, BuilderStatus, % ScreenTitle(BuilderScreen) . ": back to the Basic layout (saved)"
Return

; a job picked in the screen-job menu
ScreenMenuPick:
    if (!ScreenMenuMap.HasKey(A_ThisMenuItem))
        Return
    if (ScreenMenuMap[A_ThisMenuItem] = "@label")
        ScreenLabelAsk(BuilderScreen, ScreenMenuBtn)
    else
        ScreenJobSet(BuilderScreen, ScreenMenuBtn, ScreenMenuMap[A_ThisMenuItem])
Return

ScreenMenuNoop:
Return

OnBuilderTest:
    Gui, Builder:Submit, NoHide
    BuilderTestMode := BuilderTest ? true : false
    TestFnDown := false
    GuiControl, Builder:, BuilderStatus, % BuilderTestMode ? "TEST MODE: press any box button (FN too) - the Builder shows what it does, nothing is sent" : "Test mode off"
Return

OnFnChange:
    Gui, Builder:Submit, NoHide
    if (IsPresetProfile(ActiveProfile)) {
        for revName, revId in FnChoiceMap {
            if (revId = FnButtonId) {
                GuiControl, Builder:ChooseString, FnChoice, %revName%
                break
            }
        }
        GuiControl, Builder:, BuilderStatus, %ActiveProfile% is a built-in preset - create a new profile to customize
        Return
    }
    if (FnChoiceMap.HasKey(FnChoice)) {
        FnButtonId := FnChoiceMap[FnChoice]
        if (BtnPrimary.HasKey(FnButtonId))
            FnSendKey := BtnPrimary[FnButtonId]
        ; Auto-save
        SaveProfile(ActiveProfile)
        UpdateBuilderLabels()
        GuiControl, Builder:, BuilderStatus, FN button changed to: %FnChoice%  (saved)
    }
Return

; ============================================================
;  BUILDER BUTTON HANDLERS - open the per-button config dialog
; ============================================================
BtnHeatmap:
    ConfigButton("heatmap", "HEAT MAP", "Y")
Return

BtnPutt:
    ConfigButton("putt", "PUTT", "U")
Return

BtnFlyover:
    ConfigButton("flyover", "FLYOVER", "O")
Return

BtnClubup:
    ConfigButton("clubup", "CLUB UP", "I")
Return

BtnLeft:
    ConfigButton("left", "AIM LEFT", "Left Arrow")
Return

BtnUp:
    ConfigButton("up", "AIM UP", "Up Arrow")
Return

BtnRight:
    ConfigButton("right", "AIM RIGHT", "Right Arrow")
Return

BtnResetaim:
    ConfigButton("resetaim", "RESET AIM", "A")
Return

BtnDown:
    ConfigButton("down", "AIM DOWN", "Down Arrow")
Return

BtnTeeleft:
    ConfigButton("teeleft", "TEE LEFT", "C")
Return

BtnTeeright:
    ConfigButton("teeright", "TEE RIGHT", "V")
Return

BtnShotcam:
    ConfigButton("shotcam", "SHOT CAM", "J")
Return

BtnClubdown:
    ConfigButton("clubdown", "CLUB DOWN", "K")
Return

; ============================================================
;  CONFIGURE SECONDARY
;  Every successful configuration auto-saves the profile.
; ============================================================
ConfigButton(btnIdVal, displayName, primaryKey) {
    global ConfiguringBtnId, ConfiguringDisplayName, SecType, SecValue, SecX, SecY
    global GSProActions, GSProNameMap, GSProKeyMap, GSProCustomEntry, ActiveProfile
    global OcrActionList, OcrActionName, OcrActionByName, ProfPrimary
    global CfgTypeKey, CfgTypeOcr, CfgTypeSeq, CfgTypeClick, CfgTypeNone
    global CfgKeyChoice, CfgKeyCustom, CfgOcrChoice, CfgClickPos, CfgCapturedX, CfgCapturedY
    global CfgSeq1, CfgSeq2, CfgSeq3, CfgSeq4, CfgSeqPause, CfgTapChoice, CfgTapCustom
    global CfgPreview, CfgCaptureBtn, CfgTapDefault, CfgLabel
    global FnButtonId, ConfiguringProfile, CfgHwnd
    if (IsConfigDialogOpen())
        return
    if (IsPresetProfile(ActiveProfile)) {
        Gui, Builder:+OwnDialogs
        MsgBox, 64, Built-In Preset, "%ActiveProfile%" is read only. Choose Customize a Copy to keep its functions and edit your own version.
        Return
    }
    global BuilderScreen
    if (BuilderScreen != "" && BuilderScreen != "play") {
        ScreenJobMenu(btnIdVal)
        Return
    }
    if (btnIdVal = FnButtonId) {
        Gui, Builder:+OwnDialogs
        MsgBox, 64, FN Button, This is your FN modifier. Tap it alone for its normal action, or hold it with another button for that button's secondary.`n`nChoose a different FN button above if you want to give this button a secondary.
        return
    }
    ConfiguringBtnId := btnIdVal
    ConfiguringDisplayName := displayName
    ConfiguringProfile := ActiveProfile

    curType := SecType.HasKey(btnIdVal) ? SecType[btnIdVal] : "none"
    curVal  := SecValue.HasKey(btnIdVal) ? SecValue[btnIdVal] : ""
    CfgCapturedX := SecX.HasKey(btnIdVal) ? SecX[btnIdVal] : 0
    CfgCapturedY := SecY.HasKey(btnIdVal) ? SecY[btnIdVal] : 0
    CfgTapDefault := "Box print: " . displayName . " (" . primaryKey . ")"
    keyList := GSProActions . "|" . GSProCustomEntry
    tapList := CfgTapDefault . "|" . SubStr(GSProActions, 6) . "|" . GSProCustomEntry   ; drops "None|"

    Gui, Cfg:Destroy
    Gui, Main:+Disabled
    Gui, Builder:+Disabled
    Gui, Cfg:New, +AlwaysOnTop +OwnerBuilder +HwndCfgHwnd +Resize +MinSize300x220 +0x300000, %displayName% - Button Setup
    Gui, Cfg:Color, 1a1a2e
    Gui, Cfg:Font, s11 cWhite Bold, Segoe UI
    Gui, Cfg:Add, Text, x15 y10 w430, %displayName%

    ; ---- Tap alone (white print) ----
    Gui, Cfg:Font, s10 cWhite Normal, Segoe UI
    Gui, Cfg:Add, Text, x15 y40 w90, Tap alone:
    Gui, Cfg:Font, s9 c000000 Normal, Segoe UI
    Gui, Cfg:Add, DropDownList, x105 y37 w325 vCfgTapChoice gCfgAnyChanged, %tapList%
    Gui, Cfg:Add, Hotkey, x105 y67 w160 vCfgTapCustom gCfgAnyChanged
    Gui, Cfg:Font, s8 cAAAAAA Normal, Segoe UI
    Gui, Cfg:Add, Text, x275 y70 w160, custom tap: click, press the key
    Gui, Cfg:Add, Text, x15 y100 w430 0x10

    ; ---- Hold FN + this button (yellow print) ----
    Gui, Cfg:Font, s10 cFFD400 Bold, Segoe UI
    Gui, Cfg:Add, Text, x15 y110 w430, Hold FN + %displayName%:
    Gui, Cfg:Font, s10 cWhite Normal, Segoe UI
    Gui, Cfg:Add, Radio, x15 y136 w430 vCfgTypeKey gCfgTypeChanged Group, GSPro Hotkey - one key or combo
    Gui, Cfg:Font, s9 c000000 Normal, Segoe UI
    Gui, Cfg:Add, DropDownList, x35 y160 w395 vCfgKeyChoice gCfgKeyChanged, %keyList%
    Gui, Cfg:Add, Hotkey, x35 y190 w160 vCfgKeyCustom gCfgKeyChanged
    Gui, Cfg:Font, s8 cAAAAAA Normal, Segoe UI
    Gui, Cfg:Add, Text, x205 y193 w230, custom key: click, press the key or combo

    Gui, Cfg:Font, s10 cWhite Normal, Segoe UI
    Gui, Cfg:Add, Radio, x15 y224 w430 vCfgTypeOcr gCfgTypeChanged, Smart Click - GSPro relief menu / GSPro 4 relief list
    Gui, Cfg:Font, s9 c000000 Normal, Segoe UI
    Gui, Cfg:Add, DropDownList, x35 y248 w395 R16 vCfgOcrChoice gCfgOcrChanged, %OcrActionList%

    Gui, Cfg:Font, s10 cWhite Normal, Segoe UI
    Gui, Cfg:Add, Radio, x15 y284 w430 vCfgTypeSeq gCfgTypeChanged, Key Sequence - up to 4 keys in a row
    Gui, Cfg:Font, s9 c000000 Normal, Segoe UI
    Gui, Cfg:Add, DropDownList, x35 y308 w195 vCfgSeq1 gCfgSeqChanged, %GSProActions%
    Gui, Cfg:Add, DropDownList, x235 y308 w195 vCfgSeq2 gCfgSeqChanged, %GSProActions%
    Gui, Cfg:Add, DropDownList, x35 y338 w195 vCfgSeq3 gCfgSeqChanged, %GSProActions%
    Gui, Cfg:Add, DropDownList, x235 y338 w195 vCfgSeq4 gCfgSeqChanged, %GSProActions%
    Gui, Cfg:Font, s9 cCCCCCC Normal, Segoe UI
    Gui, Cfg:Add, Text, x35 y373 w140, Pause between keys:
    Gui, Cfg:Font, s9 c000000 Normal, Segoe UI
    Gui, Cfg:Add, DropDownList, x180 y369 w110 vCfgSeqPause gCfgSeqChanged, 100 ms|200 ms|300 ms|500 ms|800 ms

    Gui, Cfg:Font, s10 cWhite Normal, Segoe UI
    Gui, Cfg:Add, Radio, x15 y406 w430 vCfgTypeClick gCfgTypeChanged, Taught Screen Click - a fixed position you capture
    Gui, Cfg:Font, s9 c000000 Normal, Segoe UI
    Gui, Cfg:Add, Button, x35 y430 w150 h26 gCfgCapture vCfgCaptureBtn, Capture Position
    Gui, Cfg:Font, s9 cCCCCCC Normal, Segoe UI
    Gui, Cfg:Add, Text, x195 y434 w235 vCfgClickPos, (none captured)

    Gui, Cfg:Font, s10 cWhite Normal, Segoe UI
    Gui, Cfg:Add, Radio, x15 y468 w430 vCfgTypeNone gCfgTypeChanged, None - no FN function
    Gui, Cfg:Font, s10 cFFD400 Normal, Segoe UI
    Gui, Cfg:Add, Text, x15 y498 w430 h48 vCfgPreview,

    ; v5.4.1: the FN job's own label (blank = the automatic name)
    Gui, Cfg:Font, s9 cFFD400 Normal, Segoe UI
    Gui, Cfg:Add, Text, x15 y552 w235, Label on the cheat sheet (optional):
    Gui, Cfg:Font, s9 c000000 Normal, Segoe UI
    Gui, Cfg:Add, Edit, x255 y548 w175 h24 Limit17 vCfgLabel
    Gui, Cfg:Font, s8 cAAAAAA Normal, Segoe UI
    Gui, Cfg:Add, Text, x15 y582 w430 h16, GSPro hotkeys only work in the GSPro window - BA Remapper brings it to the front first.
    Gui, Cfg:Font, s10 c000000 Normal, Segoe UI
    Gui, Cfg:Add, Button, x90 y604 w120 h32 gCfgOK Default, Save
    Gui, Cfg:Add, Button, x240 y604 w120 h32 gCfgCancel, Cancel
    GuiControl, Cfg:, CfgLabel, % LabelGet("play", btnIdVal)

    ; Preselect the tap key
    if (ProfPrimary.HasKey(btnIdVal)) {
        tk := ProfPrimary[btnIdVal]
        if (GSProNameMap.HasKey(tk)) {
            GuiControl, Cfg:ChooseString, CfgTapChoice, % GSProNameMap[tk]
        } else {
            GuiControl, Cfg:ChooseString, CfgTapChoice, %GSProCustomEntry%
            GuiControl, Cfg:, CfgTapCustom, % SendToHotkey(tk)
        }
    } else {
        GuiControl, Cfg:Choose, CfgTapChoice, 1
    }
    GuiControl, Cfg:ChooseString, CfgSeqPause, 200 ms
    ; Preselect from the button's current configuration
    if (curType = "key") {
        GuiControl, Cfg:, CfgTypeKey, 1
        if (GSProNameMap.HasKey(curVal)) {
            GuiControl, Cfg:ChooseString, CfgKeyChoice, % GSProNameMap[curVal]
        } else {
            GuiControl, Cfg:ChooseString, CfgKeyChoice, %GSProCustomEntry%
            GuiControl, Cfg:, CfgKeyCustom, % SendToHotkey(curVal)
        }
    } else if (curType = "ocr") {
        GuiControl, Cfg:, CfgTypeOcr, 1
        if (OcrActionName.HasKey(curVal))
            GuiControl, Cfg:ChooseString, CfgOcrChoice, % OcrActionName[curVal]
    } else if (curType = "seq") {
        GuiControl, Cfg:, CfgTypeSeq, 1
        q := SeqParse(curVal)
        if (IsObject(q)) {
            for i, k in q.keys {
                if (GSProNameMap.HasKey(k))
                    GuiControl, Cfg:ChooseString, CfgSeq%i%, % GSProNameMap[k]
            }
            GuiControl, Cfg:ChooseString, CfgSeqPause, % q.pause . " ms"
        }
    } else if (curType = "click") {
        GuiControl, Cfg:, CfgTypeClick, 1
        GuiControl, Cfg:, CfgClickPos, % "at " . CfgCapturedX . ", " . CfgCapturedY
    } else {
        GuiControl, Cfg:, CfgTypeNone, 1
        GuiControl, Cfg:ChooseString, CfgKeyChoice, None
    }
    SelectConfigType(curType)
    ShowSettingsWindow("Cfg", CfgHwnd, 460, 646)
}

CfgTypeChanged:
    chosenType := A_GuiControl = "CfgTypeKey" ? "key" : A_GuiControl = "CfgTypeOcr" ? "ocr" : A_GuiControl = "CfgTypeSeq" ? "seq" : A_GuiControl = "CfgTypeClick" ? "click" : "none"
    SelectConfigType(chosenType)
Return

CfgKeyChanged:
    SelectConfigType("key")
Return

CfgOcrChanged:
    SelectConfigType("ocr")
Return

CfgSeqChanged:
    SelectConfigType("seq")
Return

CfgAnyChanged:
    UpdateConfigPreview()
Return

SelectConfigType(type) {
    ; Dropdowns between radio buttons can split native radio
    ; groups. Explicitly select exactly one action type.
    GuiControl, Cfg:, CfgTypeKey, % type = "key"
    GuiControl, Cfg:, CfgTypeOcr, % type = "ocr"
    GuiControl, Cfg:, CfgTypeSeq, % type = "seq"
    GuiControl, Cfg:, CfgTypeClick, % type = "click"
    GuiControl, Cfg:, CfgTypeNone, % (type != "key" && type != "ocr" && type != "seq" && type != "click")
    UpdateConfigPreview()
}

UpdateConfigPreview() {
    global FnChoiceMap, FnButtonId, ConfiguringDisplayName, CfgCapturedX, CfgCapturedY, GSProCustomEntry, GSProKeyMap
    GuiControlGet, keyMode, Cfg:, CfgTypeKey
    GuiControlGet, ocrMode, Cfg:, CfgTypeOcr
    GuiControlGet, seqMode, Cfg:, CfgTypeSeq
    GuiControlGet, clickMode, Cfg:, CfgTypeClick
    GuiControlGet, keyChoice, Cfg:, CfgKeyChoice
    GuiControlGet, keyCustom, Cfg:, CfgKeyCustom
    GuiControlGet, ocrChoice, Cfg:, CfgOcrChoice
    GuiControlGet, tapChoice, Cfg:, CfgTapChoice
    GuiControlGet, tapCustom, Cfg:, CfgTapCustom
    customKey := keyMode && keyChoice = GSProCustomEntry
    customTap := (tapChoice = GSProCustomEntry)
    GuiControl, Cfg:Enable%keyMode%, CfgKeyChoice
    GuiControl, Cfg:Enable%customKey%, CfgKeyCustom
    GuiControl, Cfg:Enable%customTap%, CfgTapCustom
    GuiControl, Cfg:Enable%ocrMode%, CfgOcrChoice
    Loop, 4
        GuiControl, Cfg:Enable%seqMode%, CfgSeq%A_Index%
    GuiControl, Cfg:Enable%seqMode%, CfgSeqPause
    GuiControl, Cfg:Enable%clickMode%, CfgCaptureBtn
    fnName := "FN"
    for name, id in FnChoiceMap {
        if (id = FnButtonId)
            fnName := name
    }
    if (keyMode) {
        if (customKey)
            action := (HotkeyToSend(keyCustom) = "") ? "click the custom key box and press a key (no Win key)" : "key " . KeyDisplayName(HotkeyToSend(keyCustom))
        else
            action := (keyChoice = "" || keyChoice = "None") ? "no FN function" : keyChoice
    } else if (ocrMode) {
        action := (ocrChoice = "") ? "choose a Smart Click action" : ocrChoice
    } else if (seqMode) {
        steps := ""
        Loop, 4 {
            GuiControlGet, sq, Cfg:, CfgSeq%A_Index%
            if (GSProKeyMap.HasKey(sq) && GSProKeyMap[sq] != "")
                steps .= (steps = "" ? "" : " > ") . KeyShortName(GSProKeyMap[sq])
        }
        action := (steps = "") ? "choose the keys in order" : "keys " . steps
    } else if (clickMode) {
        action := (CfgCapturedX = 0 && CfgCapturedY = 0) ? "capture a screen position first" : "click at " . CfgCapturedX . ", " . CfgCapturedY
    } else {
        action := "no FN function"
    }
    tap := customTap ? (HotkeyToSend(tapCustom) = "" ? "press a key in the custom tap box" : KeyDisplayName(HotkeyToSend(tapCustom))) : RegExReplace(tapChoice, "^Box print: ")
    GuiControl, Cfg:, CfgPreview, % "Tap " . ConfiguringDisplayName . " -> " . tap . "`nHold " . fnName . " + " . ConfiguringDisplayName . " -> " . action
}

CloseButtonConfig() {
    global ConfiguringProfile, CfgHwnd, ScrollViews
    Gui, Main:-Disabled
    Gui, Builder:-Disabled
    Gui, Cfg:Destroy
    ScrollViews.Delete(CfgHwnd)
    CfgHwnd := 0
    ConfiguringProfile := ""
}

CfgCapture:
    ; Capture a screen position: hide our windows, wait for a click
    Gui, Cfg:Hide
    Gui, Builder:Hide
    Sleep, 300
    ToolTip, Click the screen position for FN + %ConfiguringDisplayName%`nPress Esc to cancel, 10, 10
    capX := ""
    capY := ""
    capCancelled := false
    Loop {
        if (GetKeyState("Escape", "P")) {
            capCancelled := true
            break
        }
        if (GetKeyState("LButton", "P")) {
            DpiGetCursor(capX, capY)
            KeyWait, LButton
            break
        }
        Sleep, 30
    }
    ToolTip
    Gui, Builder:Show
    Gui, Cfg:Show
    if (!capCancelled) {
        CfgCapturedX := capX
        CfgCapturedY := capY
        GuiControl, Cfg:, CfgClickPos, % "at " . capX . ", " . capY
        SelectConfigType("click")
    }
    UpdateConfigPreview()
Return

CfgOK:
    if (ConfiguringProfile != ActiveProfile) {
        CloseButtonConfig()
        Return
    }
    Gui, Cfg:Submit, NoHide
    ; Tap (white print): box print, a list key or a custom key.
    ; Checked first, applied only once everything is valid.
    tapKey := ""
    if (CfgTapChoice = GSProCustomEntry) {
        tapKey := HotkeyToSend(CfgTapCustom)
        if (tapKey = "") {
            Gui, Cfg:+OwnDialogs
            MsgBox, 48, Custom tap key, Click the custom tap box and press the key you want (Win key combos are not allowed).
            Return
        }
    } else if (GSProKeyMap.HasKey(CfgTapChoice) && GSProKeyMap[CfgTapChoice] != "") {
        tapKey := GSProKeyMap[CfgTapChoice]
    }
    if (CfgTypeKey && CfgKeyChoice = GSProCustomEntry) {
        sendKey := HotkeyToSend(CfgKeyCustom)
        if (sendKey = "") {
            Gui, Cfg:+OwnDialogs
            MsgBox, 48, Custom key, Click the custom key box and press the key or combo you want (Win key combos are not allowed).
            Return
        }
        SecType[ConfiguringBtnId]  := "key"
        SecValue[ConfiguringBtnId] := sendKey
        SecX[ConfiguringBtnId] := 0
        SecY[ConfiguringBtnId] := 0
    } else if (CfgTypeSeq) {
        seqKeys := ""
        Loop, 4 {
            sq := CfgSeq%A_Index%
            if (GSProKeyMap.HasKey(sq) && GSProKeyMap[sq] != "")
                seqKeys .= (seqKeys = "" ? "" : "|") . GSProKeyMap[sq]
        }
        seqPause := RegExReplace(CfgSeqPause, "\D")
        seqVal := (seqPause = "" ? 200 : seqPause) . ":" . seqKeys
        if (seqKeys = "" || !IsObject(SeqParse(seqVal))) {
            Gui, Cfg:+OwnDialogs
            MsgBox, 48, Key Sequence, Choose at least one key for the sequence.
            Return
        }
        SecType[ConfiguringBtnId]  := "seq"
        SecValue[ConfiguringBtnId] := seqVal
        SecX[ConfiguringBtnId] := 0
        SecY[ConfiguringBtnId] := 0
    } else if (CfgTypeKey) {
        sendKey := GSProKeyMap.HasKey(CfgKeyChoice) ? GSProKeyMap[CfgKeyChoice] : ""
        if (sendKey = "") {
            ; "None" or no selection = no secondary
            SecType[ConfiguringBtnId]  := "none"
            SecValue[ConfiguringBtnId] := ""
        } else {
            SecType[ConfiguringBtnId]  := "key"
            SecValue[ConfiguringBtnId] := sendKey
        }
        SecX[ConfiguringBtnId] := 0
        SecY[ConfiguringBtnId] := 0
    } else if (CfgTypeOcr) {
        if (!OcrActionByName.HasKey(CfgOcrChoice)) {
            Gui, Cfg:+OwnDialogs
            MsgBox, 48, Pick an action, Choose a Smart Click action from the list first.
            Return
        }
        SecType[ConfiguringBtnId]  := "ocr"
        SecValue[ConfiguringBtnId] := OcrActionByName[CfgOcrChoice]
        SecX[ConfiguringBtnId] := 0
        SecY[ConfiguringBtnId] := 0
    } else if (CfgTypeClick) {
        if (CfgCapturedX = "" || (CfgCapturedX = 0 && CfgCapturedY = 0)) {
            Gui, Cfg:+OwnDialogs
            MsgBox, 48, No position, Click "Capture Position" first to teach the screen spot.
            Return
        }
        SecType[ConfiguringBtnId]  := "click"
        SecValue[ConfiguringBtnId] := ""
        SecX[ConfiguringBtnId] := CfgCapturedX
        SecY[ConfiguringBtnId] := CfgCapturedY
    } else {
        SecType[ConfiguringBtnId]  := "none"
        SecValue[ConfiguringBtnId] := ""
        SecX[ConfiguringBtnId] := 0
        SecY[ConfiguringBtnId] := 0
    }
    if (tapKey != "")
        ProfPrimary[ConfiguringBtnId] := tapKey
    else
        ProfPrimary.Delete(ConfiguringBtnId)
    ; v5.4.1: the FN job's own label (none without an FN job)
    LabelSet("play", ConfiguringBtnId, (SecType[ConfiguringBtnId] = "none") ? "" : CfgLabel)
    CloseButtonConfig()
    SaveProfile(ActiveProfile)
    UpdateBuilderLabels()
    GuiControl, Builder:, BuilderStatus, % ConfiguringDisplayName . ": updated  (saved)"
Return

CfgCancel:
CfgGuiClose:
CfgGuiEscape:
    CloseButtonConfig()
Return

; ============================================================
;  UPDATE BUILDER LABELS
; ============================================================
UpdateBuilderLabels() {
    global BuilderHwnd
    SetTimer, BuilderRepaint, -30   ; v5.3.0: see-through print on the picture
    UpdateLayoutCheck()
    UpdateOneLabel("heatmap",  "BtnHeatmap",  "SecHeatmap",  "HEAT MAP",  "Y")
    UpdateOneLabel("putt",     "BtnPutt",     "SecPutt",     "PUTT",      "U")
    UpdateOneLabel("flyover",  "BtnFlyover",  "SecFlyover",  "FLYOVER",   "O")
    UpdateOneLabel("clubup",   "BtnClubup",   "SecClubup",   "CLUB UP",   "I")
    UpdateOneLabel("left",     "BtnLeft",     "SecLeft",     "AIM LEFT",  "Left")
    UpdateOneLabel("up",       "BtnUp",       "SecUp",       "AIM UP",    "Up")
    UpdateOneLabel("right",    "BtnRight",    "SecRight",    "AIM RIGHT", "Right")
    UpdateOneLabel("resetaim", "BtnResetaim", "SecResetaim", "RESET AIM", "A")
    UpdateOneLabel("down",     "BtnDown",     "SecDown",     "AIM DOWN",  "Down")
    UpdateOneLabel("teeleft",  "BtnTeeleft",  "SecTeeleft",  "TEE LEFT",  "C")
    UpdateOneLabel("teeright", "BtnTeeright", "SecTeeright", "TEE RIGHT", "V")
    UpdateOneLabel("shotcam",  "BtnShotcam",  "SecShotcam",  "SHOT CAM",  "J")
    UpdateOneLabel("clubdown", "BtnClubdown", "SecClubdown", "CLUB DOWN", "K")
}

UpdateOneLabel(btnIdVal, ctrlName, secCtrl, dispName, priKey) {
    global FnButtonId, ProfPrimary
    ; A custom tap key shows on the button with a * (v5.2.0)
    if (ProfPrimary.HasKey(btnIdVal))
        priKey := KeyShortName(ProfPrimary[btnIdVal]) . " *"
    ; v5.3.0: the picture prints the button's name; the button shows
    ; its tap key (and FN on the FN button)
    label := priKey
    if (btnIdVal = FnButtonId)
        label := "FN`n" . priKey
    GuiControl, Builder:, %ctrlName%, %label%
    ; Yellow panel print under the button = the secondary (v5.4.1: on
    ; a screen, the button's job there)
    global BuilderScreen
    if (BuilderScreen != "" && BuilderScreen != "play")
        sec := BuilderScreenLabel(BuilderScreen, btnIdVal)
    else
        sec := (btnIdVal = FnButtonId) ? "FN / SHIFT KEY" : YellowSecName(btnIdVal)
    GuiControl, Builder:, %secCtrl%, %sec%
}

; ============================================================
;  SCREEN GUIDE  (v5.4.1)
;
;  Bruce, 2026-11-30: "good instructions and how to and how it works
;  and how to set different functions and where each screen comes up
;  include the screenshots so people can see what screen there custom
;  mapping would come up on ... I think most people will want the base
;  layout though".  One window: the screen's real picture, when GSPro
;  shows it, what each button does there now (this profile's layout)
;  and how to change it.  Opened from the main window (Screen Guide)
;  and by itself when a screen is chosen in Button Builder.
; ============================================================
ScreenGuideShow(scr := "", activate := false) {
    global ScrGuideHwnd, ScrGuideScreen, ScrGuideChoice, ScrGuidePic, ScrGuideText, ScrGuideCloseBtn, BuilderHwnd, MainHwnd
    if (scr = "")
        scr := ScrGuideScreen
    ScrGuideScreen := scr
    fresh := false
    if (!ScrGuideHwnd || !DllCall("IsWindow", "Ptr", ScrGuideHwnd)) {
        fresh := true
        ; Picture left, words right: 856 x 420 fits beside the Builder
        ; on a 1920-wide screen; smaller screens scroll (ShowSettingsWindow).
        Gui, ScrGuide:New, +AlwaysOnTop +HwndScrGuideHwnd +Resize +MinSize360x240 +0x300000, BA Remapper - Screen Guide
        Gui, ScrGuide:Color, 1a1a2e
        Gui, ScrGuide:Font, s12 cWhite Bold, Segoe UI
        Gui, ScrGuide:Add, Text, x20 y12 w816, Where the box's buttons change: three GSPro screens
        Gui, ScrGuide:Font, s10 c000000 Normal, Segoe UI
        Gui, ScrGuide:Add, DropDownList, x20 y44 w300 vScrGuideChoice gOnScrGuideChoice, % BuilderScreenList(false)
        Gui, ScrGuide:Add, Picture, x20 y80 w460 h287 vScrGuidePic, % ScreenPicPath(scr)
        Gui, ScrGuide:Font, s9 c000000 Normal, Segoe UI
        Gui, ScrGuide:Add, Edit, x496 y44 w340 h364 ReadOnly -WantReturn vScrGuideText
        Gui, ScrGuide:Font, s10 c000000 Normal, Segoe UI
        Gui, ScrGuide:Add, Button, x20 y378 w250 h30 gScrGuideBuilder, Change it in Button Builder
        Gui, ScrGuide:Add, Button, x330 y378 w150 h30 vScrGuideCloseBtn gScrGuideClose, Close
    }
    GuiControl, ScrGuide:ChooseString, ScrGuideChoice, % ScreenTitle(scr)
    ; no *w / *h: the picture is fitted to the control's own size
    GuiControl, ScrGuide:, ScrGuidePic, % ScreenPicPath(scr)
    GuiControl, ScrGuide:, ScrGuideText, % ScreenGuideText(scr)
    if (fresh) {
        ; beside the Builder when there is room, else at the bottom right
        ; of its screen (least in the way); from the main window, centred
        scale := A_ScreenDPI / 96
        gw := Round(856 * scale) + 20, gh := Round(420 * scale) + 44
        if (BuilderHwnd && DllCall("IsWindow", "Ptr", BuilderHwnd) && DllCall("IsWindowVisible", "Ptr", BuilderHwnd)) {
            WinGetPos, bx, by, bw, bh, ahk_id %BuilderHwnd%
            SettingsWorkArea(left, top, right, bottom, bx + bw // 2, by + bh // 2)
            if (bx + bw + 6 + gw <= right)
                gx := bx + bw + 6, gy := Max(top, Min(by, bottom - gh))
            else if (bx - 6 - gw >= left)
                gx := bx - 6 - gw, gy := Max(top, Min(by, bottom - gh))
            else
                gx := Max(left, right - gw - 8), gy := Max(top, bottom - gh - 8)
        } else {
            WinGetPos, mx, my, mw, mh, ahk_id %MainHwnd%
            SettingsWorkArea(left, top, right, bottom, mx + mw // 2, my + mh // 2)
            gx := left + Max(0, (right - left - gw) // 2), gy := top + Max(0, (bottom - top - gh) // 2)
        }
        ShowSettingsWindow("ScrGuide", ScrGuideHwnd, 856, 420, true, gx, gy)
    }
    if (activate)
        Gui, ScrGuide:Show
    else
        Gui, ScrGuide:Show, NoActivate
}

; The words for one screen: when it comes up, its buttons now (this
; profile's layout), how to change it.
ScreenGuideText(scr) {
    global ActiveProfile, AllBtnIds, BtnNames, ReliefNoFn
    static when := {relief: "WHEN IT COMES UP`nYour ball lands in water, a penalty area or out of bounds. GSPro shows RELIEF OPTIONS (or YOUR OPTIONS) at the top left: numbered choices; the highlighted one is taken with Enter. The cheat sheet comes up by itself and names the choice each button takes."
        , scramble: "WHEN IT COMES UP`nAfter each shot of a scramble GSPro shows a card for every player's ball (Select / USE). A card picked on the box shows where that ball is; the take button plays it. Auto-Pick (main window) takes the best ball by itself when its countdown ends - a card picked on the box wins."
        , scout: "WHEN IT COMES UP`nPress Shot Cam (J) during a round. GSPro shows a target on the hole and the SCOUT bar at the bottom (CANCEL, CLUBS, RESET, GO TO PIN, AIM HERE). The aim arrows move the target; Shot Cam (Aim Here) takes it and closes SCOUT. The cheat sheet comes up by itself."}
    t := when[scr] . "`n`n"
    t .= "THE BUTTONS HERE NOW`nProfile " . ActiveProfile . ", " . (ScreenCustom(scr) ? "its own layout" : "Basic layout") . "." . (ReliefNoFn ? " No FN needed." : " NOT IN USE NOW: 'There the buttons work without FN' is off on the main window, so the buttons keep their own keys and FN its FN jobs.") . "`n"
    n := 0
    for i, id in ["heatmap", "putt", "flyover", "clubup", "clubdown", "up", "down", "left", "right", "resetaim", "teeleft", "teeright", "shotcam"] {
        job := ScreenJob(scr, id)
        w := (job = "own" || job = "none") ? BuilderScreenLabel(scr, id, false) : ScreenJobText(scr, job)
        lb := (job != "none") ? LabelGet(scr, id) : ""
        if (w = "" && lb != "")
            w := "Own key"
        if (w = "" || w = "NOTHING")
            continue
        StringLower, w, w, T
        k := ""
        if (scr = "scout") {
            j := (job = "own") ? "" : ScreenJobInfo(scr, job)
            k := IsObject(j) ? j[3] : BoxTapKey(id)
            k := InStr(k, "@wheel") ? (k = "@wheelup" ? "mouse wheel up" : "mouse wheel down") : (k = "{Esc}" ? "Esc" : k)
            StringUpper, k1, k
            k := " (" . (StrLen(k) = 1 ? k1 : k) . ")"
        }
        t .= "  " . BtnNames[id] . ": " . w . k . (lb != "" ? " - label " . lb : "") . "`n"
        n++
    }
    if (scr = "relief") {
        t .= "  Mulligan: Mulligan + Enter (when Mulligan is a choice)`n"
        n++
    }
    if (scr = "scout")
        t .= "  Aim arrows: move the target`n"
    t .= (n ? "" : "  (no button has a job here)`n") . "Every other button keeps its own key; FN keeps your FN jobs.`n`n"
    t .= "TO CHANGE IT`nMost people keep the Basic layout - nothing to set. To change it: open Button Builder (button below), choose Customize a Copy if the profile is Basic Secondary (that one is locked), choose this screen under SCREEN, click a button on the box picture and pick its job here. Use Basic Layout puts the screen back."
    return t
}

OnScrGuideChoice:
    Gui, ScrGuide:Submit, NoHide
    ScreenGuideShow(BuilderScreenFromChoice(ScrGuideChoice))
Return

ScrGuideBuilder:
    sgScr := ScrGuideScreen
    Gosub, ShowBuilder
    if (BuilderHwnd && DllCall("IsWindow", "Ptr", BuilderHwnd)) {
        GuiControl, Builder:ChooseString, BuilderScreenChoice, % ScreenTitle(sgScr)
        Gosub, OnBuilderScreen
    }
Return

; The guide's words follow a change in the Builder.
ScreenGuideRefresh() {
    global ScrGuideHwnd, ScrGuideScreen
    if (ScrGuideHwnd && DllCall("IsWindow", "Ptr", ScrGuideHwnd))
        GuiControl, ScrGuide:, ScrGuideText, % ScreenGuideText(ScrGuideScreen)
}

ScrGuideClose:
ScrGuideGuiClose:
ScrGuideGuiEscape:
    ScrollViews.Delete(ScrGuideHwnd)
    Gui, ScrGuide:Destroy
    ScrGuideHwnd := 0
Return

ScrGuideGuiSize:
    if (A_EventInfo != 1)
        UpdateSettingsScroll(ScrGuideHwnd)
Return

; The main window's and the Builder's Screen Guide button: the Builder's
; own screen when one is chosen there.
ShowScreenGuide:
    ScreenGuideShow((A_Gui = "Builder" && BuilderScreen != "" && BuilderScreen != "play") ? BuilderScreen : ScrGuideScreen, true)
Return

; ---- v5.4.1: screens in the Builder ----
BuilderScreenList(withPlay := true) {
    out := withPlay ? "Play: tap and FN" : ""
    for i, scr in ScreenIds()
        out .= (out = "" ? "" : "|") . ScreenTitle(scr)
    return out
}

BuilderScreenFromChoice(choice) {
    for i, scr in ScreenIds() {
        if (choice = ScreenTitle(scr))
            return scr
    }
    return "play"
}

BuilderScreenHintText() {
    global BuilderScreen, ActiveProfile
    if (BuilderScreen = "play")
        return "Click a button to set its tap and FN jobs."
    if (IsPresetProfile(ActiveProfile))
        return "Basic layout (locked): Customize a Copy to change it."
    return "Click a button to pick its job here. " . (ScreenCustom(BuilderScreen) ? "Own layout." : "Basic layout.")
}

; The yellow print under a button on a screen: its job there.
BuilderScreenLabel(scr, btnId, useLabel := true) {
    job := ScreenJob(scr, btnId)
    if (job = "none")
        return "NOTHING"
    lb := useLabel ? LabelGet(scr, btnId) : ""   ; v5.4.1: its own label
    if (lb != "")
        return lb
    if (job = "own") {
        if (scr = "scout" && BoxTapKey(btnId) = "a")
            return "RESET"
        if (scr = "scout" && BoxTapKey(btnId) = "j")
            return "AIM HERE"
        return ""
    }
    j := ScreenJobInfo(scr, job)
    return IsObject(j) ? RegExReplace(j[2], " \((F|B)\)$") : ""
}

; Choose a button's job on a screen: a menu at the mouse, the job it
; has now ticked.  The first change makes the screen this profile's own
; layout, starting from the Basic one.
ScreenJobMenu(btnId) {
    global BuilderScreen, ScreenMenuBtn, ScreenMenuMap, BtnNames
    scr := BuilderScreen
    ScreenMenuBtn := btnId
    ScreenMenuMap := {}
    Menu, ScrJobMenu, Add, x, ScreenMenuNoop
    Menu, ScrJobMenu, DeleteAll
    head := ScreenTitle(scr) . ":  " . BtnNames[btnId]
    Menu, ScrJobMenu, Add, %head%, ScreenMenuNoop
    Menu, ScrJobMenu, Disable, %head%
    Menu, ScrJobMenu, Add
    cur := ScreenJob(scr, btnId)
    items := [["own", "Own key (" . KeyShortName(BoxTapKey(btnId)) . ")"], ["none", "Nothing on this screen"]]
    for i, j in ScreenJobList(scr)
        items.Push([j[1], ScreenJobText(scr, j[1])])
    for i, it in items {
        t := it[2]
        ScreenMenuMap[t] := it[1]
        Menu, ScrJobMenu, Add, %t%, ScreenMenuPick
        if (it[1] = cur)
            Menu, ScrJobMenu, Check, %t%
        if (i = 2)
            Menu, ScrJobMenu, Add
    }
    ; v5.4.1: the button's own label on this screen
    Menu, ScrJobMenu, Add
    lb := LabelGet(scr, btnId)
    lt := (lb != "") ? "Label on the sheet: " . lb . " ..." : "Label on the sheet ..."
    ScreenMenuMap[lt] := "@label"
    Menu, ScrJobMenu, Add, %lt%, ScreenMenuPick
    if (cur = "none")
        Menu, ScrJobMenu, Disable, %lt%
    Menu, ScrJobMenu, Show
}

; Set one button's job on a screen (the Builder's menu, and tests).
ScreenJobSet(scr, btnId, job) {
    global ProfScreen, ActiveProfile, BtnNames, AllBtnIds
    if (IsPresetProfile(ActiveProfile) || !ScreenJobValid(scr, job))
        return false
    known := false
    for i, id in AllBtnIds
        known := known || (id = btnId)
    if (!known)
        return false
    if (!IsObject(ProfScreen))
        ProfScreen := {}
    prev := ScreenJob(scr, btnId)
    if (!ProfScreen.HasKey(scr))
        ProfScreen[scr] := ScreenBasicMap(scr)
    ProfScreen[scr][btnId] := job
    ; a label named the old job: it goes with it
    dropped := (prev != job || job = "none") && LabelGet(scr, btnId) != ""
    if (dropped)
        LabelSet(scr, btnId, "")
    SaveProfile(ActiveProfile)
    UpdateBuilderLabels()
    GuiControl, Builder:, BuilderStatus, % ScreenTitle(scr) . ":  " . BtnNames[btnId] . " - " . ScreenJobText(scr, job) . (dropped ? " (its label was for the old job: taken off)" : "") . "  (saved)"
    GuiControl, Builder:, BuilderScreenHint, % BuilderScreenHintText()
    BuilderScreenBasicSync()
    ScreenGuideRefresh()
    return true
}

; Has a screen any of this profile's own labels?
ScreenHasLabels(scr) {
    global AllBtnIds
    for i, id in AllBtnIds {
        if (LabelGet(scr, id) != "")
            return true
    }
    return false
}

; v5.4.1: type a button's own label on a screen (the menu's last item)
ScreenLabelAsk(scr, btnId) {
    global BtnNames
    Gui, Builder:+OwnDialogs
    cur := LabelGet(scr, btnId)
    prompt := ScreenTitle(scr) . ", " . BtnNames[btnId] . ":`nthe label on the cheat sheet, up to 17 letters.`nEmpty = the automatic name."
    InputBox, lbIn, % "Label - " . BtnNames[btnId], %prompt%, , 380, 180, , , , , %cur%
    if (ErrorLevel)
        return
    ScreenLabelSet(scr, btnId, lbIn)
}

; Set a button's own label on a screen (the menu, and tests): false on a
; locked preset or for a button that does nothing there.
ScreenLabelSet(scr, btnId, text) {
    global ActiveProfile, BtnNames
    known := false
    for i, sid in ScreenIds()
        known := known || (sid = scr)
    if (IsPresetProfile(ActiveProfile) || !known || ScreenJob(scr, btnId) = "none")
        return false
    t := LabelSet(scr, btnId, text)
    SaveProfile(ActiveProfile)
    UpdateBuilderLabels()
    GuiControl, Builder:, BuilderStatus, % ScreenTitle(scr) . ":  " . BtnNames[btnId] . " - label " . (t = "" ? "automatic" : t) . "  (saved)"
    BuilderScreenBasicSync()
    ScreenGuideRefresh()
    return true
}

; "Use Basic Layout" can be pressed when the screen shown is this
; profile's own layout (or has its own labels).
BuilderScreenBasicSync() {
    global BuilderScreen, ActiveProfile
    basicOk := (!IsPresetProfile(ActiveProfile) && BuilderScreen != "" && BuilderScreen != "play" && (ScreenCustom(BuilderScreen) || ScreenHasLabels(BuilderScreen))) ? 1 : 0
    GuiControl, Builder:Enable%basicOk%, BuilderScreenBasic
}

; A screen back to its Basic layout.
ScreenUseBasic(scr) {
    global ProfScreen, ActiveProfile
    if (IsPresetProfile(ActiveProfile))
        return false
    if (IsObject(ProfScreen))
        ProfScreen.Delete(scr)
    global AllBtnIds
    for i, id in AllBtnIds
        LabelSet(scr, id, "")
    SaveProfile(ActiveProfile)
    UpdateBuilderLabels()
    GuiControl, Builder:, BuilderScreenHint, % BuilderScreenHintText()
    BuilderScreenBasicSync()
    ScreenGuideRefresh()
    return true
}

; Short yellow-print name for a key-type secondary
YellowKeyName(sendKey) {
    global GSProNameMap
    if (sendKey = "b")
        return "CLEAR VIEW"
    name := GSProNameMap.HasKey(sendKey) ? GSProNameMap[sendKey] : KeyDisplayName(sendKey)
    ; strip a "X - " prefix if present
    pos := InStr(name, " - ")
    if (pos)
        name := SubStr(name, pos + 3)
    ; keep only the first alternative of "A / B" names
    pos := InStr(name, " / ")
    if (pos)
        name := SubStr(name, 1, pos - 1)
    StringUpper, name, name
    if (StrLen(name) > 17)
        name := SubStr(name, 1, 17)
    return name
}

; Short yellow-print name for a Smart Click secondary
YellowOcrName(actionId) {
    static n := {MoveForward: "MOVE FORWARD", MoveBack: "MOVE BACK", NextOption: "NEXT OPTION"
        , DropRehit: "DROP/REHIT", Rehit: "OB REHIT"
        , ReliefChoice1: "CHOICE 1 + ENTER", ReliefChoice2: "CHOICE 2 + ENTER", ReliefChoice3: "CHOICE 3 + ENTER"
        , ReliefLateral: "LATERAL DROP", ReliefFlagLine: "FLAG LINE", ReliefMulligan: "MULLIGAN"
        , ReliefRotateLeft: "ROTATE LEFT", ReliefRotateRight: "ROTATE RIGHT"
        , ReliefZoomIn: "ZOOM IN", ReliefZoomOut: "ZOOM OUT", ReliefRecenter: "RECENTER"}
    return n.HasKey(actionId) ? n[actionId] : actionId
}

; On GSPro 4's relief list the five basic actions mean:
YellowReliefName(actionId) {
    static n := {MoveForward: "CLOSER (F)", MoveBack: "FURTHER BACK (B)", NextOption: "NEXT CHOICE"
        , DropRehit: "ENTER", Rehit: "REHIT + ENTER"}
    return n.HasKey(actionId) ? n[actionId] : YellowOcrName(actionId)
}

; What a Smart Click does on the relief list right now, from the same
; plan the press would run: "" when it does nothing there.  Drop Ball
; is Enter on the highlighted choice, Next Option names the choice it
; moves to, Closer / Further Back show only with Flag Line picked.
YellowReliefLabel(actionId, rel, sel) {
    plan := ReliefPlan(actionId, rel, sel)
    if (!plan.keys.MaxIndex())
        return ""
    ; (v5.4.2: a choice kept as "(not read)" shows its number only)
    if (actionId = "DropRehit")
        return (sel && rel.opts.HasKey(sel) && !rel.opts[sel].gap) ? "ENTER: " . ReliefShortName(rel.opts[sel].text) : "ENTER"
    if (actionId = "NextOption") {
        k := plan.keys[1] + 0
        return "NEXT: " . k . ((rel.opts.HasKey(k) && !rel.opts[k].gap) ? " " . ReliefShortName(rel.opts[k].text) : "")
    }
    return YellowReliefName(actionId)
}

; The yellow print for one button: what FN + it does ("" = nothing).
; relief: a CheatReliefState() with on = true for GSPro 4's relief
; list (true = the generic relief names), false elsewhere.
YellowSecName(btnId, relief := false) {
    global SecType, SecValue
    if (!SecType.HasKey(btnId) || SecType[btnId] = "" || SecType[btnId] = "none")
        return ""
    ; v5.4.1: the profile's own label for this FN job, everywhere
    lb := LabelGet("play", btnId)
    if (lb != "")
        return lb
    t := SecType[btnId], v := SecValue[btnId]
    ; A key keeps its own name everywhere: Clear View (B) stays CLEAR
    ; VIEW on the relief list too (Bruce, 2026-11-23); only Move
    ; Forward / Move Back show Closer / Further Back on Flag Line.
    if (t = "key")
        return YellowKeyName(v)
    if (t = "ocr")
        return IsObject(relief) ? YellowReliefLabel(v, relief.rel, relief.sel) : (relief ? YellowReliefName(v) : YellowOcrName(v))
    if (t = "seq") {
        q := SeqParse(v)
        if (!IsObject(q))
            return "KEYS"
        out := ""
        for i, k in q.keys
            out .= (i > 1 ? ">" : "") . KeyShortName(k)
        StringUpper, out, out
        return SubStr(out, 1, 17)
    }
    if (t = "click")
        return "SCREEN CLICK"
    return ""
}

; Keep the Builder in sync when the profile changes while it
; is open: subtitle, FN dropdown, and all button labels.
RefreshBuilderIfOpen() {
    global BuilderWinTitle, ActiveProfile, FnButtonId, FnChoiceMap
    ; the Screen Guide names the profile and its buttons too
    ScreenGuideRefresh()
    if (!WinExist(BuilderWinTitle))
        return
    GuiControl, Builder:, BuilderSubtitle, Button Builder  -  Profile: %ActiveProfile%  (auto-saves)
    for dispName, bId in FnChoiceMap {
        if (bId = FnButtonId) {
            GuiControl, Builder:ChooseString, FnChoice, %dispName%
            break
        }
    }
    UpdateBuilderLabels()
    RefreshBuilderPresetControls()
}

RefreshBuilderPresetControls() {
    global ActiveProfile
    editable := !IsPresetProfile(ActiveProfile)
    GuiControl, Builder:Enable%editable%, FnChoice
    GuiControl, Builder:Enable%editable%, BuilderResetBtn
    BuilderScreenBasicSync()
    controls := "BtnHeatmap|BtnPutt|BtnFlyover|BtnClubup|BtnClubdown|BtnLeft|BtnRight|BtnUp|BtnDown|BtnResetaim|BtnTeeleft|BtnTeeright|BtnShotcam"
    Loop, Parse, controls, |
        GuiControl, Builder:Enable%editable%, %A_LoopField%
    note := editable ? "Editable copy - changes auto-save" : "Built-in preset - read only"
    GuiControl, Builder:, BuilderLockNote, %note%
    ; Test mode, Export and Import work on every profile, presets too.
    status := editable ? "Click a button to set its tap and FN functions. Yellow text shows the FN action. Changes auto-save."
        : "This preset matches the box print. Choose Customize a Copy above to change any functions."
    GuiControl, Builder:, BuilderStatus, %status%
}

; ============================================================
;  BUILDER RESET / CLOSE
; ============================================================
BuilderReset:
    if (IsConfigDialogOpen())
        Return
    Gui, Builder:+OwnDialogs
    if (IsPresetProfile(ActiveProfile)) {
        MsgBox, 64, Built-In Preset, "%ActiveProfile%" is a built-in preset and cannot be reset or changed.`n`nTo customize: create a new profile (+ New on the main window).
        Return
    }
    MsgBox, 4, Reset Profile, Reset "%ActiveProfile%" to defaults?`n`nThis clears the FN button and all secondary functions.
    IfMsgBox, No
        Return
    ResetProfile()
    SaveProfile(ActiveProfile)
    UpdateBuilderLabels()
    GuiControl, Builder:ChooseString, FnChoice, Reset Aim (A)
    GuiControl, Builder:, BuilderStatus, Profile reset to defaults  (saved)
Return

BuilderClose:
BuilderGuiClose:
    if (IsConfigDialogOpen())
        Return
    ScrollViews.Delete(BuilderHwnd)
    BuilderHwnd := 0
    BuilderTestMode := false
    TestFnDown := false
    Gui, Builder:Destroy
    if (ScrGuideHwnd)
        Gosub, ScrGuideClose
Return

; ============================================================
;  CLEANUP / RESET
;
;  One-click removal of everything BARemapper has created:
;  - Windows startup registry entry
;  - All profile files
;  - settings.ini
;  - Temp trigger file
;
;  After confirmation, also exits the app so user starts fresh
;  on next launch.  The .exe itself is NOT touched.
; ============================================================
DoCleanup() {
    global RegistryRunKey, RegistryRunName, ConfigDir, ProfilesDir, ConfigFile, TriggerFile
    Gui, Main:+OwnDialogs
    Gui, Factory:+OwnDialogs
    ; Numeric options are intentional: legacy MsgBox interprets
    ; "4 + 48 + 256" as message text, not as Yes/No options.
    MsgBox, 308, Factory Reset, Remove all saved profiles, settings and Start with Windows?`n`nThe program and diagnostic logs stay. BA Remapper will exit.`n`nFor an incorrect OCR click, choose No and use Reset Smart Click Spots instead.
    IfMsgBox, No
        return

    ; 1. Startup folder shortcut (current method)
    link := StartupLink()
    if FileExist(link)
        FileDelete, %link%

    ; 2. Legacy registry boot entry (older versions used this)
    RegRead, val, %RegistryRunKey%, %RegistryRunName%
    if (!ErrorLevel)
        RegDelete, %RegistryRunKey%, %RegistryRunName%

    ; 3. Profile files
    if FileExist(ProfilesDir)
        FileRemoveDir, %ProfilesDir%, 1

    ; 4. settings.ini
    if FileExist(ConfigFile)
        FileDelete, %ConfigFile%

    ; 5. Trigger file
    if FileExist(TriggerFile)
        FileDelete, %TriggerFile%

    ; 6. The Remapper folder itself if now empty
    if FileExist(ConfigDir) {
        isEmpty := true
        Loop, %ConfigDir%\*.*, 1
        {
            isEmpty := false
            break
        }
        if (isEmpty)
            FileRemoveDir, %ConfigDir%
    }

    MsgBox, 64, Factory Reset, Profiles, settings and Start with Windows removed.`n`nBA Remapper will now exit. Launch it again to start fresh.
    ; Skip OnExit-driven save (it would just recreate settings.ini)
    ExitApp
}

; ============================================================
;  EXIT
;
;  Stripped to the absolute minimum.  No save calls, no OnExit
;  handler, nothing that can hang.  Just TrayTip (so the click
;  is visible) then ExitApp.  Auto-save during normal use means
;  no data is lost.
; ============================================================
SaveState() {
    global ActiveProfile
    ; Kept for the rare manual call.  Each step independent so
    ; one failure can't block the others.
    try {
        Gui, Main:Submit, NoHide
    } catch {
    }
    try {
        SaveSettings()
    } catch {
    }
    try {
        SaveWindowPos()
    } catch {
    }
    try {
        SaveProfile(ActiveProfile)
    } catch {
    }
}

ExitLabel:
DoFullExit:
    TrayTip, BA Remapper, Exiting..., 1, 1
    Sleep, 100
    ExitApp
Return

; ============================================================================
;  INLINED: OCR_Library.ahk  (Windows built-in OCR, BA Custom Products)
;  Inlined rather than #Include'd so the single-file compile carries it.
; ============================================================================
; ============================================================================
;  OCR_Library.ahk  -  Windows built-in OCR for AutoHotkey v1.1
;  BA Custom Products
; ----------------------------------------------------------------------------
;  Screen-reading via the OCR engine built into Windows 10/11
;  (Windows.Media.Ocr WinRT API). Nothing to install on the target PC.
;  Proven in production in ProTee AutoStart.
;
;  REQUIREMENTS
;    - Windows 10 or 11 (needs a language pack with OCR support; English is
;      standard). Works compiled or as a plain script, ANSI or Unicode AHK v1.1.
;    - Host script should set:  CoordMode, Mouse, Screen
;      All coordinates in and out of this library are absolute physical screen
;      pixels (multi-monitor safe, DPI-scaling safe).
;
;  QUICK START
;      #NoEnv
;      SetBatchLines, -1
;      CoordMode, Mouse, Screen
;      #Include OCR_Library.ahk
;      scan := ScanScreen()                 ; OCR every monitor
;      hit := FindLine(scan, "log in")      ; case-insensitive, single line
;      if (hit.found)
;          ClickLineObj(hit)                ; click the center of that text
;
;  MAIN API
;    ScanScreen()             OCR all monitors. Returns scan object.
;    ScanWin(incl, excl:="")  OCR one window found by title substring.
;    OcrRegion(x, y, w, h)    OCR any screen rectangle.
;      -> all return: { lines: [ {text, x, y, w, h}, ... ], text: "all text" }
;         plus .lc (lowercased .text) on ScanScreen/ScanWin, and .win on ScanWin.
;    FindLine(scan, needle)       first line CONTAINING needle (case-insens.)
;    FindLineExact(scan, needle)  first line whose whole text equals needle
;      -> { found, x, y, w, h, text }
;    ClickLineObj(line)       move to line center, pause, click
;    ClickAt(x, y)            pause length: global ClickDelayMs (default 1000ms)
;    WinRectByTitle(incl, excl:="")  locate a window by title substring
;    MonitorOf(x, y)          bounds of the monitor containing a point
; ============================================================================

global ClickDelayMs := 1000    ; ms to wait after moving the cursor, before clicking

OcrDebug(msg) {
    OutputDebug, % "[OCR] " msg
}

WinRectByTitle(include, exclude := "") {
    incL := LowerStr(include)
    excL := LowerStr(exclude)
    WinGet, idList, List
    Loop, %idList% {
        id := idList%A_Index%
        WinGetTitle, t, ahk_id %id%
        if (t = "")
            continue
        tl := LowerStr(t)
        if (!InStr(tl, incL))
            continue
        if (exclude != "" && InStr(tl, excL))
            continue
        WinGetPos, wx, wy, ww, wh, ahk_id %id%
        if (ww <= 0 || wh <= 0)
            continue
        return {found: true, x: wx, y: wy, w: ww, h: wh, hwnd: id, title: t}
    }
    return {found: false}
}

ScanWin(include, exclude := "") {
    r := {found: false, lines: [], text: "", lc: ""}
    wr := WinRectByTitle(include, exclude)
    if (!wr.found)
        return r
    o := OcrRegion(wr.x, wr.y, wr.w, wr.h)
    r.found := true
    r.lines := o.lines
    r.text  := o.text
    r.lc    := LowerStr(o.text)
    r.win   := wr
    return r
}

ScanScreen() {
    result := {lines: [], text: "", lc: ""}
    SysGet, monCount, MonitorCount
    Loop, %monCount% {
        SysGet, m, Monitor, %A_Index%
        w := mRight - mLeft, h := mBottom - mTop
        if (w <= 0 || h <= 0)
            continue
        o := OcrRegion(mLeft, mTop, w, h)
        for i, ln in o.lines
            result.lines.Push(ln)
        result.text .= o.text
    }
    result.lc := LowerStr(result.text)
    return result
}

OcrRegion(x, y, w, h) {
    ; NOTE: this is a real screen capture. Anything drawn ON the screen is in the
    ; image, including your own always-on-top GUIs. If this script shows overlays,
    ; either exclude them from capture (SetWindowDisplayAffinity, 0x11, Win10 2004+)
    ; or hide them around the capture, or OCR will read your own overlay.
    o := {lines: [], text: ""}
    if (w <= 0 || h <= 0)
        return o
    hbm := HBitmapFromScreen(x, y, w, h)
    stream := HBitmapToRandomAccessStream(hbm)
    DllCall("DeleteObject", "Ptr", hbm)
    res := ocr_words(stream)
    for i, ln in res.lines {
        ln.x += x
        ln.y += y
        o.lines.Push(ln)
    }
    o.text := res.text
    return o
}

FindLine(scan, needle) {
    nl := LowerStr(needle)
    for i, ln in scan.lines {
        if (InStr(LowerStr(ln.text), nl))
            return {found: true, x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text}
    }
    return {found: false}
}

FindLineExact(scan, needle) {
    nl := LowerStr(needle)
    for i, ln in scan.lines {
        if (LowerStr(Trim(ln.text)) = nl)
            return {found: true, x: ln.x, y: ln.y, w: ln.w, h: ln.h, text: ln.text}
    }
    return {found: false}
}

ClickLineObj(ln) {
    ClickAt(ln.x + ln.w // 2, ln.y + ln.h // 2)
}

ClickAt(x, y) {
    global ClickDelayMs
    d := ClickDelayMs ? ClickDelayMs : 1000
    MouseMove, %x%, %y%, 10
    Sleep, %d%
    Click
    Sleep, 250
}

MonitorOf(x, y) {
    SysGet, cnt, MonitorCount
    Loop, %cnt% {
        SysGet, m, Monitor, %A_Index%
        if (x >= mLeft && x < mRight && y >= mTop && y < mBottom)
            return {left: mLeft, top: mTop, right: mRight, bottom: mBottom, w: mRight - mLeft, h: mBottom - mTop}
    }
    SysGet, pw, 0
    SysGet, ph, 1
    return {left: 0, top: 0, right: pw, bottom: ph, w: pw, h: ph}
}

LowerStr(s) {
    StringLower, o, s
    return o
}

HBitmapFromScreen(X, Y, W, H) {
    HDC := DllCall("GetDC", "Ptr", 0, "UPtr")
    HBM := DllCall("CreateCompatibleBitmap", "Ptr", HDC, "Int", W, "Int", H, "UPtr")
    PDC := DllCall("CreateCompatibleDC", "Ptr", HDC, "UPtr")
    DllCall("SelectObject", "Ptr", PDC, "Ptr", HBM)
    DllCall("BitBlt", "Ptr", PDC, "Int", 0, "Int", 0, "Int", W, "Int", H
                    , "Ptr", HDC, "Int", X, "Int", Y, "UInt", 0x00CC0020)
    DllCall("DeleteDC", "Ptr", PDC)
    DllCall("ReleaseDC", "Ptr", 0, "Ptr", HDC)
    Return HBM
}

HBitmapToRandomAccessStream(hBitmap) {
    static IID_IRandomAccessStream := "{905A0FE1-BC53-11DF-8C49-001E4FC686DA}"
         , IID_IPicture            := "{7BF80980-BF32-101A-8BBB-00AA00300CAB}"
         , PICTYPE_BITMAP := 1
         , BSOS_DEFAULT   := 0
    DllCall("Ole32\CreateStreamOnHGlobal", "Ptr", 0, "UInt", true, "PtrP", pIStream, "UInt")
    VarSetCapacity(PICTDESC, sz := 8 + A_PtrSize * 2, 0)
    NumPut(sz, PICTDESC)
    NumPut(PICTYPE_BITMAP, PICTDESC, 4)
    NumPut(hBitmap, PICTDESC, 8)
    riid := CLSIDFromString(IID_IPicture, GUID1)
    DllCall("OleAut32\OleCreatePictureIndirect", "Ptr", &PICTDESC, "Ptr", riid, "UInt", false, "PtrP", pIPicture, "UInt")
    DllCall(NumGet(NumGet(pIPicture + 0) + A_PtrSize * 15), "Ptr", pIPicture, "Ptr", pIStream, "UInt", true, "UIntP", size, "UInt")
    riid := CLSIDFromString(IID_IRandomAccessStream, GUID2)
    DllCall("ShCore\CreateRandomAccessStreamOverStream", "Ptr", pIStream, "UInt", BSOS_DEFAULT, "Ptr", riid, "PtrP", pIRandomAccessStream, "UInt")
    ObjRelease(pIPicture)
    ObjRelease(pIStream)
    Return pIRandomAccessStream
}

CLSIDFromString(IID, ByRef CLSID) {
    VarSetCapacity(CLSID, 16, 0)
    if res := DllCall("ole32\CLSIDFromString", "WStr", IID, "Ptr", &CLSID, "UInt")
        throw Exception("CLSIDFromString failed. Error: " . Format("{:#x}", res))
    Return &CLSID
}

ocr_words(file) {
    static OcrEngineStatics, OcrEngine, MaxDimension, BitmapDecoderStatics
    if (OcrEngineStatics = "") {
        CreateClass("Windows.Graphics.Imaging.BitmapDecoder", IBitmapDecoderStatics := "{438CCB26-BCEF-4E95-BAD6-23A822E58D01}", BitmapDecoderStatics)
        CreateClass("Windows.Media.Ocr.OcrEngine", IOcrEngineStatics := "{5BFFA85A-3384-3540-9940-699120D428A8}", OcrEngineStatics)
        DllCall(NumGet(NumGet(OcrEngineStatics + 0) + 6 * A_PtrSize), "ptr", OcrEngineStatics, "uint*", MaxDimension)   ; MaxImageDimension
        DllCall(NumGet(NumGet(OcrEngineStatics + 0) + 10 * A_PtrSize), "ptr", OcrEngineStatics, "ptr*", OcrEngine)      ; TryCreateFromUserProfileLanguages
        if (OcrEngine = 0) {
            MsgBox, 48, OCR, Windows OCR could not start. A language pack with OCR support may be missing.
            ExitApp
        }
    }

    out := {}
    out.lines := []
    out.text  := ""

    ; NULL-SAFE: any failed step returns an EMPTY read (the caller
    ; simply reads the next frame) instead of calling into a null
    ; object.  Before, one failed async step made the next DllCall
    ; target address "" -> ErrorLevel -4 -> thrown inside the
    ; caller's try, aborting that scan, click or pick outright
    ; (field log: "-4" entries in SmartClick/ScrambleWatcher).
    if (!file)
        return out
    IRandomAccessStream := file
    BitmapDecoder := 0
    DllCall(NumGet(NumGet(BitmapDecoderStatics + 0) + 14 * A_PtrSize), "ptr", BitmapDecoderStatics, "ptr", IRandomAccessStream, "ptr*", BitmapDecoder)   ; CreateAsync
    WaitForAsync(BitmapDecoder)
    if (!BitmapDecoder) {
        OcrDebug("OCR: image decode failed - frame skipped")
        CleanupStream(IRandomAccessStream)
        return out
    }
    BitmapFrame := ComObjQuery(BitmapDecoder, IBitmapFrame := "{72A49A1C-8081-438D-91BC-94ECFC8185C6}")
    if (!BitmapFrame) {
        CleanupStream(IRandomAccessStream)
        ObjRelease(BitmapDecoder)
        return out
    }
    DllCall(NumGet(NumGet(BitmapFrame + 0) + 12 * A_PtrSize), "ptr", BitmapFrame, "uint*", width)
    DllCall(NumGet(NumGet(BitmapFrame + 0) + 13 * A_PtrSize), "ptr", BitmapFrame, "uint*", height)
    if (width > MaxDimension) || (height > MaxDimension) {
        OcrDebug("OCR skipped a capture too large: " width "x" height " (max " MaxDimension ").")
        CleanupStream(IRandomAccessStream)
        ObjRelease(BitmapDecoder), ObjRelease(BitmapFrame)
        return out
    }
    BitmapFrameWithSoftwareBitmap := ComObjQuery(BitmapDecoder, IBitmapFrameWithSoftwareBitmap := "{FE287C9A-420C-4963-87AD-691436E08383}")
    if (!BitmapFrameWithSoftwareBitmap) {
        CleanupStream(IRandomAccessStream)
        ObjRelease(BitmapDecoder), ObjRelease(BitmapFrame)
        return out
    }
    SoftwareBitmap := 0
    DllCall(NumGet(NumGet(BitmapFrameWithSoftwareBitmap + 0) + 6 * A_PtrSize), "ptr", BitmapFrameWithSoftwareBitmap, "ptr*", SoftwareBitmap)   ; GetSoftwareBitmapAsync
    WaitForAsync(SoftwareBitmap)
    if (!SoftwareBitmap) {
        OcrDebug("OCR: bitmap conversion failed - frame skipped")
        CleanupStream(IRandomAccessStream)
        ObjRelease(BitmapDecoder), ObjRelease(BitmapFrame), ObjRelease(BitmapFrameWithSoftwareBitmap)
        return out
    }
    OcrResult := 0
    DllCall(NumGet(NumGet(OcrEngine + 0) + 6 * A_PtrSize), "ptr", OcrEngine, "ptr", SoftwareBitmap, "ptr*", OcrResult)   ; RecognizeAsync
    WaitForAsync(OcrResult)
    if (!OcrResult) {
        OcrDebug("OCR: recognition failed - frame skipped")
        CleanupStream(IRandomAccessStream)
        CleanupBitmap(SoftwareBitmap)
        ObjRelease(BitmapDecoder), ObjRelease(BitmapFrame), ObjRelease(BitmapFrameWithSoftwareBitmap)
        return out
    }

    LinesList := 0
    DllCall(NumGet(NumGet(OcrResult + 0) + 6 * A_PtrSize), "ptr", OcrResult, "ptr*", LinesList)   ; get_Lines
    if (!LinesList) {
        CleanupStream(IRandomAccessStream)
        CleanupBitmap(SoftwareBitmap)
        ObjRelease(BitmapDecoder), ObjRelease(BitmapFrame), ObjRelease(BitmapFrameWithSoftwareBitmap), ObjRelease(OcrResult)
        return out
    }
    lineCount := 0
    DllCall(NumGet(NumGet(LinesList + 0) + 7 * A_PtrSize), "ptr", LinesList, "int*", lineCount)   ; Size
    loop % lineCount {
        DllCall(NumGet(NumGet(LinesList + 0) + 6 * A_PtrSize), "ptr", LinesList, "int", A_Index - 1, "ptr*", OcrLine)   ; GetAt
        DllCall(NumGet(NumGet(OcrLine + 0) + 7 * A_PtrSize), "ptr", OcrLine, "ptr*", hText)   ; get_Text
        buffer := DllCall("Combase.dll\WindowsGetStringRawBuffer", "ptr", hText, "uint*", length, "ptr")
        lineText := StrGet(buffer, length, "UTF-16")

        DllCall(NumGet(NumGet(OcrLine + 0) + 6 * A_PtrSize), "ptr", OcrLine, "ptr*", WordsList)   ; get_Words
        DllCall(NumGet(NumGet(WordsList + 0) + 7 * A_PtrSize), "ptr", WordsList, "int*", wordCount)   ; Size
        lx1 := 9999999, ly1 := 9999999, lx2 := -9999999, ly2 := -9999999
        loop % wordCount {
            DllCall(NumGet(NumGet(WordsList + 0) + 6 * A_PtrSize), "ptr", WordsList, "int", A_Index - 1, "ptr*", OcrWord)   ; GetAt
            VarSetCapacity(RECT, 16, 0)
            DllCall(NumGet(NumGet(OcrWord + 0) + 6 * A_PtrSize), "ptr", OcrWord, "ptr", &RECT)   ; get_BoundingRect (X,Y,W,H floats)
            wx := NumGet(RECT, 0, "Float"), wy := NumGet(RECT, 4, "Float"), ww := NumGet(RECT, 8, "Float"), wh := NumGet(RECT, 12, "Float")
            if (wx < lx1)
                lx1 := wx
            if (wy < ly1)
                ly1 := wy
            if (wx + ww > lx2)
                lx2 := wx + ww
            if (wy + wh > ly2)
                ly2 := wy + wh
            ObjRelease(OcrWord)
        }
        ObjRelease(WordsList)

        line := {}
        line.text := lineText
        if (wordCount > 0) {
            line.x := Round(lx1), line.y := Round(ly1), line.w := Round(lx2 - lx1), line.h := Round(ly2 - ly1)
        } else {
            line.x := 0, line.y := 0, line.w := 0, line.h := 0
        }
        out.lines.Push(line)
        out.text .= lineText "`n"
        ObjRelease(OcrLine)
    }

    CleanupStream(IRandomAccessStream)
    CleanupBitmap(SoftwareBitmap)
    ObjRelease(BitmapDecoder)
    ObjRelease(BitmapFrame)
    ObjRelease(BitmapFrameWithSoftwareBitmap)
    ObjRelease(OcrResult)
    ObjRelease(LinesList)
    return out
}

CleanupStream(IRandomAccessStream) {
    Close := ComObjQuery(IRandomAccessStream, IClosable := "{30D5A829-7FA4-4026-83BB-D75BAE4EA99E}")
    DllCall(NumGet(NumGet(Close + 0) + 6 * A_PtrSize), "ptr", Close)
    ObjRelease(Close)
    ObjRelease(IRandomAccessStream)
}

CleanupBitmap(SoftwareBitmap) {
    Close := ComObjQuery(SoftwareBitmap, IClosable := "{30D5A829-7FA4-4026-83BB-D75BAE4EA99E}")
    DllCall(NumGet(NumGet(Close + 0) + 6 * A_PtrSize), "ptr", Close)
    ObjRelease(Close)
    ObjRelease(SoftwareBitmap)
}

CreateClass(string, interface, ByRef Class) {
    CreateHString(string, hString)
    VarSetCapacity(GUID, 16)
    DllCall("ole32\CLSIDFromString", "wstr", interface, "ptr", &GUID)
    result := DllCall("Combase.dll\RoGetActivationFactory", "ptr", hString, "ptr", &GUID, "ptr*", Class)
    if (result != 0) {
        if (result = 0x80004002)
            MsgBox No such interface supported
        else if (result = 0x80040154)
            MsgBox Class not registered
        else
            MsgBox % "OCR init error: " result
        ExitApp
    }
    DeleteHString(hString)
}

CreateHString(string, ByRef hString) {
    DllCall("Combase.dll\WindowsCreateString", "wstr", string, "uint", StrLen(string), "ptr*", hString)
}

DeleteHString(hString) {
    DllCall("Combase.dll\WindowsDeleteString", "ptr", hString)
}

WaitForAsync(ByRef Object) {
    if (!Object) {
        Object := 0
        return
    }
    AsyncInfo := ComObjQuery(Object, IAsyncInfo := "{00000036-0000-0000-C000-000000000046}")
    if (!AsyncInfo) {
        ObjRelease(Object)
        Object := 0
        return
    }
    loop {
        DllCall(NumGet(NumGet(AsyncInfo + 0) + 7 * A_PtrSize), "ptr", AsyncInfo, "uint*", status)   ; Status
        if (status != 0) {
            if (status != 1) {
                DllCall(NumGet(NumGet(AsyncInfo + 0) + 8 * A_PtrSize), "ptr", AsyncInfo, "uint*", ErrorCode)
                OcrDebug("OCR async error: " ErrorCode)
                ObjRelease(AsyncInfo)
                ObjRelease(Object)
                Object := 0
                return
            }
            ObjRelease(AsyncInfo)
            break
        }
        sleep 10
    }
    ObjectResult := 0
    DllCall(NumGet(NumGet(Object + 0) + 8 * A_PtrSize), "ptr", Object, "ptr*", ObjectResult)   ; GetResults
    ObjRelease(Object)
    Object := ObjectResult
}


