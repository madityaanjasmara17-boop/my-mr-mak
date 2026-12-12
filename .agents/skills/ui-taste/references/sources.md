# Sources and further reading

The skill adapts principles from public design guidance and agent skills. The
wording here is written for this workspace; the sources keep their own licences.
They are credited because the reasoning is theirs, not because their files were
copied.

## Primary sources

| Source | What it contributed | Link |
| --- | --- | --- |
| **Anthropic frontend-design skill** | Grounding a design in the subject, the two-pass plan-and-review process, distinctive typography, the "AI design cluster" tells (cream + serif + terracotta, dark + acid green, broadsheet, SaaS card kit, template chrome), restraint and self-critique, writing as design content | [anthropics/skills - frontend-design](https://github.com/anthropics/skills/tree/main/skills/frontend-design) |
| **Vercel Web Interface Guidelines** | The interaction and accessibility floor: keyboard, focus, targets, forms, state, drag, motion, layout, content resilience, performance, dark mode, hydration | [vercel-labs/web-interface-guidelines](https://github.com/vercel-labs/web-interface-guidelines) |
| **Hallmark** (Nutlope / Together AI, MIT) | The Floor / Reflex / Finish tiering, the hard floor items (tokens, focus, reduced motion, real facts, hero above the fold, no invented proof), "one idea per screen", material-first design, the fresh-context review | [Nutlope/hallmark](https://github.com/Nutlope/hallmark) |
| **Impeccable** (Paul Bakaus) | The 62-rule slop catalogue: eyebrow labels, side-tab cards, hairline plus wide shadow, radial halos, pulsing dots, blinking cursors, marquees, bounce easing, hero-metric layout, identical card grids, copy tells, design-system checks | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) and [the slop catalogue](https://impeccable.style/slop) |
| **WCAG 2.2** | Contrast, keyboard, focus, labels, status cues, target size, motion, semantic structure | [W3C WCAG 2.2](https://www.w3.org/TR/WCAG22/) |
| **WAI-ARIA Authoring Practices** | Keyboard patterns for dialogs, menus, tabs, comboboxes, disclosures and focus management | [W3C WAI-ARIA APG](https://www.w3.org/WAI/ARIA/apg/) |

## Research behind the "first impression" claim

- Lindgaard, Fernandes, Dudek and Brown, "Attention web designers: You have 50
  milliseconds to make a good first impression!" *Behaviour & Information
  Technology*, 2006. The 50 ms figure is about visual appeal judgments, not
  about reading content.
- The "low visual complexity + prototypicality" finding comes from the same
  line of research on website aesthetics: people prefer pages that are easy to
  parse and that look like a good example of their category. The practical
  conclusion is familiar structure with a distinctive surface, not an unusual
  layout for its own sake.

## Further reading

- [Refactoring UI](https://www.refactoringui.com/) (Adam Wathan and Steve
  Schoger): hierarchy, spacing, colour and depth explained for developers.
- [Practical Typography](https://practicaltypography.com/) (Matthew Butterick):
  measure, scale, tracking and the details that make type feel professional.
- [Laws of UX](https://lawsofux.com/): Hick's law, Fitts's law, Miller's law,
  Jakob's law and the aesthetic-usability effect, with short explanations.
- [The Elements of Typographic Style](https://en.wikipedia.org/wiki/The_Elements_of_Typographic_Style)
  (Robert Bringhurst): the reference for type scales, rhythm and page
  composition.
- [Google Antigravity skills documentation](https://antigravity.google/docs/skills):
  where Antigravity discovers skills (`.agents/skills` in the workspace,
  `~/.gemini/config/skills` globally) and how it activates them.
- [Agent Skills standard](https://agentskills.io/home): the folder and
  `SKILL.md` format shared by Antigravity, Claude Code, Codex and others.

## How to use these sources

Do not copy a source's visual style. Use it to understand *why* a choice works,
then make a choice for this brief. The catalogue is a list of failure modes, not
a style guide; the design directions are starting points, not templates. When a
source and the user's own taste disagree, the user's taste wins.
