# Website update: BA Remapper 5.4.3

A note for the bacustomproducts.com (store) session. Apply it on top of [WEBSITE-UPDATE-5.4.2.md](WEBSITE-UPDATE-5.4.2.md); the screens wording there stays. Nothing here asks for emails, payments or any other change. Written 2026-12-22 by the Claude Code session that built 5.4.3.

**Status: RELEASED 2026-12-22** on Bruce's word ("Yes push it out now and I'll sync it and try it on a bay", 17:20). Source: squash commit `392cec1718480774ff11238c8b1db3330f26b338` (PR #18); release workflow run 51196497676 passed. The public files below were downloaded again after publication and match their published SHA-256; the program inside says 5.4.3.

## Do this, in order (after the release)

1. **The download.** Bruce runs the store's sync himself. The site's updater picks `BARemapper_Setup_v5.4.3.zip` from the public GitHub release. Check afterwards that the page offers 5.4.3 and that the file matches the size and SHA-256 below.
2. **The page.** Apply the wording below.
3. **Anything that shows a version, date, file size or checksum** takes its value from the table.
4. **No email** goes out for this update unless Bruce asks for one.

## Release facts

| | |
|---|---|
| Version | **5.4.3** |
| Released | 2026-12-22 (23:32 UTC, 5:32 pm Central) |
| Release page | https://github.com/DiyGolfGuy/BA-Remapper/releases/tag/v5.4.3 (marked latest) |
| Setup | `BARemapper_Setup_v5.4.3.zip`, 1,386,084 bytes, SHA-256 `4656e5e877cfc80653221c4bed11e828c78836ecc51c3dbf4149708e62435904` |
| Portable | `BARemapper_v5.4.3_portable.zip`, 1,441,818 bytes, SHA-256 `8dd73825b32febefb927fb5823cbe433defd3595d472d3592e01500e93823a1d` |
| Requirements | Unchanged: 64-bit Windows 10 or 11, GSPro, a BA Custom Products control box |
| Upgrade | Run the new setup over the old version; profiles and settings are kept. |

## Wording for the page

1. Where the page describes SCOUT: **Tee Left / Tee Right turn the view, Club Up / Club Down zoom and the aim arrows move the target - hold the button to keep going.**
2. Version history line:

> **5.4.3** — On GSPro's SCOUT bar, relief list and scramble cards every quick tap counts. On the SCOUT bar, hold a button to keep turning, zooming or moving the target.

## Keep the claims accurate

- Checked on a Windows test PC with a stand-in for GSPro showing real screenshots, Full HD and 4K. Not tried on a bay at the time of writing.
- What to do only, no explanations of why (Bruce, 2026-12-04). Nothing about administrator rights.
