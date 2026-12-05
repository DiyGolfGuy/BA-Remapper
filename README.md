# BA Remapper

**Control box software for GSPro — by BA Custom Products LLC**

[Full how-to guide](HOW_TO_USE.txt) · [Scramble highlight with screenshots](docs/scramble-preview.md)

BA Remapper is the companion app for the BA Custom Products wireless control box. Out of the box, every button sends its printed GSPro hotkey with no software at all. BA Remapper adds the FN secondary layer (the yellow print) with an on-screen cheat sheet that shows a picture of your box, support for GSPro 4's relief list (the buttons work there without FN, and a one-press Mulligan when mulligans are on), scramble card picking from the box, on-screen Smart Clicks powered by built-in Windows OCR, your own custom layouts, and an automatic scramble shot picker. Free with your box; installs like any normal Windows program (a portable version is available too).


**Like it? Tell another sim golfer.** BA Remapper is free with every BA Custom Products control box; the boxes are at [bacustomproducts.com](https://www.bacustomproducts.com/). Sharing the site with a friend or your league is the best way to support it.

---

## Install

**Recommended — the installer:**

1. Download the **Setup** zip from the [latest release](../../releases/latest) (or bacustomproducts.com) and unzip it.
2. Run the `BARemapper_Setup` exe inside. If Windows SmartScreen appears, click **More info → Run anyway** (the app is not yet code-signed).
3. Follow the wizard — check **"Start BA Remapper with Windows"** for a sim PC and it boots ready forever.

The installer puts BA Remapper in Program Files, adds it to the Start Menu and **Add/Remove Programs** with a proper uninstaller, and keeps your settings and profiles in `Documents\BA Custom Products\Remapper` — uninstalling asks before touching them, so a reinstall picks up right where you left off. Installing a newer version over an older one upgrades in place.

**Upgrading:** exit the running app from its tray menu, then run the newer Setup over the installed version — your profiles and settings are kept. The installer adds **BA Remapper How To** to the Start menu; the portable ZIP includes **HOW_TO_USE.txt** beside the EXE.

**Portable option:** prefer no installer? Download the portable zip from the same release instead, unzip `BARemapper.exe` to a permanent folder of your choosing, and run it — same app, you manage the location.

**Requirements:** 64-bit Windows 10 or 11, GSPro. Smart Clicks and Auto-Pick Scramble use the OCR engine built into Windows (standard English installs qualify) — no extra software, no internet, nothing sent anywhere.

---

## Quick Start

1. Choose **Basic Secondary** for the yellow functions printed on the box.
2. **Button Mapping** turns ON by itself every time BA Remapper opens (Ctrl+F12 or the button turns it off to type). Tap for a white function; hold Reset Aim (A) and tap another button for its yellow function. FN + either club button sends Camera Clip / Clear View (B).
3. To change a function, choose **Customize a Copy**, give it a name, open the Builder, click a button, choose the action, and **Save**. The original preset and Windows Startup Profile stay unchanged. **New Blank** starts without secondary actions.
4. Optional: choose **Use Current Profile at Windows Startup**, then check **Start with Windows**.
5. Hold FN in GSPro to see the **cheat sheet**, a picture of your box with each button's job. On GSPro 4's water / OB relief list, the scramble cards and SCOUT it comes up **by itself** and the buttons work **without FN** (FN + Club is still Clear View). **Size and Place...** on the main window sets its size and spot. **Screen Guide...** shows those three screens and what each button does there.

**Button Mapping and Scramble Auto-Pick have separate status indicators.** Turning mapping off with Ctrl+F12 does not turn Auto-Pick off; use its own checkbox.

## What It Does

### Primary keys — always working
The box's white-printed functions (Heat Map, Putt, Flyover, Club Up/Down, Aim arrows, Tee position, Reset Aim, Shot Cam, Mulligan) work exactly as printed, remapper running or not. Turning the remapper OFF (Ctrl+F12 or the big button) restores plain typing everywhere.

### FN secondary layer
Hold the FN button (Reset Aim by default) and press any other button to fire its secondary function. Keep FN held and tap repeatedly — consecutive presses of the same Smart Click fire near-instantly, so you can cycle Next Option or walk the ball with Move Forward / Move Back as fast as you can tap.

Each button's secondary can be one of three types:

| Type | What it does |
|---|---|
| **GSPro Hotkey** | Sends any GSPro key, including scramble Select Shot 1–4, Camera Clip / Clear View (B), Mulligan, and every standard binding |
| **Smart Click (OCR)** | Reads the live GSPro screen, finds the menu button by its text, and clicks it — zero setup, works at any resolution and with any number of screens (keep every screen at the same Windows scale - see [Troubleshooting](#troubleshooting)) |
| **Taught Screen Click** | Clicks a fixed position you capture yourself (the classic method, still available) |

### Smart Clicks
Five relief actions are built in: **Move Forward, Move Back, Next Option, Drop Ball / Rehit, OB Rehit**, for GSPro 4's relief list (5.3.0 is for GSPro 4; the older GSPro relief menu is no longer read).

**GSPro 4 relief list.** GSPro 4 shows water and out-of-bounds relief as a numbered list at the top left (RELIEF OPTIONS / YOUR OPTIONS): a number picks a choice, Enter takes it, and on Flag Line B / F move the drop further back / closer. The same box buttons work there, pressing GSPro's own keys: **OB Rehit** = Rehit's number + Enter (1 on out of bounds, 3 on water), **Drop Ball / Rehit** = Enter on the highlighted choice, **Next Option** = the next number, **Move Forward / Move Back** = Closer / Further Back with Flag Line picked, and the box's **Mulligan** button takes the mulligan when Mulligan is one of the choices (its Ctrl+M as always, then Mulligan's number and Enter; nothing more when it isn't on the list). Without the list on screen a relief press sends nothing and says so. Anything more (Preview Lie, rotating the map) is the mouse or keyboard.

**No FN needed on GSPro 4's screens (5.3.0).** A light screen watch spots the relief list and the scramble cards; the cheat sheet comes up by itself and the buttons do that screen's jobs without FN (see the how-to guide).

**GSPro's SCOUT bar.** Shot Cam (J) opens SCOUT in GSPro: a target on the hole and a bar at the bottom of the screen. The aim arrows move the target, Shot Cam is AIM HERE and Reset Aim is RESET, as printed. While the bar is up, with no FN needed: **Tee Left / Tee Right** turn the view, **Club Up / Club Down** zoom, **Putt** = Go to pin, **Flyover** = Grid, **Heat Map** = Cancel. FN keeps your FN functions. The cheat sheet shows these at the top right. When SCOUT closes, every button is back to normal.

**Your own layout per screen.** In Button Builder, choose a screen under the box (Relief list, Scramble cards or SCOUT) and click a button to pick its job there: one of that screen's jobs, its own key, or nothing. The first change gives your profile its own layout for that screen, starting from the Basic one; **Use Basic Layout** takes it back. Basic Secondary always uses the Basic layouts (use Customize a Copy to change them).

### Where the buttons change: three GSPro screens
Most people keep the Basic layout: nothing to set. These are the only three screens where the box's buttons do something other than their printed job, and each comes up by itself in GSPro. The **Screen Guide** button on the main window (and in the Button Builder) shows the same pictures with what each button does there for your profile right now.

**Relief list** — your ball lands in water, a penalty area or out of bounds. GSPro 4 shows RELIEF OPTIONS (or YOUR OPTIONS) at the top left.

![GSPro 4 relief list: RELIEF OPTIONS at the top left](assets/screen-relief.jpg)

Basic layout: Aim Right = Enter (takes the highlighted choice), Aim Left = next choice, Tee Left = Rehit + Enter, Aim Up / Aim Down = closer / further back on a Flag Line drop, Mulligan = Mulligan + Enter when Mulligan is a choice.

**Scramble cards** — after each shot of a scramble, a card for every player's ball.

![GSPro scramble cards, one per player (example names)](assets/screen-scramble.jpg)

Basic layout: Reset Aim (tap) = card 1, Tee Left = card 2, Tee Right = card 3, Shot Cam = card 4 (GSPro shows where that ball is), Aim Right = take the picked card.

**SCOUT** — press Shot Cam (J) during a round: a target on the hole and the SCOUT bar at the bottom.

![GSPro SCOUT: the target and the SCOUT bar at the bottom](assets/screen-scout.jpg)

Basic layout, no FN needed: Tee Left / Tee Right = turn (Q / E), Club Up / Club Down = zoom (mouse wheel), Putt = Go to pin (W), Flyover = Grid (G), Heat Map = Cancel (Esc), Reset Aim = Reset (A), Shot Cam = Aim Here (J), aim arrows = move the target.

**To change a screen's layout:**
1. On the main window choose **Customize a Copy** (Basic Secondary itself is locked), then open the **Button Builder**.
2. Under the box picture, choose the screen in **SCREEN:**. The Screen Guide opens beside the Builder with that screen's picture, and the yellow print under each button now shows its job on that screen.
3. Click a button and pick its job from the list: one of that screen's jobs, **Own key** (its normal key) or **Nothing on this screen**. It saves at once.
4. **Use Basic Layout** puts that screen back. Choose **Play: tap and FN** to see the normal jobs again.

The layout check at the bottom of the Builder warns if a screen loses something it needs (a scramble card, taking the card, Enter on the relief list). Export / Import Profile carries the screen layouts too.

**Your own labels.** The cheat sheet names each job by itself. To use your own words (up to 17 letters): for an FN job, type it in **Label on the cheat sheet** in the button's window; on a screen, click the button and pick **Label on the sheet ...** at the bottom of the list. Leave it empty for the automatic name. A label only names the job; what is sent stays the same.

### Your own layout (v5.2.0)
**Customize a Copy**, open the **Button Builder** and click any button:
- **Tap alone:** keep the box print, choose a key, or **Custom key or combo…** (click the box, press the key — Ctrl / Alt / Shift combos work). A `*` on the Builder button marks a custom tap.
- **Hold FN:** GSPro Hotkey (list or custom key / combo), Smart Click, **Key Sequence** (up to 4 keys in a row with a set pause), Taught Screen Click, or None.
- **GSPro 4 relief-list Smart Clicks:** Choice 1 / 2 / 3 + Enter, Lateral Drop / Flag Line / Mulligan + Enter (finds the choice's number on screen), Rotate Left / Right (Q / E), Zoom In / Out, Recenter.
- **Test mode:** tick it in the Builder and press box buttons — the Builder shows what each one does; nothing is sent.
- **Layout check:** the Builder's bottom line flags anything worth a look (a screen click with no spot, two buttons tapping the same key).
- **Export / Import Profile:** a `.baprofile` file to copy a layout to another bay or share it. Imports are checked: a profile can only press keys — no Win-key combos, clicks or typed text — and anything else is turned off and listed.

### FN cheat sheet
Hold FN in GSPro and a picture of the control box appears (bottom left to start): every button where it sits on the box, the FN button in yellow, and each button's yellow function for the profile in use printed under it, so a custom layout shows its own functions. On the GSPro 4 relief list it follows the screen: the top line shows the choice picked, and each button says what it does for that choice (ENTER: FLAG LINE, NEXT: 3 REHIT, CLOSER (F) / FURTHER BACK (B) only with Flag Line picked), changing as soon as another choice is picked. **Show FN cheat sheet** on the main window turns it on or off. **Size and Place...** shows it over GSPro with a size slider (20% to 80% of the screen width, live); drag it where you want it and **Lock it in** to keep that size and spot.

### Built-in preset: "Basic Secondary"
Select **Basic Secondary** from the profile dropdown and the yellow print on the box just works — zero programming:

| FN + button | Action |
|---|---|
| CLUB DOWN or CLUB UP | Camera Clip / Clear View (B) |
| TEE LEFT | OB Rehit |
| AIM UP | Move Forward |
| AIM DOWN | Move Back |
| AIM LEFT | Next Option |
| AIM RIGHT | Drop Ball / Rehit |
| TEE RIGHT | Green Grid (G) — not printed on the box; shown on the cheat sheet |
| HEAT MAP | Club Throw (Shift+C) — not printed on the box; shown on the cheat sheet |

The preset is locked so it always matches the print — it can't be edited, reset, or renamed. Its **Restore** button restores that preset only. To customize, use **Customize a Copy** to keep its working functions in an editable profile; **New Blank** starts with no secondaries.

### Auto-Pick Scramble
Check **Auto-Pick Scramble Shot**, choose a delay (15 seconds is a useful starting point), and check **Show chosen card highlight and countdown**. Return to GSPro and keep it active. BA Remapper watches for GSPro's scramble shot-select cards whenever the app is running. After your chosen delay (5 / 10 / 15 / 20 seconds, with an optional chosen-card highlight and countdown), it picks the best ball by pressing its shot key (1–4):

1. **Fewest strokes first** — a 2nd-shot ball always beats a closer 3rd-shot ball from a penalty drop
2. **Green always wins** among those — a ball on the green beats any distance advantage elsewhere
3. **Shortest distance** decides the rest

The lie is not judged otherwise — rough, woods and concrete never stop a pick. If the group wants a longer ball from a better lie, they pick it themselves before the countdown ends.

[See the Windows preview screenshots and behavior notes](docs/scramble-preview.md).

**Chosen-card preview (v5.1.2):** a bright green outline marks the card leading the same vote the picker uses. The panel shows its card number, parsed feet/inches or yards, lie, shot number, selection reason and remaining time. It is click-through and keeps GSPro focused; you can still pick another card's Select (older GSPro: USE) button yourself. The existing countdown preference now controls both the highlight and panel. If no readable choice is available it says Reading Cards without highlighting a card. The frame hides when the game loses focus, moves/resizes before its next read, or the card positions become stale. Nothing new is assigned to the printed box buttons.

The cards are read over and over while the countdown runs (every 2 seconds, from the moment they appear), so the decision is made before zero. Each read votes for the card it would pick; at zero, after a quick look that the cards are still up, the card most reads agree on gets its key — one bad frame can't swing it, and a pick the players make in the last second is never overridden.

Lie and shot number are read from each card's lie row only, so a player name like "Woods" or "Sandy" can never be mistaken for a lie. The row is read whether the screen reader returns it as one piece ("ROUGH 4TH") or two, and a single misread letter ("R0UGH") is tolerated. When the screen reader skips a card's distance (it can miss one on the putting-green grid, and skips a lone digit like "8"), that card's distance area is read again close up. Pick manually any time — when the cards close, the countdown cancels silently. If nothing can be decided by zero, it keeps reading a few more seconds; if the cards still can't be read completely, the picker stands down and leaves the choice to the players. It never guesses. Works with 2, 3, or 4 player groups. The setting is global (all profiles).

### Button Builder
The Builder window mirrors the physical panel — same layout, with each button's current secondary printed in yellow beneath it, exactly like the box. Click any button to set its secondary in one dialog (hotkey list, Smart Click list, position capture, or none). The action dialog shows a plain-language preview, enables only the selected action type, and applies the action when you press **Save**. Cancel leaves the profile unchanged. Other Builder changes save automatically. The FN modifier itself explains its role instead of offering a secondary that cannot fire. Built-in presets are visibly read only and offer **Customize a Copy**.

### Profiles
Each profile is a plain .ini file in the profiles folder — copy them, back them up, share them. The **Windows Startup Profile** (tagged [BOOT]) is what loads at Windows startup, kept separate from whatever you're experimenting with, so the sim always boots into a known state.

### Start with Windows
Check the box and BA Remapper launches hidden at every boot — straight to the tray, Windows Startup Profile loaded, mapping ON, nothing to touch. Another program opening it (for example a BayLauncher game card) gets the same: tray only, startup profile, mapping ON. Opened by hand from the desktop, Start menu or taskbar, the window shows, also with mapping ON. The tray balloon confirms it, and the green BA icon's tooltip shows the live state. The startup chain is self-healing: the app repairs its startup shortcut, re-enables itself if Windows' Startup-apps list has it disabled, clears the download flag that can silently block logon launches, and writes every launch to `launch_log.txt` so boot behavior is never a mystery.

---

## Files and Diagnostics

Everything lives in `Documents\BA Custom Products\Remapper\` — visible, plain files, no registry data, no hidden folders.

| File | Purpose |
|---|---|
| `settings.ini` | App-wide preferences |
| `profiles\*.ini` | One file per profile |
| `launch_log.txt` | Every app launch: time, version, manual / WINDOWS-STARTUP / opened-by-program, exe path, and the program that opened it |
| `ocr_last_scan.txt` | Written by the **OCR Test** button — everything the OCR currently reads, with coordinates |
| `ocr_last_miss.txt` | Written when a Smart Click can't find its target — shows exactly what the screen said |
| `scramble_last_decision.txt` | Written on every auto-pick or stand-down — each card's lie, shot number, and distance as parsed, the exact text read on each card, how many reads agreed on the pick, or the reason it stood down |
| `ocr_last_scramble_miss.txt` | Written when auto-pick stands down — every line on screen with its position |
| `scramble_card<N>.bmp` | Written when even the close-up read can't find card N's distance — the exact area that was read |
| `scramble_log.txt` | The same record for the last ~100 picks and stand-downs, so an earlier miss is never lost when a later pick succeeds |
| `ocr_trace.txt` | Every FN and button press on a Smart Click profile, and every Smart Click step by step: each screen read, where it found the button, the click — or why it held off |
| `error_log.txt` | Any internal error the app caught and recovered from, with version and location |

The **OCR Test** button (main window and tray menu) scans the GSPro window on demand and opens the result in Notepad — the first stop for any "it didn't click" question. With scramble cards on screen it also shows which card the auto-pick would choose from that exact frame (no key is sent).

**OCR Test** (main window) saves what Windows reads on the GSPro screen, for support.

**Factory Reset** is a separate action with explicit confirmation and an optional backup enabled by default. It removes profiles, preferences and the auto-start shortcut, then exits. Backups go beside the Remapper folder under `Remapper Backups`, outside the folder being reset. The program and diagnostic logs remain. Use Windows Add/Remove Programs to uninstall an installed copy.

The main window, Builder and action editor can be resized and scrolled when they exceed the available screen area. Text keeps its normal Windows scaling, and reopening a window moves it back into a connected monitor's usable area.

---

## Troubleshooting

**SmartScreen prompt on first run** — click More info → Run anyway. Once per downloaded file; the app clears the flag automatically after that.

**"Smart App Control blocked a file that may be unsafe"** — Windows 11's Smart App Control (a stricter feature than SmartScreen) blocks unsigned apps with no override. Windows Security → App & browser control → Smart App Control settings → Off. Note Windows makes this a one-way switch.

**Didn't start with Windows** — check `launch_log.txt`. No WINDOWS-STARTUP line after a reboot means Windows didn't run it: check Task Manager → Startup apps → BARemapper is Enabled (the app re-enables this itself on next manual run), and see the Smart App Control note above. A WINDOWS-STARTUP line present means it ran — check the tray for the green BA icon.

**Several screens: the cheat sheet flickers or never comes up, the buttons don't change on the relief list, the scramble cards or SCOUT, or Mulligan / Rehit moves the highlight but the choice isn't taken** — check each screen's Windows scale: Settings → System → Display, click each screen and look at **Scale**. Every screen must use the **same** scale (all 100 %, or all 150 %). When GSPro's screen has a different scale from the others (for example the projector at 100 % and the monitors at 150 %), BA Remapper 5.4.1 looks at the wrong part of GSPro's picture. When it can't see the list, Aim Right stays the arrow key and the Mulligan button sends only GSPro's Ctrl+M (which moves the highlight) with no Enter. Set them all the same, then sign out of Windows and back in (or restart) so every program picks up the change. The screens' resolutions may differ; only the scale must match. This has fixed it on every PC where we have seen it.

**Still: Mulligan or Rehit moves the highlight but the choice isn't taken, Aim Right acts like the arrow key, or FN jobs don't work — with every screen at the same scale** — GSPro, or the program that starts it (GSPro's launcher, your launch monitor's connector), is probably running **as administrator** while BA Remapper is not. Windows does not let a normal program send keys to a program running as administrator, and BA Remapper then cannot see the box's buttons while GSPro is in front; the box's own keys still reach GSPro, so Mulligan moves the highlight but nothing presses Enter. Check: Task Manager → Details → right-click a column heading → Select columns → tick **Elevated**; GSPro.exe should say **No**. Fix: right-click GSPro and the program that starts it → Properties → Compatibility → untick **Run this program as an administrator**, then start them again. (Running BA Remapper as administrator too also works, but Windows then asks every time it opens and may not start it with Windows.) Also confirm Button Mapping is ON and the intended profile is selected.

**The sheet stayed up, or a button did the wrong job on the relief list, the scramble cards or SCOUT** — Ctrl+F12 twice (mapping off and on) clears it. Then send `ocr_trace.txt` (and `ocr_trace_old.txt` if present) from the settings folder: it lists what Remapper saw and which keys it sent, with the time of day.

**A Smart Click missed** — press OCR Test with the menu on screen and send in `ocr_last_scan.txt`, plus `ocr_trace.txt` and `error_log.txt` if present. Nearly every miss is wording or layout the dump reveals immediately.

**Auto-pick didn't pick** — send `scramble_last_decision.txt` (or `scramble_log.txt` if it picked later) and any `scramble_card<N>.bmp`; they show each card exactly as read and the reason it stood down.

**A box button does nothing** — press it a few times, then open tray menu → **Key Test (last keys received)** (F5 in that window refreshes it). A button that never shows up there isn't reaching the PC at all — a hardware problem, not a settings one.

**FN keyboard actions are missed** — the app focuses GSPro and holds each secondary key for 60 ms. If GSPro runs as administrator, see the entry above. Confirm Button Mapping is ON and the intended profile is selected. Smart Clicks and primary key behavior are separate paths.

**Typing goes weird in other apps** — mapping is ON and catching your keys. Ctrl+F12 toggles it off instantly.

---

## Version History

**v5.4.1** — Fixed, from the bay with 5.4.0: on an out-of-bounds list over GSPro's red tint the cheat sheet did not come up until the view moved. Not reproduced with the screenshot of that list (the sheet comes up within a second on 5.4.0 too); the likeliest cause - the red ground's shadows looking like panel paint, read in vain before the list came up, then a wait - is ruled out: GSPro's own list colours appearing are now read at once, and the trace says what a read saw when it found no list. Recenter is read once more, larger, when it was missed. Button Mapping OFF gives Ctrl+M back to the keyboard. A custom tap key with Ctrl, Alt or Shift goes out as a normal press. New: SCOUT without FN (Tee Left / Right turn, Club Up / Down zoom, Putt = Go to pin, Flyover = Grid, Heat Map = Cancel); Basic Secondary's FN + Tee Right = Green Grid and FN + Heat Map = Club Throw; your own layout per screen (relief list, scramble cards, SCOUT); your own labels; the Screen Guide with a real picture of each screen. Export carries screen layouts and labels.

**v5.4.0** — New: GSPro's SCOUT bar works from the box (Putt = Go to pin, Flyover = Grid, Tee Left = Clubs, Tee Right = Cancel, FN + aim arrows turn and zoom), with the cheat sheet coming up by itself. Fixed, from the bay with 5.3.1: the relief sheet could still stay up over the next shot after Mulligan or Enter, with the aim buttons on their relief jobs (GSPro does not take the list away the instant of the press, and a read made as it closed remembered the wrong picture). Every press on the relief list is quicker (the highlighted choice is read from one screen copy instead of 20 single reads), the Mulligan button's Ctrl+M (which the box sends in one instant) now reaches GSPro as a normal key press, M held 60 ms under Ctrl (reported from the bay: the button had to be held or pressed several times while Remapper ran; not yet confirmed there), and on the relief list the button goes by the list the screen watch already has. On a 1280-wide picture LATERAL DROP could be read as DROP and the choices below it moved up one number: fixed. DROP ZONE is printed by name. `ocr_trace.txt` now records the Mulligan button's press and keys, and a full trace is kept as `ocr_trace_old.txt`.

**v5.3.1** — Found on the bay with 5.3.0: after a Mulligan (or Rehit) on the relief list the sheet could stay up over the next shot for up to two minutes with the aim buttons still on their relief jobs, and in a scramble the next shot's cards could be read late. A wait left over from an earlier picture held the watch's read back; it no longer can.

**v5.3.0** — GSPro 4 only: the older GSPro relief menu's reading and Reset Smart Click Spots are removed. New installs start on Basic Secondary. The cheat sheet is now a real picture of the V2.5 box (round buttons) with the yellow print on it. A light screen watch (a few pixels, short reads of one part of the picture; it goes by a dark panel, a coloured button on a card and the words, not by exact colours) finds GSPro 4's relief list and the scramble cards: the sheet comes up by itself and says what each button does on that screen, and the buttons work there without FN. Scramble: Reset Aim (tap) / Tee Left / Tee Right / Shot Cam pick card 1-4 (GSPro shows that ball), Aim Right takes it; Auto-Pick takes the box's card at zero.

**v5.2.2** — Mulligan button on GSPro 4's water relief list: it highlighted Mulligan but did not press Enter (the highlighted 4th card was not read: its number circle shifted its line out of the list's column). The highlighted card now always counts, a card without its detail line still counts, text beside the list can't hide a title, the list is read again while GSPro moves the map, and Enter alone takes a Mulligan that is already highlighted.

**v5.2.1** — GSPro 4 relief list: the Mulligan button takes the mulligan when Mulligan is one of the choices (choice 4 on water, 2 on out of bounds; Ctrl+M as always, then its number and Enter; never Enter on its own), and the FN cheat sheet follows the list and the highlighted choice (ENTER: <choice>, NEXT: <choice>, Closer / Further Back only with Flag Line picked).

**v5.2.0** — Custom layouts: custom keys and combos, key sequences, custom tap (white) keys, GSPro 4 relief-list actions (choice by number or name, rotate, zoom, recenter), Builder test mode, layout check, and Export / Import of profiles with safety checks. FN cheat sheet: a picture of the control box with each button's yellow function at the bottom left of GSPro while FN is held (on/off, live size and drag-to-place on the main window). Typing in the app's own text boxes now gets the plain box keys.

**v5.1.6** — GSPro 4's new relief list (water: Lateral Drop / Flag Line / Rehit; out of bounds: Rehit, plus Mulligan when mulligans are on) works from the box: OB Rehit presses Rehit's number + Enter, Drop Ball / Rehit presses Enter, Next Option moves to the next choice, Move Forward / Move Back press F / B on Flag Line. The older relief menu works exactly as before.

**v5.1.5** — GSPro's update renamed the scramble card button from **USE** to **Select**, and Auto-Pick only looked for USE, so it never saw the cards (no countdown, no frame, no pick). It now accepts either word, so old and new GSPro both work. Reading, voting, the countdown, the pick rule and the shot key are unchanged.

**v5.1.4** — Mapping turns ON every time the app opens, whatever opens it. A bay where BayLauncher's golf card opens the Remapper used to get the full window with mapping OFF; now it stays in the tray with the startup profile and mapping ON, like Windows startup. Opened by hand, the window shows with mapping ON. A program reopening it while it runs turns mapping back ON without popping the window up. `launch_log.txt` names the program that opened it.

**v5.1.3** Checked against real GSPro 2-, 3- and 4-player scramble screens with the real Windows reader. The card-strip safety net now reads 45%–92% of the game height (GSPro's USE buttons sit at about 74–76%, which the 25%–75% strip cut through, so it found 0 of 3 and 0 of 4 cards). The chosen-card frame now fits the real card edges. The preview windows are no longer owned by the GSPro window, so the two programs' input is never tied together. Windows CI now reads those real screens on every build.

**v5.1.2** Adds a click-through highlight and explanation for the voted scramble card. Feet-only OCR readings such as `100'` retain their actual value; letter-based green-distance recovery uses the same validation as numeric readings. If a full GSPro read misses the scramble cards, the watcher retries the central card strip on the same game display. Windows regression cases now require three/four-card selection and preserve green/fringe/yard behavior. See [DEVELOPMENT.md](DEVELOPMENT.md) for validation status. [Download v5.1.2](https://github.com/DiyGolfGuy/BA-Remapper/releases/tag/v5.1.2).

**v5.1.1** — Keeps the 64-bit build. Green distances: curly or prime feet/inch marks are read the same as plain ones (the 64-bit build was reading 14' 7" with a misread mark as 141 ft), and an inch mark read as `1'` (`291 71'` for 29' 7", found with the real Windows reader) is no longer taken as 29,171 ft; a green distance over 199 ft is treated as unreadable. The installer refuses 32-bit Windows. Windows CI now reads drawn scramble cards with the real Windows OCR in the 64-bit build.

**v5.1.0** — Separate mapping/Auto-Pick status, Customize a Copy, visibly locked presets, action previews and modal Save/Cancel editing, readable scrollable settings windows, clearer Windows Startup Profile wording, Quick Start, and an OCR-only Reset Smart Click Spots that also clears transient click caches. Factory reset is separate and offers backup first. Repeated FN-down events no longer cause an extra Reset Aim when FN is released. FN hotkeys focus GSPro and use a 60 ms key press instead of an instantaneous SendInput tap; primary keys, Smart Click matching/learning and scramble choice logic are unchanged. Game behavior still needs a live GSPro check on the sim PC.

**v5.0.9** — Basic Secondary: Camera Clip / Clear View (B) now works with FN on either club button. On a box whose club buttons send I and K the other way round (the reason to tick Swap Club Up/Down), FN + Club Down landed on Club Up, which had nothing assigned, so Clear View did nothing. The key trace now logs the key a secondary sent, an FN combo with nothing assigned, and the active profile.

**v5.0.8** — Auto-pick reads the cards all through the countdown and votes on every read, so the decision is made before zero and the key goes out right at zero (after a quick check that the cards are still up). When the screen reader skips a card's distance — CARTER's 28' 0" on the putting green, a lone "8" — that card's distance area is read again close up: enlarged, with only the white text kept, and with a marker word beside a single digit. A zero read as the letter O on the green is accepted. New tray item: Key Test (last keys received).

**v5.0.7** — Drop Ball / Rehit / Go to DZ is confirmed by Move Forward and Move Back in their locked places, so the changing word no longer forces a slow full read; locked sizes are judged against the menu's text-height range. The OB dialog's wobbling Rehit button is allowed for. A menu re-sliding in after Move Back is waited out; a press with no menu up still stops quickly. Auto-pick remembers each card across screen reads (the putting-green grid spoils a different card each frame), drops stand-alone grid marks, reads green feet/inches even with misread marks, and tries 6 times. Every FN/button event is traced.

**v5.0.6** — Smart Clicks are fast again: the first press on a PC verifies the menu with two reads and locks in every button's position; later presses read only that button's small area. Spots re-learn automatically when the GSPro window size changes (or via tray → Reset Smart Click spots). A sliding/zooming menu is never clicked; extra Drop Ball taps during a press are dropped; the scramble watcher pauses while FN is held. Auto-pick rule: fewest strokes → green always wins → shortest; the lie no longer stops a pick (5.0.5 stood down on CONCRETE). Green distances parse correctly when the ' mark reads as a 1.

**v5.0.5** — Fixes auto-pick standing down on screens where the text reader splits a card's lie row in two ("ROUGH" | "4TH") — the v5.0.4 lie-row change only looked at the "4TH" piece. Smart Clicks now click only when two back-to-back screen reads agree on the button's position, so a menu caught mid-animation can never send a click between Drop Ball and Move Back. A failed screen read is skipped instead of aborting the press, and two reads never run on top of each other. Fixes OCR Test failing (and the trace / miss / error logs never being created) on PCs that had not written those files before. New `scramble_log.txt`; OCR Test shows the card auto-pick would choose.

**v5.0.4** — Reliability release. Scramble picker reads lie and shot from the lie row only (player names can no longer be mistaken for a lie, so a ball on the green always wins as intended), rejects mangled distance reads, and re-reads frames spoiled by the animated green grid instead of giving up. Smart Clicks: full support for the mulligans-off relief menu and the Rehit-only OB dialog, screen read starts the moment FN is pressed, menus still fading in are waited out, scans never collide, picks the GSPro game window by size so connector apps can't confuse it, on-screen messages appear on the game screen on multi-monitor rigs. Internal errors are logged and recovered from instead of stopping a feature.

**v5.0** — Smart Clicks (Windows OCR, menu-verified clicking), Basic Secondary built-in preset, Auto-Pick Scramble with penalty-aware best-ball logic and on-screen countdown, Select Shot 1–4 hotkeys, Builder yellow secondary labels, rapid-tap fast paths, self-healing Windows startup, full diagnostics suite.

**v4.x** — Builder redesigned to mirror the physical panel, per-profile .ini storage in Documents, boot profile system, mutex-based reopen, Startup-folder auto-start, auto-save everywhere.

---

## Source and Transparency

The complete application source (`BARemapper.ahk`) and the installer script (`BARemapper_Setup.nsi`) are published in this repository — what you install is exactly what you can read. BA Remapper makes no network connections, collects nothing, and sends nothing anywhere; every file it writes lives visibly in your Documents folder. Each release lists the SHA-256 of its download so you can verify your copy (`certutil -hashfile <file> SHA256`).

---

## Support

BA Custom Products — bacustomproducts@gmail.com
Include the relevant file from the Diagnostics table above and it's usually a one-reply fix.

