# Choosing the open-source project

Compare every serious candidate in one table before choosing:

| Candidate | Link | License | Does the task? | Colab fit | Last update | Glue needed |
| --- | --- | --- | --- | --- | --- | --- |

## License

Read the license on the repository and on the model card: code and weights can
have different licenses, and the weights decide what the output may be used for.

| License | Use |
| --- | --- |
| MIT, Apache-2.0, BSD, ISC, Unlicense, CC0 | Free to use, also commercially. Keep the credit |
| OpenRAIL, OpenRAIL-M, CreativeML OpenRAIL | Usable, with the listed use restrictions. Mention them |
| Llama, Gemma, Qwen and similar model licenses | Usable within their terms (user limits, acceptable use). Mention them |
| GPL, AGPL | Fine to run in a notebook. Code built on it and shipped must share its source: mention it |
| CC-BY-NC, research-only, non-commercial "other" | Test only. Say so clearly; not for a game or product unless the user decides |
| No license (`NONE`) | Not usable: all rights reserved. Skip it |

## Fit to a Colab GPU

Free Colab usually gives a T4 (about 15 GB VRAM), about 12 GB RAM and a session
that ends after a few idle hours. Check the model card or the README for the VRAM
it needs. Rough guide for loading weights: parameters × 2 bytes in fp16, × 1 in
8-bit, × 0.5 in 4-bit, plus room for activations. A model too big for the user's
runtime is not chosen unless a smaller variant or a quantized version exists.

## Maintenance and quality

Prefer: a recent push or model update, many stars or downloads, open issues that
get answers, an official example or notebook, and results shown on the project
page that match what the user wants. An archived repository or one that pins very
old libraries costs more glue and breaks more often.

## Where to look

- The finder script (GitHub, Hugging Face models, Hugging Face Spaces).
- The project's own README for an "Open in Colab" badge or a `notebooks/` folder.
- Hugging Face task pages (`https://huggingface.co/tasks/<task>`) and model
  cards for the usage code.
- A web search for the current best open model of the task when the field
  changes fast.
