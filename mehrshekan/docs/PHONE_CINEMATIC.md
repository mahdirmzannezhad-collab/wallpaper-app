# Phone-Based Cinematic Dialogue

Chapter dialogue is presented through a native Godot UI, not a flattened screenshot or imported phone image.

## Interface
- A full in-world phone frame with status bar, contact identity, secure-channel status, scrollable chat history, message stamps, and an animated entrance/exit.
- Message bubbles are built from Godot Controls and styled by speaker.
- Persian text appears with a typewriter reveal. Touching the screen or the Continue button reveals the remaining text, then advances.
- Aatrin's internal thoughts use a distinct private-note style and portrait expression.
- The active speaker is displayed as a live character rig beside the phone; the listening character remains visible at reduced scale.
- Choice blocks are interactive buttons. Selecting one adds Aatrin's message to the chat and inserts the matching authored response into the running sequence.

## Content format
Dialogue arrays are authored in scripts/dialogue/*.gd. A line can use speaker, kind, expression, text, typing_speed, and optional choices. Each choice contains text and a response dictionary that follows the ordinary dialogue-line format.

## Implementation rule
Do not replace the phone UI, message bubbles, or character portraits with screenshots. The phone layout, message flow, choice controls, character expression, and animation remain native, interactive Godot nodes.

Portrait pairing follows the authored left_character/right_character values so the speaker and listener stay consistent across dialogue and memory-echo scenes.

## World presentation update
The playable level also uses a slower-moving panorama layer and a phase-aware atmospheric pass with drifting mist ribbons and memory motes. These effects are drawn in-engine and shift their accent palette between the bright and shadow worlds.

The main-menu scene is now part of the launch flow: gameplay actors stay idle behind the menu, then the menu starts the first phone cinematic and enables movement after the scene concludes.
