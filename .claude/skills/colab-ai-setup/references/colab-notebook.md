# The Colab notebook

## Cell layout

1. **Text cell** — title, what the AI does, source repository and model links,
   license of the code and of the weights, credits, and "how to use: Runtime →
   Run all, then change the input in cell X".
2. **History cell** from [result-history.md](result-history.md), with
   `NAMA_AI` set to the `tools/colab/<name>` folder. It keeps
   `/content/riwayat/` in the runtime and sends nothing anywhere; the user picks
   which results to download.

   **GPU check**

   ```python
   !nvidia-smi
   import torch; print(torch.__version__, torch.cuda.is_available())
   ```

3. **Install** — only what Colab does not already have, with fixed versions or
   a fixed commit, and quietly:

   ```python
   !pip install -q "package==1.2.3"
   # or
   !git clone https://github.com/<owner>/<repo> && cd <repo> && git checkout <commit>
   !pip install -q -r <repo>/requirements.txt
   ```

   Keep Colab's own `torch` unless the project needs another version; replacing
   it causes most install errors. Restart the runtime only when pip says so.
4. **Weights** — through the project's own loader (`from_pretrained`,
   `hf_hub_download`) or its download script, into `/content/`.
   A gated model reads the token from Colab Secrets:

   ```python
   from google.colab import userdata
   import os; os.environ["HF_TOKEN"] = userdata.get("HF_TOKEN")
   ```

5. **Load** — once, kept in a variable, in fp16 on the GPU when the project
   supports it.
6. **Run** — one function that takes the user's input and returns the output,
   called on a real sample. Inputs come from `/content/input/`, an upload
   (`from google.colab import files; files.upload()`) or a public URL.
7. **Show and save** — display the result in the notebook (`IPython.display`
   for images and audio), write it to `/content/output/` and record it at once
   with `catat_hasil([path, …])`, which copies it into the history.
8. **UI (optional)** — when the user wants to use it again by hand, a small
   Gradio app around the run function, with a **Riwayat** tab where the user
   picks results and downloads them as a ZIP
   ([result-history](result-history.md)). Its handlers show the history number
   of each result (`gr.Info`). `launch(share=True)` makes a public link
   that lasts about 72 hours: tell the user it is public.

## Getting results back

Only the results the user picked, or the outputs a calling skill needs for its
next step: `unduh_riwayat([nomor, …])` or `files.download(path)` through the
adfree-live tools. Downloads land in the user's Downloads folder; move them from
there to where they belong.

## Saving the notebook

The colab-mcp scratch notebook is not saved by itself. Copy its code into
`tools/colab/<name>/` (File → Save a copy in Drive only when the user asks) with
[colab-save-local](../../colab-save-local/SKILL.md), which writes a notebook like
this from the `get_cells` result (code only, no outputs or downloads):

```json
{
  "nbformat": 4,
  "nbformat_minor": 5,
  "metadata": {
    "accelerator": "GPU",
    "colab": { "gpuType": "T4", "provenance": [] },
    "kernelspec": { "name": "python3", "display_name": "Python 3" },
    "language_info": { "name": "python" }
  },
  "cells": [
    { "cell_type": "markdown", "metadata": {}, "source": ["# Title\n", "Source: …"] },
    { "cell_type": "code", "metadata": {}, "execution_count": null, "outputs": [], "source": ["!nvidia-smi"] }
  ]
}
```

A local `.ipynb` opens again in Colab through File → Upload notebook.
