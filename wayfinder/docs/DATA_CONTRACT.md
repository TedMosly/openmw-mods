# Wayfinder data contract

Interface between the offline generator (`tools/`, Python) and the runtime (`mod/scripts/wayfinder/`, Lua).
Generated files live in `mod/scripts/wayfinder/data/` and are loaded with `require`. Change this file first when
the interface changes.

## Layout

```
mods/wayfinder/
  tools/        Python (uv): extract.py -> build/raw/*.json ; build_world.py, build_quests.py -> mod/.../data/
  build/        intermediate output, reports (not shipped)
  overrides/    hand-written corrections, YAML, read by the generators
  mod/          the OpenMW data directory (added to openmw.cfg as data=)
    wayfinder.omwscripts
    scripts/wayfinder/
      player.lua global.lua          engine glue only
      logic/*.lua                    pure Lua 5.1, no openmw.* requires -> testable with luajit
      ui/*.lua                       openmw.ui code
      data/*.lua                     GENERATED
    textures/wayfinder/              icons
    l10n/Wayfinder/<locale>.yaml     shared by Settings and the runtime through catalog.lua
  tests/        luajit tests for logic/ against the generated data
```

## Conventions

- All ids are lowercase strings. Positions are world units `{x, y, z}` arrays.
- **Space key** (`space`): the unit in which straight-line distance makes sense.
  - interior cell: lowercase cell name, e.g. `"balmora, caius cosades' house"`
  - the exterior worldspace: the literal `"@ext"` (positions are global world coordinates; Solstheim included)
  - Runtime mapping: `cell.isExterior and "@ext" or cell.name:lower()`.
- Generated modules must keep each table constructor small (chunk big tables, <= ~4000 entries per constructor,
  no nested constructor beyond what LuaJIT accepts) and must load under LuaJIT 2.1 (`luajit -e 'require(...)'`).

## data/world.lua  (loaded at startup; must stay small and fast)

```lua
return {
  version = 1,
  spaces = { ["@ext"] = { name = "Vvardenfell" }, ["seyda neen, census and excise office"] = { name = "Seyda Neen, Census and Excise Office" }, ... },
  -- nodes: places the router can stand on. Parallel arrays indexed by node id (1..N).
  node_space = { "@ext", ... },
  node_x = {...}, node_y = {...}, node_z = {...},
  node_kind = { "door", "travel", "anchor", ... },  -- anchor = exterior road/pathgrid point
  node_ref  = { "ex_common_door_01", "darvame hleran", false, ... }, -- base record id of the door / travel NPC
  node_label = { "Arrille's Tradehouse", "Silt Strider (Darvame Hleran)", false, ... }, -- text for the UI
  -- directed edges out of each node that LEAVE by an action (walking edges inside a space are implicit, see below)
  -- edges[i] = { to1, cost1, kind1, to2, cost2, kind2, ... } flat triples; kind: "door" | "travel" | "teleport"
  edges = { ... },
  node_lock = { [nodeId] = { level = 50, key = "key_xyz" } },  -- sparse
  -- explicit walking edges for the exterior only (road graph): walk[i] = { to1, cost1, to2, cost2, ... }
  walk = { ... },
  -- nodes grouped by space, for implicit intra-space walking (interiors: every pair, Euclidean cost)
  space_nodes = { ["@ext"] = {...}, ["..."] = {...} },
  -- Intervention targets
  divine = { {x,y,z}, ... }, almsivi = { {x,y,z}, ... },
}
```

## data/locations.lua and data/names.lua

```lua
-- locations: where a base record id can be found. Only ids referenced by quests or world.lua.
return { ["fargoth"] = { { "@ext", x, y, z }, ... },
         ["ring_keley"] = { { "@ext", x, y, z, "com_barrel_01_fargoth" }, ... } }  -- 5th = holder id (container/NPC)
-- names: display names
return { ["fargoth"] = "Fargoth", ["ring_keley"] = "Engraved Ring of Healing", ... }
```
`locations` may be split into `locations_1.lua ...` with an index module if large; then `data/locations.lua`
exposes `get(id)`.

## Quest index and lazy quest packs

A **group** is the set of journal ids that share a quest name (the journal's unit of display). Unnamed ids form
single-id groups with `hidden = true`.

Each index entry names a pack. A stable hash of the group ID assigns it to one of 32 packs,
so adding a quest leaves unrelated packs alone. Several groups can share one file.
Use `Data:quest(id)` to resolve it. The example below shows the expanded Lua data.

The generator writes translated rows (rule ID, hint, topic, choice and space) once per pack.
The local stage lists reference rows in order. A pack in `data/rules/` holds constructors
for the matching gameplay fields across all native editions. The rule ID is a digest of the
serialized fields. Different requirements, targets or flags produce separate rules.
Each invocation constructs fresh tables. The Italian overlay translates a private copy of the
English pack. Rebuilding one edition preserves every rule still referenced by the others.

```lua
-- quests_index.lua
return {
  groups = { ["ms_fargothring"] = { name = "Fargoth's Ring", ids = { "ms_fargothring" }, file = "<pack>", hidden = false }, ... },
  quest_group = { ["ms_fargothring"] = "ms_fargothring", ... },
}

-- Optional group field `unobtainable = true`: no INFO and no script in the game data sets any stage of any id of the group
-- (cut content, stubs, test quests; 12 groups today). The UI may label such a group instead of showing guidance.
--   e.g. ["mg_telvanni"] = { name = "...", ids = {...}, file = "<pack>", hidden = false, unobtainable = true }

-- quests/<pack>.lua after expansion
return {
  ["ms_fargothring"] = {            -- journal id
    stages = {
      [10] = {
        finished = false,
        objectives = {              -- ordered best-first; rank 1 = primary
          {
            next = 100,             -- journal index this leads to (false if unknown)
            action = "talk",        -- talk | kill | activate | get | bring | goto | equip | escort | wait | note
            targets = { "fargoth" },-- base record ids to go to (resolved via locations); may be empty
            space = false,          -- for action "goto": space key to reach (target cell), optional pos = {x,y,z}
            topic = "ring",         -- talk only; false for greetings
            choice = "Give him the ring",  -- text of the dialogue choice if one is required, else false
            any = false,            -- true: targets is a class of interchangeable NPCs (nearest wins)
            requires = {            -- runtime-checkable prerequisites; unmet ones become sub-objectives
              { type = "item", id = "ring_keley", count = 1 },
              -- { type = "dead", id = "...", count = 1 }, { type = "journal", id = "...", op = ">=", value = 10 }
            },
            hint = "Give the Engraved Ring of Healing to Fargoth.",   -- one-line human text
            confidence = 3,         -- 3 gated by own index, 2 inferred, 1 ungated guess, 0 override-less fallback
          },
        },
      },
    },
    start = { ... same objective shape: how the quest is first obtained (quest giver) ... },
  },
}
```

The journal text itself is NOT stored; the runtime reads it from `core.dialogue.journal.records` / the player's
journal.

## Runtime evaluation rules (must match the generator's assumptions)

- `types.Player.quests(player)[id].stage` is the highest index reached; `Journal Q n` raises it only when n is
  higher. Objectives are looked up by that stage.
- `requires` of type `item` are checked against the player's inventory; unmet -> the marker points at the item's
  location (`locations[id]`) instead of the objective target.
- When the player is in the same space as a target, the live object position (`nearby.*` by recordId) replaces
  the static one.

## Additions (additive, older runtimes may ignore them)

- `requires` type `gold`: `{ type = "gold", count = N }`. Any `gold_*` item id (gold_001 ...) is emitted this way instead of
  `type = "item"`; it never has a location and must not produce a "get gold" step.
- Spawn-derived placements: ids that are never placed in a cell but are created at run time now get locations too:
  leveled lists (`LEVC`/`LEVI`/`LEVN`, recursively) at the list's spawn points, `<ref>->PlaceAtMe X` / host `PlaceAtMe X` at
  the spawner, `PlaceItem X "cell" x y z` at the exact position. In `locations`, the 5th element (holder) is the spawner id.
- Things created only by `PlaceAtPC` (they appear next to the player) are emitted as `action = "wait"` with no targets and a hint
  that says so; script-only objectives whose script no object carries are emitted as `action = "note"`; "talk to a <class>"
  objectives without a resolvable NPC are `note`s with their topic kept. No objective has a target without any location unless
  a sibling target in the same objective has one (validator: "Objectives with nothing to walk to").
- Build order: `tools/build_all.sh` (extract optional) = build_quests -> validate -> make_review -> build_world -> Lua tests.
  `build/needed_ids.txt` is written from the final merged objectives (overrides, `quests.d`, vote groups) and every target, `item`
  and `dead` id is in it.


## Additions: generator rules (quest-objective generator, additive)

- Objective field `prereq_of = i` (1-based index into the same stage's `objectives` list): this objective is an explicit prerequisite
  of objective `i` (today: `kill X` for a `dead X` require of `i`, `src = "prereq:dead"`, `next = false`). It is listed directly before
  its parent, and the parent keeps its `dead` require. Objective field `count = n` (kill objectives with n > 1, e.g. "kill 2 mudcrabs").
- Objective field `failure = true`: the branch is a failure / penalty / aftermath path (NPC dead, expelled, declined ...). The generator
  ranks these objectives last. For mainland groups the resolver excludes marked failure branches and their
  explicit prerequisites, keeping original indices for manual progress.
- Optional `if_item` and `unless_item` are mutually exclusive inventory gates keyed by a lowercase record ID.
  They control visibility without generating a fetch objective. Both register the item for inventory refresh.
  With `unless_item`, `delivered_to` also hides the step when the specified nearby recipient holds the item.
  This observation requires a loaded recipient and does not prove who delivered the item.
- The generated group flag `mainland` is based on the original journal DIAL owner. A TR edit to a base-game
  quest preserves its original category. Unknown expansions still use journal fallback.
- `requires` item alternatives: `{ type = "item", id = "a", ids = { "a", "b", "c" }, count = 1 }` means ANY of `ids` satisfies the
  requirement (`id` = first / most common). Absent `ids` = just `id`.
- Stage field `no_text = true`: the index is set by a script/INFO but the journal has no entry for it (no journal text). Such stages exist in
  the data so they get objectives; at run time the engine may or may not keep the index, and `pickStage` (exact stage, else the highest
  defined stage <= the current index) still resolves a current index that has no entry at all. The generator ranks candidates leading
  to a `no_text` stage after ordinary ones and gives them no kill-first objective.
- Finished stages (`finished = true`) have objectives only when one leads back to an unfinished stage (a restart); otherwise `objectives = {}`.
- Start objectives of quest N+1 of a giver chain carry the journal requirement `{ type = "journal", id = <previous quest>, op = ">=", value = n }`
  (derived from the giver's Orders/duties/jobs/... topic order, or from the first-start INFO variant); alternatives that differ per
  INFO variant carry no gate. `build/cache/giver_chains.json` lists the derivation (quest -> [giver, requires, topic]).
- Generator tooling: `tools/oracle.py` (agreement of the override-less generator with the reviewers' overrides; `--snapshot/--diff` rank-1
  regression tool), `tools/changes_report.py` (per-fix before/after, writes `build/reports/generator_changes.md`), env `WF_DISABLE=G,M,N,I,E,K,B,D`
  switches single generator fixes off, `build/cache/quest_objectives_pre.json` is the pre-override output.


## Localisation (additive; the data is built for the language the user's OpenMW actually loads)

**Packaging (generic mod, one install for every language).** Every available language is built and shipped side by side; the runtime
picks one at start-up (`meta.locale` of the chosen dir should match the game's language; unknown game language -> `locales.default`).

```
mod/scripts/wayfinder/data/
  locales.lua                 return { default = "en", available = { "en", "de", "fr", "ru", "it" }, sources = { en = {<esm paths>}, ru = {...} } }
  rules/<pack>.lua             shared objective constructors
  it/                         meta.lua (fallback = "en"), names.lua, tr.lua, extra.lua
  <locale>/                   ALL generated modules of that locale, required as scripts.wayfinder.data.<locale>.<module>:
    quests_index.lua  quests/<file>.lua  names.lua  world.lua  locations.lua  locations_<n>.lua  actor_places.lua  meta.lua
```
`locations.lua` derives its chunk module names from its own module name (`...`), so it works under any `data.<locale>` path.
A translation-only locale declares a single generated fallback in its own `meta.lua`. The manifest
writer inherits that locale's sources. Only such a locale may omit the generated index. Translate
private copies of text-bearing tables so requiring the original language still returns pristine data.
LOAD and PLAYER share the same detector. Explicit data settings in PLAYER take precedence, followed by game settings,
live record names and the default. English, German and French use win1252, so the extractor checks GMST values in each
master. The registry reads `built_from` from the shipped metadata so a single-locale rebuild preserves other editions.
Space keys use the raw cell names of the selected edition. German and French translate interior names directly.
Both the player resolver and the global actor search use that edition’s `actor_places.lua`.
(The only locale-dependent ids are two NPCs whose ids contain a non-ASCII byte: `yatúr gro-shak` / `atúlg gro-largúm`, decoded as `ú` under
win1252 and `ъ` under win1251, i.e. what the engine itself sees under the configured `encoding=`.)

Build commands (project root; builds every locale found in the openmw.cfg load order — English from the data dir(s) with English ESMs,
each additional localisation from its own data dir):
```
tools/build_all.sh                 # all locales, reusing build/raw_<locale>
tools/build_all.sh --extract       # re-extract every locale first (build/raw_en, build/raw_ru, ...)
tools/build_all.sh --only ru       # one locale (English is always extracted as the translation reference)
tools/build_all.sh --cfg FILE      # another openmw.cfg
```
It ends with `luajit tools/check_quests.lua` (loads every locale dir), the Lua suites once per locale with env `WF_LOCALE=<locale>`, and a
per-locale summary. Per-locale work dirs: `build/raw_<locale>`, `build/cache/<locale>/`, `build/reports/<locale>/` (build.log, locale_map.txt,
locale_report.txt, quest_validation.*, quest_review.md, world_report.txt); every generator tool reads `WF_LOCALE` (default `en`), e.g.
`WF_LOCALE=ru uv run tools/show_quest.py ms_fargothring`.
`tools/extract.py` options: `--list`, `--all [--only L]`, `--cfg FILE`, `--data DIR` (repeatable), `--plugins A.esm ...`,
`--encoding auto|win1250|win1251|win1252` (auto = per content file, recorded in `manifest.json`; a warning is printed when the cfg's
`encoding=` disagrees with the data the engine would load), `--out DIR`. `tools/locale_map.py` (cache `build/cache/<locale>/locale_map.json`)
maps EN -> locale: topics via shared INFO ids, choices via (INFO id, choice number), cells via identical reference sets, names via record ids;
`overrides/locale_manual_<locale>.yaml` holds exceptional mappings. An entry in `paths` maps an English topic and choice
sequence to ordered pairs of INFO ID and reply number. An empty sequence omits a prompt merged into the preceding dialogue.
When exact placement sets differ, a unique candidate must share at least three placements and 85% of both sets to win over a
same-name cell. `overrides/hints_<locale>.yaml` translates custom hints and stat text. The generator reports fallback text
in `build/reports/<locale>/locale_report.txt`.

### data/<locale>/meta.lua (new, generated by build_world.py)
```lua
return { locale = "ru" | "en" | "de" | "fr", encoding = "win1251" | "win1252" | ..., built_from = { "Morrowind.esm", ... } }
```
`encoding` is the encoding the data was decoded with, i.e. the one openmw.cfg SHOULD say (`encoding=win1251` for the Russian data).

### Cell names, space keys, aliases
- FACT: in the official Russian localisation the ESM cell records are NOT translated (`CELL.NAME` stays English: "Balmora, Caius Cosades' House",
  all 1328 interiors and 1559 exteriors are byte-identical, same reference sets). The Russian names live in the OpenMW translation files
  `Morrowind.cel / Tribunal.cel / Bloodmoon.cel` ("ESM name TAB translated name"), which extract.py reads (`build/raw/cel.json`).
  So space keys are identical in both builds. `world.spaces[key].name`, door labels, hint texts use the TRANSLATED display name.
  Whether `cell.name` seen from Lua is the raw ESM name or the .cel-translated one is NOT verified (no engine run); hence the alias table.
- `world.space_alias = { ["<cell name exactly as stored in the ESM, original case>"] = "<space key>" }` for every interior space; in the
  Russian build it also carries the translated display names (`.cel`) as extra keys (never overriding an ESM name). The runtime must use
  `world.space_alias[cell.name]` first and only then `cell.name:lower()` (Lua's `string.lower` does not lowercase Cyrillic).
- Space keys are "lowercased cell name" with Unicode-aware lowercasing; `"@ext"` unchanged.

### World additions
- `world.node_service = { [nodeId] = "strider" | "boat" | "gondola" | "guild" }` sparse (absent / nil = no service; generic travel NPCs have none).
- `world.edge_label[node][k]` is already in the active language, e.g. "Силт-страйдер → Балмора" / "Silt Strider to Balmora".
- `world.edge_to_name[node][k]` = destination display name (town / cell short name in the active language) for EVERY edge (door, travel, teleport),
  so the runtime can compose its own sentence ("Silt Strider to <name>").
- `world.node_label`, `spaces[..].name`, `names.lua`, `locations.lua`, quest data: same shapes, active-language strings. Group keys of
  `quests_index.lua` are derived from the ENGLISH quest names (stable across locales), `groups[..].name` is the active-language quest name.

### Hint patterns (generated hints; names always stay in the nominative, quotes are «»)
```
Поговорить: Фаргот — тема «кольцо»[, ответ «...»]       Принести: Гравированное кольцо исцеления → Фаргот [— тема «...»]
Убить: Пещерная крыса ×3 | Убить: X — всего N          Активировать: X   Экипировать: X   Добыть: X
Сопроводить: X → Балмора, Гильдия Магов                 Идти: <место>      Ждать: ~N дн. (отдых или путешествие) | Ждать: один день
Поговорить: любой член фракции «X» (ближайший)          любой NPC класса «X» / расы «X» / кто-нибудь в «<ячейка>» / любой NPC
Примечание: ...                                         (steps with nothing to point at)
requires.stat texts: "Член фракции «X», ранг «Y» или выше", "Уровень >= 20", attribute/skill names from the game's GMSTs
```
English hint wording is unchanged (tools/hints_en.py); German and French share the pattern renderer in `tools/hints.py`. Russian templates live in `tools/hints_ru.py`. `stat` texts and hints in
overrides are translated at build time; everything else a runtime shows (journal text) comes from the engine.

### Tests
`tests/fixtures/locale_names_<locale>.lua` (generated by build_world.py; `locale_names.lua` is the legacy single-locale file) = `{ locale, space = { [en cell key] = active space key }, name = { [en cell key] = display name } }`
for matching interior cells, so route tests can use one set of English reference keys across editions.


## Quest discovery: places and quest starts (additive, 2026-12-10)

Purpose: list quests the player has NOT started (and active quests with a step nearby), grouped by place, so the player can
find every quest ("100 %"). Two new generated modules per locale, written by `tools/build_places.py` (run by `build_all.sh`
after `build_world.py`; reads `build/raw_<locale>`, `build/raw_en`, the generated `world.lua`, `locations`, `quests_index`, `quests/*`).

### data/<locale>/places.lua
```lua
return {
  -- regions: key = "r:" .. lowercased ESM region id. name = display name in the active language (REGN FNAM; translated in ru).
  regions = { ["r:west gash region"] = { name = "West Gash" }, ... },           -- trailing " Region"/" Регион" is NOT stripped by the generator
  -- areas: a settlement / named site, or a whole region's wilderness. key = "a:" .. lowercased area name (English / ESM based,
  -- identical in every locale); wilderness of a region uses the region key itself as area key.
  areas = { ["a:balmora"] = { name = "Balmora", region = "r:west gash region" },
            ["r:west gash region"] = { name = "West Gash", region = "r:west gash region", wild = true },
            ["a:mournhold"] = { name = "Mournhold", region = false }, ... },
  space_area = { ["balmora, guild of mages"] = "a:balmora", ["ashinabi"] = "r:west gash region", ... }, -- EVERY interior space key
  cell_area  = { ["-3,-2"] = "a:balmora", ["-4,-2"] = "r:west gash region", ... },                    -- EVERY exterior cell "gx,gy"
}
```
Rules (generator):
- Exterior cell with a name -> area named after it: text before the first comma ("Vivec, Arena" -> "Vivec"), except names starting
  "Solstheim, " -> the text after it. Display name: the `.cel` translation of that text when present, else the ESM text.
- Exterior cell without a name -> its region's wilderness area; cell without a region -> the region of the nearest cell that has one.
- Interior space -> follow door edges (world.lua, BFS, fewest doors) to the first exterior destination and use that cell's area.
  No exterior reachable (Mournhold, test cells) -> area named after the text before the first comma of the cell name (region false).
- Runtime lookup of a location `{space, x, y}`: interior -> `space_area[space]`; `@ext` -> `cell_area[floor(x/8192)..","..floor(y/8192)]`.

### data/<locale>/starts.lua
One entry per visible (not `hidden`), obtainable group, describing how to START it (from the group's `start` objectives, rank 1 of
the first id that has any).
```lua
return {
  ["ms_fargothring"] = {
    area = "a:seyda neen",        -- area of the giver's first location (false when unknown: no target / no location)
    areas = { "a:seyda neen" },   -- all distinct areas of the rank-1 target's locations, max 4 (an `any` giver -> its first 4)
    giver = "fargoth",            -- rank-1 target id (false if none); display name via names / live
    space = "@ext", pos = { x, y, z },  -- first location of the giver (false/false when unknown)
    action = "talk",              -- start objective action
    hint = "Talk to Fargoth about \"ring\".",      -- start objective hint (active language)
    any = false,                  -- giver is "any member of a class/faction"
    gates = { { id = "a1_1_findspymaster", value = 10 } },  -- optional op defaults to ">=". Preserve equality, exclusion and upper bounds.
    notes = { "Member of Great House Telvanni, rank Mouth or higher" },  -- stat requires texts (not checkable), {} if none
    cat = "misc",                 -- categories.lua forGroup(g) (same value the runtime would compute)
  },
}
```
Runtime classification of a group nobody started yet: `unstarted` when no id of the group is started; `available` when every gate is
met using `journalgate.lua` and the recorded comparison, else `locked` (show the gate quests' names). `notes` are shown, never evaluated.
Areas are display/grouping only; nothing is matched by display name at run time.

Generator notes (as built, tools/build_places.py + tools/places_dump.lua, which dumps door edges / quest starts / giver locations / `categories.forGroup` from the generated Lua):
- The no-exterior fallback name is the text before the first comma, then before the first ":" ("Mournhold Temple: High Chapel" -> "Mournhold"; "Old Mournhold: ..." and
  "Mournhold Temple" also -> "Mournhold"); a leading "Solstheim, " is dropped first ("Solstheim, Mortrag Glacier: Entry" -> "Mortrag Glacier"). Such areas have `region = false`.
- Only door edges count for the interior -> exterior walk (not travel/teleport edges). Region display names are the REGN FNAM text as is ("West Gash Region", ru "Район Западного Нагорья").
- A visible obtainable group whose `start` has no objective still gets an entry: `action = "note"`, `hint = ""`, `giver/space/pos/area = false`, `areas = {}`.
  A location in an exterior cell that does not exist in the data resolves to the nearest existing cell's area when building `starts` (`cell_area` itself only has real cells).
- `pos` is `false` when the location came from a `goto` objective without `pos`.
- `tools/check_quests.lua` also loads and shape-checks places.lua / starts.lua (skipped via env `WF_SKIP_PLACES` during the early validate step, before they exist).

### Optional mainland data

The first DIAL owner is recorded as `origin` during extraction. Later INFO edits preserve that owner. Only journal records introduced by TR_Mainland.esm receive the `mainland` flag in the quest index. The grouping key combines that flag and the reference title. This keeps the original quest IDs stable when expansions reuse a title. Grouping by the TR_ prefix would conflate Tribunal with Tamriel Rebuilt.

Run `WF_LOCALE=ru luajit tools/check_mainland.lua` (or use `en`) from the Wayfinder directory after building both locales. Each row reports the result of routing from Old Ebonheart with an empty journal and inventory, travel enabled, and no live NPC scan. A computed path does not establish in-game quest availability or traversability.
