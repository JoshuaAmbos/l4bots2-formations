# Left 4 Bots 2 - Finale Formations

A standalone Left 4 Dead 2 VScript addon extending **Left 4 Bots 2** with dynamic 4-survivor and 8-survivor finale holdout formations and Tank-kiting spreads, starting with **No Mercy Finale (`c8m5_rooftop`)**.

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

## Survivor Cast Sync (`tools/sync_survivor_set.py` / `l4d2-cast`)

If you use `left4dead2_l4d2survivors` in `left4dead2/gameinfo.txt` to override L4D1 campaign survivor sets, disabling **Spawn L4D2 Survivors** (`1319008172.vpk`) in the in-game Add-ons menu (`addonlist.txt`) won't automatically unmount `gameinfo.txt` on its own.

Use `tools/sync_survivor_set.py` (or the global `l4d2-cast` command in `~/.local/bin/l4d2-cast`) to keep `gameinfo.txt` in sync:

- `l4d2-cast --status` — Show detected L4D2 path, `addonlist.txt` status (`1319008172.vpk` / `2634208272.vpk`), and `gameinfo.txt` mount state.
- `l4d2-cast --auto` *(default)* — Sync `left4dead2_l4d2survivors` in `gameinfo.txt` to match `1319008172.vpk` in `addonlist.txt`.
- `l4d2-cast --l4d1` — Comment out `left4dead2_l4d2survivors` to restore the vanilla L4D1 cast (Bill, Zoey, Francis, Louis).
- `l4d2-cast --l4d2` — Enable `left4dead2_l4d2survivors` in `gameinfo.txt` for the L4D2 cast on L4D1 campaigns.

To sync automatically on every launch, set your Steam Launch Options for Left 4 Dead 2 to:

```text
python3 /home/joshuuu/l4b2_formations_dev/tools/sync_survivor_set.py --auto && %command%
```
