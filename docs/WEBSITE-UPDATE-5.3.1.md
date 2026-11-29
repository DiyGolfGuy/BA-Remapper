# Website update: BA Remapper 5.3.1

A note for the bacustomproducts.com (store) session. Apply it on top of [WEBSITE-UPDATE-5.3.0.md](WEBSITE-UPDATE-5.3.0.md): that note has the page wording for the 5.3 features, this one only adds the fix release. Nothing here asks for emails, payments or any other change. Written 2026-11-28 by the Claude Code session that built 5.3.1.

**Status: RELEASED 2026-11-28 (night).** Bruce (22:24, from the bay): "Get it built and pushed to git so I can sync download and test."

## Do this, in order

1. **The download.** Bruce runs the store's sync himself. The site's updater picks `BARemapper_Setup_v5.3.1.zip` from the public GitHub release. Check afterwards that the page offers 5.3.1 and that the file matches the size and SHA-256 below.
2. **The page.** If the 5.3.0 wording is not on the page yet, apply WEBSITE-UPDATE-5.3.0.md first. Then add the version history line below. No other wording changes: 5.3.1 changes no feature.
3. **Anything that shows a version, date, file size or checksum** takes its value from the table.
4. **No email** goes out for this update unless Bruce asks for one.

## Release facts (from the published files, downloaded and checked)

| | |
|---|---|
| Version | **5.3.1** |
| Released | 2026-11-28, 10:57 pm Central (published 2026-11-29 04:57 UTC) |
| Release page | https://github.com/DiyGolfGuy/BA-Remapper/releases/tag/v5.3.1 |
| Setup | `BARemapper_Setup_v5.3.1.zip`, 1,198,598 bytes, SHA-256 `9cbb8bc096e5fa1d9c6925bcc1885fe742a6907a7e731da8a325655f264f34a4` |
| Setup link | https://github.com/DiyGolfGuy/BA-Remapper/releases/download/v5.3.1/BARemapper_Setup_v5.3.1.zip |
| Portable | `BARemapper_v5.3.1_portable.zip`, 1,247,712 bytes, SHA-256 `3934c3f21b9f1a7de97ce39f60fbff82276d8df1d6db0c4677cafbdfc359278c` |
| Checksums file | `SHA256SUMS.txt` on the release page (both files match it) |
| Source | main `a3ddaa12c0d9b47e1ab9e4d095184327385d8127` |
| Requirements | Unchanged: 64-bit Windows 10 or 11, GSPro, a BA Custom Products control box |
| Upgrade | Run the new setup over the old version; profiles and settings are kept. |

## What 5.3.1 fixes

Found by Bruce on a bay with 5.3.0, the evening it was released:

1. After a Mulligan on a hazard (also after Rehit, and at times after Enter on a drop) the cheat sheet stayed up over the next shot, for up to two minutes, and Aim Right, Aim Left, Tee Left and Aim Up / Down stayed on their relief jobs, so they did not aim. Fixed: the sheet goes when GSPro closes the list, and the buttons are back to normal with it.
2. In a scramble, the next shot's cards could be picked up late after cards had been found and taken. Fixed.
3. The sheet leaves sooner in general when a list or the cards close.

**Version history.** Add at the top:

- **5.3.1**: Fix: after a Mulligan or Rehit on the relief list the cheat sheet could stay up and the aim buttons stay on their relief jobs. Scramble cards are no longer picked up late.

## Keep the claims accurate

- Tested by the AI on Windows CI with tests that replay the report (they fail on 5.3.0 and pass on 5.3.1). Not tested by the AI: a real bay. Bruce is testing 5.3.1 on a bay himself; do not write that it was tested on a bay until he says so.
- Anyone who downloaded 5.3.0 in the hours it was the latest should update to 5.3.1. On 5.3.0, a stuck sheet clears with Ctrl+F12 (mapping off) and Ctrl+F12 again (mapping on).
