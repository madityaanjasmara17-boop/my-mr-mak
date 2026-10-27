# Mr. Mak Workspace

Read [AGENTS.md](AGENTS.md) for the repository rules and
[getting started](docs/getting-started.md) for setup. Its mandatory workflow
([processes/mandatory-workflow.md](processes/mandatory-workflow.md)) applies to
every task: five project documents, fixed generation tools in the user's Chrome,
`BLOCKED:` and stop on a blocker, and no early stop.

Complete project skills are available in `.claude/skills/`, including their
scripts and references. `.agents/skills/` is the maintained source shared with
Codex. Edit that source and run `npm run skills:sync` for a change intended for
both agents. Keep project instructions, workflows and knowledge here rather
than in global memory.
