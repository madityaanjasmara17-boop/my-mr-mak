---
name: voice-dictation-setup
description: Help configure optional dictation into terminals and other apps, with the Whisper speech model run in Google Colab and only a small recorder and hotkey client on this computer, plus language, hotkey and latency checks.
card-type: any
---

# Voice dictation setup

Read [the setup note](../../../knowledge/voice-dictation.md) and the chosen
tool's current upstream instructions. Dictation is independent of Mr. Mak's
conversational voice assistant. Keep the two workflows distinct.

The speech model runs in Google Colab, not on this computer
([colab-ai-setup](../colab-ai-setup/SKILL.md), section "Running AI inside other
skills"): an existing open-source server such as faster-whisper behind a Gradio
API (`launch(share=True)`), with the model size and language chosen for the
user's speech. This computer runs only a small client that records on the
hotkey, sends the audio to that link and pastes the text. No local Whisper,
whisper.cpp or CUDA build, and the local install routes in the setup note, unless
the user asks for local. Tell the user the link changes each Colab session and
dictation stops when the runtime ends; the client should show that clearly
instead of failing silently.

Check the operating system, microphone and language. Measure the round trip
(record, send, text back) and pick a smaller model or a shorter chunk when it is
too slow to use.

Choose a hotkey with the user before rebinding an existing shortcut. Test a short
sentence in a plain text field, then in a terminal without submitting it. Check
mixed technical vocabulary, silence and quick repeated recordings. Confirm that
the next recording starts reliably after a failure.

Leave optional cloud formatting disabled unless requested. If enabled, explain
which text goes to the selected provider and use the user's own credentials.
Store only reusable setup notes in this project, not voice history or account
settings. Do not restart Mr. Mak to configure a separate dictation application.
