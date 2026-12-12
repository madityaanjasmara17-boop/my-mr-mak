---
name: colab-save-local
description: 'Mandatory whenever a Google Colab notebook is written or changed through the colab-mcp tools (add_code_cell, update_cell, run_code_cell and so on), even when the user does not ask. After every change, after a failure or disconnect (GPU time used up, runtime gone, tab closed) and before stopping, the notebook''s code is saved as a .ipynb in the AI Colab folder tools/colab/<name>/<name>.ipynb with save-colab.mjs. A hook enforces it. Never overwrites: a new AI always gets a new file, even with the same name as an older one; an existing file is changed only when the user asks for it to be edited and gives its location. Only the code is copied - never model weights, downloads, outputs or generated files. Also use for "salin dari colab", "simpan notebook colab", "masukkan ke folder ai colab".'
card-type: any
---

# Always keep the Colab notebook saved in the AI Colab folder

Code written in Colab lives only in the browser tab: the colab-mcp notebook is not
saved by itself, and a closed tab or a new runtime loses it. So the notebook is
saved here **all the time**, not only at the end: after every change, after
every failure or disconnect, and before you stop, whether the work finished or
was cut off.

```
tools/colab/<name>/<name>.ipynb          the latest code and text cells, every output removed
tools/colab/<name>-2/<name>-2.ipynb      a new AI whose name was already taken (nothing is overwritten)
tools/colab/<name>/<name>.pulihan.ipynb  emergency copy rebuilt from the journal (only when Colab could not be read)
tools/colab/<name>/history/              the copy from before each session, and superseded emergency copies
tools/colab/.journal/                    the hook's record of every colab-mcp call (local, not committed)
```

**Only the code.** Do not copy what the notebook downloaded or made: model
weights, checkpoints, pip packages, cloned repositories, datasets, `/content/`
files, generated images, audio or video, cell outputs. They are fetched again
when the notebook runs. Never use Colab's File → Download for this, and never
pull files from the Colab runtime into the folder.

## Never overwrite

A new request is a new notebook. When the user asks for an AI (for example a new
"AI gambar" tomorrow) and does **not** give a file to edit, save it as a new file,
even if `tools/colab/` already has an AI with the same or a similar name. The
script does this by itself: when `tools/colab/<name>/` exists, it saves to
`<name>-2`, `<name>-3`, … and prints `NEW:` with the folder it used. An
identical notebook is not saved twice.

An existing notebook is changed **only** when the user tells you to edit a file
and says where it is (a path, or a file they point to in `tools/colab/`). Then
save with `--edit <that path>` instead of `--name`. The previous version goes to
`history/` beside it, and the rest of the session keeps saving to that file.
Guessing which old file the user means is not an edit request: ask, or make a new
file.

Within one session, the notebook this session created (or was told to edit) is
updated on every save; that is the same work, not an overwrite.

## The hook does the bookkeeping

[`colab-hook.mjs`](scripts/colab-hook.mjs) is registered in `.claude/settings.json`
(PostToolUse, PostToolUseFailure, Stop, SessionEnd). It:

- writes every colab-mcp call (the code sent, the result or error) to
  `tools/colab/.journal/<session>.jsonl`;
- after a cell change (add, update, delete, move, run), marks the notebook
  unsaved and tells you to call `get_cells`;
- **saves every successful `get_cells` result straight to
  `tools/colab/<name>/<name>.ipynb`** once the notebook has a name;
- when a call fails (runtime disconnected, GPU limit, error), tells you to save
  at once and how to recover if Colab cannot be read;
- at Stop and SessionEnd with unsaved changes, first writes an emergency copy
  `<name>.pulihan.ipynb` from the journal (this needs no Colab), then blocks the
  stop once so you save the real notebook.

Follow what its `[colab-save-local]` messages say. Codex and other agents have no
hook: they follow the same steps by hand.

## What you do

1. **First save, as soon as the first cell exists.** Call `get_cells`. The hook
   copies the result to `tools/colab/.journal/<session>-cells.json` and gives the
   command. Choose a short lowercase slug that says what the AI does (`ai-suara`,
   `hapus-latar`, `whisper-id`). Then run:

   ```bash
   node .agents/skills/colab-save-local/scripts/save-colab.mjs --name <slug> --cells tools/colab/.journal/<session>-cells.json --session <session> --title "<Judul AI>" --gpu T4
   ```

   `--gpu none` for a CPU notebook, or the runtime it runs on (`L4`, `A100`).
   If the name is taken, the script picks `<slug>-2` and so on; tell the user the
   folder it printed. When the user asked you to edit a file and gave its path,
   use `--edit <path>` in place of `--name <slug>`. From then on every
   `get_cells` in this session is saved automatically to that same file.
2. **After every change** (a cell added, updated, deleted, moved or run): call
   `get_cells`. Do it before starting a long cell too, so a timeout during the run
   loses nothing.
3. **When something breaks** (the runtime disconnects, the GPU quota or time runs
   out, a cell call fails, the user stops you): call `get_cells` right away. The
   cells stay in the notebook even when the runtime is gone, so this usually still
   works. If it does not (tab closed, AdFree Browser closed or its AI control off), rebuild
   the copy from the journal:

   ```bash
   node .agents/skills/colab-save-local/scripts/save-colab.mjs --name <slug> --journal tools/colab/.journal/<session>.jsonl
   ```

   It writes `<slug>.pulihan.ipynb`: the last saved snapshot plus the code sent
   after it, each recovered cell marked with a comment. Check its order and
   duplicates, and tell the user it is a recovered copy. The next real save moves
   it to `history/`.
4. **Before you stop**, finished or not: the last `get_cells` must come after the
   last change. The Stop hook checks this.

The script removes every output and empty cell, keeps the copy from before the
session in `history/` (once per session, so saving after every step does not fill
it), and **refuses** to write when a cell holds something that looks like a token
or API key. Then move the value into Colab **Secrets**
(`userdata.get('HF_TOKEN')`), update the cell in Colab, and save again. Never strip
the key out only in the local copy.

A notebook the user gives as a file (a downloaded `.ipynb`) is saved the same way
with `--cells <file.ipynb>`: as a new notebook, or with `--edit` only when they say
which existing file it replaces.

## Result history

This folder keeps only the code. Generated results stay in the Colab runtime's
history ([colab-ai-setup/references/result-history.md](../colab-ai-setup/references/result-history.md)),
where the user picks which ones to download; nothing is sent to Google Drive by
itself. Weights and downloads stay out of both.

## Report

Tell the user the file (`tools/colab/<slug>/<slug>.ipynb`) as a link and the number
of cells, and say when it went to a new folder because the name was taken. Say so when an earlier version went to `history/`, or when only an
emergency copy from the journal exists. This is part of the final report from
[colab-ai-setup](../colab-ai-setup/SKILL.md), not a separate message.

## Blockers

Never rebuild a notebook from memory. When neither `get_cells` nor the journal
works, reply with one line starting with `BLOCKED:` that says the code is not
saved and why, and stop.
