---
description: Hand a task to another agent in a new Mr. Mak chat (/switch <agent> "<title>" <task>)
---

Use this when you must hand work to another agent, when all your tasks are done (switch back to Claude with your report), when you are blocked, or when the user types /switch.

1. Read the command: `/switch <agent> "<title>" <task summary>`. Agent is usually `claude`.
2. Write the full text into a Markdown file in `inbox/handoffs/` of the Mr. Mak repository: the task or your report (what you made with file paths, the prompts used, what failed, what to check), and any BLOCKED: line for the user.
3. Run in the terminal: `node "<Mr. Mak repo>/scripts/switch.mjs" <agent> "<title>" --from <your Mr. Mak chat id from your brief> --file "<that file>"`.
4. When it prints "Switched", stop: the other chat has the work. Do not tell the user the project is done — only Claude does that.
