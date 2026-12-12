# Worked example - same product, two pages

`before-slop.html` is what a one-shot AI page tends to look like: Inter,
indigo-to-purple gradient, gradient headline, "Welcome to", emoji icons,
buzzword copy, three equal glass cards, centred everything, no focus styles.
The audit reports 7 FAIL, 18 WARN and 1 INFO on it.

`after-klip-landing.html` is the same product (Klip Studio) made with this
skill:

```
Mode:       Persuade, with an operate-quality product view
Direction:  Precise tool - a dense, keyboard-first desktop editor page
Feeling:    precise, fast, nocturnal
References: Linear, Raycast - borrowing the asymmetric hero with a real product view
Material:   real product UI, real copy; no invented logos or testimonials
Type:       Instrument Sans (display and text) / JetBrains Mono (timecodes, data, kbd)
Colour:     tinted near-black #0d0e12, surfaces #15171d / #1c1f27, text #e7e8ec,
            muted #8f94a3, ONE accent signal orange #ff6a2b
Shape:      radius 6 / 8 / 12, hairline borders, no shadows
Signature:  the editor itself - a real timeline with timecodes, a playhead and
            the assistant's actual command - instead of an illustration
Banned:     purple, centred hero, three equal cards, emoji, buzzwords, eyebrow label
```

The final page reports 0 FAIL, 0 WARN and 0 INFO. The audio waveform uses a
repeating gradient deliberately, so its line carries
`slop-ignore: repeating-stripes` with the reason; an intentional choice is
allowed, a silent one is not.

What the render-and-critique rounds changed (none of these show up in an audit):

1. Round 1: the headline broke into five lines and pushed the button below the
   fold on a 700 px tall window -> smaller display clamp, wider text column,
   less top padding.
2. Phone: the logo and the nav button wrapped onto two lines, a code chip broke
   in the middle -> `nowrap`, a short "Unduh" label on phones.
3. The spec grid's `.specs div` selector also styled the nested number divs
   (double borders) and the "1x - bayar: tidak pernah" stat confused readers
   -> child selector, "Rp0 - biaya langganan".
4. The first draft still had an uppercase eyebrow above the headline. Removing
   it made the headline land harder and removed a template tell.

Copy is in Indonesian because the audience is; the numbers are illustrative.
