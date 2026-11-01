# Upstream

The 28 `blender-*` skills that carry an MIT `LICENSE` file come from
https://github.com/EL4CTEO/blender-skills (v1.2.0, commit
`fb92cfb4cc5a238c22113a6a230b09f535bd0656`, 2026-10-30), copyright EL4CTEO.

Mr. Mak changes, to keep when updating from upstream:

- `blender-core/SKILL.md`: the Execute section runs live through the official
  Blender Lab MCP (`result = ...`), maps `look` to the official MCP tools and
  allows headless runs only when the user asks.
- `blender-workflow-recipes/SKILL.md`: live execution and the Mixamo-first
  asset pipeline note.
- `blender-pipeline-automation/SKILL.md`: headless only on request.

To update, copy the upstream `skills/` folders over these, reapply the changes
above, then run `npm run skills:sync`.
