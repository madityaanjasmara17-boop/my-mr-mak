---
description: Hand a task to another agent in a new Mr. Mak chat (/switch <agent> "<title>" <task>)
argument-hint: <agent> "<title>" <task summary>
---

Hand this task over with Mr. Mak's /switch: `$ARGUMENTS`

1. The first word is the agent (claude, antigravity/gemini, antigravity-cli, codex, vscode, opencode, kimi, command-code), the quoted text is the title, the rest is the task summary.
2. Write the complete brief for the other agent to `inbox/handoffs/<date>-<short-title>-brief.md`: the task summary as given, plus everything that agent needs and cannot see from here — card folder, exact copy-ready prompts, file names, the batch rule, the checks. Follow `processes/agent-roles.md` ("What a good brief contains").
3. Run `node scripts/switch.mjs <agent> "<title>" --file <that file>`, adding `--from <id>` when this chat's brief names its Mr. Mak chat id (or `--from "$MRMAK_SESSION_ID"` when that variable is set).
4. When the script prints "Switched", stop working on that task here and tell the user in one line which chat took it over.
