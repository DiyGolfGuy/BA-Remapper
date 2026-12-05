# Website note: BA Remapper and screens at different Windows scales

A note for the bacustomproducts.com (store) session. Written 2026-12-04 by the Claude Code session working on BA Remapper. **No new version, no download change, no email.** It adds help wording for the BA Remapper page; apply it whenever Bruce says.

## Why

Several customers with more than one screen had the cheat sheet flicker or never come up, and the box's buttons did not change on GSPro's relief list, scramble cards or SCOUT. Each had GSPro's screen at a different Windows scale from the other screens (for example the projector at 100 % and the monitors at 150 %). Setting every screen to the same scale fixed it on every PC where it was seen (Bruce, 2026-12-04). BA Remapper 5.4.1 cannot work with mixed scales; a fix is being tested and is not released.

## Change on the page

1. If the page says BA Remapper works at **any Windows scale** (or "any scaling"), change it to: **works at any resolution and with any number of screens; keep every screen at the same Windows scale.**
2. Add to the page's help / FAQ:

> **I have more than one screen and the cheat sheet flickers or never comes up, the box's buttons don't change on GSPro's relief list, scramble cards or SCOUT, or Mulligan / Rehit moves the highlight but the choice isn't taken.**
> Check each screen's Windows scale: Settings > System > Display, click each screen and look at Scale. Every screen must use the same scale (all 100 %, or all 150 %). Set them the same, then sign out of Windows and back in (or restart). The screens' resolutions may differ; only the scale must match.

> **Every screen has the same scale, and Mulligan or Rehit still moves the highlight but the choice isn't taken, or Aim Right acts like the arrow key.**
> GSPro, or the program that starts it (GSPro's launcher, your launch monitor's connector), is probably set to run as administrator. Windows does not let a normal program send keys to a program running as administrator. Right-click GSPro and the program that starts it > Properties > Compatibility > untick "Run this program as an administrator", then start them again.

## Keep the claims accurate

- Do not say a newer version fixes mixed scales until one is released.
- Both customers' problems, the Mulligan / Enter one included, went away with the same scale on every screen (Bruce, 2026-12-04, "as far as I know"). The administrator answer is the second thing to check: documented Windows behaviour, reproduced on a test PC, not seen on a customer's PC.
- The same wording is in the GitHub README (Troubleshooting) and in HOW_TO_USE.txt.
