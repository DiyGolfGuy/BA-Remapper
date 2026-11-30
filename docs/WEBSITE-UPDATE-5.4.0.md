# Website update: BA Remapper 5.4.0

A note for the bacustomproducts.com (store) session. Apply it on top of [WEBSITE-UPDATE-5.3.0.md](WEBSITE-UPDATE-5.3.0.md) and [WEBSITE-UPDATE-5.3.1.md](WEBSITE-UPDATE-5.3.1.md). Nothing here asks for emails, payments or any other change. Written 2026-11-30 by the Claude Code session that built 5.4.0.

**Status: NOT RELEASED YET.** Built and tested on Windows CI on 2026-11-30; it goes public only on Bruce's word. Until this line says RELEASED and the table below is filled in, change nothing on the site.

## Do this, in order (once released)

1. **The download.** Bruce runs the store's sync himself. The site's updater picks `BARemapper_Setup_v5.4.0.zip` from the public GitHub release. Check afterwards that the page offers 5.4.0 and that the file matches the size and SHA-256 below.
2. **The page.** Add the SCOUT paragraph and the version history line below. If the 5.3.0 wording is not on the page yet, apply WEBSITE-UPDATE-5.3.0.md first.
3. **Anything that shows a version, date, file size or checksum** takes its value from the table.
4. **No email** goes out for this update unless Bruce asks for one.

## Release facts

To be filled in from the published files after the release (version 5.4.0, release page `https://github.com/DiyGolfGuy/BA-Remapper/releases/tag/v5.4.0`, setup `BARemapper_Setup_v5.4.0.zip`, portable `BARemapper_v5.4.0_portable.zip`, sizes, SHA-256, source commit). Requirements unchanged: 64-bit Windows 10 or 11, GSPro, a BA Custom Products control box. Upgrade: run the new setup over the old version; profiles and settings are kept.

## All the updates in 5.4.0, in one list

Found by Bruce on a bay with 5.3.1 on 2026-11-30:

1. **The cheat sheet could still stay up after Mulligan or Enter on the relief list**, with Aim Right, Aim Left, Tee Left and Aim Up / Down still on their relief jobs. GSPro does not take the list away the instant of the press; a read made as it closed remembered the wrong picture. Fixed, with a second safeguard: while a list is up it is checked by a read every 8 seconds.
2. **Presses on the relief list are quicker.** Finding the highlighted choice took 20 separate screen reads at every press; it is one now.
3. **Mulligan button.** Bruce reported that with 5.3.1 running the box's Mulligan button had to be held or pressed several times (on the hazard list and in play), while Ctrl+M on a keyboard worked. Remapper now takes the box's Ctrl+M and gives GSPro a normal press (M held 60 ms under Ctrl, sent when the button is let go or after a quarter second if it is held; one press per button press), and on the relief list it uses the list already shown on the sheet instead of reading the screen again. (Not confirmed on the bay before this build; see "Keep the claims accurate".)
4. **New: GSPro's SCOUT bar from the box.** GSPro's Shot Cam key (J) now opens SCOUT, a target on the hole with a bar at the bottom of the screen. While it is up: Putt = Go to pin, Flyover = Grid, Tee Left = Clubs, Tee Right = Cancel, FN + Aim Left / Right turn the view, FN + Aim Up / Down zoom. The aim arrows move the target, Shot Cam is Aim here and Reset Aim is Reset, as printed. The cheat sheet shows all of it at the top right.
5. **Relief list on small pictures (1280 wide).** "LATERAL DROP" could be read as "DROP" and the choices below it moved up one number. Fixed.
6. **Support file.** `ocr_trace.txt` now records the Mulligan button's press and keys and why the sheet went away; a full file is kept as `ocr_trace_old.txt`.

## Page wording

**SCOUT (add where the relief list and scramble cards are described):**

> GSPro's SCOUT screen works from the box too. Press Shot Cam to open it, move the target with the aim arrows, and press Shot Cam again to aim there. While SCOUT is open, Putt goes to the pin, Flyover shows the grid, Tee Left shows the club distances and Tee Right cancels. Hold FN and use the aim arrows to turn and zoom the view. The cheat sheet comes up by itself and shows what each button does.

**Version history.** Add at the top:

- **5.4.0**: GSPro's SCOUT screen works from the box. Fixes: the cheat sheet could still stay up after Mulligan or Enter on the relief list; presses on the relief list are quicker; the Mulligan button uses the list already on the sheet.

## Keep the claims accurate

- Tested by the AI on Windows CI. The stuck-sheet test fails on 5.3.1 and passes on 5.4.0.
- SCOUT and the relief lists are tested on Bruce's own GSPro screenshots of 2026-11-30 at several picture sizes, in a window that stands in for GSPro. That is not a bay: do not write that SCOUT was tested on a bay until Bruce says so.
- Other picture shapes than Bruce's 16:10 are tested with a drawn SCOUT bar only.
- Do not write that the Mulligan button problem is "fixed" until Bruce has tried it on a bay. Accurate wording: "the Mulligan button's Ctrl+M now reaches GSPro as a normal key press, and on the relief list it uses the list already on the sheet."
- SCOUT is GSPro's name for its screen. GSPro can change that screen again; the wording should not promise it will always match.
- Nothing about colours has changed: "Does not depend on exact colours" stays the accurate wording.
