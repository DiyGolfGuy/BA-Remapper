# BA Remapper 5.4.0

Fixes from the bay with 5.3.1, and GSPro's new SCOUT bar on the box.

## Fixed

- **The sheet goes away after Mulligan, Rehit or Enter.** On 5.3.1 the relief sheet could still stay up over the tee, with the aim buttons on their relief jobs. Cause: GSPro does not take the list away the instant you press. Remapper read the corner again about a second after the press, could still read the closing list, and then remembered the spot a moment later, when the list was already gone. From then on it compared the tee picture with itself and took the list for still being up. Now the spot is copied before the read, and a list that goes while it is being read counts as closing. As a second safeguard, while a list is up Remapper checks it with a read every 8 seconds.
- **Every press on the relief list is quicker.** Each press read 20 points off the screen one by one to find the highlighted choice. With the sheet up, Windows takes about a screen frame for each such read. It is now one screen copy.
- **Mulligan button.** Reported from the bay with 5.3.1: with Remapper running, the box's Mulligan button had to be held or pressed several times, on the relief list and in play, while Ctrl+M on a keyboard worked. Two changes. The button's Ctrl+M now passes straight through: 5.3.0 had put two conditions on that key, and Windows had to wait for Remapper's answer to them at every press, which is late whenever Remapper is busy with the screen. And on the relief list the button goes by the list Remapper already has on the sheet instead of reading the screen again (on the test PC 1.3 s from the press to its keys on 5.3.1, 0.8 s now). Not yet confirmed on the bay.
- **DROP ZONE** is printed by its name on the sheet like the other choices.

## New: GSPro's SCOUT bar

Shot Cam (J) now opens SCOUT in GSPro: a target on the hole and a bar at the bottom of the screen. While that bar is up:

| Button | Does |
|---|---|
| Aim arrows | move the target, as always |
| Shot Cam | AIM HERE |
| Reset Aim (tap) | RESET |
| Putt | GO TO PIN |
| Flyover | GRID |
| Tee Left | CLUBS |
| Tee Right | CANCEL |
| FN + Aim Left / Right | turn the view |
| FN + Aim Up / Down | zoom in / out |

Mulligan, Heat Map and Club Up / Down keep their own jobs. The cheat sheet shows these at the top right while the bar is up. When SCOUT closes, every button is back to normal.

## For support

`ocr_trace.txt` (main window, Open Folder) now records the Mulligan button's press and each key it sends, and why the sheet went away. A full trace is kept as `ocr_trace_old.txt` instead of being deleted.

## How this was checked

- Windows CI, on screen: the relief list stays up after the box's Mulligan button, Enter and Rehit and is taken away while Remapper reads it again. On 5.3.1 this test fails (the sheet was still up after 12 s, Aim Left still on its relief job). On 5.4.0 the sheet went within half a second every time.
- The Mulligan button is pressed in the test as a real Ctrl+M keystroke with the list and the sheet up.
- The relief lists and the SCOUT bar in the tests are Bruce's own GSPro screenshots of 2026-11-30 (13 of them, from more than one course and hole): drop zone, penalty area with every choice highlighted, the lie's preview, out of bounds with a mulligan, and SCOUT plain, with the club arcs and on the green. Each is read as captured (about 3400 x 2130) and shrunk to 2560, 1920 and 1280 wide (SCOUT down to 1024 wide), and shown on screen in a window that stands in for GSPro.
- Other picture shapes (16:9, 21:9, 4:3, 5:4): there are no GSPro screenshots of SCOUT in those shapes. They are tested with a drawn bar, sized both by the picture's height and by its width.
- Not tested by the AI: a bay and the box itself.
