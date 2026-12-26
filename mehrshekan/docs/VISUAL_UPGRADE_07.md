# Mehrshekan 0.8 — Visual Upgrade

## Art direction
Chapter One now uses a unified Persian-fantasy pixel-art direction: deep navy stone, turquoise architectural accents, warm gold dusk light, and violet/cyan memory effects.

## Imported game assets
- `assets/backgrounds/azarkuh_ruins_07.jpg`: 16:9 painted gameplay/menu/cinematic environment.
- `assets/characters/aatrin_sprite_atlas.jpg`: 4×3 action atlas for Aatrin.
- `assets/characters/rasta_portrait.jpg`: isolated Rasta character portrait.
- `assets/characters/tarme_sprite_atlas.jpg`: 4×2 magenta-keyed companion atlas for Tarme, including a shadow-form panel.
- `assets/characters/story_npc_atlas_magenta.jpg`: two-panel atlas for Mahdokht and Vardan.
- `assets/enemies/memory_wraith_atlas.jpg`: 4×2 memory-wraith action atlas.

## Runtime integration
- `character_art.gd` renders the characters through AnimatedSprite2D and AtlasTexture regions; the former polygon-drawn character bodies are no longer used for the hero, Tarme, or the two story NPCs.
- The character atlas backgrounds are removed by per-atlas canvas shaders at runtime. The source images remain self-contained JPEG assets, so the game remains offline-capable.
- The wraith uses an AnimatedSprite2D atlas; collision, patrol, hit, phase and dissolve logic are preserved.
- The Azarkuh environment is a single overscanned screen-space panorama. Its background scrolls at 5.5% of player travel to preserve foreground readability without repeating the image or exposing a tile seam.
- The menu and phone-cinematic backdrop share the same environment art and palette.
 
## Atlas notes
- Aatrin: 4 columns × 3 rows. Regions are mapped to idle, run, jump, fall, land, cast, hurt, attack and thought.
- Tarme: 4 columns × 2 rows. Gold form uses the first seven panels; the eighth is the shadow form.
- NPCs: two 512×1024 panels, Mahdokht on the left and Vardan on the right.
- Wraith: 4 columns × 2 rows. The final row contains hit/phase/dissolve poses.

## Validation
The CI pipeline must pass Godot import, script parsing, headless startup, story smoke tests, sprite-atlas checks and Android export before this upgrade is marked build-ready. No physical-device test is implied by CI success alone.


## 0.8 quality, animation and display
- Android and handheld orientation are explicitly landscape.
- Base viewport remains 1280×720, while stretch aspect is set to expand for wide landscape phones. This prevents a portrait-mode viewport from appearing as a small inset rectangle.
- Touch controls and top-right HUD buttons are anchored to viewport edges.
- Main menu card, information panel, footer and cinematic phone UI use responsive anchors.
- Main-menu emblem and Android launcher icon use the new Mehrshekan seal artwork.
- Aatrin, Tarme, Mahdokht and Vardan now use high-resolution painterly sprites.
- Aatrin has four-frame idle/run loops. Tarme has a four-frame wing-beat loop. Motion changes use a short 110 ms crossfade.
- New painterly art uses linear texture filtering; the game remains offline-capable.
- Smoke tests verify landscape orientation, expanded viewport scaling, new icon/background files and hero/companion frame counts.
