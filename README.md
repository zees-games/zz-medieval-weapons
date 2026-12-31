![Medieval Weapons banner](https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/banner.png)

Ten medieval weapons for [gs-weapon](https://github.com/gamespice-platform/weapon), each with a real PBR model and its own tuned profile: a longsword, a dagger, three axes, a mace, a spear, a round shield that blocks and bashes, a bow with a real draw and a dropping arrow, and a crossbow with a slow reload and a flatter bolt. Every number below is a default read straight from the pack's data, and every one can be changed per game or per server without touching the pack. Made for Zombie Zone, usable in any game or server (`provides.json`, kind `weapon`, games `*`). The addon is `addons/zz_medieval_weapons`.

<!-- gen_readme:toc -->
**Contents**

- [Weapons](#weapons)
- [Download / Getting started](#download--getting-started)
- [What's in it](#whats-in-it)
- [Using it](#using-it)
- [Settings](#settings)
- [Testing](#testing)
- [Quality and ongoing improvement](#quality-and-ongoing-improvement)
- [Documentation](#documentation)
- [Status](#status)
- [Credits](#credits)
- Weapon pages: [Longsword](docs/weapons/longsword.md), [Dagger](docs/weapons/dagger.md), [Battle Axe](docs/weapons/battle_axe.md), [War Axe](docs/weapons/war_axe.md), [Double Axe](docs/weapons/double_axe.md), [Mace](docs/weapons/mace.md), [Spear](docs/weapons/spear.md), [Round Shield](docs/weapons/round_shield.md), [Bow](docs/weapons/bow.md), [Crossbow](docs/weapons/crossbow.md)
- [What a game must give the weapon view model](docs/lighting.md)
- [View model, world model and replication](docs/view-model.md)
<!-- /gen_readme:toc -->

### In GameSpice

- **[GameSpice](https://gamespice.net)**: the pack is published to the Workshop as `zz-medieval-weapons`. Add it to a server's or game's pack list and its weapons appear in the spawn menu under Melee, Shields and Ranged; players get it with the server's pack overlay, so there is nothing to install.
- **Playlot:** Playlot automatically places the pack's items into its spawn menu so you can test them there, or use the [Workbench](https://github.com/gamespice-platform/workbench) tool.
- **Your own Godot game:** link or copy `addons/zz_medieval_weapons` beside gs-weapon and use the code in [Using it](#using-it).

Stamina, knockback and blocking come out of the pack as events and a helper the game applies (see [Using it](#using-it)). A weapon's carry weight is in its profile.

<!-- gen_readme:summary -->
## Weapons

Each weapon has its own page with full specifications, screenshots and animations.

| | Weapon | Class | Damage | Fire rate |
| --- | --- | --- | --- | --- |
| <a href="docs/weapons/longsword.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/longsword_thumb.webp" width="160" alt="Longsword"></a> | [Longsword](docs/weapons/longsword.md) | Sword | 55 | one swing every 0.66 s |
| <a href="docs/weapons/dagger.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/dagger_thumb.webp" width="160" alt="Dagger"></a> | [Dagger](docs/weapons/dagger.md) | Dagger | 28 | one swing every 0.31 s |
| <a href="docs/weapons/battle_axe.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/battle_axe_thumb.webp" width="160" alt="Battle Axe"></a> | [Battle Axe](docs/weapons/battle_axe.md) | Axe | 80 | one swing every 1.09 s |
| <a href="docs/weapons/war_axe.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/war_axe_thumb.webp" width="160" alt="War Axe"></a> | [War Axe](docs/weapons/war_axe.md) | Axe | 72 | one swing every 0.97 s |
| <a href="docs/weapons/double_axe.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/double_axe_thumb.webp" width="160" alt="Double Axe"></a> | [Double Axe](docs/weapons/double_axe.md) | Axe | 90 | one swing every 1.22 s |
| <a href="docs/weapons/mace.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/mace_thumb.webp" width="160" alt="Mace"></a> | [Mace](docs/weapons/mace.md) | Mace | 66 | one swing every 0.88 s |
| <a href="docs/weapons/spear.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/spear_thumb.webp" width="160" alt="Spear"></a> | [Spear](docs/weapons/spear.md) | Spear | 60 | one swing every 0.81 s |
| <a href="docs/weapons/round_shield.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/round_shield_thumb.webp" width="160" alt="Round Shield"></a> | [Round Shield](docs/weapons/round_shield.md) | Shield | 14 | one swing every 0.88 s |
| <a href="docs/weapons/bow.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/bow_thumb.webp" width="160" alt="Bow"></a> | [Bow](docs/weapons/bow.md) | Bow | 75 | one shot every 1.5 s at full draw |
| <a href="docs/weapons/crossbow.md"><img src="https://raw.githubusercontent.com/zees-games/zz-medieval-weapons/main/docs/img/crossbow_thumb.webp" width="160" alt="Crossbow"></a> | [Crossbow](docs/weapons/crossbow.md) | Crossbow | 90 | one shot every 3.38 s with reloads |

*Rates are the time between shots and ignore reloading; rpm is the cyclic rate of an automatic weapon.*
<!-- /gen_readme:summary -->

## Download / Getting started

This is a content pack for a GameSpice game, not a standalone download. Install [Godot 4.7](https://godotengine.org/download), then let [gs-bootstrap](https://github.com/gamespice-platform/bootstrap) clone the game and link this pack into it:

```bash
git clone https://github.com/gamespice-platform/bootstrap.git
cd bootstrap
./bootstrap.sh
```

The large content files are not in git: `./fetch-content.sh` here (or bootstrap) fetches them as pinned in `content.lock.json`.

A ready-to-play bundle is not available yet; it is planned with the games' next release.

## What's in it

| What | Count | Which |
| --- | --- | --- |
| Weapons (`provides.json`) | 10 | Longsword, Bow, Round Shield, Battle Axe, Mace, Spear, Crossbow, Dagger, War Axe, Double Axe |

## Using it

- The addon is `addons/zz_medieval_weapons/`. The Workshop form is `weapons/*.tres` plus `provides.json`, generated by `tools/export-defs.sh`.
- `ZzMedievalPack.weapons()` returns the `GSWeaponDef`s. Add them to a `GSWeaponCatalogue`.
- Melee is gs-weapon's sweep of rays. The bow fires through `GSWeaponProjectile`. Stamina and knockback come out as events (`{"type": "stamina", "cost"}` and `{"type": "knockback", "impulse", "direction"}`) that the game applies.
- A raised shield is a stance. The damage path calls `ZzMedievalBlock.reduced(def, damage, facing, hit_from, blocking)` and charges `ZzMedievalBlock.stamina_cost`.
- A spawn menu calls `ZzMedievalSpawnProvider.spawn_entries()`.

The pack also draws the weapons: a first-person view with arms, a world model, swings, a shield guard and bash, a bow draw and loose, and a crossbow cocking. See [docs/view-model.md](docs/view-model.md). Metal needs something to reflect: see [docs/lighting.md](docs/lighting.md).

## Settings

Every number is in a weapon profile, `cfg/addons/zz_medieval_weapons/weapon/<id>.yml`. Common keys (`name`, `slot`, `deploy_ticks`, `holster_ticks`, `reserve`, `magazine`, `reload_ticks`, `use_interval_ticks`, `min_charge`) are at the top; this pack's keys are under `extra:`.

| Keys | Weapons | Meaning |
| --- | --- | --- |
| `damage`, `reach`, `arc_degrees`, `rays`, `swing_ticks`, `stamina_cost` | melee | Hit and swing |
| `speed`, `min_speed`, `gravity_scale`, `draw_ticks` | bow, crossbow | Projectile speed and arrow drop |
| `knockback`, `block_reduction`, `block_arc_degrees`, `block_stamina_per_damage` | shield | Bash and block |

Durations are ticks at 64 Hz. A game overrides keys in `cfg/game/<game>/weapon/<id>.yml` (set `ZzMedievalConfig.game`), a server operator in `cfg/server/weapon/<id>.yml`. Deleting a shipped file changes nothing: built-in defaults apply. A weapon with a folder may hold `upgrades/<id>.yml` (`set`, `mul`, `add`, a `cost` and `requires`), applied with `ZzMedievalConfig.upgraded(id, [ids])`.

## Testing

`./game.sh test` parses every script and runs the pack's suite. `tools/screenshot.sh [weapon ...]` renders each model to `screenshots/`.

The images on the weapon pages come from `tools/media_shot.sh` (first-person frames on a lit map, needs a GPU) and `tools/gen_media.py`.

The weapon table above and the pages in `docs/weapons/` are generated, so edit their sources instead. `tools/gen_readme.sh` renders the studio shots on a GPU box (`tools/readme_shot.sh`, settings in `tools/readme.cfg`) and turns them into `docs/img/*.webp`. `tools/visual_qa_shot.sh` records the clips and `tools/gen_media.py` turns them into the GIFs and screenshots in `docs/media/`. The text and tables come from the profiles and `docs/readme/weapons.yml`; `tools/gen_readme.sh --check` fails when they are out of date.

<!-- gen_readme:quality -->
## Quality and ongoing improvement

The models, textures, animations, sounds and maps in this pack are improved automatically and recursively by AI agents. [Nightly](https://github.com/gamemann/nightly) keeps a board of improvement items. Agents pick up an item, make the change, render fresh frames and check them with a visual judge. Judge findings become new items, and the loop repeats until the result is production quality. Improvements ship as new pack versions, and the screenshots in this README are re-shot each time. Some assets are still low quality today.
<!-- /gen_readme:quality -->

## Documentation

- [`docs/lighting.md`](docs/lighting.md): The weapon models keep their authored PBR values, metal included (blades, heads and rims are metallic near 1).
- [`docs/view-model.md`](docs/view-model.md): zee-gs-weapons has a rig, a view model and a net codec for guns.

## Status

- This pack is still a big work in progress and in development. A lot of it works, but it is not ready for general release or use yet.
- [GameSpice](https://gamespice.net) and the games together are now over 1.5 million lines of code as a whole. There is a lot to it, and that is a big part of why things take time.
- It is developed by one person right now, [gamemann](https://github.com/gamemann).
- Expect rough edges, crashes and breaking changes.
- Report problems on the [issue tracker](https://github.com/zees-games/zz-medieval-weapons/issues).

## Credits

Two axes are decimated Sketchfab models; every other model is built by `tools/gen_weapons.py`. Author, URL and change notes are in [CREDITS.md](CREDITS.md). The code is MIT, see [LICENSE](LICENSE).

| Weapon | Model | Author | Licence | Source |
| --- | --- | --- | --- | --- |
| `double_axe` | Decorative Double-Bladed Battle Axe | Arms Museum | CC0 1.0 | [link](https://sketchfab.com/3d-models/decorative-double-bladed-battle-axe-f0bfbca7a2804efd9cf77fd0f5a806aa) |
| `war_axe` | Decorative Battle Axe | Arms Museum | CC0 1.0 | [link](https://sketchfab.com/3d-models/decorative-battle-axe-97575b982f5944baa0c9062d8107a983) |
| `longsword` | Longsword | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `bow` | Bow | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `round_shield` | Round shield | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `battle_axe` | Battle axe | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `mace` | Flanged mace | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `spear` | Spear | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `crossbow` | Crossbow | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `arrow`, `bolt` | Arrow and crossbow bolt | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
| `dagger` | Dagger | own work (zz-medieval-weapons) | CC0 1.0 | this repo |
