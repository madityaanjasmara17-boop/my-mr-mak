# 星詠みの旅路 ― 星の砂時計と千の街 (The Star-Reader's Journey: The Stardust Hourglass and the Thousand Cities) — OP and ED brief

The series is at episode 6.

The OP and the ED are two songs and two videos. Songs: ElevenLabs API only (`npm run voices`), never the website. Videos: their own e-konte through [anime-director](../anime-director/SKILL.md), 90 s, 18-30 cuts, no dialogue — so no film-voice-cast on them.

## Opening (OP)

- Title: 星の足跡 (Hoshi no Ashiato)
- Length: 90 s (TV size)
- Song brief: J-pop acoustic fantasy orchestral, 138 BPM, acoustic guitar, violin, flute, piano, female clear melancholic uplifting vocal, Japanese
- Lyrics: 見上げた空の蒼さに 迷い込んだ風の唄 / 誰も知らない街の扉を そっと開けてゆく / 流れる星の砂時計 チクタクと胸を叩く / さあ 行こう 終わりのない物語のその先へ
- Promises the arc without spoiling past it; 3 signature images; the chorus lands on the title card

```bash
npm run voices -- music "J-pop acoustic fantasy orchestral, 138 BPM, acoustic guitar, violin, flute, piano, female clear melancholic uplifting vocal, Japanese" --out mr_mak/series/tabi_no_majo/op_ed/op.mp3 --seconds 90
```

Two takes at least, keep the better one, then write the accepted file and manifest into `anime.op_ed.op`.

## Ending (ED)

- Title: 夜明けの灯火 (Yoake no Tomoshibi)
- Length: 90 s (TV size)
- Song brief: Acoustic ballad, 78 BPM, celesta, cello, gentle piano, warm female breathy vocal, serene, Japanese
- Lyrics: 灯火ひとつ 抱きしめて歩いた / 冷たい夜の 向こう側に / あなたがくれた 言葉があるから / 私はまた 新しい街へ
- One place, the cost of the arc, the last frame holds

```bash
npm run voices -- music "Acoustic ballad, 78 BPM, celesta, cello, gentle piano, warm female breathy vocal, serene, Japanese" --out mr_mak/series/tabi_no_majo/op_ed/ed.mp3 --seconds 90
```

Two takes at least, keep the better one, then write the accepted file and manifest into `anime.op_ed.ed`.

## After both exist

```bash
node .agents/skills/anime-series-adaptation/scripts/series.mjs check --series tabi_no_majo
node .agents/skills/anime-series-adaptation/scripts/series.mjs sheet --series tabi_no_majo --card workspace/<card folder>
```

