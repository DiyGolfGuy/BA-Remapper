# Website update: BA Remapper 5.4.2

A note for the bacustomproducts.com (store) session. Apply it on top of [WEBSITE-UPDATE-5.4.1.md](WEBSITE-UPDATE-5.4.1.md); it replaces the wording in [WEBSITE-NOTE-SCREENS.md](WEBSITE-NOTE-SCREENS.md). Nothing here asks for emails, payments or any other change. Written 2026-12-07 by the Claude Code session that built 5.4.2.

**Status: RELEASED 2026-12-07** on Bruce's word ("go ahead and build and release the newest one", 12:45). Source: squash commit `7204aa49c0ec0760e9ae38a61732f384b6f7b87e` (PR #17); release workflow run 47927899940 passed (the full test suite, installer, upgrade over 5.0.9, packages). The public files below were downloaded again after publication and match their published SHA-256; the program inside says 5.4.2.

## Do this, in order (after the release)

1. **The download.** Bruce runs the store's sync himself. The site's updater picks `BARemapper_Setup_v5.4.2.zip` from the public GitHub release. Check afterwards that the page offers 5.4.2 and that the file matches the size and SHA-256 below.
2. **The page.** Apply the wording below.
3. **Anything that shows a version, date, file size or checksum** takes its value from the table.
4. **No email** goes out for this update unless Bruce asks for one.

## Release facts

| | |
|---|---|
| Version | **5.4.2** |
| Released | 2026-12-07 (22:05 UTC, 4:05 pm Central) |
| Release page | https://github.com/DiyGolfGuy/BA-Remapper/releases/tag/v5.4.2 (marked latest) |
| Setup | `BARemapper_Setup_v5.4.2.zip`, 1,385,060 bytes, SHA-256 `c56ca9f3f432c0e021404d7e95036c852b6ae606c768c977836808c9b4c80644` |
| Portable | `BARemapper_v5.4.2_portable.zip`, 1,440,204 bytes, SHA-256 `1035180d0ef465b9172843a663d2f4278442bedd2bc55b2ca471197b11bce340` |
| Requirements | Unchanged: 64-bit Windows 10 or 11, GSPro, a BA Custom Products control box |
| Upgrade | Run the new setup over the old version; profiles and settings are kept. |

## The updates in 5.4.2

1. **Fixed: screens with different Windows scales.** With GSPro on a screen at a different scale from the others (say the projector at 100 % and the monitors at 150 %), the cheat sheet could flicker or never come up, the buttons did not change on the relief list, the scramble cards or SCOUT, and Mulligan or Rehit moved GSPro's highlight without taking the choice. 5.4.2 works with any mix of scales.
2. **Fixed: GSPro's relief list with five choices** (penalty area, no penalty: 1 Lateral Drop, 2 Play It As It Lies, 3 Flag Line, 4 Rehit, 5 Mulligan). On a smaller GSPro picture the choices could be numbered one off, or Rehit or Mulligan missed; every choice now keeps GSPro's own number, and Rehit and Mulligan are found even when their title is hard to read.

## Wording for the page

1. Where the page says what screens work (or where the 2026-12-04 note had it say "keep every screen at the same Windows scale"): **works at any resolution and with any number of screens, also when they use different Windows scales.**
2. Help / FAQ entry (replaces the 2026-12-04 one):

> **I have more than one screen and the cheat sheet flickers or never comes up, the box's buttons don't change on GSPro's relief list, scramble cards or SCOUT, or Mulligan / Rehit moves the highlight but the choice isn't taken.**
> Update to BA Remapper 5.4.2 or later. If it still happens, set every screen to the same Windows scale: Settings > System > Display, click each screen and set Scale to the same value (all 100 %, or all 150 %). Then sign out of Windows and back in (or restart). The screens' resolutions may differ; only the scale must match.

3. Version history line:

> **5.4.2** — Screens with different Windows scales work (the cheat sheet, the relief list, scramble cards, SCOUT, Mulligan and Rehit). GSPro's relief list with five choices keeps every choice on GSPro's own number.

## Keep the claims accurate

- Checked on a Windows test PC with a second, virtual screen at mixed scales and 4K; 5.4.1 failed the mixed layouts and 5.4.2 passed them all. The five-choice list was checked with a picture built from real GSPro screenshots (no screenshot of that exact list yet). Running on Bruce's own bays since the evening of 2026-12-07 ("its working on my bays good"); not tried on a customer's mixed-scale PC yet: say "works with", not "proven on every PC". The two customers' mixed-scale problems went away with the same scale on every screen (Bruce, 2026-12-04); 5.4.2 on their PCs is not reported yet.
- Keep it to what to do: no explanations of why (Bruce, 2026-12-04: "they dont care how or why it just needs to work"). Nothing about administrator rights.
