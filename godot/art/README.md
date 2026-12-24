# Brass Standard · Map art

P2.4 and the [company trip](../trip.tscn) share these source PNGs. They work in both the world preview and the campaign.

## First swap

1. Make a copy of `oak.png`. Edit the copy at its native size or a multiple, keeping the trunk at bottom center.
2. Save your version as `art/oak.png` beside the other PNGs in the Godot project. Preserve the filename and its lowercase extension. The project root contains `project.godot`.
3. Return to Godot 4.8, let the import finish and restart Play. On seed 53, check the forest southwest of Bellford. Drag Tilt and confirm the roots stay on the slope.

To test alternatives, import a texture under a new name. Open `trip.tscn`, select **Company** (or **Expedition** in `main.tscn`) and expand **Landscape → Map Art** in the Inspector. Assign a texture in the corresponding slot. Clear that slot to return to the matching PNG. Restart Play after changes.

## Sprites

Use one transparent RGBA PNG per object. The bottom center sits on the terrain. Trim transparent padding below the feet or foundation. Buildings use fixed world heights. Tree height varies by placement. The traveler scales with zoom between 28 and 112 logical pixels on the trip, or 28 and 56 in P2.4. The new map draws at display resolution up to **Camera → Terrain Megapixels**. The interface scales independently. Width follows the image aspect ratio. Increasing the source resolution preserves placement, but the viewport limits how much detail reaches the screen. Each slot currently displays a single static image. See the [presentation goal](../../docs/campaign.md).

| File | Template pixels | Purpose |
| --- | ---: | --- |
| traveler.png | 14 × 14 | Player marker |
| keep.png | 21 × 19 | Town center and larger realm seat |
| house.png | 12 × 11 | Outlying homes |
| fir.png | 13 × 19 | Conifer |
| oak.png | 14 × 15 | Broadleaf tree |
| willow.png | 17 × 16 | Swamp tree |
| reeds.png | 9 × 8 | Marsh and swamp reeds |

In `keep.png`, opaque magenta (#FF00FF) becomes the realm color. Other pixels keep their original colors. Use a hard brush with lossless PNG and no smoothing on this mask. Omit magenta for a fixed-color keep.

## Ground and paths

Use opaque, seamless 64 × 64 tiles for `grass.png`, `forest.png`, `rock.png`, `snow.png`, `desert.png`, `badlands.png`, `marsh.png` and `ocean.png`. Larger tiles are resampled to this size with nearest filtering. The ocean's top-left pixel also colors the area beyond the mesh.

Hills use tinted grass. Passes mix grass and rock. Marsh and swamp share a ground tile, with willows on wooded ground. Badlands add bands of light and shade to the tile. Waterfalls use the river palette and follow the drop in the riverbed.

The terrain renderer tints rock by region and elevation. Snow coverage follows the surface height and varies locally. Check replacements on a high peak and near a river source.

The map paints roads, water courses, coastal strips and shadows along generated shapes. Recolor them in `details.png`, a 112 × 48 palette with seven columns of 16 × 16 squares. The renderer samples the center of each swatch.

| Row | Colors from left to right |
| --- | --- |
| Top | Outer water, middle water, shallows, foam, beach edge, sand, unused |
| Middle | River bank, shallow river, channel, road edge, road surface, road center, unused |
| Bottom | Trail edge, trail dot, tree shadow, deep shadow, town edge, town ground, town shadow |

Art swaps change appearance only. The elevation, settlement sites, routes, faction colors and movement rules come from the project. Copy only the files you changed when updating a project.
