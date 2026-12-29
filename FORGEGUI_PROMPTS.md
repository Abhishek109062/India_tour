# ForgeGUI asset prompts

This is a reusable art reference. The [handoff](HANDOFF.md) tracks shipped assets and the active build. Office sketches are optional ideas for a future story.

Use assets/references/gameplay-concept.png as the style reference. Generate one asset or tightly related set at a time. Requested sizes and transparency are output goals; inspect exports before treating them as game-ready. If animation generation is inconsistent, approve a single idle character first and use it as the reference for every subsequent pose.

## Shared style instructions

Append this to every prompt:

Original 2D side-view pixel art for an Indian comedy puzzle platformer. Match the attached reference: crisp dark outlines, simple readable shapes, restrained shading, warm peach and teal palette with yellow accents. Flat side elevation, consistent pixel size, no perspective or isometric view. No blur, gradients, antialiasing, watermark, mockup, labels or decorative border. Transparent background for sprites and props; backgrounds are the exception. Each asset must be fully visible, with no cropping or overlap. Do not include the reference image's HUD, character or scenery unless explicitly requested. Produce original artwork, not copied commercial game assets.

## First playable street level

### 1. Player idle — approve this first

Create one original young adult Indian male platformer character wearing a bright blue T-shirt, dark navy trousers and dark shoes, with short black hair and a small expressive face. Full body, standing idle, facing right in a strict side view. Friendly, determined personality. Compact silhouette readable at phone size. One transparent 64 × 64 pixel frame, character approximately 48 pixels tall, feet on a consistent baseline with room above for jumping poses. No props or ground. Follow the shared style instructions.

### 2. Player animation frames — use the approved idle image

Use the attached approved character as the exact design reference. Keep face, hair, clothing, proportions, palette and pixel scale identical. Create ONLY the requested animation: [ANIMATION]. Every frame uses a transparent 64 × 64 canvas with consistent character scale and alignment. Keep grounded poses on the same foot baseline. Frames arranged left to right in one evenly spaced row, no gaps, labels or extra frames. No scenery, motion trails or camera movement. Follow the shared style instructions.

Generate separately: idle breathing (4 frames); run cycle facing right (6 frames); jump takeoff/rising (1 frame); falling (1 frame); landing squash (1 frame); harmless comic defeat reaction (4 frames, no gore). Left-facing poses can initially be mirrored in Godot. Separate PNG frames are also suitable if available. AI-generated frame grids may need manual alignment and cleanup.

### 3. Street ground tiles

Create a seamless modular side-view Indian street platform tile set: one top surface middle tile, one left edge, one right edge, one dark underground fill tile. Each tile 64 × 64 pixels. Top tiles have a level walkable surface and a black-and-yellow curb along the upper edge; below is dark charcoal ground. All top edges align exactly. Middle and fill tiles must repeat seamlessly. Supply isolated tiles on transparent backgrounds, with no perspective, cracks opening into pits, props or characters. Follow the shared style instructions.

### 4. Pothole edge and face sprites

Create separate decorative sprites for an opening pothole in a side-view platformer: broken asphalt left lip, matching right lip, and a small mischievous smiling face that can appear inside the dark opening. Each piece isolated on a transparent 64 × 64 canvas. Asphalt lips remain attached visually to the ground edge, with crisp black outlines and grey broken slabs. No floating rock platform and no complete ground slab spanning the opening. Follow the shared style instructions.

The actual hole, collision gap and opening animation will be built in Godot; this image must not determine collision geometry.

### 5. Exit doorway

Create an original side-view platformer exit doorway, front-facing within the flat side-view scene: dark teal frame and warm pale-yellow glowing interior rendered with solid pixel colours. Approximately 96 × 128 pixels, transparent background, flat baseline. Add a blank yellow sign above the frame for an EXIT label that will be added in the game. No text, stairs, scenery, player or effects outside the frame. Follow the shared style instructions.

### 6. Chai stall

Create one Indian roadside chai stall as a side-view decorative prop, approximately 256 × 192 pixels, transparent background. Small wooden counter, red-and-cream striped awning, kettle, a few cups, and a blank yellow signboard. Warm brown colours, restrained details, strong silhouette. No people, lettering, pavement, sky or background. The stall must remain readable behind the player without overpowering the gameplay. Follow the shared style instructions.

### 7. Street props — generate separately

Create one isolated side-view [PROP] on a transparent background for an Indian street pixel-art platformer. Use a flat base and restrained details. No text, people, scenery or additional objects. Follow the shared style instructions.

PROP options: dark metal streetlight with a yellow lamp (64 × 192); simple wooden stool (48 × 48); blank yellow street sign on a pole (64 × 128); leafy roadside tree with a visible trunk (192 × 256). Overhead wires can be drawn directly in Godot.

### 8. Street background

Create a background-only landscape for an Indian street pixel-art platformer, 1280 × 720 composition. Warm peach sunset sky, a few simple cream clouds, distant muted terracotta buildings and subtle skyline details. Keep the bottom third subdued and the central gameplay area uncluttered. Flat side view, crisp pixel-art edges, low contrast relative to foreground sprites. No ground platform, foreground props, people, vehicles, doors, signs, text or HUD. Follow the shared style instructions, but use an opaque background.

### 9. Auto-rickshaw — after the basic platformer works

Create one original black-and-yellow Indian auto-rickshaw facing right, strict side elevation, transparent background, approximately 128 × 96 pixels. Compact readable silhouette, two visible side wheels, solid pixel shading and dark outlines. No logos, text, driver portrait, road, shadow extending beyond the vehicle or scenery. Wheels and body should read clearly at a small size. Follow the shared style instructions.

### 10. Chai vendor — optional polish

Create one original adult Indian chai vendor NPC standing behind an imaginary counter, friendly moustached face, cream shirt and simple brown apron. Full body visible, transparent 64 × 64 frame, matching the approved player's scale and art style. No actual counter, cups, text or scenery. Follow the shared style instructions.

## Railway reference

### 11. Railway environment assets

Create ONLY [ASSET] for a side-view Indian railway-station pixel-art platformer. Teal and blue structure colours with yellow warning accents, crisp dark outlines, transparent background and no text or characters. Match the street assets' pixel scale. Follow the shared style instructions.

Generate separately: repeating station platform top tile (64 × 64); dark moving-platform body with a yellow-and-black hazard stripe along its top (256 × 64); orange bench (128 × 64); blank hanging yellow announcement board (192 × 96); teal roof support column (64 × 256); blank blue platform-number sign (64 × 64).

### 12. Railway background

Create a background-only Indian railway station in flat side-view pixel art, 1280 × 720 composition. Muted teal station roof and distant blue passenger train, simple windows and restrained city silhouettes. Clear quiet foreground gameplay area. No walkable foreground platforms, people, signs with text, exit doors or HUD. Low contrast so foreground hazards remain obvious. Follow the shared style instructions, but use an opaque background.

## Office concept

### 13. Office props and tiles

Create ONLY [ASSET] for a side-view Indian office comedy platformer. Teal, cream and muted brown palette with crisp dark outlines and flat side-view geometry. Transparent background, no text, characters or surrounding room. Match existing assets' pixel scale. Follow the shared style instructions.

Generate separately: seamless cream office floor tile with dark side thickness (64 × 64); wooden desk with monitor and paper stacks (192 × 128); office chair (64 × 96); potted leafy plant (64 × 96); ceiling light (128 × 32); plain wall clock face without hands or numbers (96 × 96). Add clock hands, numbers and the 6 PM label in Godot.

Disappearing floors reuse ordinary floor tiles; movement, visibility and warning outlines are implemented in Godot.

### 14. Manager NPC

Create an original adult Indian office manager character, white shirt, red tie, dark trousers, black hair and moustache, exaggerated annoyed expression, hands on hips. Full body, transparent 64 × 64 pixel frame, same scale and outline style as the approved player. Slight three-quarter face is acceptable but body must fit the side-view game. No logos, text, desk or scenery. Follow the shared style instructions.

## Assets we can create directly in Godot

Save generation credits on left/right/jump/pause buttons, hearts, level labels, EXIT lettering, speech bubbles, warning marks, jump trails, basic shadows and simple particles. These are simple shapes or text and benefit from consistent sizing and sharp rendering. All readable text should remain editable in the game.

## Export checklist

- PNG with real alpha transparency for sprites; no baked checkerboard.
- Same character design, palette and pixel density across assets.
- No cut-off limbs, unwanted text, overlapping frames or inconsistent baselines.
- Keep the approved source image and original export; resizing and slicing happen in the project.
- Reference dimensions are targets, not guaranteed generator output. Never stretch sprites to force them into those dimensions.
- Test one idle sprite, one ground tile and the exit together in Godot before spending credits on all animation sets.

Store approved exports under assets/characters/, assets/environments/street/, assets/environments/railway/ and assets/environments/office/. Keep concept references under assets/references/.
