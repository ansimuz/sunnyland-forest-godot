# Sunny Land Forest — Godot 4 Demo

A platformer demo made with **Godot 4.6** using the **Sunny Land Forest** pixel art pack by [Ansimuz](https://ansimuz.com).

A bunny girl runs through the forest, stomping on enemies and collecting stars.

**▶ Play in your browser:** https://ansimuz.github.io/sunnyland-forest-godot/

## How to play

| Action | Keys |
| --- | --- |
| Move | ← → / A D / stick or d-pad |
| Jump | Space / Z / W / ↑ / A button |
| Restart | R / Enter |

- **3 lives**, shown as carrots in the HUD. Touching an enemy or falling into a pit costs one life.
- **Jump on** slugs, bees and piranha plants to defeat them (hold jump to bounce higher).
- **Piranha plants spit fireballs** when you get close. Fireballs can't be stomped: jump over them.
- Collect all **14 stars** to win. Carrots placed in the level restore one life.

## Project structure

```
assets/        Spritesheets, tileset, backgrounds, props and music (Hurt and Heart)
scripts/       game.gd (autoload: lives/stars/music), player, enemies, pickups, HUD
scenes/        Generated scenes: main, player, slug, bee, piranha, fireball, star, carrot, enemy_death
resources/     Generated SpriteFrames and TileSet
tools/         build.gd: generates resources, scenes and the level · shot.gd: test screenshots
docs/          Web export (GitHub Pages)
```

The level is defined in code in `tools/build.gd` (`build_level()`), using 16 px tile coordinates.
To regenerate resources and scenes after changing it:

```bash
godot --headless --path . res://tools/build.tscn
```

You can also edit `scenes/main.tscn` directly in the editor (the TileMapLayer, enemies and stars are regular nodes),
but keep in mind that running the build again will overwrite it.

To export the web version:

```bash
godot --headless --path . --export-release "Web" docs/index.html
```

## Credits

- Art: Sunny Land Forest by Ansimuz.
- Music: "Hurt and Heart".
