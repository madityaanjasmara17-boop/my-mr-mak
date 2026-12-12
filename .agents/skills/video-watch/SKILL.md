---
name: video-watch
description: Inspect a local or publicly accessible video through sampled scene frames, timestamps and a visual report, especially for motion and 3D reference analysis.
card-type: any
---

# Video Watch

For a YouTube link use `node scripts/yt-learn/watch.mjs <url>` from
[youtube-learn](../youtube-learn/SKILL.md) instead: it watches in the user's
AdFree Browser with the full transcript and needs no Python, FFmpeg or yt-dlp.
This helper is for local files and other video sites.

Read [the workflow](../../../knowledge/video-watch.md). Use the project helper
at `scripts/video-watch/extract.py` with a local file or supported video URL and
a new dated Workspace folder. Install its optional dependencies in a local
virtual environment, not the system Python environment.

Inspect the extracted frames. Cite timestamps for observations and open the
original clip when a sparse sample cannot establish timing or continuity.
For gait and fast action, use denser samples around the relevant range. Do not
claim to have watched every frame from a contact sheet.

Keep visual observations separate from audio or transcript claims. URL downloads
in this helper prefer video-only streams; do not assume they contain audio.
For transcription, run a Whisper model on the original audio in Google Colab
([colab-ai-setup](../colab-ai-setup/SKILL.md)), never a local install. Frame
extraction is not AI and stays on this computer. Create an English summary with evidence and links
in the existing task card. Use `workspace-authoring` for its presentation.
