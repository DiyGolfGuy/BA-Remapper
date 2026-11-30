# BA Remapper 5.4.0

Fixes from the bay with 5.3.1, and GSPro's new SCOUT bar on the box.

## Fixed

- **The sheet goes away after Mulligan, Rehit or Enter.** On 5.3.1 the relief sheet could still stay up over the tee, with the aim buttons on their relief jobs. Cause: GSPro does not take the list away the instant you press. Remapper read the corner again about a second after the press, could still read the closing list, and then remembered the spot a moment later, when the list was already gone. From then on it compared the tee picture with itself and took the list for still being up. Now the spot is copied before the read, and a list that goes while it is being read counts as closing. As a second safeguard, while a list is up Remapper checks it with a read every 8 seconds.
- **Every press on the relief list is quicker.** Each press read 20 points off the screen one by one to find the highlighted choice. With the sheet up, Windows takes about a screen frame for each such read. It is now one screen copy.
- **Mulligan button.** Reported from the bay with 5.3.1: with Remapper running, the box's Mulligan button had to be held or pressed several times, on the relief list and in play, while Ctrl+M on a keyboard worked at once. The box sends Ctrl and M in the same instant. Remapper now takes the box's Ctrl+M and gives GSPro a normal press instead: Ctrl down, M held 60 ms, Ctrl up, the same press the FN keys use. The press goes out when the button is let go (a tap is about a tenth of a second), or after a quarter second if the button is held. One button press is one mulligan, also when the box sends its key several times. Nothing waits on that key any more (5.3.0 had put two conditions on it). On the relief list the button goes by the list Remapper already has on the sheet instead of reading the screen again. Not yet confirmed on the bay.
- **Relief list on a small picture.** At 1280 wide, "LATERAL DROP" could be read as "DROP" and every choice below it moved up one number (Rehit would have pressed Flag Line's). Found with the new screenshots, fixed. At 1920 wide and above it read correctly.
- **Recenter** is clicked in the middle of its button; the click could land near the button's lower edge.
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
- The Mulligan button is pressed in the tests as a Ctrl+M whose four key events arrive at once (as the box sends them), as short taps while Remapper is busy, and with the list and the sheet up. Each must reach the game window as one press with M held 40 ms or more under Ctrl. The test's keys are sent by a program, not by a box.
- The relief lists and the SCOUT bar in the tests are Bruce's own GSPro screenshots of 2026-11-30 (13 of them, from more than one course and hole): drop zone, penalty area with every choice highlighted, the lie's preview, out of bounds with a mulligan, and SCOUT plain, with the club arcs and on the green. Each is read as captured (about 3400 x 2130) and shrunk to 2560, 1920 and 1280 wide (SCOUT down to 1024 wide), and shown on screen in a window that stands in for GSPro.
- Other picture shapes (16:9, 21:9, 4:3, 5:4): there are no GSPro screenshots of SCOUT in those shapes. They are tested with a drawn bar, sized both by the picture's height and by its width.
- Not tested by the AI: a bay and the box itself.
