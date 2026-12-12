# The quality floor

This is the part of the skill that is never optional. A page that fails any
item here is not "almost done"; it is broken. Each rule exists because it
either blocks someone from using the page or makes it feel untrustworthy.

Check the floor twice: while building, and again on the rendered page before
delivery. The audit script catches some of it statically; the rest needs a
browser, a keyboard and a phone-width window.

## 1. System and tokens

- Every colour, font family, font size, radius and spacing step comes from a
  declared token set (`:root`, a theme block or the project's existing tokens).
  A literal colour or `font-family` outside the token block is a bug.
- Inside an existing product, reuse its tokens and components. Do not create a
  second theme because the new page wants to look "better".
- One radius family and one depth language. Nested radii are concentric:
  child radius <= parent radius.
- Dark mode is a designed theme, not an automatic inversion.

## 2. Accessibility

- Text contrast is at least 4.5:1; large text and UI parts at least 3:1.
  Prefer APCA tooling where it exists, but WCAG 2.2 AA is the baseline.
- Every interactive element is reachable by keyboard, in a sensible order.
- `:focus-visible` is visible, high-contrast and never hidden behind a sticky
  header, footer, toast or cookie bar.
- Never `outline: none` without a visible replacement. Group focus with
  `:focus-within` where a control contains other controls.
- Use native semantics first: `button`, `a`, `label`, `input`, `select`,
  `table`. Add ARIA only when native semantics cannot express the pattern.
- Icon-only buttons have an accessible name. Decorative images and icons are
  hidden from assistive technology.
- Images have meaningful `alt` text; decorative images use `alt=""`.
- One `h1` per page and a logical heading order. Do not skip levels for style.
- `<html lang>` is set. The page `<title>` matches the current view.
- A "Skip to content" link exists on long pages. `scroll-margin-top` keeps
  anchored headings visible below sticky headers.
- Status is never communicated by colour alone. Add an icon, a word or a
  pattern.
- Forms use real labels, not placeholder-as-label. Every field has a name,
  the correct `type` and `inputmode`, and `autocomplete` where it applies.
- Mobile inputs are at least 16 px to prevent iOS zoom. Never disable browser
  zoom (`user-scalable=no`, `maximum-scale=1`).
- Touch targets are at least 24 x 24 px, and 44 x 44 px on mobile. If the
  visual is smaller, expand its hit area.
- Motion respects `prefers-reduced-motion`. Autoplaying motion longer than
  5 seconds has pause, stop or hide controls.

## 3. Keyboard and pointer

- Enter submits the focused input; in a textarea, Cmd/Ctrl+Enter submits.
- Dialogs trap focus, close on Escape, and return focus to the trigger.
- Menus and popovers are operable with arrow keys, Home/End and Escape.
- No keyboard trap outside a modal. No focus lost when a control disappears.
- Drag, swipe and pinch gestures have a tap, click or keyboard alternative
  unless the gesture is essential.
- If it looks clickable, it is clickable. Never use `<div onClick>` for
  navigation; use a link or a button.
- Links use `<a>` so Cmd/Ctrl/middle-click and "open in new tab" work.
- Hover-only information is also available on focus and touch.
- During a drag, disable text selection and set dragged elements `inert`.

## 4. Forms and feedback

- Inputs are hydration-safe: no lost focus or value after a re-render.
- Pasting is never blocked in inputs or textareas.
- A loading button keeps its original label and adds a spinner; it does not
  become an empty grey rectangle.
- Submit stays enabled until the request starts, then disables with a spinner.
- Validation happens after input, not by blocking typing. Accept free text
  and validate the result.
- Errors appear inline next to the field, say what to do, and focus moves to
  the first error on submit.
- Destructive actions require confirmation or offer an Undo window.
- Toasts and inline validation use a polite `aria-live` region.
- Unsaved changes warn before navigation.
- Password managers and 2FA work; codes can be pasted.
- Placeholders end with `…` and show an example pattern; they never replace a
  visible label.
- Checkboxes and radios have one hit target shared with their label, no dead
  zones.

## 5. States

Every control and every data view needs the states that apply:

- hover, active/pressed, focus-visible, disabled;
- loading (skeleton in the real layout, or an inline spinner);
- empty (what will appear here, and the action to start);
- error (what happened, what to do, retry);
- success (quiet confirmation, not a celebration);
- offline or slow network;
- long names, long numbers, long unbroken strings;
- 0, 1, 2 and many items;
- first run, and returning with existing data.

A missing empty state, error state or focus style is a floor failure, not a
nice-to-have.

## 6. Layout and content resilience

- Text containers handle long content: `truncate`, `line-clamp-*`,
  `overflow-wrap: anywhere` where needed.
- Flex and grid children that must shrink get `min-width: 0`; image tracks use
  `minmax(0, 1fr)`.
- No horizontal scroll at 320 px. No content clipped by a container.
- Modals and drawers use `overscroll-behavior: contain`.
- Safe areas are respected: `env(safe-area-inset-*)`.
- The layout is checked at 375, 768, 1280 and 1440 px, and at 200% zoom.
- The phone layout is designed, not merely stacked. Touch targets and thumb
  reach are considered.
- Content is visible with scripting off. Entrance animations never gate the
  content.
- No dead ends: every screen offers a next step, a back path or recovery.
- Numbers that are compared use `font-variant-numeric: tabular-nums`.
- Dates, times and numbers use `Intl.DateTimeFormat` / `Intl.NumberFormat`
  where the audience is locale-specific.

## 7. Truth and trust

- No invented metrics, testimonials, logos, customer counts, awards or
  case-study numbers. If the material is missing, leave a slot and say what
  belongs there.
- No fake urgency, fake scarcity, fake discounts or countdowns that reset.
- No pre-checked consent, hidden costs, confirm-shaming or difficult
  cancellation. These are dark patterns, not conversion optimisations.
- Every claim is specific enough to be checked. "2x faster" needs a baseline
  and a source.
- Destructive actions are reversible or confirmed.
- Errors do not blame the user, and they never expose internal jargon.

## 8. Performance and loading

- Images have explicit dimensions or `aspect-ratio` to prevent layout shift.
- Above-the-fold images preload; below-the-fold images lazy-load.
- Fonts use `font-display: swap` and only the weights actually used.
- `preconnect` the font/CDN origins that matter.
- Large lists (more than about 50 items) are virtualised.
- Animations use `transform` and `opacity`; no layout thrash.
- Test with CPU and network throttling, and in Safari on iOS where possible.
- A mutation (create, update, delete) responds in under 500 ms or shows
  progress immediately.

## 9. The pre-ship pass

Do all of these on the rendered page, not in the code:

1. Tab through the whole page. Is focus always visible and in a sensible order?
2. Use only the keyboard for the primary task. Can it be completed?
3. Zoom to 200%. Does anything overlap, clip or scroll sideways?
4. Set the window to 320 px. Is the phone layout designed?
5. Turn on reduced motion. Does the page remain usable and calm?
6. Throttle to slow 3G. Does the layout hold, and is progress visible?
7. Empty every list and break one image. Do the states still look designed?
8. Fill every field with a 40-character name and a 12-digit number. Does the
   layout survive?
9. Check contrast on the actual rendered colours, including dark mode.
10. Read the copy aloud. Does it sound like a person who knows the product?

If any answer is no, it is not ready to deliver.
