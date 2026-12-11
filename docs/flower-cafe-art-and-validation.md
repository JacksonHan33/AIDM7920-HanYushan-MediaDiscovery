# Flower shop / café artwork and checks

Date:2026-12-11. User approved both scenes in `codex-clipboard-80e56fca-318b-474f-a7d8-d06241618761.png`. Built-in image generation was used for all new raster artwork. No external art credit or manual-painting claim is made.

## Final production assets

| File under `product/ios/MoodCheck/` | Purpose | Verified property |
|---|---|---|
| FlowerShopBackdrop.png | Empty shop architecture | Portrait1122×1402, no loose inventory baked in |
| FlowerShopAtlas.png |18 separate floral/tool sprites |1536×1024 RGBA; alpha0–254,44.4% fully transparent before cropping |
| CafeBackdrop.png | Empty café architecture | Portrait1122×1402, no dishes/food/jars baked in |
| CafeAtlas.png |18 separate pastry/service sprites |1536×1024 RGBA; alpha0–254,59.5% fully transparent; sampled central cloche alpha0 |
| FlowerPotsAligned.png | Same-baseline replacement for the three terracotta pots |1774×887 RGBA; alpha0–255; crop and actual feet inspected |

Source crops, directions, scale, bottom anchors and draw depths are in `DecorScene.swift`. Crops follow actual source silhouettes, including the flower book's easel and the tool orientations. Two café display stands/covers and two shelf cups reuse matching source art with distinct IDs/state; counter flowers share the flower-shop cream-vase sprite.

## Generation prompt set

1. **Flower empty background:** edit only the left approved scene into full-bleed4:5 watercolor, no phone/UI/tray/arrows. Keep green-cream awning, sunlit left window, ivy/pink climbing roses, wood wall, two wall shelves, flower-display bench and foreground wooden worktop/green drawers. Remove all loose bouquets, pots, tools, can, books, paper, vases and ribbon rack. All support surfaces must be empty and readable. Actual generated shelf/bench/worktop geometry was measured for placement rather than assuming the requested normalized positions were obeyed.
2. **Flower atlas:**1536×1024, six columns/three rows, zero-alpha outside objects, no grid/text/white outline. Row1 sunflower, hydrangea, roses, lilies, lavender, tulips each upright in a silver bucket with a closed flat base. Row2 baby's breath in cream vase, ivy in terracotta pot, botanical book standing on shelf easel, galvanized can spout-left/handle-right, gold scissors lying flat handles-left/blades-right, gardening gloves lying flat. Row3 wooden ribbon rack, terracotta pot group, kraft-paper fan inside silver bucket, empty silver bucket, clear tall glass vase, cream ribbed vase. Preserve reference watercolor, detailed flowers and elevated camera.
3. **Café empty background:** edit only right approved scene into4:5 watercolor without phone/UI/tray/arrows; left sunlit window, ivy, three empty wooden shelves, fixed brass pendant, blank dark wall board, broad empty worktop in shallow top-down perspective. Remove every pastry, dish, cup, bag, jar, bottle, plant, stand, cover, menu and basket; no inventory baked in.
4. **Café atlas:**1536×1024, six columns/three rows,18 isolated objects, no backdrop/grid/text/white sticker borders. Row1 croissant, pain au chocolat, muffin, berry tart, strawberry cake slice, cookie; horizontal food bases/tabletop perspective. Row2 sage coffee cup handle-right without saucer, separate flat saucer, plate stack, empty hollow transparent cloche with knob but no base/cake, empty ivory pedestal stand, napkin basket. Row3 coffee bag pair, syrup pump bottle trio, coffee bean jar pair, marshmallow/cookie jar pair, menu easel with decorative coffee motif, potted ivy. All jars/bottles stand on flat bases.
5. **Café background extraction:** preserve all18 exact object positions/sizes and layout, remove all cloudy beige backdrop to alpha0, including corners/gaps; no shadow halos. Make cloche center alpha0–20 so a separate cake appears inside; retain glass rim/knob/highlights, do not fill hollow glass white. First café atlas was rejected for lacking true zero-alpha background; only the extracted result is used by the app.

## Verification and limitations

- Foundation executable `tests/desk/scene_checks.swift`: three unique scene IDs/files; seaside filename compatibility; full and empty save round-trips; duplicate/invalid coordinates/IDs rejected;18/23 new items; all item/viewport/tray bounds; flower bench alignment; cake/cover/stand centers, sizes and render order; cup over saucer.
- Existing seaside tests retained, including compartment containment and prior snap migration. Existing app model tests and Python catalog tests retained.
- `tests/desk/render_sticker_scene.swift` consumes the same production scene data/source crops/depths to generate `docs/previews/flower-shop-{empty,complete}.png` and `cafe-{empty,complete}.png`. These are offscreen composition checks, NOT screenshots of a running iOS app.
- Actual-device dragging, safe areas, gallery navigation and persistence after switching/relaunching still require verification after installation. This task does not create a Git commit, GitHub release or efficacy evidence.

## Shelf-contact correction

Student's marked screenshots showed gaps from transparent PNG padding and the difference between a plant's hanging leaves and its pot base. `Item.footFraction` identifies the actual source support point; `imageBottom` compensates transparent/lower material, and both native placement and offscreen composition use that same geometry. Shelf-plane coordinates were measured from the empty backgrounds. The new `tests/desk/shelf_checks.swift` reads source alpha in support regions and checks18 feet against the physical shelf bands, including all three pots separately. It failed against the old watering-can placement, then passed after corrections. Exact former snap positions migrate while free placement coordinates are preserved.

Built-in image generation was used for the replacement pots with this prompt:

> Use case: precise-object-edit. Create a replacement for ONLY the group of three terracotta flowerpots in the bottom row second cell of reference. Isolate exactly three EMPTY terracotta pots, large left, medium right, small middle/front, in the same warm fine watercolor and material. CRUCIAL geometric repair: all THREE pot bottoms must touch the SAME EXACT HORIZONTAL BASELINE. Arrange them SIDE BY SIDE with 20 pixels of transparent space between pots rather than one behind another. All lower flat foot edges at identical y; no floating rear pot, no perspective depth offset. Upright empty terracotta pots, same slightly elevated camera as reference, no saucers, no plants. A short wide group, width about 2 times height. Output transparent1536x1024 RGBA with object group centered, all three feet at y=790, pots wholly within x150..1380 y220..790. Real alpha zero everywhere outside pot silhouettes; no colored backdrop or painted surface, no ground, no broad shadows, no grid, no lettering, no white sticker border. Preserve the existing watercolor style. This is a sprite asset, not a scene.

The generator returned1774×887 instead of the requested dimensions; actual alpha bounds were inspected and the production crop uses the actual output coordinates. Original atlas remains unchanged for other objects.
