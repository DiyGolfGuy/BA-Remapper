# BA Remapper 5.3.1

Fixes found on the bay with 5.3.0.

## What's fixed

- **The sheet goes away after a Mulligan or Rehit.** After Mulligan on a hazard the relief sheet stayed up over the tee (your photo), for up to two minutes. The same could happen after Rehit. Cause: once the list is used, Remapper reads the corner again to see whether it is still up, and that read was being held back by a wait left over from before the list came up. It is now read as soon as GSPro has taken the press, and the sheet goes in about a second.
- **The buttons go back to normal with it.** While the sheet was stuck, Aim Right, Aim Left, Tee Left and Aim Up / Down were still on their relief jobs, so they did not aim. That is fixed with the sheet, and a press when no list is on screen now always does the button's own job.
- **Scramble cards are not read late.** The same leftover wait could delay the next shot's cards after cards had been found and taken. Fixed the same way.

Everything else is as in 5.3.0.

## How this was checked

- Windows CI, on screen: a round's view with GSPro 4's player board, then the water list, the box's Mulligan button, and the round's view back; the same with Rehit on the OB list; and scramble cards coming up while an old wait was still running, then again after a card was taken. The same tests fail on 5.3.0 and pass now.
- All 5.3.0 checks still pass, at 100% and 150% Windows scale.
- Not tested by the AI: your bay and the box itself. Please try the same hazard and Mulligan again.
