---
name: mak-buddy-cute-motion
description: 'Direct the motion of a Mak Buddy desktop character so it is as cute, funny and pretty as possible, written as beat-by-beat Google Vids prompts: idle loops that never get boring, fidgets, dances, walks, talking, mood reactions and lift/land reactions, with timing, appeal and loop rules. Use with mak-buddy-gif whenever a Mak Buddy animation is planned or a Vids prompt is written ("animasi lucu", "imut", "cantik", "gerakan idle", "joget", "ekspresi ngambek/marah/malu").'
---

# Cute motion for Mak Buddy

The motion is generated in Google Vids ([mak-buddy-gif](../mak-buddy-gif/SKILL.md));
this skill decides **what she does and how**, so every clip reads as a living,
lovable person and not a puppet. Write it into the prompt's `Motion:` line as
timed beats.

## What makes it cute

- **Small, soft, bouncy.** Small steps, little hops, knees that give a bit on
  every landing. Nothing stiff, nothing heavy, nothing fast and sharp unless she
  is startled or angry.
- **Head first.** Head tilts (10–15°), a glance to the side, a chin lift when
  proud. The head leads, the body follows a beat later.
- **Follow-through.** Twin tails, ribbons, skirt hem and sleeve ribbons keep
  swinging after she stops and settle over half a second. Always ask for it.
- **Anticipation.** A small dip before a hop, a lean back before a lean in.
- **Eyes and face.** Blinks every 2–4 s, happy closed-eye smiles (^^), puffed
  cheeks when sulking, a tiny fang smile for a vampire. Ask for the expression
  by name in each beat.
- **Hands are acting.** Hands near the face (cheek, chin, covering a giggle),
  holding the hem, fingers fiddling with a twin tail. Never limp T-pose arms.
- **Asymmetry.** One knee bent, weight on one leg, one hand up: never a mirror
  pose.
- **Timing.** Hold the cute pose 0.4–0.8 s so it reads; move in between.
  One-shot clips 3–6 s, idle loops 4–6 s.
- **Stay pretty.** Ask to keep her face on model and her proportions the same;
  no squash of the face, no body horror, no extra fingers, nothing suggestive.

## Loop and return rules

- Every one-shot clip **starts and ends in the neutral pose** (standing, arms
  relaxed, hands loosely together in front, feet together, facing the viewer,
  calm small smile). Write it into the first and the last beat.
- Idle loops: the last second moves back into the first frame. If Vids drifts,
  cut with `--start/--end` or use `--boomerang` in make-gif.
- She stays in place: no walking out of frame, no turning her back for long
  (except a twirl), whole body in frame.

## Beat sheets (adapt to the persona)

Write each as `0–1 s: …, 1–2.5 s: …` in the prompt.

**idle (base loop, 5 s, two versions so it never looks frozen)**
- A: breathing gently, slight sway side to side, one blink, a little head tilt
  to the left and back, twin tails swaying softly.
- B: shifts weight from one leg to the other, glances to the side and back with
  a small smile, fingers fidget with the skirt hem, one blink.

**fidget (once, 3–5 s; make 3–4 different ones)**
- stretch: laces fingers, stretches arms up on tiptoe with eyes closed, a tiny
  yawn, drops back with a happy sigh.
- hair twirl: winds one twin tail around a finger, looks off thinking, lets it
  bounce free.
- peek: leans to one side as if peeking at the user's screen, eyes wide with
  curiosity, leans back with a satisfied nod.
- giggle: covers mouth with one hand, shoulders shake with a giggle, eyes
  closed happily.
- yawn (vampire in daylight): big yawn behind the hand, rubs one eye, shakes
  her head awake.
- bat-wink (vampire): makes a little bat shape with her hands, then winks with
  a tiny fang smile.

**dance (once, 4–6 s)**: a cute idol-style dance in place: side step with a
bounce, hands in small fists swinging, a spin with the skirt and twin tails
flaring, ends with a peace sign by her eye and a wink, then back to neutral.

**walk (loop)**: "In the first half second she turns to her right and then, for
the rest of the clip, she walks in place in a cute bouncy walk cycle, seen
exactly from the side (right profile), facing right the whole time. She never
turns around, never faces the camera again and never faces left." A walk prompt
without the "never turns" lines came back turning left and right inside the
clip, which looked like spinning when she walked left (2026-11-12). Cut the
turn with `--start 1.0` and close the cycle with `--loop-find 0.7`; the app
mirrors it for walking left.

**talk (loop, 3 s)**: talking cheerfully to the viewer, mouth moving clearly,
small hand gestures at chest height, slight head bobs, blinks. Frame 1 mouth
closed.

**think (loop, 4 s)**: finger on her chin, eyes up to one side, slight sway,
a small "hmm" mouth.

**greet (once, 3 s)**: brightens up, waves with one hand above shoulder height
and a small hop, big smile.

**pat (once, 3 s)**: closes her eyes, shoulders rise, blushes and leans her
head up into an invisible hand, melts with a happy smile.

**emotes (once, 3 s each, one per mood)**
- senang: two little hops with fists up, sparkling eyes.
- manja: sways shyly, hands together at her chest, puppy eyes.
- ngambek: crosses arms, puffs her cheeks, turns her face away with a "hmph",
  peeks back once.
- marah: stomps one foot, fists down at her sides, angry pout, a little steam
  of annoyance in her face (no effects drawn).
- sedih: shoulders drop, looks down, fiddles with her fingers, a small sniff.
- malu: covers her blushing cheeks with both hands, wiggles side to side.
- kaget: jumps a little, eyes wide, hands up near her face, twin tails flying,
  then settles.
- ngantuk: sways, head nods down and snaps up, rubs her eye.

**drag (loop, 5 s clip)**: "Right at the start she is lifted off the ground and
from then on she dangles in mid-air for the whole clip, high up in the frame
with a lot of empty green space below her boots, held from above by the back of
her collar like a kitten. She kicks her legs back and forth and waves her arms
cutely, pouting. Her boots never touch the ground again and she never stands."
Softer wording came back standing on the ground after half a second. Use
`--start 1.0 --boomerang --char-height <standing px>`.

**fall (loop, 4 s clip)**: "she jumps up and then she is falling through the
air for the rest of the clip; the camera follows her so she stays in the
centre. Skirt and twin tails blow upward, arms reach up, knees bent, eyes wide,
mouth open in a cute 'waa'. She never lands." `--start 1.2 --boomerang`.

**land (once, 1.5 s)**: lands from a small drop, knees bend, arms out for
balance, wobble, then straightens with a relieved smile.

**sleep (loop, 5 s)**: sitting curled up asleep in place, head resting on her
knees, slow breathing.
