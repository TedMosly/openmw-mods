# Tamriel Rebuilt verification

Wayfinder ships separate TR and TR-Factions archives. These instructions cover the English and Russian reference profiles for the TR archive. See optional faction integration below for the second pair. The tracked base data excludes the mainland. Keep the generated mainland build in a separate directory. Use the original game plus Tribunal and Bloodmoon, Tamriel_Data 26.08 and TR_Mainland 26.11.19 in order. Load Tamriel_Data.omwscripts and tamrielrebuilt.omwscripts from the TR core directory before Wayfinder. The Russian profile uses the 1C game and tamrielrus replacements with win1251. No optional ESP is in the reference profiles.

After building both locales, run these checks in the expanded directory.

```bash
python tools/check_mainland_pair.py
luajit tools/check_quests.lua
for lang in en ru; do
    WF_LOCALE="$lang" luajit tests/test_mainland_steps.lua
    WF_LOCALE="$lang" luajit tools/check_mainland.lua > "build/routes-$lang.tsv"
done
```

The paired check compares the first owner of each journal ID and its INFO records, parsed writes to mainland journals, and all generated non-failure candidates. It considers actions, next stages, sorted target IDs, spaces, positions, inventory switches, source IDs and structured requirements. It skips prose and localized stat labels. Candidate agreement can include two empty lists. A matching comparison does not establish that every route works.

The November 22 translation contains extra writes to stages 50 and 55 of TR_m3_FG_OE_Ghosts in TR_m3_OE_FG_q_AureliaScr. Neither Dondril nor Aurelia's death should be proposed as the next step based on that script. The translation alone can set the textless index 55. Show a note there. Review this exception again on any update.

The route fixture starts in Old Ebonheart with empty inventory and journal, travel and magic available. It tests graph connectivity. Faction membership, NPC presence, locks, quest globals and timed events still need in-game verification. Inspect the list of flagged stages by group, since sub-journals can delegate navigation to the main ID.

## Source references

- [TR files](https://www.nexusmods.com/morrowind/mods/42145?tab=files) and the bundled 00 Core/Docs/TR_Readme.txt, section iii
- [TR installation](https://www.tamriel-rebuilt.org/content/how-install-tamriel-rebuilt), [translation](https://www.nexusmods.com/morrowind/mods/55464?tab=description) and [translated Tamriel_Data](https://www.nexusmods.com/morrowind/mods/60552)
- [UESP quest index](https://en.uesp.net/wiki/Tamriel_Rebuilt:Quests), [Headless](https://en.uesp.net/wiki/Tamriel_Rebuilt:Headless), [The Heart Thief of Tur Julan](https://en.uesp.net/wiki/Tamriel_Rebuilt:The_Heart_Thief_of_Tur_Julan), [The Scamp and the Hat](https://en.uesp.net/wiki/Tamriel_Rebuilt:The_Scamp_and_the_Hat), [Reconciliation](https://en.uesp.net/wiki/Tamriel_Rebuilt:Reconciliation), [The Hall of the Dwemer King](https://en.uesp.net/wiki/Tamriel_Rebuilt:The_Hall_of_the_Dwemer_King) and [A Grave Mistake](https://en.uesp.net/wiki/Tamriel_Rebuilt:A_Grave_Mistake)

## Optional faction integration

Keep a second pair of builds for TR_Factions.esp, loaded after TR_Mainland.esm. In RU check the actual ESP path and win1251 detection in build/raw_ru/manifest.json. The small ESP has only 19 Cyrillic names under the old detector. The new sample includes INFO responses. Run the paired check above in both builds, plus `WF_LOCALE=en luajit tests/test_factions.lua` and the same command with `WF_LOCALE=ru`.

The expanded comparison includes seven new journals and checks the structure of TR_Factions dialogue and scripts. Localized wording in Choice, MessageBox and AddTopic is excluded. A translated topic can still be linguistically incorrect. The game and the data pack must both have faction integration for live faction guidance.

- CountTelvanniHortator checks 12 seats. TR_B7_AryonHort contains advice. Gothren's refusal does not count. HT_BaladasAlly 100 makes Baladas a required councilor. Dral and his Mouth share one seat. Ordinary final replies require HortatorVotes > 11. Malvas can also supply the last vote during Choice 99.
- All_Nerevarine uses TR_Fac_NerevarineCount >= 4. The four island replies award stage 50. Mainland replies 142899628241688 and 3255012304291042968 award exactly 100. Higher mainland indices are failure states. Danso also needs the three Houses. Test the handoff at B8_MeetVivec 1 and verify vanilla guidance resumes at 5.
- The [global Lua API](https://openmw.readthedocs.io/en/latest/reference/lua-scripting/openmw_world.html) reads counters on demand. Before the first response the resolver estimates progress from journal entries and observed deaths. Deaths before Wayfinder was installed may be unknown. A counter test does not exercise dialogue availability, disposition, faction rank or progression through an entire playthrough.
- In [Where has the Horse Gone?](https://en.uesp.net/wiki/Tamriel_Rebuilt:Where_has_the_Horse_Gone%3F) and [Rite of Passage](https://en.uesp.net/wiki/Tamriel_Rebuilt:Rite_of_Passage), check actual CELL placements. Do not infer NPC availability from dialogue or ownership. Retest with a restoration plugin before claiming compatibility. For [Anti-Magic](https://en.uesp.net/wiki/Tamriel_Rebuilt:Anti-Magic) test stages 70 and 75 in the Arch-Mage's chambers. INFO 291921947429314739 issues PositionCell and TR_m7_Ns_MG_Arch03_MhasTele updates the journal.

## Stage audit and movement checks

Run `WF_LOCALE=en luajit tests/test_mainland_review.lua` and repeat with `WF_LOCALE=ru`. In an isolated OpenMW profile verify [Guide to Hlan Oek](https://en.uesp.net/wiki/Tamriel_Rebuilt:Guide_to_Hlan_Oek) at stages 10, 20, 30 and 40. Load the temple, mural and ruins in order. Before changing cells the couple can still be at the previous stop. Check the outgoing destination while the old actors are visible, then check that the marker follows the live actor on arrival. Lysenia handles payment.

In [Out of Order](https://en.uesp.net/wiki/Tamriel_Rebuilt:Out_of_Order), TR_m1_FW_SenillosTulnusMove applies moves on a cell change. For the active appointment the first move has completed when triggerFirstMove equals 2. After the appointment expires Senillos is back in the Great Hall. The stopped script and an active timed meeting need separate tests. For [Sanguine's Quest](https://en.uesp.net/wiki/Tamriel_Rebuilt:Sanguine%27s_Quest), use the four-bottle check and removal in INFO 31979173801082217152 for this build. Retest that count on plugin updates.

The generator registers each parsed trigger once. The all-edges graph includes original candidates before manual overrides and continuations filtered from completed stages. Its reachability numbers describe possible graph edges. Only the generated graph describes visible candidates. A journal entry below the current index can leave the current index unchanged. In [Deal with a Devil](https://en.uesp.net/wiki/Tamriel_Rebuilt:Deal_with_a_Devil), replay the entry for stage 10 before entry 5. Setting an index alone also misses completion flags. Verify those using actual journal entries.

## Journal handoffs and scripted doors

Run `WF_LOCALE=en luajit tests/test_mainland_review.lua` and the equivalent RU command after rebuilding both quests and world data. Regenerate locations after changing targets. A previously unused container or activator may have no entry in an older locations file.

- In [The Smiler](https://en.uesp.net/wiki/Tamriel_Rebuilt:The_Smiler), swap both shovels in the equipment chest. In [Trouble Brewing in Bal Foyen](https://en.uesp.net/wiki/Tamriel_Rebuilt:Trouble_Brewing_in_Bal_Foyen), the barrel script checks for a letter and exactly 400 gold. Test the blocked branches with the other two journals advanced.
- In [Noble Protection](https://en.uesp.net/wiki/Tamriel_Rebuilt:Noble_Protection), check both floors before leaving Telomas Manor. Start the arrest branch on a fresh save. Adding 105 after the ending at 100 preserves the engine's finished flag.
- For [Getting Rid of Vildaryn Terano](https://en.uesp.net/wiki/Tamriel_Rebuilt:Getting_Rid_of_Vildaryn_Terano), activate the two kinds of concealed doors in the labyrinth. The win script takes the player to the Sanctum of Souls. The lose script returns the player to Sehutu. The entrance can skip the labyrinth with the key. The graph keeps the ordinary route through the labyrinth.
- Keep [Expedition to Barzamthuand](https://en.uesp.net/wiki/Tamriel_Rebuilt:Expedition_to_Barzamthuand) and [Blood Ritual of Volenfaryon](https://en.uesp.net/wiki/Tamriel_Rebuilt:Blood_Ritual_of_Volenfaryon) distinct from A Man in the Crystal. The damaged connector and the mummy are separate references in the same chamber.
- Test [Remnants of Resdayn](https://en.uesp.net/wiki/Tamriel_Rebuilt:Remnants_of_Resdayn) from Dusara during the dream. In [Anti-Magic](https://en.uesp.net/wiki/Tamriel_Rebuilt:Anti-Magic), check the amulet prompt in Alta Vathor and the boss target in both cavern cells with the actual journal index held at 10. The amulet script does not write stage 20.
- Keep index injection, journal insertion and dialogue playthroughs separate in reports. A direct stage write can leave a finished flag unset. Entries with a speaker placeholder need dialogue context. Verify those through their speakers before signing off on text.

## Scripted transitions in TR 26.11.19

Rebuild quests, world and places for both locales. With and without TR_Factions, select the affected group and inspect both the journal and the active waypoint. Use isolated saves for branch tests.

- In [A Soulful Demonstration](https://en.uesp.net/wiki/Tamriel_Rebuilt:A_Soulful_Demonstration), the scamp script checks Soul Trap. At stage 10 the hint should send the player to Tynachos for the summon and keep the scamp alive.
- In [Striking Iron](https://en.uesp.net/wiki/Tamriel_Rebuilt:Striking_Iron), place the forged slip inside Sa’Ravi’s desk at stage 40. The desk script advances the journal to 50. The nearest guard can differ between runs.
- For The Smiler, resolve the chest inventory before an automated swap. Confirm zero good shovels and one broken shovel in the chest, one good shovel on the player, stage 20 and Telis Zamra as the destination.
- For TR_m3_MG_OE_Q3b at 20, light the candle inside the Moth and Tiger. Check stage 30 and Valia Vautere. For TR_m3_Oth_TT_3 at 10, activate the shrine, remain within 300 units for a day and activate again. TR_m4_TT_ShrineOlmsRest should reach 10 while the original journal remains at 10. The objective should change to Maryl Sevenas.
- Validate the scripted chest in Tel Mothrivra by activation. It leads to the prison and the route text must name the chest in both locales. A static list of teleport doors omits this container. The winning door in Sehutu also requires activation because its script changes the destination.

## Branch and spawn regression checks

- In Firewatch, distinguish a journal entry from the current index. The Absolon conversation requires TR_m1_FW_MG07 at 30, membership of the Mages Guild and TR_m1_FW_MG07a at least 10. INFO 22040292921484219846 writes entry 5. Compare the engine index to the tracked index after the response.
- In Old Ebonheart, ask Porcilla Dythos about the confiscated cargo at disposition 40, then above 50. Only the latter advances to 20. In Almas Thirr, the order of dialogue records matters. Silsi’s earlier surrender offer is shadowed at TR_m3_Ord_Watch3 stage 30. The arrest dialogue is with Telyn.
- For the Face Stealer, select stages 38 and 39 both before and after the final form spawns. The final form has no permanent placement. Wait for a nearby scan, verify the marker at the live actor, then check that the death event advances to 40 and changes the target. A cached empty route must be invalidated even if the player stands still.
- In Theras Ancestral Tomb, distinguish the central ash pit from the urn on the altar. Remove the Destroyer’s ringlet from the latter with path 10 and stage 90, then on a separate save with path 50 and stage 95. Expect 100 and 105 respectively.
- Check journal entries containing a speaker name through their owning event. Six of the ten TR cases use OnDeath, one uses a sibling greeting and three require choosing dialogue topics. In the Cano case, first verify stage 200 with surviving clients, then 205 with a recorded client death. Wait for the death event before changing cells.

## Outcomes without an ordinary next stage in TR 26.11.19

Run the following in EN and RU. Use separate characters for mutually exclusive branches. Compare the engine stage, finished flag and journal entry IDs against Wayfinder after each dialogue. The tracked base game data excludes these quests. Run tests/test_mainland_steps.lua again in each generated mainland build.

- TR_m1_FW_MG07. Accept the delivery, collect the filled gem from Absolon and use the altar at 20. Speak the message and hear Tatho's offer. Tell Absolon about Tatho's request and confirm it. TR_m1_FW_MG07a should retain index 10 with entry 3013155761889512475 appended. Only the guidance should use stage 5. At parent stage 30 follow the marker to Gindaman and report YASHAZ. Expect one reward, parent 100 finished and the optional journal still at 10 with no second delivery.
- TR_m7_wil_LongWayDown. Pick up the ring, refuse to hand it over to Marahat and visit Llethra at the inn. Verify a single ring is removed and three potions (p_restore_health_s) are awarded. Expect 120 both times, with the marker only while carrying the ring.
- TR_m3_TT_RuinousKeep. Start with Reynard, ask Relam for details and activate Dilavesa's body. At 50 try the greeting with the katana behind a locked door. Unlock with the jailer's key and verify that the marker changes to Relam at the same index. Give him the katana and agree to proceed. At 60 check both targets, the locket and the survivor. With Relam accompanying the player, his thanks leave index 70 unchanged. In a separate run leave the cell locked and ask about getting out after both deaths. Expect 71 with the finished flag carried over from 70. Direct index assignment at 70 bypasses that flag.
- TR_m1_FW_VA_BloodSample. Agree to donate and verify Marcel's death produces 130 without a new recipient. TR_m3_Sleepers_Llarar. Ask about the Sixth House after the prerequisite and repeat. Expect one point of reputation and one entry at 1. Preserve the engine flags in both cases.
