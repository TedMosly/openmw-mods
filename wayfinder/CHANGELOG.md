# Changelog

All notable changes to Wayfinder. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versions: [SemVer](https://semver.org/).

## [Unreleased]

- Added German and French support for Morrowind, Tribunal and Bloodmoon, including localized quest hints, dialogue choices, place names, routes, spells and settings.
- Both language selectors use the installed locale list. Automatic selection uses the game’s content language.
- Quest search accepts unaccented names, including `Caius Cosades` for `Caïus Cosadès` and `ss` for `ß`.

## [2.0.0] - 2026-12-12

**Wayfinder 2.0.0 · From Balmora to the mainland**

Find errands in town with **N**, follow the compass to the right door, and open **K** to see where the journey goes next. Click **Route** to fold a long itinerary down to a single stop.

[Gameplay tour · 48 seconds](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/Wayfinder-2.0.0.mp4) · [Русские субтитры](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/Wayfinder-2.0.0.ru.srt) · [Gallery · 15 PNGs](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/Wayfinder-15-Lossless.zip)

### What's new

- A redesigned journal with a clearer selection, current objective, keyboard focus and a one-click search reset. Compact filters fit narrower windows.
- Compass bearings and waypoints now sit on separate rows. Distance stays beside the marker or moves to the caption when world markers are hidden.
- Four guidance profiles. Try **Explorer** for local counts without revealing quest names. Select **Custom** to return to your settings.
- Optional Tamriel Rebuilt routes and discovery in English and Russian, with a separate edition for TR_Factions. Russian search treats е and ё alike.
- Named quests beyond the route index can appear under **Journal only** after you start them. These entries have no navigation.

### Which file do I need?

Install **one** archive for Morrowind with Tribunal and Bloodmoon. Both languages are included.

- [**Base**](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/wayfinder-2.0.0.zip) for the original game and expansions.
- [**TR**](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/wayfinder-2.0.0-TR.zip) for Tamriel_Data 26.08 and Tamriel Rebuilt 26.11.19.
- [**TR-Factions**](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/wayfinder-2.0.0-TR-Factions.zip) for the same setup with TR_Factions.esp enabled.

Base indexes 495 entries. Both mainland editions index 1,523 each. Some quests are mutually exclusive.

Back up your save, replace the previous Wayfinder folder and enable `wayfinder.omwscripts` once. Install mainland dependencies and translations separately. See the [English guide](https://github.com/volcmen/openmw-mods/blob/wayfinder-v2.0.0/wayfinder/README.md) or [инструкция на русском](https://github.com/volcmen/openmw-mods/blob/wayfinder-v2.0.0/wayfinder/README.ru.md).

### Known limits

A listed quest may still need a rank, a dialogue choice or a timed event. Some stages have journal guidance only. The tests cover selected in-game states and automated route checks. Full playthroughs of every branch remain unverified.

If a marker sends you to the wrong place, please include your location, quest name, last journal entry, language and edition in the [issue](https://github.com/volcmen/openmw-mods/issues).

## [1.1.0] - 2026-12-11

### Added
- Non-keyboard triggers for Android, touch screens and gamepads:
  - *Wayfinder's Guide* spell (0 magicka, 100 % success, assignable to Quick Keys) to open the quest window or "Quests here".
  - **Quick actions** in *Options → Scripts → Wayfinder*. Open the quest window or "Quests here" directly, or cycle active quests without closing Options.
  - Built-in Journal integration: **Wayfinder** and **Quests here** buttons above the paper journal, or an option to open Wayfinder directly when pressing the Journal button.
  - Footer **Close** button in the quest window for easier touch navigation.

## [1.0.0] - 2026-12-10

First public release.

### Added
- Compass bar with the active quest's marker, objective line and distance.
- Floating world marker over the next waypoint; door, travel and teleport markers along the route.
- Route planner across interiors, doors, silt striders, boats, gondolas, Guild Guides and (optionally) Mark/Recall and Interventions.
- *Wayfinder's Sight* spell: a trail of dots on the ground to the next waypoint (or always / never, configurable).
- Quest window (`K`): search, categories, objectives with alternatives, route steps and the journal of the quest.
- Quest discovery: every quest you have **not started yet**, grouped by region and town, with where it starts, who gives it,
  how to start it and what it is waiting for (`Locked: available after …`).
- "Here" view (`N`) and an optional notice when you enter a town that still has quests you have not started.
- Progress line: quests done out of all quests in the game.
- English and Russian (1C localisation) data and interface, picked automatically from the game you run.
