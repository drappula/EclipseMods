# Any Dojo

Adds a button to switch the background of your dojo to any of the core maps in the game.

One teal dojo-gate button opens a custom carousel screen (dark teal,
distinct from de128's medallion picker):

- **Previous / Next** glide through all 142 locations with a live
  preview image (extracted game preview art; the two hw24 night
  stages reuse their village/waterfall art, and fear_raid — which
  has no scene preview anywhere in the game data — shows a title
  card) — paging wraps around at both ends.
- Type in the jump box to leap to the first matching location.
- **Set as Dojo** saves the previewed location (applies on the next
  dojo/shop entry).
- **Enter Dojo** saves it, then re-enters the dojo via the map so the
  new backdrop shows immediately.

Notes:

- The native (de128-style) picker cannot host custom Previous/Next
  buttons and is capped at 64 choices, which is why this is a custom
  screen in a single mod.
- This writes the same single dojo selection as de128's picker:
  picking here replaces de128's pick and vice versa. Entries marked
  "de128 dojo" are the same stages de128's picker offers.
- If a catalog location is not present in your game build, selecting
  it will error for that entry only (logged in `Player.log`).

Requires Project Eclipse core >=2.0 <3.0. Restart after installing,
and make sure the mod is enabled in the Mods menu.
