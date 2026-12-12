# UI signature ideas

An idea bank for the signature element, buttons and delight moments. It is a
starting point for the lenses, not a menu to copy: pick or mutate one idea that
fits the pembeda and the ui-taste brief, then use it everywhere. Craft numbers
(type, spacing, contrast, states) stay in
[ui-taste references/craft.md](../../ui-taste/references/craft.md).

## Generic tells to avoid in buttons

- Fully rounded pill + gradient + right-arrow icon + "Get Started".
- Every button the same size and colour; primary and secondary look alike.
- Hover = slightly darker colour only; press = nothing.
- Ghost buttons with grey text that look disabled.
- Icon-only buttons without a label or tooltip.
- `transition: all 0.3s ease` on everything.

## Button personalities

Each one: the feeling, how it behaves, and the CSS idea behind it. Always add
`:focus-visible`, `:disabled` and a reduced-motion fallback.

### Rubber key (chunky, toy-like, arcade)

Sits on a solid "base" and sinks into it when pressed.

```css
.btn-key { background: var(--accent); color: var(--on-accent);
  border-radius: 12px; padding: 14px 22px; font-weight: 800;
  box-shadow: 0 5px 0 var(--accent-deep); transform: translateY(0);
  transition: transform 80ms ease-out, box-shadow 80ms ease-out; }
.btn-key:hover { transform: translateY(-1px); box-shadow: 0 6px 0 var(--accent-deep); }
.btn-key:active { transform: translateY(5px); box-shadow: 0 0 0 var(--accent-deep); }
```

### Stamp (cap batik, rubber stamp, official)

Slightly rotated outline that "inks" when pressed.

```css
.btn-stamp { border: 2.5px solid currentColor; color: var(--ink);
  background: transparent; border-radius: 6px; padding: 10px 18px;
  text-transform: uppercase; letter-spacing: .08em; rotate: -1.5deg;
  transition: background 120ms ease-out, color 120ms ease-out, scale 90ms ease-out; }
.btn-stamp:active { background: var(--ink); color: var(--paper); scale: .97; }
```

### Ticket stub (events, rewards, tickets, kupon)

Notched sides made with radial gradients; tears a little on click (move the
right part).

```css
.btn-ticket { --n: 10px; padding: 12px 26px; color: var(--on-accent);
  background:
    radial-gradient(circle at left center, transparent var(--n), var(--accent) calc(var(--n) + .5px)) left / 51% 100% no-repeat,
    radial-gradient(circle at right center, transparent var(--n), var(--accent) calc(var(--n) + .5px)) right / 51% 100% no-repeat;
  border: 0; }
```

### Light switch / toggle (settings, on-off actions)

A real two-state object: the knob travels and the label changes.

### Bottle cap / tutup gentong (rewards, open, claim)

A round button whose lid rotates a few degrees and lifts on hover, pops on click
with a short spring (`cubic-bezier(.34,1.56,.64,1)`), revealing the reward.

### Handwritten bon (warung, orders, receipts)

Lined-paper card, monospace numbers, the action underlined by a hand-drawn SVG
stroke that draws itself (`stroke-dasharray` + `stroke-dashoffset`) on hover.

### Cassette / remote key (retro, media, nostalgia)

Rectangular keys in a row that share one border; the pressed one stays down
(`aria-pressed="true"` keeps the sunken style).

### Ink in water (calm, premium, editorial)

No fill until hover; the fill spreads from the pointer position
(`clip-path: circle()` grown from a CSS variable set on `pointermove`).

### Horror UI

Buttons that do not want to be pressed: the label flickers once on hover
(opacity steps, never strobing), the border is a scratched SVG, the press makes
a low thud and the screen vignette tightens for 150 ms. Keep it readable and
reduced-motion safe.

## Delight moments (one per screen)

- **Save:** a stamp lands on the card ("TERSIMPAN") and fades to a corner mark.
- **Counter:** numbers roll like an odometer (`font-variant-numeric:
  tabular-nums`, each digit a vertical strip moved with `translateY`).
- **Empty state:** an illustrated object from the project's world (an empty
  gentong, a kite stuck in a tree) and the one action that fills it.
- **Loading:** a skeleton in the real layout plus one on-brand detail (the kite
  string drawing itself, steam rising from a pan).
- **Success:** a short burst using the project's own shapes (petals, sparks,
  kerupuk crumbs), never generic confetti.
- **Error:** says what happened and what to do, in the project's voice, with
  the fix button right there.
- **Hover on a card:** the image shifts 4 px with a slow parallax, not a scale
  zoom.

## Signature ideas by feeling

| Feeling | Signature ideas |
| --- | --- |
| warm, handmade, kampung | batik-stamp borders, hand-drawn underlines, paper grain, bon-style lists |
| chunky, loud, toy-like | rubber keys, thick outlines, sticker badges, oversized numerals |
| precise, fast, nocturnal | hairline grid, mono numbers, one neon accent on near-black, keyboard hints |
| quiet, expensive, editorial | huge type contrast, generous margins, ink-spread hover, no shadows |
| eerie, tense, horror | scratched SVG frames, slow vignette, flicker on hover, whisper-weight type |
| playful, kawaii, mascot | blob shapes, squash-and-stretch press, mascot reacting to the cursor |
| retro, nostalgic | cassette keys, TV test-card colour bars, pixel shadows, CRT scanline overlay at low opacity |

## Game HUD and menus

- The HUD is part of the world: a horror HUD can live on an old phone screen
  the character holds; a warung game's money lives on a handwritten bon.
- Buttons are sized for thumbs on mobile (at least 44 px) and labelled with the
  real key on keyboard.
- The Store button follows the pembeda (a gentong, a kentongan, a kite) and
  never opens by itself (roblox-gdd-ship).
