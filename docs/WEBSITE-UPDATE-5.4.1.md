# Website update: BA Remapper 5.4.1

A note for the bacustomproducts.com (store) session. Apply it on top of [WEBSITE-UPDATE-5.4.0.md](WEBSITE-UPDATE-5.4.0.md). Nothing here asks for emails, payments or any other change. Written 2026-12-01 by the Claude Code session that built 5.4.1.

**Status: RELEASED 2026-12-01** on Bruce's word ("Let's get that new one out ... So I can sync it from my website", 14:58). Source: squash commit `5cdfbfbe788ee2e36aace4ebbaee12931b28d667` (PR #16); release workflow run 46743844713 passed (tests, installer, upgrade over 5.0.9, packages). The public files below were downloaded again after publication and match their published SHA-256; the app inside says 5.4.1.

## Do this, in order (after the release)

1. **The download.** Bruce runs the store's sync himself. The site's updater picks `BARemapper_Setup_v5.4.1.zip` from the public GitHub release. Check afterwards that the page offers 5.4.1 and that the file matches the size and SHA-256 below.
2. **The page.** Replace the SCOUT paragraph and add the paragraphs and the version history line below.
3. **Anything that shows a version, date, file size or checksum** takes its value from the table.
4. **No email** goes out for this update unless Bruce asks for one.

## Release facts

| | |
|---|---|
| Version | **5.4.1** |
| Released | 2026-12-01 (21:11 UTC, 3:11 pm Central) |
| Release page | https://github.com/DiyGolfGuy/BA-Remapper/releases/tag/v5.4.1 (marked latest) |
| Setup | `BARemapper_Setup_v5.4.1.zip`, 1,384,022 bytes, SHA-256 `e88c9046fc6bca5555e5ee8f6c766d5e741f52c0293ebe911864a074327d79b6` |
| Portable | `BARemapper_v5.4.1_portable.zip`, 1,438,306 bytes, SHA-256 `5550b4b77adaf63de3d013aa7b0dde11b27e11359322763ea1b93a03d4bccd36` |
| Requirements | Unchanged: 64-bit Windows 10 or 11, GSPro, a BA Custom Products control box |
| Upgrade | Run the new setup over the old version; profiles and settings are kept. |

## All the updates in 5.4.1, in one list

1. **From Bruce's bay with 5.4.0:** on an out-of-bounds list over GSPro's red tint, the cheat sheet once did not come up until the view moved. The screen watch now reads the list as soon as GSPro's list colours appear, whatever came before. (Not reproduced in testing: with the screenshot of that list the sheet came up within a second on 5.4.0 too. Say "improved", not "fixed", until Bruce confirms it on a bay.)
2. **Fixed:** with Button Mapping OFF, Ctrl+M on the keyboard is the keyboard's own again (5.4.0 still took it and passed it on late).
3. **New FN jobs in Basic Secondary:** FN + Tee Right = Green Grid, FN + Heat Map = Club Throw.
4. **New SCOUT layout, no FN needed:** Tee Left / Right turn, Club Up / Down zoom, Putt = Go to pin, Flyover = Grid, Heat Map = Cancel; Reset Aim and Shot Cam as printed; the aim arrows move the target.
5. **New: your own layout per screen** (relief list, scramble cards, SCOUT), set in Button Builder.
6. **New: your own labels** on the cheat sheet.
7. **New: Screen Guide** - a real GSPro picture of each screen where the buttons change, and what each button does there.

## Page wording

**SCOUT (replaces the 5.4.0 SCOUT paragraph):**

> GSPro's SCOUT screen works from the box, no FN needed. Press Shot Cam to open it and move the target with the aim arrows. Tee Left and Tee Right turn the view, the club buttons zoom, Putt goes to the pin, Flyover shows the grid and Heat Map cancels. Reset Aim and Shot Cam do what is printed on them. The cheat sheet comes up by itself and shows what each button does.

**FN jobs (add to the Basic Secondary description):**

> Hold FN for the yellow jobs printed on the box, plus two more shown on the cheat sheet: FN + Tee Right for GSPro's green grid and FN + Heat Map for Club Throw (GSPro decides when a throw is allowed).

**Make it yours (new paragraph):**

> Most players keep the Basic layout. If you want to change it, Button Builder lets you pick what each button does on GSPro's relief list, the scramble cards and SCOUT, and give any job your own name on the cheat sheet. The Screen Guide shows a picture of each of those screens and what every button does there.

**Version history.** Add at the top:

- **5.4.1**: SCOUT works without FN; FN + Tee Right = Green Grid, FN + Heat Map = Club Throw; your own layout per screen and your own labels; Screen Guide. Fixes: the cheat sheet comes up sooner on GSPro's relief list (reported on an out-of-bounds list over the red tint); with mapping off, Ctrl+M on the keyboard is the keyboard's own again.

## Keep the claims accurate

- Tested by the AI on Windows CI (PR check 142837722500; release run 46743844713), with Bruce's own GSPro screenshots in a window that stands in for GSPro. That is not a bay: do not write that anything new in 5.4.1 was tested on a bay until Bruce says so.
- The red-tint change is tested on Bruce's screenshot of that list, with a moving red view drawn from it before the list. The bay problem itself was not reproduced; do not call it fixed until Bruce says so.
- SCOUT's turn and zoom directions follow GSPro's own keys (Q / E, mouse wheel); not yet confirmed on a bay.
- Club Throw is GSPro's Shift+C. GSPro decides when a throw is allowed; do not promise it works on every shot.
- SCOUT is GSPro's name for its screen. GSPro can change that screen again; the wording should not promise it will always match.
