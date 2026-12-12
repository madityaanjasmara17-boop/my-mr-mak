---
name: google-drive
description: Upload, download, list, search and organize files in the user's Google Drive using Mr. Mak's gdrive MCP tools (gdrive_status, gdrive_upload, gdrive_mkdir, gdrive_list, gdrive_search, gdrive_download) or node scripts/gdrive.mjs. Use only when the user explicitly asks to put files on, read from, or organize Google Drive (or fetch Colab Drive secrets); never auto-upload Colab outputs. Triggers: "upload ke drive", "google drive", "gdrive", "simpan ke drive", "ambil dari drive", "cari di drive".
card-type: any
---

# Google Drive (`gdrive` MCP and CLI)

Access the user's Google Drive through Drive API v3 (`scripts/gdrive.mjs`) using their own Desktop OAuth client (`%USERPROFILE%\.mrmak\gdrive\client.json` and `token.json`).

## Rules

- **Only when requested:** never upload Colab outputs or local results to Google Drive automatically. Colab outputs stay in the runtime history ([colab-ai-setup](../colab-ai-setup/SKILL.md)) until the user asks to save or upload specific files.
- **No secrets in git:** `client.json`, `token.json`, and `colab-secrets` values stay outside the repository, never committed or pasted into project files.
- **No deletion:** this integration intentionally exposes no delete or trash tool.
- **Native Google Docs/Sheets/Slides:** `gdrive_download` fetches binary/file media (`alt=media`) and refuses `application/vnd.google-apps.*` native Google Docs/Sheets/Slides (ask the user to export them from Drive if needed).

## Tools and CLI equivalents

| Action | MCP tool | CLI command (`scripts/gdrive.mjs`) |
| --- | --- | --- |
| Check account & quota | `gdrive_status` | `node scripts/gdrive.mjs status` |
| Upload local file(s) | `gdrive_upload` (`paths`, `folder`, optional `name`) | `node scripts/gdrive.mjs upload <file>... --folder "<path>" [--name x]` |
| Create nested folder(s) | `gdrive_mkdir` (`path`) | `node scripts/gdrive.mjs mkdir "<path>"` |
| List folder contents | `gdrive_list` (`folder`, `limit`) | `node scripts/gdrive.mjs list ["<folder>"] [--limit 50]` |
| Search by file name | `gdrive_search` (`text`, `limit`) | `node scripts/gdrive.mjs search "<text>"` |
| Download file to disk | `gdrive_download` (`file`, `out`) | `node scripts/gdrive.mjs download "<id or folder/name>" <out>` |
| OAuth sign-in | *(CLI only)* | `node scripts/gdrive.mjs login` |
| Print Colab Drive secrets | *(CLI only)* | `node scripts/gdrive.mjs colab-secrets` |

Notes:
- `gdrive_upload` uses resumable upload directly from disk, creates missing parent folders automatically, and preserves original file MIME types (e.g., `.png`, `.mp4`, `.glb`, `.fbx`, `.ipynb`, `.blend`) without converting to Google Docs.
- `node scripts/gdrive.mjs login` opens the Google OAuth consent screen in AdFree Browser. While the user's OAuth app is in Testing mode, refresh tokens expire after ~7 days.

## Blockers

If `gdrive_status` or any Drive call fails because `client.json` is missing or the token is missing/expired, reply with one `BLOCKED:` line telling the user to run `node scripts/gdrive.mjs login` (or place their Desktop OAuth `client.json` in `%USERPROFILE%\.mrmak\gdrive\`) and stop.
