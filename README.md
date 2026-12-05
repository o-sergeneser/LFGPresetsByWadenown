# LFG Templates By Wadenown

Save and reuse application notes, shared whisper messages, dungeon listing titles/descriptions and raid listing titles/descriptions beside Blizzard's Group Finder.

Open settings with **`/lft`**, **`/lfgtemplates`**, or the **LFG Templates** tab in Dungeons & Raids. The previous `/lfp` and `/lfgpresets` commands remain available as aliases. A launcher is also available in Blizzard's AddOns settings.

- Account-wide templates and preferences, shared across characters.
- Three initial whisper slots and five initial slots in other categories, with **+ Slot** to add more.
- Classic and Modern themes; English and Turkish interfaces.
- Independent automatic opening, position and lock settings for each panel.
- Attach panels to native windows, or drag them independently.
- Attach/detach the editor from its list, with live screen-edge switching.
- Optional retention of the native application note between applications.
- Adjustable scale and background opacity.

Open a template and edit its text. **Ctrl+C** copies the current selection through the native EditBox, saves all draft fields and closes the editor. Paste manually into Blizzard's fields. **Save** saves without copying; **X/Escape** discards changes. **Delete** requires confirmation. Enter does not insert hard line breaks; pasted line breaks become spaces. Character limits are 31 for titles, 255 for descriptions and 63 for application notes.

Pending applications show the cancel button above a paper-plane **Send** button, centered vertically in the result row. **Send** whispers the saved active message directly to that listing's current leader. The adjoining **>** arrow opens **Whisper Templates** directly beside that arrow. Click outside the popup to dismiss it; its editor and delete confirmation remain usable. The popup opens beside the arrow, then stays fixed on screen while search rows scroll or get reused. Its editor also stays fixed while typing. Old saved panel positions are ignored. These account-wide templates are shared across every listing category, start with three empty slots, and support the same **+ Slot**, edit, save and delete workflow. Each has one message field and a **Set Active / Deactivate** button; only one can be active, and the selection persists across reloads. Whisper messages are limited to 255 bytes, including multibyte characters.

Empty or whitespace-only whisper templates cannot be activated. **Send** is disabled until a template is active and the leader is available; hovering explains why. Sending and error messages follow the game's normal whisper behavior. Buttons are removed when the application finishes or is cancelled, and while in combat. Opening a template or activating it does not send a message.

Blizzard restrictions prevent arbitrary template autofill into native fields. Note persistence keeps an existing native note rather than writing a template, and does not store that native note across reloads. It uses an independent implementation of the direct-show approach also used by EnhanceQoL, with current activity IDs and secure calls to Blizzard's role and popup helpers. Another addon with its own persistence enabled can also retain it when our setting is off. Actual taint behavior still requires in-game verification.

Settings and templates use account-wide `LFGPresetsByWadenownDB` SavedVariables and are written to disk on normal logout/reload. This folder is loaded directly by WoW: no local build step or third-party addon dependency is required.

Turkish labels keep common WoW terminology in English: Dungeon, Raid, Whisper, combat and reload. General interface actions remain Turkish. The compact Options window is 620×504. Language selectors show the supplied UK and Türkiye flags at 85×18, with localized hover labels and a border indicating the current language. Whisper cards place a smaller activation button beneath the copy/edit button at the upper right, leaving more room for the message.

![Whisper Templates in Group Finder](https://raw.githubusercontent.com/o-sergeneser/LFGPresetsByWadenown/v1.0.2/docs/screenshots/Whisper-Templates.png)

## Bundled media

The current language buttons display a simplified GB flag and the supplied `TR_85x18.png`. GB was adapted with Imagegen for small-size readability: wider red diagonal cores, thinner soft off-white diagonal edging and a clear central cross. Its generated source, prompt and 85×18 preview are in `tests/fixtures/flags/gb-balanced-*`. GB stores 340×72 artwork inside a transparent 512×128 RGBA TGA, retaining 4× detail for UI scaling, and uses trilinear texture filtering; TR retains its supplied 85×18 pixels inside a 128×32 texture. Both display at 85×18, with UV coordinates excluding the padding. The supplied originals remain unchanged in `tests/fixtures/flags/user-gb-85x18.png` and `user-tr-85x18.png`. Earlier supplied artwork and the [flag-icons v7.5.0](https://github.com/lipis/flag-icons/tree/v7.5.0) assets with their MIT notice remain preserved. Source records are in `Media/Flags/SOURCES.txt`. Source files and previews under `tests` are excluded from addon packages. To reconvert the current flags, install `@resvg/resvg-js` in tests with `npm install --prefix tests --no-save --package-lock=false @resvg/resvg-js` and run `node tests/convert-flags.cjs`.

PT Sans Narrow Bold is bundled under SIL Open Font License 1.1. Copyright (c) 2010 ParaType Ltd. The unmodified font and its license are in `Media/Fonts`. SharedMedia and global Blizzard font changes are not required. The native Group Finder launcher follows its neighboring tabs' font.

`Media/Icon.tga` uses the supplied 32-pixel Wade icon at its native resolution. The Group Finder tab includes a 16-pixel copy beside its label and follows the rightmost visible native tab. The current CurseForge artwork is saved in `docs/branding/CurseForge-Icon-Templates.png`; the earlier artwork is preserved in `docs/branding/CurseForge-Icon.png`. Branding originals and preview PNGs are excluded from the install package.

## Development

Application, Dungeon and Raid template lists can be extended vertically, including locked lists. Drag anywhere along the full bottom border to resize; its yellow line appears only while hovering that edge. Existing minimum heights and widths are retained, and taller lists show more cards. List heights are saved independently across reloads. Whisper Templates keeps its original automatic height: it grows through five slots, then scrolls from the sixth. Editors, Options and confirmation dialogs cannot be resized manually.

Application notes can have multiple dungeon tags. When Mythic+ is active and Blizzard provides a complete eight-dungeon season, the note editor adds a 4×2 icon picker beneath the text field. Names, artwork and initials come from the game APIs; no season dungeon list is bundled. Abbreviations sit inside the bottom of each icon with an outlined font and shadow. Selected icons straddle the saved note card's upper border from the left, with the border behind them. Tags are saved separately from the note text and survive reloads. When season data is unavailable or incomplete, the picker and tags are hidden without deleting saved tag data. Tags from another season stay hidden until reassigned. The application editor expands automatically to fit the picker, without a manual resize handle.

Selected dungeons in the editor show a gold checkmark on a dark corner badge and a faint gold tint, with a brief flash when selected. Dungeon icons on the saved note list are passive: they do not highlight, show tooltips or open the editor when clicked.

Run from this directory with Node.js 22:

```text
npm ci --prefix tests --cache tests/.npm-cache
node tests/run.cjs
node tests/check-font.cjs
node tests/check-project.cjs
```

These are development dependencies only. WoW loads only the modules in the TOC. The tests run Lua under Fengari with a mock UI and cover editing, persistence, localization, attachment, dragging, scrolling, startup safeguards and package metadata. The application-show fixture follows Blizzard 12.1.5.70783 at commit `297d7aaaa736f346b3e036f38ee088eaf7f8c07f` ([source](https://github.com/Gethe/wow-ui-source/blob/297d7aaaa736f346b3e036f38ee088eaf7f8c07f/Interface/AddOns/Blizzard_GroupFinder/Mainline/LFGList.lua)).

Text previews are cached by content, language, width and font size. Truncation uses UTF-8-safe binary search; unchanged labels/fonts skip redundant writes. A 200-slot mock check records zero new width/height measurements across 20 unchanged refreshes, and 10 measurements for one changed long UTF-8 row. This is a work-count regression check, not an in-game FPS/CPU benchmark.

No hidden-UI polling runs continuously. Frame updates are limited to active dragging and an attached list's visible editor, where geometry is checked for native window movement. Card frames are reused; memory still scales with the maximum number of slots opened in a session. Native clipboard order, mouse feel, taint behavior and actual CPU/memory usage require in-game verification.

## Publishing

See [the publishing checklist](docs/PUBLISHING.md). GitHub validation and tag-triggered BigWigs packaging workflows are prepared. No project IDs, credentials, remote uploads or local release ZIPs are included. Font license notices must remain in distributed packages.
