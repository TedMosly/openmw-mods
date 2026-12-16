-- Places an actor is moved to that the generated actor_places misses (cell ids, as in the game data). The global
-- search looks there when the actor is no longer where it is placed, and the step lists them as places to try.
return {
  -- Razing the Forest: after the escort Unel Lloran stays by the roots, waiting for the bittergreen petals
  ['unel lloran'] = { 'raven rock, abandoned mine shaft' },
}
