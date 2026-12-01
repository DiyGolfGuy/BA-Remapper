# Working on BA Remapper

**Released — 2026-10-28:** Owner-approved **v5.1.3 is public** (Claude Code, PR #4, source `48db0b5da06f715d14acdc1c63b4c924ee0e7d07`, public downloads verified) and supersedes v5.1.2: card-strip retry reads 45%-92% of the game height, the chosen-card frame fits real card edges, preview windows are not owned by GSPro. Checked against Bruce's real GSPro 2/3/4-player screenshots in `tests/fixtures/gspro/` with the real Windows OCR on every build. See AI_HANDOFF.md entries 17-18 for what changed and why, and the release record. Future feature releases need another owner instruction. PIP belonged to another chat and was withdrawn.

**Released — 2026-12-01:** Owner-approved **v5.4.1 is public** (Claude Code, PR #16, source `5cdfbfbe788ee2e36aace4ebbaee12931b28d667`, release run 46743844713, public downloads re-downloaded and checked; AI_HANDOFF.md entry 29) and supersedes v5.4.0: SCOUT without FN (Bruce's option 2), Basic Secondary FN + Tee Right = Green Grid and FN + Heat Map = Club Throw, your own layout per screen (relief list, scramble cards, SCOUT), your own labels, the Screen Guide with real GSPro pictures; Button Mapping OFF gives Ctrl+M back; custom taps with modifiers go out as normal presses; Export carries screen layouts. His bay report on 5.4.0 (OB list over the red tint, sheet late) was NOT reproduced with his screenshot: GSPro's panel colours coming into the corner are now read at once and the trace says what a missed read saw - say "improved", not "fixed", until his bay says so. Recenter is read once more when missed. The box hotkeys keep `#If` (his "Not now"). Nothing new had run on a bay at release. Website facts: docs/WEBSITE-UPDATE-5.4.1.md.

**Released — 2026-11-30:** Owner-approved **v5.4.0 is public** (Claude Code, PR #13, source `ce978c2f7ed850b367c1bf88d55daedd35b3d460`, AI_HANDOFF.md entries 27 and 28) after Bruce's bay tests of v5.3.1 that day, his trace and his own screenshots. Fixed: the relief sheet still stayed up after Mulligan or Enter (GSPro keeps the list up for over a second after the press; a read made as it closed took its marks from the tee picture - shown by a Windows test that fails on v5.3.1 and confirmed in his trace); every press on the list was slow with the sheet up (20 single screen reads, now one copy); on a 1280-wide picture LATERAL DROP could be read as DROP and the choices below moved up one number; Recenter's click stood low on its button. Mulligan button, his ruling of 13:00 (replaces v5.2.1's "Ctrl+M untouched"): the Remapper takes the box's Ctrl+M, which the box sends in one instant, and gives GSPro a normal press once the box has let go (Ctrl down, 60 ms, M held 60 ms; `$^m` with no `#If`; one press per button press); whether the v5.3.x hotkeys were what cost the box its presses was NOT shown. New: GSPro's SCOUT bar from the box, measured on and tested with his own screenshots (13 real screenshots of 2026-11-30 are fixtures; his scramble screenshots with other players' names are not in the repo and must not be added with names). Nothing of this had run on a bay or with a box at release: his next bay test decides. Website facts: docs/WEBSITE-UPDATE-5.4.0.md (Bruce syncs the store himself).

**Released — 2026-11-28 (night):** Owner-approved v5.3.1 (Claude Code, PR #12, AI_HANDOFF.md entry 26) supersedes v5.3.0 after his first bay test: the relief sheet no longer stays up (with the aim buttons on their relief jobs) after Mulligan, Rehit or Enter - a wait left over from an earlier picture held the watch's read back; the sheet now goes when the list's words go, and the next scramble cards are no longer read late. Website facts: docs/WEBSITE-UPDATE-5.3.1.md. Future feature releases need another owner instruction.

**Released — 2026-11-28:** Owner-approved **v5.3.0 is public** (Claude Code, PR #11, source `be915f8203bc745bb8dd5c1098c7771cfc496917`, public downloads verified; AI_HANDOFF.md entry 25) and supersedes v5.2.2: the cheat sheet is a picture of the box, it comes up by itself on GSPro 4's relief list and the scramble cards where the buttons work without FN, scramble cards can be picked from the box, a box press always goes to GSPro, and the screen watch does not go by fixed colours (a coloured button of any hue, dark flat paint, the read words still in place). The older GSPro relief menu's reading and Reset Smart Click Spots are removed (GSPro 4 only). Website facts and wording: docs/WEBSITE-UPDATE-5.3.0.md. Not yet tried on a bay by Bruce at the time of release. Future feature releases need another owner instruction.

**Released — 2026-11-24:** Owner-approved v5.2.2 (Claude Code, PR #10, AI_HANDOFF.md entry 24) supersedes v5.2.1: the Mulligan button takes the mulligan on GSPro 4's water relief list too (the highlighted 4th card, dropped as off-column because its number circle was read into its line, now counts). Website facts and wording: docs/WEBSITE-UPDATE-5.2.2.md. Future feature releases need another owner instruction.

**Released — 2026-11-23:** Owner-approved v5.2.1 (Claude Code, PR #9, AI_HANDOFF.md entry 23) supersedes v5.2.0: the Mulligan button takes the mulligan on GSPro 4's relief list when Mulligan is a choice (safe version: Ctrl+M untouched, then its number and Enter only when listed; 4 on water, 2 on out of bounds), and the FN cheat sheet follows the relief list and the highlighted choice (Clear View stays CLEAR VIEW). Future feature releases need another owner instruction.

**Released — 2026-11-16 (night):** Owner-approved v5.2.0 (Claude Code, PR #8, AI_HANDOFF.md entry 22) supersedes v5.1.6: custom layouts (custom keys, key sequences, custom taps, GSPro 4 relief-list actions, test mode, layout check, Export / Import with `KeyValid` checks) and the FN cheat sheet with Size and Place. The FN / held-B key path is unchanged from v5.1.6. Future feature releases need another owner instruction.

**Released — 2026-11-16:** Owner-approved v5.1.6 (Claude Code, PR #7, AI_HANDOFF.md entry 21) supersedes v5.1.5: GSPro 4's numbered relief list works from the box (`SmartAction` reads the panel corner first; `RunOcrAction` unchanged for the older menu). Future feature releases need another owner instruction.

**Released — 2026-11-07:** Owner-approved v5.1.5 (Claude Code, PR #6, AI_HANDOFF.md entry 20) supersedes v5.1.4: GSPro renamed the scramble card button USE -> Select; every card lookup accepts both words (`ScrambleButtons` / `ScrambleIsButtonWord`). Future feature releases need another owner instruction.

**Released — 2026-11-03:** Owner-approved v5.1.4 (Claude Code, PR #5, AI_HANDOFF.md entry 19) supersedes v5.1.3: mapping turns ON however the app is opened; a program opening it (BayLauncher's golf card) stays in the tray like Windows startup; opened by hand (parent explorer.exe) or `/show` shows the window. Future feature releases need another owner instruction.

**Real screens beat drawn cards:** geometry (where cards sit, how big the frame is, which strip to read) must be checked against the real screenshots in `tests/fixtures/gspro/`. The drawn test cards are useful for OCR/parsing/UI behavior but are not laid out like GSPro.

Read [AI_HANDOFF.md](AI_HANDOFF.md) before changing the app. It records the owner's decisions, implementation reasons, release state, and evidence from prior work. Check the current source and GitHub state when continuing; dated notes are historical context.

## Product direction

- BA Remapper is companion software for **BA Custom Products LLC's physical control boxes**. The goal is easier simulator operation from the hitting mat, with fewer trips to the keyboard or mouse.
- Prioritize useful actions customers can trigger from the box/FN layer: gameplay, camera/view controls, relief/menu operation, and scramble control. Optional on-screen help should explain the physical buttons and current profile.
- Preserve the printed white/yellow functions, familiar panel arrangement, native primary-key operation, and the working GSPro defaults.
- GSPro is the current implementation target. Prepare future Remapper enhancements for PurePlay with separate simulator-specific action definitions/profiles; verify its actual controls rather than assuming GSPro keys, OCR text, menus, or timing carry over.
- Prefer simple setup and reliable button response over adding settings or unrelated desktop-automation features. Proposed features remain ideas until their behavior and implementation are agreed; do not claim PurePlay Remapper support has been built or tested.
- The owner redirected the conversation to product ideas. Do not keep pursuing access audits/browser setup unless he reopens that task.

## Work with the owner

- Public readers may view/download; only Bruce and his authorized accounts/apps should have write or publish access. Do not invite collaborators or grant new write access. A full collaborator/admin audit has not been completed through this connection.
- Keep development a back-and-forth conversation with Bruce. Explain your understanding and the next useful step, give concise progress updates, and explain the result in plain language.
- Ask when a missing answer changes the requested behavior or scope. Continue routine work already authorized; do not repeatedly request permission for the same work.
- Surface unexpected behavior, meaningful tradeoffs, and uncertain assumptions. Do not silently redesign working features or expand an agreed change.
- After meaningful work, update the dated decision log in AI_HANDOFF.md with the request, response/change, why, validation, and remaining questions. Summarize actual exchanges; never invent dialogue or test results.
- When a prior contributor leaves an open question, answer it in the next dated entry when you have evidence or an owner decision; keep unresolved questions visible.
- Keep the handoff useful to the next AI: distinguish implemented, locally checked, Windows-tested, publicly released, and owner-confirmed behavior.

## Preserve the working product

- This is AutoHotkey **v1.1**, not v2. Keep the physical control-box layout, printed white/yellow functions, and existing profile compatibility.
- Smart Click OCR recognition, learned positions, fast repeat clicks, scramble picking, multi-monitor coordinates, and cursor parking already worked well. Keep changes focused; explain any proposed behavior change.
- Reset Smart Click Spots is the everyday reset for an incorrect OCR-learned click. Preserve profiles, preferences, startup selection, and taught coordinates. Factory Reset is separate.
- FN + Club Down/Up in Basic Secondary sends B (Camera Clip / Clear View). Preserve held-FN repeat handling and reliable secondary key delivery.
- Support the owner's 1–4-screen setup. Cursor parking currently moves the pointer; it does not make the Windows cursor invisible. See the precise behavior and fallback in the handoff.
- The owner excluded the diagnostics redesign from the UI work. Do not treat it as an unfinished authorized task.

## Verification and delivery

- Run `python tests/verify_remapper.py` for preserved-core checks when changing application code. Windows UI/input checks require the official AutoHotkey v1.1.37.02 Unicode 64-bit runtime; use the existing Windows workflow.
- Preserve meaningful regression checks. If an intentional core change requires updating a baseline assertion, explain why and verify the resulting behavior.
- For releases, also run the installer-upgrade/package checks in the release workflow. Keep version metadata, release notes, and asset names consistent.
- Packaging/installer upgrade fixtures require a disposable Windows runner. Never seed them over an existing Remapper configuration on a simulator PC.
- Ordinary main pushes build without publishing. After an explicit owner release instruction, publication can use manual dispatch with the exact confirmed version, or an exact standalone commit footer `Publish-Remapper: <version>` on main. The footer must match release-version.txt; PR/development events cannot publish. Never add that footer for an unapproved release. The shared gate and its refusal/default cases are tested in tests/verify_release_request.ps1.
- A Windows event-receiver test is not a live GSPro test. Source comparison is not a physical multi-monitor test. State what was actually verified.
- A GitHub source commit or Actions preview is not a public update. The BA website updater consumes a public release installer ZIP; see the handoff.
- Documentation-only changes do not need an app version bump or a new installer release.
