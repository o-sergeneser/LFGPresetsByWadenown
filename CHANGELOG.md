# Changelog

## 1.0.4 - Dungeon Tags and Compact Controls

You can now add dungeon tags to your application notes, making it easier to tell your notes apart and quickly choose the right one for each dungeon.

### Dungeon tags for application notes

- Choose one or more dungeons from the 4-by-2 icon grid in the note editor. Selected dungeons show a gold checkmark and a subtle highlight.
- Saved dungeon icons sit along the upper edge of each note card, with readable abbreviations inside the icons.
- Tags stay inside the addon and are not added to the note you copy for a group leader.
- Dungeon choices follow the active Mythic+ season. When season information is unavailable, the icons are hidden and your saved tags are retained.

![Dungeon tags help distinguish your application notes](https://media.forgecdn.net/attachments/2339/834/dungeon-tags-png.png)

### More compact controls

- Extend Application, Dungeon and Raid template lists vertically by dragging anywhere along the bottom edge. The yellow resize line appears only when hovered, and each list remembers its height.
- Whisper Templates keeps its automatic height and starts scrolling after five notes.
- Whisper cards now place a smaller Set Active / Deactivate button beneath the copy/edit button at the upper right, leaving more room for your message.
- Reduced padding and the overall size of the Options window, and refreshed the language flag buttons.
- Moved the application note counter and copy shortcut hint above the dungeon picker, and refined icon text alignment.
- Existing templates and settings are preserved.

## 1.0.3 - Note Persistence and Window Fixes

- Reworked application-note persistence to reduce interference with Blizzard's protected UI actions. The feature remains available without requiring EnhanceQoL.
- Reduced every window close button to 24 × 24, matching the lock button and its vertical alignment.
- Release uploads now include only the matching version's changelog.

## 1.0.2 - Whisper Templates

### New: shared Whisper Templates

Send your active whisper template directly to a pending group's leader with the paper-plane button below Cancel Application. Open the templates with the adjoining **>** arrow.

- Start with **three empty whisper slots** on new installations; add more with **+ Slot** or delete slots you no longer need.
- Share the same account-wide templates across Dungeon, Raid and all other listing categories and characters.
- Activate one saved template at a time with **Set Active**, or turn it off with **Deactivate**. The active choice persists across reloads.
- Edit each template in a single message field. Empty templates cannot be activated, and the Send button explains when no active template or leader is available.
- The popup opens beside the arrow and stays fixed while the search list scrolls, so templates remain easy to edit. Click outside or press the arrow again to close it.
- Existing templates and preferences are preserved.

![Whisper Templates in Group Finder](https://raw.githubusercontent.com/o-sergeneser/LFGPresetsByWadenown/v1.0.2/docs/screenshots/Whisper-Templates.png)

### Interface improvements

- Added green Save and Set Active buttons, with a contrasting Deactivate button.
- Replaced text-based window close buttons with Blizzard's native close icon.
- Added UK and Türkiye flag buttons for language selection.
- Kept common WoW terms such as Dungeon and Raid in English throughout the Turkish interface.
- Improved button text alignment and popup spacing.

## 1.0.1 - LFG Templates

### Updated interface

- Renamed the addon display name and all in-game preset labels to **LFG Templates** and **Template** in menus, panels, tooltips and dialogs.
- Added **/lft** and **/lfgtemplates** to open settings. **/lfp** and **/lfgpresets** continue to work.

### Group Finder tab

- Moved the **LFG Templates** tab beside the other bottom tabs, away from the Sign Up button.
- The tab finds the rightmost visible tab and follows its position as tabs are shown, hidden or resized, including different UI scales.
- Reduced horizontal padding and corrected spacing between neighboring tabs.
- Added a small addon icon beside the tab label while keeping the neighboring tabs' font.

### Artwork and saved templates

- Updated the in-game icon with the supplied native 32-pixel artwork.
- Added the new **LFG Templates** artwork for the CurseForge project page.
- Fresh installations start with **five empty slots per category**, ready for your own templates.
- Existing templates and preferences are retained through the update. Account-wide storage and the addon installation folder remain compatible with version 1.0.0.

## 1.0.0

- Account-wide application, dungeon and raid presets with expandable slot lists.
- Classic and Modern themes, English and Turkish interfaces.
- Manual copy workflow with automatic draft saving on Ctrl+C.
- Configurable panel attachment, locking, preview, scale and opacity.
- Optional native application note retention.
- Bundled PT Sans Narrow Bold and addon icon.
- Cached text previews and font updates, UTF-8-safe binary-search truncation.
