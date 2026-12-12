---
name: simple-image-prompts
description: 'Write every image prompt as a short plain caption — a subject plus a few design words, like "gadis penyihir rambut putih, jubah ungu, 3 sudut depan samping belakang" — never a long detailed paragraph. The owner proved it on 2026-11-16: short prompts make prettier, more natural pictures in Google Flow, while long prompts come out stiff and plain. Mandatory whenever an image is generated, edited or described for generation, in every skill and project: characters, NPCs, props, maps, UI, thumbnails, storyboards, modeling references, Flow (Nano Banana), fal.ai or any other image model. Use for "bikin gambar", "generate gambar", "prompt gambar", "gambar karakter", "visual", "concept art", "edit gambar", "ganti gambar", "gambar referensi", and every request that ends in a picture, even when the user never mentions prompt length.'
card-type: any
---

# Simple image prompts

A prompt for a picture is a **caption, not a specification**. Say what is in the
picture in the words a person would use pointing at it, then stop. This is the
strongest quality rule we have for images (the owner's comparison,
2026-11-16).

## Why short wins

In Google Flow the prompt box feeds an agent that rewrites the input into its own
detailed description before Nano Banana draws. The owner's 18-word line

`seorang gadis penyihir dengan memakai rok, jubah, rambut putih, remaja. no background, dengan 3 sudut depan samping belakang`

became, in Flow's own words, "a teenage witch girl with a skirt, cloak, and
white hair shown from three character turnaround angles on a plain white
background" — and it produced beautiful, natural sheets. The long paragraphs we
used to write produced stiff, plainer pictures: the model spends its freedom
obeying the words instead of drawing well, and every extra adjective pulls the
design toward the average.

So: give the idea, let Flow write the details.

## The shape

`<subject>, <1–3 design words>. <background / view / pose, only if the picture needs it>`

- 8–20 words is the sweet spot; **25 words is the ceiling** for one item.
- One subject per item.
- Indonesian or English, whichever words the owner used; do not translate a
  working caption.
- At most two short lines, never a paragraph. If it reads like a manual, cut it
  until it reads like the caption under the finished picture.

```
Image 1: gadis penyihir, rambut putih, jubah ungu, remaja. no background,
3 sudut: depan, samping, belakang.
Image 2: kucing oranye gemuk, mata kuning, duduk. latar putih.
Image 3: warung kayu kecil, atap seng, lampu kuning. malam, hujan.
```

## What earns a word

- The subject noun — `gadis penyihir`, `warung`, `mobil sport`, `zombie dog`.
- The one to three design words that change the silhouette or the read — hair
  colour, one garment, age or size, one accessory, one broken part.
- The structural line the picture cannot do without — `no background` /
  `latar putih`, `depan lurus`, `pose T`, `3 sudut: depan samping belakang`.
- The one fix clause when repairing a take.

A design word may be specific (`rambut putih`, `jubah ungu`, `tanduk kiri
patah`). What is banned is decoration.

## What never earns a word

- Style and quality: masterpiece, best quality, 8k, 4k, ultra detailed, highly
  detailed, photorealistic, hyperrealistic, cinematic, octane render, unreal
  engine, artstation, trending on artstation, award-winning, sharp focus,
  intricate details.
- Lighting and camera: cinematic lighting, rim light, volumetric light, depth of
  field, bokeh, 85mm, lens, colour grading, film grain.
- Mood adjectives: beautiful, gorgeous, stunning, epic, elegant, delicate. The
  model already draws pretty; these push it toward plastic.
- Negative lists and "no bad anatomy, no extra fingers". Say what should be
  there; the only "no" allowed is a frame instruction the picture needs, like
  `no background`.
- Sentences and prose ("the character stands in a way that suggests…").
- The full wardrobe inventory — every seam, strap, buckle and fold.
- Restating what the attached reference already shows.
- The same instruction twice in different words.

## Identity comes from the picture, not the words

Consistency used to be carried by a 40-word identity block. It is carried better
by the approved image: attach it and say only what changes.

```
gambar yang sama, samping, latar putih
gambar yang sama, pose T, depan lurus, seluruh badan
gambar yang sama, ubah jubah jadi hijau
```

Never describe again what the reference shows. This is why every view after the
front is a six-to-ten-word item.

## Views, poses and backgrounds are structural, not detail

A modeling sheet still needs a strict front, the whole body and a plain
background. Those are short phrases, not a paragraph:

```
depan lurus, seluruh badan, pose A, latar putih polos
3 sudut: depan, samping, belakang
tampak samping, latar abu-abu
```

Keep the same words in every numbered item (Flow reads each item on its own),
and keep the wording identical across items of one batch.

## Batches stay numbered, each item a caption

The batch rule — up to 24 numbered items in one Flow message, the rest in the
next, numbers running on — is about speed. It does not make prompts longer:
`Image 1:` is followed by one short caption. Never pad an item to look
thorough, and never split a batch into one prompt per message.

## Repair one thing

A take is wrong in one way: add one clause for that thing, send only that item
again, and keep every word that already worked. If a structural word is ignored
twice (`depan lurus`, `90 derajat`), change the reference or the subject wording;
do not grow the prompt.

## The user's own words win

When the owner types a prompt, send it as it is — same words, same language,
even if short or casual. Do not translate, polish or expand it. If it breaks the
ceiling, cut adjectives and lighting words only, never the design nouns.

## Other models

- **Flow / Nano Banana:** no style words at all; it has a house look. Let its
  agent do the expansion.
- **A model that needs a style** (fal.ai, a local model): one style word at
  most, chosen once and kept for the set.
- **Roblox Studio texture / decal prompts:** the surface in three to eight words, not a scene.
- **Video prompts** stay tight for the same reason
  ([blender-flow-vids-director](../blender-flow-vids-director/SKILL.md) Stage 4).
- **Storyboards:** one caption per frame.

## Check before sending

- [ ] Under 25 words, one subject.
- [ ] No style, quality, lighting or camera words.
- [ ] No sentence, no negative list.
- [ ] The design words are the ones the owner used.
- [ ] The reference is attached and named wherever identity matters.
- [ ] A view, pose or background line only if it changes the result.
- [ ] It could stand as the caption under the finished picture.

On a prompt list, run the checker:

```bash
node .agents/skills/simple-image-prompts/scripts/check-prompts.mjs <card>/prompts.md
```

It flags items over the word ceiling and style words; fix the items before the
batch is sent.

## Worked rewrites

| Too long (the old habit) | Short (send this) |
| --- | --- |
| 62-word anime identity block with body shape, outfit layers, lighting and style | `gadis penyihir, rambut putih, jubah ungu, remaja. depan lurus, seluruh badan, latar putih` |
| 48-word zombie dog with fur, ribs, collar, eyes and "stylized 3D game creature" | `zombie dog, besar, kurus, kulit hijau abu-abu, tulang rusuk kiri kelihatan. pose T, latar putih` |
| 30-word car with paint code, rim design, reflections and camera lens | `mobil sport merah, roda hitam, bodi rendah. tampak samping, latar abu-abu` |
| 25-word jungle map with biome list, river bends and lighting mood | `hutan tropis, sungai kecil, jalan tanah. tampak atas` |
| A paragraph explaining an outfit change on an approved character | `gambar yang sama, jubah jadi hijau` |

## Reading older templates

The identity blocks in [asset-pipeline](../../../processes/asset-pipeline.md)
and the long skeletons in
[character-sheet-pipeline](../character-sheet-pipeline/prompts/01a_apose_front.md)
are **what the picture must show** — a checklist, not text to paste. Turn each
one into its short line. If a strict sheet still fails twice with the short
line, add the next structural phrase only, and stay under the ceiling.
