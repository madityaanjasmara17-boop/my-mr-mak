# Creative production loop

[The mandatory workflow](mandatory-workflow.md) fixes the providers: Google
Flow for images in the user's signed-in AdFree Browser, ElevenLabs for songs,
music and sound effects through its API only (`npm run voices`,
[elevenlabs-api](../.agents/skills/elevenlabs-api/SKILL.md)), and the MiniMax Audio
website in AdFree Browser for every character voice
([game-audio-workflow](../.agents/skills/game-audio-workflow/SKILL.md)). A film or
anime made in Google Vids keeps its own Vids sound while generating, then its
final stage cleans the joined film's voices on Cleanvoice, converts every
character with a line to its own sample with Seed-VC in the
Colab notebook and puts every line back, with the
cast tab in the Workspace card ([film-voice-cast](../.agents/skills/film-voice-cast/SKILL.md));
**Roblox Studio ONLY** for every Roblox game asset, NPC, animation, prop, and
map ([roblox-npc-only](../.agents/skills/roblox-npc-only/SKILL.md)); Blender
for non-Roblox 3D models and non-Roblox hand-keyed animation only; `scripts/roblox-upload.mjs`
for Open Cloud 2D/audio uploads to Roblox Studio. Choose
another provider only when the user asks. On a blocker, reply `BLOCKED:` with
the reason and stop.

Read the brief and inspect references. Decide which result the user needs now:
an exploration, a faithful edit, a modeling reference, a mesh, a material or a
motion study. Use `3d-production-routing` to select the relevant skill.

Choose the exact provider and model from the task and current capabilities.
Inspect the live input schema before submission. Save the job receipt locally,
recover that job after a timeout and download the result once it completes.
Avoid duplicate paid submissions and preserve the accepted source image.

Review at full size. Keep successful execution separate from visual acceptance.
Explain a rejection with concrete evidence, such as a missing limb, a changed
face, an unwanted camera move or sliding foot contact. Make the smallest useful
revision instead of restarting the entire design without a reason.

Present selected and rejected takes in the task's Workspace card with clear
labels and usable media previews. Retain enough prompt and version information
to reproduce the work, while excluding tokens and signed provider links from
public exports. End with a precise next step or the verified final artifact.

For game work, continue into the relevant production skill: VFX, UI, animation
integration, level design or game audio. Carry the accepted concept and real
gameplay event markers into the implementation. Keep proposals, implemented
behavior, agent verification and user acceptance distinct. Use
`gameplay-visual-review` for evidence from the actual engine; a browser study or
generated clip cannot establish that an effect works in the game.
