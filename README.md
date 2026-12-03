# Left 4 Bots 2 - Finale Formations

A standalone Left 4 Dead 2 VScript addon extending **Left 4 Bots 2** with dynamic 4-survivor and 8-survivor finale holdout formations, Tank-kiting spreads, and calm-window ammo replenishment for **No Mercy Finale (`c8m5_rooftop`)** and **Dark Carnival Concert Finale (`c2m5_concert`)**.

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
- **Dynamic Tank Spreads:** Automatically switches bots to wide `tank` kiting positions when a Tank is active and reforms on `hold` once all Tanks are dead.
- **Calm-Window Ammo Replenishment:** During calm lulls (no Tanks, not in combat, no nearby Special Infected, commons, or Witches), bots below `pickups_wep_ammo_replenish` (`80%`) walk to the nearest `weapon_ammo_spawn` ranked by walkable NavMesh path distance (`Left4Utils.GetNavAreasFromBuildPath`), then return to their formation slot (or immediately cancel if combat resumes).
- **Supported Finales:**
  - `c8m5_rooftop` (No Mercy Finale)
  - `c2m5_concert` (Dark Carnival Concert Finale)

## In-Game Chat Commands

- `!form` or `!form_debug` — Renders 3D NavMesh-snapped boxes and slot labels for 20 seconds (green = active 4-player slots, amber = 8-player-only slots).
- `!tankform` — Renders 3D boxes for the 8 Tank-spread slots for 20 seconds.
- `!pos` or `!form_pos` — Prints your current NavMesh-snapped `Vector(x, y, z),` to both in-game chat and the developer console for authoring new finale presets.
- `!reform` — Forces bots to clear current slot assignments and re-enter the current map's formation immediately.

## Adding Additional Finales

1. Load the target finale in-game with `sv_cheats 1` (if needed for debug visuals) and use `!pos` at each desired holdout and Tank-spread location to log NavMesh-snapped `Vector(x, y, z)` coordinates.
2. Add a new entry under `::L4BFormations.Presets["<mapname>"]` in `src/scripts/vscripts/left4bots2/formations/formation_presets.nut` with `hold` (8 vectors: `0..3` core, `4..7` extended) and `tank` (8 wide-spread vectors).
3. Create `src/scripts/vscripts/left4bots2/automation/coop/<mapname>.nut` and an identical copy at `src/scripts/vscripts/left4bots2/automation/realism/<mapname>.nut` that include `left4bots2/formations/formation_manager` and call `::Left4Bots.Automation.DoHoldFormation("<mapname>")` at the finale holdout trigger.
4. Run `python3 build.py` to rebuild and install the VPK.
