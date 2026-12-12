---
name: klip-studio
description: Edit, assemble, subtitle, color-grade, apply effects or transitions, match a reference video style, and export videos in Mr. Mak's local Klip Studio editor (projects/klip-studio/) through its klip-studio MCP (klip_state, klip_edit, klip_frame, klip_export, klip_ai, klip_view, klip_jobs, klip_project, klip_help). Use for "edit video", "potong video", "klip studio", "tambah subtitle video", "tiru gaya edit video", "hapus latar video", "export video lokal", or local timeline video editing.
card-type: any
---

# Klip Studio (local video editor via MCP)

Edit multi-track video, audio, and subtitles in Mr. Mak's local CapCut-style editor (`projects/klip-studio/`, UI at `http://127.0.0.1:5177`) using the `klip-studio` MCP server (`projects/klip-studio/mcp/server.mjs`). Calling any `klip_*` MCP tool automatically starts the local Klip Studio server if it is not running yet (or the user can launch `projects/klip-studio/Start Klip Studio.cmd`).

If `klip-studio` MCP tools are not available in this session, reply `BLOCKED: klip-studio MCP is not connected` and stop.

## Tool reference

| Tool | Purpose |
| --- | --- |
| `klip_project` | List, create, or open projects: `action: "list" \| "new" \| "open"` |
| `klip_state` | Token-efficient project summary (tracks, clips, non-default fields, `rev`, `locks`, active `jobs`). Pass `detail: "all"` or `[id, ...]` only when needed |
| `klip_help` | Built-in live schema reference: `topic: "ops" \| "fields" \| "ai"` |
| `klip_edit` | Execute atomic timeline ops (`ops: [...]`) with optimistic concurrency (`baseRev`) and undo/redo support for MCP edits |
| `klip_frame` | Render export-accurate frames via FFmpeg at `t` or `times` (up to 8 per call, default `w: 480`) |
| `klip_ai` | Run Klip Studio's built-in local AI / FFmpeg analyzers (`subtitles`, `translate`, `remove_bg`, `silence`, `scenes`, `beats`, `analyze_ref`, `apply_ref`, `compare_ref`) |
| `klip_view` | Inspect local images such as reference contact sheets returned by `klip_ai` |
| `klip_jobs` | List background jobs, `wait` (seconds) for completion, or `cancel: true` |
| `klip_export` | Render final output (`res`: `original\|2160\|1440\|1080\|720\|480\|360`, `format`: `mp4\|hevc\|webm\|mov\|gif\|mp3\|wav\|m4a`, `quality`: `low\|medium\|high\|max`, optional `out`, `from`, `to`) |

## Standard editing loop

1. **Inspect first:** call `klip_project({ action: "list" })` (then `open` or `new`), followed by `klip_state()`. Read the current `rev` and check `locks` (built-in AI jobs lock the track they write to).
2. **Check exact ops & fields:** call `klip_help({ topic: "ops" })` or `klip_help({ topic: "fields" })` whenever needed so every field name, filter, transition, or easing matches the live schema.
3. **Edit atomically:** pass `ops` to `klip_edit({ ops, baseRev })`. Inside a single `ops` array you can reference earlier results with `"$0"`, `"$1"`, etc. Always pass `baseRev` from `klip_state` so concurrent user edits in the Klip Studio UI are never overwritten silently.
4. **Verify visually with `klip_frame`:** before exporting, render key timestamps (`klip_frame({ times: [...], w: 480 })`) across cuts, transitions, and text overlays, and actually look at the returned images to confirm framing, legibility, and sync.
5. **Export and verify file:** run `klip_export`, wait for completion, verify the exported file exists on disk with non-zero size, and report the output path, resolution, format, and duration.

## Built-in AI & reference matching (`klip_ai`)

Klip Studio includes lightweight local FFmpeg/ONNX pipelines for its own timeline features (`subtitles` via tiny/base/small Whisper, `translate`, `remove_bg`, `silence`, `scenes`, `beats`, `analyze_ref`, `apply_ref`, `compare_ref`). For any **separate** AI model you set up or run outside Klip Studio, follow [colab-ai-setup](../colab-ai-setup/SKILL.md) in Google Colab rather than installing models locally.

Reference-style matching workflow (`klip_help({ topic: "ai" })`):
1. `klip_ai({ task: "analyze_ref", args: { path: "<ref.mp4>", transcribe: true } })` → inspect the returned `sheet` with `klip_view` and review shot durations, cuts, BPM/beats, and color stats.
2. `klip_ai({ task: "apply_ref", args: { ref: "<ref.mp4>", ... } })` (or assemble manually via `klip_edit`).
3. Inspect frames via `klip_frame`, add visible text/stickers/effects the analyzer noted cannot be read automatically from pixels, then run `compare_ref` and refine until style/cut alignment matches.
