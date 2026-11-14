# Lesson notes template

Write one `notes-<videoId>.md` per video in the task folder while studying.
These notes are the bridge between the video and the skill; the skill is
written from them, not from memory of the video.

```markdown
# Notes: <video title>

- Link: https://www.youtube.com/watch?v=<id>
- Channel / date: <channel> · <publish date>
- Software and version seen: <e.g. Blender 3.6, Rigify rig "<name>">
- Goal of the lesson in one line: <…>
- Starting state: <file, rig, scene, settings the presenter starts from>
- Captions: <manual | auto: names and numbers checked on frames>

## Steps

| # | Time | What is done | Exact values | Why | Tag |
| --- | --- | --- | --- | --- | --- |
| 1 | [02:14](https://youtu.be/<id>?t=134) | Sets scene to 24 fps, range 1-25 | fps 24, end 25 | loop: frame 25 = frame 1 | SHOWN |
| 2 | [03:05](https://youtu.be/<id>?t=185) | Contact pose, left foot forward | heel down, toe up ~20° | the most readable pose | SAID+SHOWN |
| … | | | | | |

## Principles (the reasons that transfer to other cases)

- <principle> — [time]

## Pitfalls shown or mentioned

| Mistake | How it looks | Fix | Time |
| --- | --- | --- | --- |

## Checks the presenter uses

- <how they know a stage is right: a view, a playback, a curve shape> — [time]

## Unclear / to verify

- <item> — needs a dense pass at <range> / the manual / the try

## Conflicts with this workspace

- <what the video does> → <what the workspace does instead, and the rule>
```

Tags: `SAID` comes from the transcript, `SHOWN` from a frame you looked at,
`INFERRED` is your reading. A step that is only `INFERRED` and matters for the
result is checked before it goes into the skill.
