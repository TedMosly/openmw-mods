<div align="center">

<img src="docs/media/cover.webp" alt="Wayfinder" width="900">

**English** · [Русский](README.ru.md) · [Nexus Mods](https://www.nexusmods.com/morrowind/mods/61212) · [Download 2.1.1](https://github.com/volcmen/openmw-mods/releases/tag/wayfinder-v2.1.1)

[Watch the 48-second tour](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/Wayfinder-2.0.0.mp4) · [Russian subtitles](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/Wayfinder-2.0.0.ru.srt) · [15 gameplay images](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.0.0/Wayfinder-15-Lossless.zip)

</div>

## What did you miss in Balmora?

Press **N** beside the river. Pick an errand you passed by or see which of your active quests has a step nearby. **K** opens the full journal. Search by name, check the latest entry and choose a quest to follow.

![Finding a quest, turning on the trail and folding a route](docs/media/demo.webp)

## From a front door to the mainland

In *Exterminator*, the first marker points to Drarayne Thelas' front door. For *Dead Shores*, the trip can take ten steps. Click **Route** to keep just the next stop in view, then click again to see the whole journey. Routes can use boats, silt striders, gondolas and Guild Guides. Travel services and teleportation have separate switches.

| Quests in Balmora | Dead Shores · Tamriel Rebuilt |
| --- | --- |
| ![Nearby quests](docs/media/log_here.webp) | ![Route to the Great Hall](docs/media/log_category.webp) |

## Choose how much help you want

Choose a profile under **Options → Scripts → Wayfinder**. Return to **Custom** (the default) to restore your saved choices.

| Profile | What changes |
| --- | --- |
| Minimal | Keep the journal. Hide navigation and town notices. |
| Classic | Follow the compass and marker. Cast *Wayfinder's Sight* for a 30-second trail. |
| Full | Keep the trail on and see secondary targets. |
| Explorer | Press N for local counts and regional progress without quest names. K still reveals details and possible spoilers. |

| Trail and route | Discovery and settings |
| --- | --- |
| ![A trail through the Skaal village](docs/media/skaal.webp) | ![Explorer in Port Telvannis](docs/media/explorer.webp) |
| ![Fold the route down to one stop](docs/media/fold.webp) | ![Choose a guidance profile](docs/media/profiles.webp) |

## Supported languages

All three downloads include five interface languages. Quest hints and routes use the game data listed below.

| Language | Base | TR and TR-Factions quest data | `encoding` in `openmw.cfg` |
| --- | --- | --- | --- |
| English | English masters | Yes | `win1252` |
| Русский | Russian masters (1C) | Yes | `win1251` |
| Deutsch | German masters | — | `win1252` |
| Français | French masters | — | `win1252` |
| Italiano | [Italian translation](mod/LEGGIMI_IT.md) over English data | — | `win1252` |

In Italian, some dialogue choices and interior names remain in English.

Use the same edition for all three masters. Under **Options → Scripts → Wayfinder**, leave both language settings on **Auto** to follow the game. **Language** changes the interface independently. Restart OpenMW after changing **Game data language**. The settings page follows OpenMW’s preferred locale.

- **Deutsch** · Für die deutsche Ausgabe unter **Optionen → Skripte → Wayfinder** die **Sprache der Spieldaten** auf **Automatisch** lassen. Mit **K** öffnet Ihr das Aufgabenfenster.
- **Français** · Pour l’édition française, laissez **Langue des données du jeu** sur **Automatique** dans **Options → Scripts → Wayfinder**. Appuyez sur **K** pour ouvrir le journal des quêtes.

## Install one edition

Base indexes 497 entries. Each mainland edition includes those quests and has 1,525 entries in total. Some quests are mutually exclusive.

Use [OpenMW](https://openmw.org/downloads/) with *Morrowind*, *Tribunal* and *Bloodmoon*. Match the archive to the plugins you already use.

| Archive | Your game |
| --- | --- |
| [Base](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.1.1/wayfinder-2.1.1.zip) | Morrowind and both expansions |
| [TR](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.1.1/wayfinder-2.1.1-TR.zip) | Also [Tamriel_Data 26.08](https://www.nexusmods.com/morrowind/mods/44537?tab=files) and [Tamriel Rebuilt 26.11.19](https://www.nexusmods.com/morrowind/mods/42145?tab=files) |
| [TR-Factions](https://github.com/volcmen/openmw-mods/releases/download/wayfinder-v2.1.1/wayfinder-2.1.1-TR-Factions.zip) | Same as TR, with `TR_Factions.esp` enabled |

1. Back up your save and profile. Replace the previous Wayfinder directory with a clean copy of **Wayfinder** from one archive.
2. Add that folder under **Data Directories** in the launcher. In **Content Files**, enable `wayfinder.omwscripts` once.
3. For TR, load `Tamriel_Data.esm`, `TR_Mainland.esm`, optionally `TR_Factions.esp`, then `Tamriel_Data.omwscripts` and `tamrielrebuilt.omwscripts` before Wayfinder. The game, mainland files and translations are separate downloads. See [Russian setup](README.ru.md) for the matching translations.

## Controls

| Key / Trigger | Action |
| --- | --- |
| `K` | Open or close the quest window |
| `N` | "What's here?" — the quest window for the place you're in |
| `]` / `[` | Follow the next / previous active quest |
| *Wayfinder's Guide* | Spell (0 magicka, always succeeds): opens the quest window (or "Quests here") |
| *Wayfinder's Sight* | Spell (5 magicka, 30 s): shows the trail to your destination |
| Built-in Journal (`J`) | Shows **Wayfinder** / **Quests here** buttons above the journal (or opens Wayfinder directly, configurable) |
| *Options → Scripts → Wayfinder* | **Quick actions** buttons to open the quest window, open "Quests here" or switch active quests |

**Without a keyboard** (Android, touch or gamepad)

- Open the built-in journal and tap **Wayfinder** or **Quests here**. For one-tap access, set *Built-in journal integration* to *Open Wayfinder instead*.
- Cast *Wayfinder's Guide* from your spellbook. It costs no magicka. You can change its destination or disable it in Wayfinder's settings.
- During a game, go to *Options → Scripts → Wayfinder → Quick actions*. **Open** closes the menu and shows the selected window. **Switch** cycles active quests while keeping the menu open.

Tap **Close** at the bottom of the quest window to return to the game.

Keys can be changed in *Options → Scripts → Wayfinder*, along with the compass, marker, trail, spells, journal integration, route options (travel, teleports), auto-switching after a quest ends and the town notice.

## Limits and compatibility

- Named quests outside your edition's index can appear under **Journal only** once started. They have no route or marker. Some stages require waiting, a faction rank or a dialogue choice. A marker cannot guarantee a quest is available.
- Mutually exclusive branches count towards the same total. Regional counts use each quest's primary known starting point.
- Disable overlapping compass elements and let just one mod replace the built-in journal. Keyboard-free controls are available. Android and Steam Deck remain unverified.
- If a step looks wrong, [report the quest](https://github.com/volcmen/openmw-mods/issues) with the latest journal entry, location, language and edition.

## Behind Wayfinder

I kept coming back to Morrowind and losing my place between sessions. I wanted to open my journal and remember what I was doing without leaving the game. I orchestrated development with AI coding tools and tested Wayfinder in OpenMW. Gameplay images come from the game. AI tools assisted with the artwork and documentation.

[Development](docs/DEVELOPMENT.md) · [Data contract](docs/DATA_CONTRACT.md) · [Mainland verification](docs/MAINLAND_QA.md) · [MIT](../LICENSE)

*Morrowind* is a trademark of ZeniMax Media Inc. This project is independent of Bethesda.
