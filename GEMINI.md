# GEMINI.md — Left 4 Bots 2 Finale Formations

## Repository Layout

```text
l4b2_formations_dev/
├── .gitignore
├── GEMINI.md
├── README.md
├── build.py
└── src/
    ├── addoninfo.txt
    └── scripts/
        └── vscripts/
            └── left4bots2/
                ├── formations/
                │   ├── formation_presets.nut
                │   └── formation_manager.nut
                └── automation/
                    ├── coop/
                    │   ├── c2m5_concert.nut
                    │   └── c8m5_rooftop.nut
                    └── realism/
                        ├── c2m5_concert.nut
                        └── c8m5_rooftop.nut
```

## Squirrel Syntax Rules (`<-` vs `=`)

- Use `<-` (new slot operator) when creating a **new** slot in the root table (`::`) or any existing table (e.g., `::L4BFormations <- { ... }`, `::Left4Bots.Automation.DoHoldFormation <- function(...)`).
- Use `=` (assignment operator) only when **updating** an existing slot or declaring/assigning local variables (`local x = 1;`).
- Always verify slot existence (`"Key" in table` or `rawin`) before assigning with `=` if a slot might not exist yet.

## 4- vs. 8-Slot Preset Structure

Each map entry in `::L4BFormations.Presets` defines:
- `hold`: Array of 8 `Vector(x, y, z)` positions.
  - Indices `0..3`: Core 4-survivor squad positions (used when `::Left4Bots.Survivors.len() <= 4`).
  - Indices `4..7`: Extended 8-survivor perimeter positions (activated alongside `0..3` when `::Left4Bots.Survivors.len() > 4`).
- `tank`: Array of 8 `Vector(x, y, z)` positions (wide kiting/spread positions used whenever `_l4b.Tanks.len() > 0`).

## `coop/` + `realism/` Mirroring Rule

- Left 4 Bots 2 loads `scripts/vscripts/left4bots2/automation/<coop|realism>/<mapname>.nut` depending on the active game mode.
- Every map script under `src/scripts/vscripts/left4bots2/automation/coop/<map>.nut` **must** have an identical mirror at `src/scripts/vscripts/left4bots2/automation/realism/<map>.nut`.

## Build & Deploy Requirement

- **Always run `python3 build.py` after every `.nut` or `addoninfo.txt` edit.**
- `build.py` packs `src/` into a VPK v1 archive at `./dist/l4b2_finale_formations.vpk` and installs a copy directly into Steam's `left4dead2/addons/l4b2_finale_formations.vpk`.
- Never modify Workshop VPKs (`addons/workshop/2634208272.vpk` or `3022416274.vpk`).

## Calm-Window Ammo Replenishment

- `HoldFormation.Think()` checks `_IsCalmForAmmo(bot)` (no Tanks, not in combat/incapped/IT, no visible Specials within `700`, no commons within `450`, no Witch within `350`) and `_BotNeedsAmmo(bot)` (`GetAmmoPercent < pickups_wep_ammo_replenish`).
- `_FindNearestAmmoPack(bot)` ranks `weapon_ammo_spawn` entities within `3000` units by walkable NavMesh path length (`Left4Utils.GetNavAreasFromBuildPath`), falling back to straight-line distance if pathing fails.
