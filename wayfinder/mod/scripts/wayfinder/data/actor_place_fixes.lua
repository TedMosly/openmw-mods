-- Places an actor is moved to that the generated actor_places misses (cell ids, as in the game data). The global
-- search looks there when the actor is no longer where it is placed, and the step lists them as places to try.
-- An escorted companion usually stays where the escort ends, so every escort that ends in an interior adds that
-- cell for its companion (Razing the Forest: Unel Lloran waits by the roots for the bittergreen petals).
return {
  ['deval beleth'] = { 'koal cave' },
  ['din'] = { 'gnisis, temple' },
  ['garding'] = { 'vivec, arena pit' },
  ['falura llervu'] = { "zainab camp, ashkhan's yurt" },
  ['hides_his_foot'] = { "sterdecan's farmhouse" },
  ['huleeya'] = { "vivec, jobasha's rare books" },
  ['itermerel'] = { 'pelagiad, halfway tavern' },
  ['madura seran'] = { 'ald velothi, outpost' },
  ['mathis dalobar'] = { 'maar gan, shrine' },
  ['mirisa'] = { 'fort frostmoth, imperial cult shrine' },
  ['rabinna'] = { "balmora, vorar helas' house", 'ebonheart, argonian mission' },
  ['reeh_jah'] = { 'ebonheart, argonian mission' },
  ['saprius entius'] = { 'ebonheart, hawkmoth legion garrison' },
  ['sinnammu mirpal'] = { 'ald daedroth, inner shrine' },
  ['tarvyn faren'] = { 'pelagiad, halfway tavern' },
  ['teres arothan'] = { 'dissapla mine' },
  ['teris raledran'] = { 'vivec, foreign quarter canalworks' },
  ['unel lloran'] = { 'raven rock, abandoned mine shaft' },
  ['varvur sarethi'] = { 'ald-ruhn, sarethi manor' },
  ['vedelea othril'] = { 'odirniran' },
}
