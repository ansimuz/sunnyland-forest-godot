# Sunny Land Forest — Demo Godot 4

Demo de plataformas hecho en **Godot 4.6** con el pack de pixel art **Sunny Land Forest** de [Ansimuz](https://ansimuz.com).

Una conejita recorre el bosque saltando sobre los enemigos y juntando estrellitas.

**▶ Juega en el navegador:** https://ansimuz.github.io/sunnyland-forest-godot/

## Cómo se juega

| Acción | Teclas |
| --- | --- |
| Moverse | ← → / A D / stick o cruceta |
| Saltar | Espacio / Z / W / ↑ / botón A |
| Reiniciar | R / Enter |

- **3 vidas**, marcadas con las zanahorias del HUD. Tocar a un enemigo o caer al vacío quita una.
- **Salta encima** de babosas, abejas y plantas piraña para eliminarlas (mantén saltar para rebotar más alto).
- Junta las **14 estrellas** para ganar. Las zanahorias del nivel recuperan una vida.

## Estructura

```
assets/        Spritesheets, tileset, fondos, props y música (Walky Talky)
scripts/       game.gd (autoload: vidas/estrellas/música), player, enemigos, pickups, HUD
scenes/        Escenas generadas: main, player, slug, bee, piranha, star, carrot, enemy_death
resources/     SpriteFrames y TileSet generados
tools/         build.gd: genera recursos, escenas y el nivel · shot.gd: capturas de prueba
docs/          Exportación web (GitHub Pages)
```

El nivel se describe en código en `tools/build.gd` (`build_level()`), en coordenadas de tile de 16 px.
Para regenerar recursos y escenas después de cambiarlo:

```bash
godot --headless --path . res://tools/build.tscn
```

También puedes editar `scenes/main.tscn` directamente en el editor (el TileMapLayer, enemigos y estrellas son nodos normales),
pero ten en cuenta que volver a correr el build lo sobrescribe.

Exportar la versión web:

```bash
godot --headless --path . --export-release "Web" docs/index.html
```

## Créditos

- Arte: Sunny Land Forest por Ansimuz.
- Música: "Walky Talky".
