# BA Remapper 5.3.1

Fixes found on the bay with 5.3.0.

## What's fixed

- **The sheet goes away after a Mulligan or Rehit.** After Mulligan on a hazard the relief sheet stayed up over the tee (your photo), for up to two minutes. The same could happen after Rehit. Cause: once the list is used, Remapper reads the corner again to see whether it is still up, and that read was being held back by a wait left over from before the list came up. Now the sheet goes when the list's words go: Remapper keeps watching the words it read and takes the sheet away within about half a second of GSPro closing the list.
- **The buttons go back to normal with it.** While the sheet was stuck, Aim Right, Aim Left, Tee Left and Aim Up / Down were still on their relief jobs, so they did not aim. That is fixed with the sheet, and a press when no list is on screen now always does the button's own job.
- **Quicker to go away in general.** When a list or the cards close, the second look now comes after 0.15 s instead of 0.4 s, and cards that are up are checked twice as often.
- **Scramble cards are not read late.** The same leftover wait could delay the next shot's cards after cards had been found and taken. Fixed the same way.

Everything else is as in 5.3.0.

## How this was checked

- Windows CI, on screen: a round's view with GSPro 4's player board, then the water list, the box's Mulligan button, and the round's view back; the same with Rehit on the OB list; and scramble cards coming up while an old wait was still running, then again after a card was taken. The same tests fail on 5.3.0 and pass now.
- All 5.3.0 checks still pass, at 100% and 150% Windows scale.
- Not tested by the AI: your bay and the box itself. Please try the same hazard and Mulligan again.
