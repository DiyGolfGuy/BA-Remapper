# BA Remapper 5.4.0

Fixes from the bay with 5.3.1, and GSPro's new SCOUT bar on the box.

## Fixed

- **The sheet goes away after Mulligan, Rehit or Enter.** On 5.3.1 the relief sheet could still stay up over the tee, with the aim buttons on their relief jobs. Cause: GSPro leaves the list on screen for about a second after the press. Remapper read the corner again in that second, could still read the list, and then remembered the spot a moment later, when the list was already gone. From then on it compared the tee picture with itself and took the list for still being up. Now the spot is copied before the read, and a list that goes while it is being read counts as closing. As a second safeguard, while a list is up Remapper checks it with a read every 8 seconds.
- **Every press on the relief list is quicker.** Each press read 20 points off the screen one by one to find the highlighted choice. With the sheet up, Windows takes about a screen frame for each such read. It is now one screen copy.
- **Mulligan button on the relief list.** With the list up, the button now goes by the list Remapper already has on the sheet instead of reading the screen again, and its Ctrl+M watch no longer depends on a condition being answered in time. On the test PC the button took 1.3 s from the press to its keys on 5.3.1.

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
- The SCOUT bar in the tests is a drawing made from bay photos, not a GSPro screenshot.
- Not tested by the AI: a bay, the box itself, and SCOUT in a real GSPro.
