# Website update: BA Remapper 5.3.0

A note for the bacustomproducts.com (store) session. It has the facts and wording for the BA Remapper page and for the GitHub repository description. Use the site's own release and listing procedure to apply them. Nothing here asks for emails, payments or any other change. Written 2026-11-27 and completed at the release on 2026-11-28 by the Claude Code session that built 5.3.0.

**Status: RELEASED 2026-11-28.** Bruce (17:33): "lets get this fully commited ill sync to my store and download from my store also leave a note for my store about all the updates so we can update everything."

## Do this, in order

1. **The download.** Bruce runs the store's sync himself. The site's updater picks `BARemapper_Setup_v5.3.0.zip` from the public GitHub release, so the file needs no hand edit. Check afterwards that the page offers 5.3.0 and that the file matches the size and SHA-256 below.
2. **The page.** Apply "What's new", "Page wording to update", the version history line and the FAQ entries below. If the 5.2.1 and 5.2.2 changes are not on the page yet, apply [WEBSITE-UPDATE-5.2.1.md](WEBSITE-UPDATE-5.2.1.md) and [WEBSITE-UPDATE-5.2.2.md](WEBSITE-UPDATE-5.2.2.md) first.
3. **Anything that shows a version, date, file size or checksum** takes its value from the release facts table.
4. **Claims.** Read "Keep the claims accurate" at the end before publishing wording. Bruce is testing this release on a bay after downloading it from the store; do not write that it was tested on a bay until he says so.
5. **No email** goes out for this update unless Bruce asks for one.

## Release facts (from the published files, downloaded and checked 2026-11-28)

| | |
|---|---|
| Version | **5.3.0** |
| Released | 2026-11-28 (published 23:54 UTC, 5:54 pm Central) |
| Release page | https://github.com/DiyGolfGuy/BA-Remapper/releases/tag/v5.3.0 |
| Setup | `BARemapper_Setup_v5.3.0.zip`, 1,198,397 bytes, SHA-256 `4c8ce03bbf83d93a91eae5c8534b90e4b92a92a57b4d24afec6ac3879c283773` |
| Setup link | https://github.com/DiyGolfGuy/BA-Remapper/releases/download/v5.3.0/BARemapper_Setup_v5.3.0.zip |
| Portable | `BARemapper_v5.3.0_portable.zip`, 1,247,238 bytes, SHA-256 `af035be2b841a6888c9e78a11b35a59a564043830d45a89a78b85229103eaf2e` |
| Checksums file | `SHA256SUMS.txt` on the release page (both files match it) |
| Source | main `be915f8203bc745bb8dd5c1098c7771cfc496917` |
| Requirements | Unchanged: 64-bit Windows 10 or 11, GSPro, a BA Custom Products control box |
| Upgrade | Run the new setup over the old version; profiles and settings are kept (checked by the installer upgrade test on every build). Both new settings are on by default: nothing to set up. |

## All the updates in 5.3.0, in one list

What a customer sees:

1. The cheat sheet is a picture of their control box with each button's yellow job on it.
2. It comes up by itself on GSPro 4's water / OB relief list and on the scramble cards, shows only that screen's jobs, and goes away when the screen closes.
3. On those screens the buttons work without holding FN.
4. Scramble cards can be picked from the box (bottom row picks, Aim Right takes; Auto-Pick takes the picked card at zero).
5. A box press always goes to GSPro, also after a click on another screen.
6. The Builder shows the box picture and lists every GSPro hotkey by name.
7. A "share bacustomproducts.com" link on the main window.

What changed underneath (say it only where the page has room for detail):

8. It does not go by exact colours: a dark panel, a strongly coloured button of any colour on a card, and the words Windows reads; each PC learns what its own cards look like.
9. A relief choice the reader misses in the middle of the list keeps its place, so the numbers the box presses stay right.
10. Works at every picture size and shape that was tried (see the accuracy notes); on screens under 4K the list and the cards are read enlarged.
11. Auto-Pick reads the scramble cards a second time, enlarged, when a card may be missing (screens under 4K).
12. A browser tab, Discord or a folder with GSPro in its title is not taken for the game.
13. GSPro 4 only: the older GSPro relief menu is no longer read, the Reset Smart Click Spots button is gone, and new installs start on Basic Secondary.

A line for the top of the page, if Bruce wants one (his words: "set it up and never think about it again"):

> Set it up once. Remapper knows GSPro's screens and puts the right jobs on your buttons by itself.

## What's new in 5.3.0 (for the page)

Short version:

> The cheat sheet is now a picture of your control box, and it comes up by itself on GSPro 4's water / OB relief list and the scramble cards. On those screens the buttons work without holding FN.

Bullets:

- **A picture of your box.** The cheat sheet shows the V2.5 control box from above, round buttons and all, with each button's job printed in yellow under it. It is sharp at any size, on any screen.
- **It knows the screen.** When GSPro 4's water or out-of-bounds relief list comes up, or the scramble shot cards, the sheet appears by itself and says what each button does on that screen. When the screen closes, it goes away and every button is back to normal.
- **No FN needed there.** On the relief list, Aim Right takes the highlighted choice, Aim Left goes to the next one, Tee Left rehits, and Aim Up / Down move a Flag Line drop, without holding FN. FN + Club is still Clear View.
- **Pick scramble shots from the box.** The bottom row picks a card: Reset Aim card 1, Tee Left card 2, Tee Right card 3, Shot Cam card 4. GSPro shows where that ball is; press another to compare. Aim Right takes it. With Auto-Pick on, the countdown keeps running and takes the card you picked.
- **Not tied to GSPro's colours.** It finds the list and the cards by what they are (a dark panel, a coloured button on a card, the words), not by one exact shade, and each PC learns what its own cards look like.
- **Light on the PC.** It looks at a few pixels of the GSPro picture about three times a second; Windows' own OCR does short reads of one part of the picture when the list or the cards may have come up, and now and then on a new view.
- Both are on by default and can be turned off on the main window.
- **Only what works on that screen.** The sheet shows just that screen's jobs: relief jobs on the relief list, CARD 1-4 and TAKE CARD on the scramble cards, Clear View (and anything you add) when FN is held during play.
- **The box always goes to GSPro.** After a click on another screen (a video, a stats page), the next box press brings GSPro back to the front first, and the sheet still comes up by itself on the relief list and scramble cards. To type in another program, turn mapping off with Ctrl+F12.
- **Builder on the box picture**, with every GSPro hotkey listed by name.
- **Any screen.** Works at any size from 1024 x 768 to 4K, any shape (4:3, 16:9, 16:10, ultrawide) and any Windows scale.
- **Auto-Pick sees every card on screens under 4K.** It reads the scramble cards a second time, enlarged, when a card may be missing.
- **GSPro 4 only.** The older GSPro relief menu is no longer read; the Reset Smart Click Spots button is gone. New installs start on Basic Secondary.

## Page wording to update

**Key features.** Replace the cheat sheet bullet with:

- Cheat sheet: a picture of your control box with each button's yellow job, over the game. Hold FN to see it anytime; on GSPro 4's relief list and the scramble cards it comes up by itself. You choose its size and spot (Size and Place).

Add:

- No FN needed on GSPro 4's relief list and the scramble cards: the buttons switch to what that screen needs, and switch back when it closes.
- Scramble picking from the box: the bottom row picks a card (GSPro shows the ball), Aim Right takes it; Auto-Pick takes your pick at zero.

**Version history.** Add at the top:

- **5.3.0**: Cheat sheet with a picture of the box; it comes up by itself on the relief list and scramble cards, where the buttons work without FN. Scramble cards can be picked from the box.

**FAQ.** Add:

- *Do I still need FN?* For Clear View (FN + Club) and the other yellow jobs during play, yes. On the water / OB relief list and the scramble cards, no: the buttons do that screen's jobs by themselves.
- *Does watching the screen slow the PC down?* It checks a few pixels of the GSPro picture about three times a second, and reads one part of the picture with Windows OCR when the list or the cards may have come up, and now and then on a new view (once a minute at most after the first minutes). Nothing is uploaded.
- *Does it depend on GSPro's exact colours?* It does not go by exact colours. It goes by a dark panel in the corner, a strongly coloured button of any colour on a scramble card, and the words themselves.
- *Can I turn it off?* Yes, two checkboxes on the main window: the sheet coming up by itself, and the buttons working without FN.

## Sharing (Bruce, 2026-11-27)

No tip or donation ask for BA Remapper: it needs a BA control box, so its users are already customers. Instead, ask them to pass it on. The program's main window now has one quiet link, "Know another sim golfer? Share bacustomproducts.com", which opens the site's home page. On the BA Remapper page, a short line near the download fits the same idea, for example:

> Free with every BA control box. Know another sim golfer? Send them this page.

If the page has share buttons or a copy-link button, put them next to that line. (Tips or support payments for Bruce's other software, such as BayLauncher, are a separate topic he is handling in another chat.)

## GitHub repository description

Bruce sets this on GitHub himself (Settings, About, the gear icon). Suggested text (under 350 characters):

> Free companion app for BA Custom Products golf simulator control boxes (GSPro). Cheat sheet with a picture of your box, buttons that switch by themselves on GSPro 4's relief list and scramble cards, custom layouts, Smart Clicks and scramble Auto-Pick. Windows 10/11.

## Keep the claims accurate

- **Tested by the AI:** Windows CI with the real Windows OCR on a 1920 x 1080 screen, using Bruce's real GSPro 4 relief screenshots and GSPro scramble screenshots shown on screen (water list found in 1.1 s, scramble cards in 1.6 s); the drawn sheet captured and checked; the keys each press sends recorded by a separate program; the watch measured at about 3 ms of CPU per look (under 1% of one core). Say "light on the PC", not a number, on the page.
- **Screens tested by the AI:** pictures from 1024 x 637 to 3840 x 2160 and shapes from 5:4 to 32:9 built from Bruce's real screenshots (all about 16:10), on screen at 1024, 1280, 1641 and 1738 wide, at 100% and 150% Windows scale. Not tested: two or more real screens, screens with different scales side by side, real screenshots of other shapes. Say "any screen size and shape" only once Bruce is comfortable with that; "1080p to 4K" is the safe wording.
- **Colours tested by the AI:** Bruce's real relief and scramble screenshots with the colours changed 12 ways (hue turned five steps round the wheel, red and blue swapped, half colour, strong colour, no colour, washed out, dimmed, brightened), through the real looks and the real Windows OCR, and four of them on screen. Not tested: a real display with HDR on, GSPro's own colour or graphics settings, a real GSPro 4 scramble screen in any colours (drawn from photos only). "Does not depend on exact colours" is the accurate wording; do not say "works with any theme".
- **Not tested by the AI:** a live round on a bay with the box, GSPro 4's real scramble screen (the scramble test screens are from before GSPro 4, with the button word edited), and the click on the player's name in GSPro. Don't claim field testing until Bruce confirms it.
- **Picture:** the sheet's box picture is drawn from Bruce's product photo; call it "a picture of your control box", not a photo.
- **Wording:** say "works without FN on the relief list and scramble cards", not "no FN button needed" in general: FN is still used for Clear View and the other jobs during play.
