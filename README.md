# Left 4 Bots 2 - Finale Formations

A standalone Left 4 Dead 2 VScript addon extending **Left 4 Bots 2** with dynamic 4-survivor and 8-survivor finale holdout formations, Tank-kiting spreads, and calm-window ammo replenishment for **No Mercy Finale (`c8m5_rooftop`)**, **Dark Carnival Concert Finale (`c2m5_concert`)**, **Swamp Fever Plantation Finale (`c3m4_plantation`)**, **Hard Rain Finale (`c4m5_milltown_escape`)**, and **The Last Stand Lighthouse Finale (`c14m2_lighthouse`)**.

## Requirements

- Left 4 Dead 2 (Flatpak Steam on Ubuntu Linux or standard Steam)
- **Left 4 Lib** (`2634208272.vpk`) installed in `addons/workshop/`
- **Left 4 Bots 2** (`3022416274.vpk`) installed in `addons/workshop/`
- Python 3 (standard library only: `struct`, `zlib`, `os`, `pathlib`)

## Build & Install

Run the VPK v1 packager from the repository root:

```bash
python3 build.py
```

This packs `src/` in deterministic sorted order into:
1. `./dist/l4b2_finale_formations.vpk`
2. `~/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Left 4 Dead 2/left4dead2/addons/l4b2_finale_formations.vpk`

Left 4 Bots 2 automatically prioritizes `scripts/vscripts/left4bots2/automation/<coop|realism>/<mapname>.nut` ahead of its built-in `l4b_<mapname>.nut` scripts, so no Workshop VPKs are modified.

## Features

- **4- & 8-Survivor Scaling:** Uses Slots `0..3` when survivor count `<= 4` and expands to Slots `0..7` when `> 4`.
- **Dynamic Tank Surround Ring:** When a Tank is active, bots follow and surround the Tank in a 360° NavMesh-validated ~430-unit ring with line-of-sight checks (repositioning if too close, too far, or blocked, and reforming on `hold` once all Tanks are dead).
- **Calm-Window Ammo Replenishment:** During calm lulls (no Tanks, not in combat, no nearby Special Infected, commons, or Witches), bots below `pickups_wep_ammo_replenish` (`80%`) walk to the nearest `weapon_ammo_spawn` ranked by walkable NavMesh path distance (`Left4Utils.GetNavAreasFromBuildPath`), then return to their formation slot (or immediately cancel if combat resumes).
- **Tight Slot Positioning:** Formation `"wait"` orders override `move_end_radius_wait` to `28` units (instead of L4B2's default `150`) so bots stand right on their designated NavMesh slot.
- **Safe Tank-Only Molotov & Bile Throws:** Wraps L4B2's throw logic so bots throw Molotovs and Vomit Jars on Tanks only (never wasted on common hordes or revives) with overhead/forward trajectory, distance, and teammate-corridor safety checks.
- **Supported Finales:**
  - `c8m5_rooftop` (No Mercy Finale)
  - `c2m5_concert` (Dark Carnival Concert Finale)
  - `c3m4_plantation` (Swamp Fever Plantation Finale — automatically selects `c3m4_plantation_res1`, `c3m4_plantation_res2`, or `c3m4_plantation` based on where `mansion_resources` spawned)
  - `c4m5_milltown_escape` (Hard Rain Finale — Burger Tank rooftop holdout)
  - `c14m2_lighthouse` (The Last Stand Lighthouse Finale — automatically selects `c14m2_lighthouse`, `c14m2_lighthouse_res2`, or `c14m2_lighthouse_res3` based on where `item_spawn_set1`/`2`/`3` spawned, pauses holdout for gascan scavenge, and resumes for the final holdout + boat escape)

## In-Game Chat Commands

- `!form` or `!form_debug` — Renders 3D NavMesh-snapped boxes and slot labels for 20 seconds (green = active 4-player slots, amber = 8-player-only slots).
- `!tankform` — Prints current Tank-handling mode (Tanks release holdout pins and use vanilla Left 4 Bots 2 kiting/retreat AI, then regroup into holdout slots when the Tank dies).
- `!pos` or `!form_pos` — Prints your current NavMesh-snapped `Vector(x, y, z),` to both in-game chat and the developer console for authoring new finale presets.
- `!reform` — Clears slot assignments and re-enters formation immediately (during active scavenge phases like `c14m2_lighthouse`, refreshes gascan gathering instead; use `!forceform` to override into holdout or `!scavenge` to resume gathering).
- `!minigun` (or `!minigun on` / `!minigun off`) — Toggles whether a bot in formation may man a nearby mounted minigun or `.50 cal` (disabled by default; auto-dismounts on Tank, close threats, overheat, or if a human uses it).

## Adding Additional Finales

1. Load the target finale in-game with `sv_cheats 1` (if needed for debug visuals) and use `!pos` at each desired holdout and Tank-spread location to log NavMesh-snapped `Vector(x, y, z)` coordinates.
2. Add a new entry under `::L4BFormations.Presets["<mapname>"]` in `src/scripts/vscripts/left4bots2/formations/formation_presets.nut` with `hold` (8 vectors: `0..3` core, `4..7` extended) and `tank` (8 wide-spread vectors).
3. Create `src/scripts/vscripts/left4bots2/automation/coop/<mapname>.nut` and an identical copy at `src/scripts/vscripts/left4bots2/automation/realism/<mapname>.nut` that include `left4bots2/formations/formation_manager` and call `::Left4Bots.Automation.DoHoldFormation("<mapname>")` at the finale holdout trigger.
4. Run `python3 build.py` to rebuild and install the VPK.
