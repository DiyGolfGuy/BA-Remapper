# BA Remapper 5.4.2

Two fixes: PCs with more than one screen, and GSPro's relief list with five choices. Install over your old version: profiles and settings are kept.

## Fixed

- **Screens with different Windows scales.** With GSPro on a screen at a different scale from the others (say the projector at 100 % and the monitors at 150 %), the cheat sheet could flicker or never come up, the buttons did not change on the relief list, the scramble cards or SCOUT, and Mulligan or Rehit moved GSPro's highlight without taking the choice. 5.4.2 works with any mix of scales. If you set every screen to the same scale to get around this, you can leave it that way.
- **The relief list with five choices** (penalty area, no penalty: 1 Lateral Drop, 2 Play It As It Lies, 3 Flag Line, 4 Rehit, 5 Mulligan). On a smaller GSPro picture a choice could be numbered one off, or Rehit or Mulligan missed, so a button could take the wrong choice or none. Every choice now keeps GSPro's own number, Rehit and Mulligan are found even when their title is hard to read, and the cheat sheet shows PLAY IT AS IT LIES by name.

## If something still looks wrong with several screens

Set every screen to the same Windows scale: Settings > System > Display, click each screen and set **Scale** to the same value (all 100 %, or all 150 %). Then sign out of Windows and back in (or restart). If it still happens, send `ocr_trace.txt` and `launch_log.txt` (main window, Open Folder) to BA Custom Products.

## For support

`launch_log.txt` and `ocr_trace.txt` (main window, Open Folder) now list each screen with its size and Windows scale, and which screen GSPro is on.

## How this was checked

On a Windows test PC with a second, virtual screen: GSPro's screen at 100 % with the main screen at 150 %, the other way round, and 4K. 5.4.1 failed the mixed layouts; 5.4.2 passed every layout with the relief list, the scramble cards, SCOUT, the Mulligan button and the box's own keys. The five-choice list was checked with a picture built from real GSPro screenshots (there is no screenshot of that exact list yet), as it comes up and after the Mulligan button, from 4K down to 1152 wide. Not yet tried on a bay or with a projector.
