# Design for the job

A landing page and a dashboard are not the same design problem with different
colours. The mode decides what belongs on the first screen, how dense the page
is, how much motion is appropriate and what "working" means. Pick one dominant
mode before the brief; a product can mix two, but one must own the first screen.

## Persuade

**Products:** landing pages, campaign pages, sales pages, product launches,
event sites, app store pages.

**The visitor's job:** understand the offer and decide whether to act.

**First screen:** what it is, who it is for, the outcome, and one primary
action. Proof nearby: a real screenshot, a number with context, a named quote
or a demo. Not a wall of adjectives.

**Structure:** open with the most characteristic thing in the subject's world
(the product doing its job, the place, the object, a live demo). Then proof,
then how it works, then objections, then the close. The page ends on the action,
not on a generic email band.

**Rules:**
- One primary action repeated at natural decision points; one primary button
  style.
- Real product imagery or the product itself, not abstract shapes.
- Specific numbers with a baseline, unit and source.
- Headline under about 10 words; subline is the proof or the how.
- Motion: at most one orchestrated reveal. No scroll fade-up on every section.
- Density: airy, but every section earns its height. No empty hero.
- Avoid the default run: hero metric, three icon cards, testimonial, pricing,
  CTA band. Use it only when the content genuinely has that shape.

**Signature:** the product or the place shown at its best, not a decorative
illustration.

## Operate

**Products:** dashboards, editors, admin panels, settings, desktop apps,
internal tools, game HUDs mocked in HTML.

**The user's job:** complete a task quickly, with confidence and without
losing work.

**First screen:** the work itself. The data, the canvas, the list, the editor,
the controls. No marketing hero, no oversized welcome message, no decorative
image that pushes the task below the fold.

**Structure:** navigation -> context (title, filters, state) -> the work area
-> detail or inspector. The primary action sits where the task happens, not in
a floating hero.

**Rules:**
- Density is a feature. Rows 28-32 px, UI text 13-14 px, alignment perfect.
- Keyboard-first: shortcuts, visible focus, command palette where it fits.
- Every table and list has empty, loading, error and long-content states.
- Destructive actions are reversible or confirmed.
- Filters, tabs, pagination and expanded panels are reflected in the URL.
- Back/Forward restores scroll and state.
- Motion only for feedback and state change; no ambient animation.
- One accent for the primary action and key data; semantic colours separate.
- No card-in-card dashboards. Use space, rules and section headers.

**Signature:** one real control that feels unusually good, such as a timeline,
a command palette, a diff view or a live preview. Not a decorative gradient.

## Read

**Products:** documentation, reports, articles, changelogs, guides, policies,
long-form portfolios.

**The reader's job:** understand the content and find the part they need.

**First screen:** title, one-sentence summary, author/date/reading time where
relevant, and the structure (table of contents, sections, next step). The text
starts high; it is not pushed down by a giant decorative header.

**Structure:** a readable measure (55-75 characters), clear heading hierarchy,
short paragraphs, lists and tables where they help. Navigation shows where the
reader is. Code, figures and callouts have a consistent treatment.

**Rules:**
- Body 17-20 px, line-height 1.5-1.7; serif body can take slightly more.
- Never justify body text; align to the start.
- No cards around every paragraph. Prose is the interface.
- Headings earn their level; no skipped levels for style.
- Links are recognisable without relying on colour alone.
- Tables of contents and anchors work; `scroll-margin-top` is set.
- Print stylesheet or a clean print view for reports and policies.
- Images have captions and alt text; figures are numbered when referenced.
- Motion is almost absent; reading is the experience.

**Signature:** a typographic treatment that makes the reading feel authored:
a drop cap, marginal notes, numbered sections, a distinctive pull quote, a
hand-made diagram. One, not five.

## Experience

**Products:** game menus, game landing pages, portfolios, interactive stories,
event microsites, brand worlds.

**The visitor's job:** feel something and find the way in.

**First screen:** atmosphere, one clear action ("Main", "Masuk", "Mulai",
"Lihat karya"), and enough context to know what this is. The world can be loud;
the navigation cannot be ambiguous.

**Structure:** a strong opening image or motion moment, then the content in
the world's own vocabulary (chapters, levels, rooms, cases). The menu is part
of the world, not a generic navbar pasted on top.

**Rules:**
- One bold signature executed everywhere: shape language, type, colour,
  texture, sound or motion.
- Readability still wins: menu labels and body text pass contrast.
- Every animation has a reduced-motion path; nothing essential is motion-only.
- Audio never autoplays without a visible mute control.
- The way in is visible in the first screen; a hidden "start" is not mystery,
  it is a dead end.
- Build the menu in the engine's real resolution and test it at phone width.
- Avoid the generic game look: purple neon, hexagons, lens flares, "Press
  Start" in a techno font, unless the world genuinely calls for it.

**Signature:** the world itself. A menu that could only belong to this game,
not a template with a new logo.

## Mixed modes

Most real products mix modes:

- A SaaS landing page is **persuade**, but its embedded product shots follow
  **operate** rules.
- A docs site is **read**, but its search and navigation follow **operate**.
- A game's store page is **persuade**, its menu is **experience**, its settings
  screen is **operate**.

Name the dominant mode and the secondary mode in the brief. Apply the stricter
floor to both.
