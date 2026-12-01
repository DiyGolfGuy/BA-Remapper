# BA Remapper 5.4.1

A change for a report from the bay with 5.4.0, a SCOUT layout without FN, two new FN jobs, and ways to make the box your own on each GSPro screen. Most people keep the Basic layout: nothing to set.

## Fixed

- **Out of bounds over GSPro's red tint.** Reported from the bay with 5.4.0: on an out-of-bounds list among houses the cheat sheet did not come up until the view moved. With the screenshot of that list, both 5.4.0 and 5.4.1 bring the sheet up within a second in our tests, so the cause on the bay is not confirmed. 5.4.1 rules out the likeliest cause: GSPro tints the out-of-bounds ground red, and its shadows can look like a dark panel to the screen watch, so it could read the corner in vain before the list came up and then wait. Now, the moment GSPro's own list colours appear in the corner, the list is read at once, whatever came before. If it happens again, `ocr_trace.txt` now says what a read saw when it found no list.
- **Recenter** is read once more, larger, when its word was not found the first time (on that screenshot at one picture size it was missed).
- **Button Mapping OFF gives Ctrl+M back to the keyboard.** 5.4.0 still took Ctrl+M with mapping off and passed it on a quarter second late, and a second Ctrl+M within 0.3 s was lost. The Mulligan key now switches off and on with the mapping.
- **A custom tap key with Ctrl, Alt or Shift in it** (say Ctrl+M on Putt) goes out as a normal key press, like every FN key, so GSPro sees the modifier. Plain tap keys keep their quick tap.
- **Export Profile** now carries a profile's screen layouts and labels (new in this version).

## New

**FN jobs in Basic Secondary.** FN + Tee Right = **Green Grid** (G). FN + Heat Map = **Club Throw** (Shift+C; GSPro decides when a throw is allowed). Clear View stays on both club buttons. Neither is printed on the box; the cheat sheet shows both.

**SCOUT without FN.** Press Shot Cam (J) during a round to open GSPro's SCOUT. While its bar is up:

| Button | Does |
|---|---|
| Tee Left / Tee Right | turn the view (Q / E) |
| Club Up / Club Down | zoom in / out (mouse wheel) |
| Putt | Go to pin (W) |
| Flyover | Grid (G) |
| Heat Map | Cancel (Esc) |
| Reset Aim | Reset (A), as printed |
| Shot Cam | Aim here (J), as printed |
| Aim arrows | move the target |

Hold FN and the buttons do their FN jobs. The cheat sheet shows all of it at the top right.

**Your own layout per screen.** In Button Builder, choose a screen under the box picture (Relief list, Scramble cards or SCOUT) and click a button to pick its job there: one of that screen's jobs, its own key, or nothing. **Use Basic Layout** puts the screen back. Basic Secondary always uses the Basic layouts; choose Customize a Copy to change them. The layout check warns if a screen loses something it needs.

**Your own labels.** Type your own words (up to 17 letters) for a button's FN job ("Label on the cheat sheet" in the button's window) or for its job on a screen ("Label on the sheet ..." in the Builder's list). They show on the cheat sheet, in the Builder and in the Screen Guide. A label only changes the name shown, never what the button sends.

**Screen Guide.** A new button on the main window (and in the Builder) shows a real GSPro picture of each of the three screens where the buttons change, when each one comes up, and what each button does there for your profile.

## For support

`ocr_trace.txt` (main window, Open Folder) now also says when GSPro's list colours came into the corner and the list was read at once, and what a read saw when it found no list although GSPro's list colours were there.

## How this was checked

- Windows CI, on screen: Bruce's out-of-bounds screenshot of 2026-12-01 is shown after the round's view, and after 2.8 seconds of the red scene moving without the list; the cheat sheet must be up within 2.5 seconds (it was up in under a second, on 5.4.0 as well). The same list is read at four picture sizes.
- SCOUT, the relief lists and the scramble cards are tested on Bruce's own GSPro screenshots at several picture sizes, in a window that stands in for GSPro. The cheat sheet was drawn over each screen and checked by eye.
- The box's keys were also sent as real keystrokes by another program, including the Windows key the box sends with Shot Cam and the Pause key it sends after Putt: each press is handled once and neither extra key reaches the game.
- Labels, screen layouts, Export and Import, and the Screen Guide are tested in the app on Windows.
- Not tested by the AI: a bay and the box itself.
