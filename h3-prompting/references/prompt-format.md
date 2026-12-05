# H3 prompt formats (short form)

MiniMax publishes two official prompt styles. This file summarizes both.

| Style | Use it for | Official source |
|---|---|---|
| **Cookbook style** (Part 0) | Hosted API and app, where MiniMax's rewriter (Context-IR) runs | H3 Cookbook, section 4: https://app.notion.com/p/MiniMax-H3-The-Next-Gen-Open-Weight-Multimodal-Generation-Model-5cdd99c3d331822397f18130e7b480a8 ; MiniMax CLI skill: https://github.com/MiniMax-AI/cli (`skill/h3-video/`) |
| **Strict style** (Parts A and B) | Open weights with no rewriter. It is also the format the rewriter produces | https://huggingface.co/MiniMaxAI/MiniMax-H3/blob/main/docs/VIDEO_PROMPT_WRITING_GUIDE_base_en.md and `..._ref_en.md` ; https://github.com/MiniMax-AI/MiniMax-H3/tree/main/.claude/skills/h3-prompt-writing |

Run `scripts/fetch_official_guides.sh` to save the guides into `references/official/`.
When this summary and an official guide disagree, the official guide wins.

---

## Part 0 - Cookbook style (hosted API / app)

### 0.1 The formula

```text
Complete prompt = Reference asset instructions + Core concept + Shot-by-shot description
```

**1. Reference asset instructions** (skip if you send no files)
- Name each file by type and upload order: `@Image 1`, `@Video 1`, `@Audio 1`.
  (In API requests, the order is the order of the items in `content`.)
- Give each file one role. Roles MiniMax lists: character reference, object reference,
  environment reference, keyframe (say opening or ending frame), voice reference, storyboard,
  style reference (look, not content), composition reference, audio reuse, partial audio reuse,
  motion reference, camera-motion reference, video editing.
- Name the features that must not change.
- For audio reuse, write out the exact words or lyrics.

**2. Core concept** - one sentence with:
- subject, place, action
- genre / style (photoreal, animated, documentary, commercial, ...)
- special camera treatment (aerial, slow motion, **one continuous take**). H3 cuts by default.
- camera movement. For an orbit, write "truck left + pan right" (or the mirror), not "orbiting camera".
- editing style: standard cuts, dissolves, beat-synced cuts, fast cuts.

**3. Shot-by-shot description** - by shot or time range. In each shot:
- shot size and framing
- what is visible
- camera movement inside the shot
- who speaks, and the **exact** words
- sound effects
- exact on-screen text in quotes, if any

End with what you do **not** want, only when needed. For no score: `Non-diegetic music: N/A`.

### 0.2 Rules from the Cookbook

- Use visible, concrete words. Fewer metaphors.
- Keep dialogue short enough for the shot. Long speech in a short shot breaks lip-sync.
- A line can run across a cut (J-cut / L-cut). Say which shots it spans, or write that the character
  "continues speaking from the previous shot".
- Name the on-screen speaker in each shot. Mark off-screen speech as off-screen or voice-over.
  If a cut reveals the off-screen speaker, say so.
- After a cut, name the framing and which known character is shown.
- With one image: say if it is the opening or the ending frame.
- With opening + ending frames: H3 adds no cut. It builds the motion between them.
- Text-to-video: describe appearance, place and motion in more detail. A good order is
  wide shot (space) → medium shot (action) → close-up (detail).

**Common mistakes (Cookbook table)**

| Mistake | Fix |
|---|---|
| One long unstructured paragraph | Use the 3-part formula |
| Files with no stated purpose | Add "@Image 1 is the ... reference." |
| Asking for music and "no BGM" | Keep one, or set rules per scene |
| "One continuous take" plus a Shot 1 / Shot 2 list | Remove the shot list; write one paragraph |
| Same face wanted, no face image sent | Send a character reference and label it |
| Very short prompt with no files | Describe appearance, place, action and style at least |

### 0.3 MiniMax CLI skill additions (hosted API)

- Write the prompt in the user's language.
- If the prompt is too short, add: length and ratio, subjects and reference mapping, actions in
  order, scene and light, shot size / angle / camera / cuts, style and pace, dialogue / ambience /
  music, what to keep and what to avoid.
- With **two or more ordered reference images**, use a storyboard:
  a master timeline of shots that covers the whole clip with no gaps, each shot with its exact time
  range, its reference image, start state, camera, small timed steps inside the shot, and a
  **locked end state**. The next shot starts from that end state. End with a short block of things
  to avoid.
- If the user already wrote a full storyboard, do not rewrite it. Only check length, timing,
  reference order, mode rules and conflicts.

### 0.4 Template: reference video, 10 seconds

```text
@Image 1 is the character reference: keep her face, short grey hair and red raincoat. @Image 2 is the environment reference: keep the harbour, the blue boats and the wooden dock. @Audio 1 is the voice reference for the woman.

A woman in a red raincoat (@Image 1) ties up a small boat at a quiet harbour at dawn (@Image 2) and calls out to someone off screen. Photoreal, documentary look, natural light.

0-4 seconds: Wide shot. The woman walks along the dock (@Image 2) from the left side of the frame, carrying a coiled rope. The camera trucks right slowly with her. Footsteps on wet wood, small waves against the hulls.
4-7 seconds: Cut to a medium shot. She kneels and loops the rope around a post, pulling it tight. Rope creaks.
7-10 seconds: Cut to a close-up of her face. She looks up toward the right side of the frame and says, in the voice of @Audio 1: "Breakfast in ten minutes." A gull cries once.

Non-diegetic music: N/A
```

### 0.5 Template: one continuous take, image-to-video, 8 seconds

```text
@Image 1 is the opening frame: a barista behind a counter holding a milk jug over a cup.

The barista from @Image 1 pours latte art and slides the cup toward the viewer. Photoreal café, warm morning light, one continuous take with no cuts.

The camera pushes in slowly as she tilts the jug and a thin white stream draws a leaf in the foam. She sets the jug down, turns the cup by its handle and slides it across the wooden counter toward the viewer, still smiling and reaching forward at the last frame. Steam wand hiss at the start, then the soft pour and the scrape of the cup on wood.

Non-diegetic music: N/A
```

---

# Strict style (open weights / rewriter output)

---

## Part A - Base modes (T2VA, I2VA, FL2VA, L2VA)

### A1. First line: the alignment instruction

T2VA has no alignment line. The other three start with one fixed line, then one empty line.

| Mode | First line |
|---|---|
| I2VA | `For the target video, at 0.00 seconds into the target video, <Picture 1> (from [Shot 1]) is fully referenced.` |
| FL2VA | `How the reference pictures align with the target video — Picture 1 (from Shot 1) aligns with the 0.00-second mark of the target video; Picture 2 (from Shot N) aligns with the S.SS-second mark of the target video.` |
| L2VA | `How the reference pictures align with the target video — <Picture 1> (from [Shot N]) aligns with the S.SS-second mark of the target video.` |

- `N` = the number of the last shot. `S.SS` = the video duration with exactly two decimals (`8.00`).
- Copy the punctuation exactly, including the long dash `—`.

### A2. The three fields, in this order

```text
integrated_multimodal_description: [Shot 1] <style>, <shot size>, <what is seen, done, said and heard, in time order> [Shot 2] At 00:04.000, the camera cuts to ...

overall_soundscape: <1-4 sentences: ambience, physical sounds, breathing, laughter - for the whole video>

non_diegetic_music: <1-3 sentences: instruments, tempo, rhythm, how loudness changes - or N/A>
```

**`integrated_multimodal_description`** - the main body.
- Start `[Shot 1]` with the style and the opening framing: `Live-action, cinematic, a wide shot ...`
  Other styles: `2D-animated`, `3D CG`, `claymation`, `watercolor`, `vintage film`.
  In frame modes, take the style from the image.
- Only describe things that can be seen or heard.
- `[Shot 1]` has **no** time stamp. Every later shot starts with a cut time that goes up, inside
  the duration: `[Shot 2] At 00:03.500, the camera cuts to ...`
- Cut words: `the camera cuts to`, `the shot cuts to`, `the shot transitions to`, `the shot changes to`,
  `the shot switches to`. Dissolve / fade / wipe only if the user asks.
- A cut must bring new information (new subject, place, angle or time). For a small framing change,
  use a camera move, not a cut.

**`overall_soundscape`** - ambience and physical sounds for the whole video. Do not repeat dialogue
or music here. `N/A` only if the user asks for full silence.

**`non_diegetic_music`** - music only the audience hears. Describe instruments, tempo and volume
changes. No mood words like "emotional" or "uplifting". Music a character can hear (a radio, a band
in the scene) goes in the main description. `N/A` if there is no score.

### A3. How each frame mode uses its image

| Mode | Picture 1 is | Write the path as |
|---|---|---|
| I2VA | the first frame, in `[Shot 1]` | first-frame anchor → action starts → action develops → result |
| FL2VA | Picture 1 = start, Picture 2 = end | start state → visible changes → the gap gets smaller → end state |
| L2VA | the **last** frame, in the last shot | a believable earlier state → clear actions → slow approach → land on the image |

- Keep identity, clothes, colours, key objects and positions the same as the image.
- FL2VA works best as **one shot**. Use more shots only if the user asks.
- Do not describe two still pictures. Describe the **movement** that connects them.

### A4. Camera moves

Write a camera move as a normal English sentence inside the shot: **type + (amplitude) + (speed)**.
Leave out amplitude and speed when they are medium / normal.

| Type | Meaning |
|---|---|
| `Zoom In` / `Zoom Out` | lens changes, camera body does not move |
| `Push In` / `Pull Out` | camera moves forward / back |
| `Pan Left` / `Pan Right` | camera turns left / right in place |
| `Truck Left` / `Truck Right` | camera slides left / right |
| `Tilt Up` / `Tilt Down` | camera turns up / down in place |
| `Pedestal Up` / `Pedestal Down` | whole camera moves up / down |
| `Arc Shot` | camera moves in a curve around the subject |
| `Tracking Shot` | camera follows a moving subject |
| `Static Shot` | camera does not move |
| `Shake Slightly` / `Shake Strongly` | camera shake |
| `POV` | the subject's point of view |
| `Roll Clockwise` / `Roll Counterclockwise` | camera rolls around the lens axis |

Amplitude: `with small amplitude`, `with large amplitude`. Speed: `at slow speed`, `at fast speed`.

```text
The camera trucks left with small amplitude at slow speed past the row of bicycles.
```

### A5. Speakers, dialogue, singing

- Every voice gets a fixed ID: `(S1)`, `(S2)`. Same ID in every shot. Silent people get no ID.
  Several speakers together: `(S1,S2)`.
- The first time a speaker appears, describe them: age, gender, on/off screen, pitch, timbre,
  speed, accent.
- Words go inside `<d>` with a language tag. Keep the user's words exactly. Do not translate.

```text
The tall man with a deep, slow voice (S1) says: <d>[English] We open in five minutes.</d>
```

- Voice-over: use the exact phrase `says in an off-screen voiceover`, and right after the `<d>`
  block say that the character's lips stay closed.
- A line that runs across a cut: put `<scenetrans>` at both sides of the cut and say the audio
  continues across the cut.
- A line cut off by the end of the video: `<cutoff>`.

Community tips that fit this format (not official; sources in the research file):
- Number speakers in **speaking order**: S1 is the first person who speaks.
- End every line inside `<d>` with `.`, `?` or `!`. Without it, people often mumble after the line.
- "..." inside a line usually gives a short pause.
- Fill `overall_soundscape` even in quiet clips. Write "silently" for actions with no speech.
- In `retention_analysis`, do not keep details you want removed. It can win over the description.

### A6. Text on screen

Put visible text (signs, labels, banners) in double quotes, in its original language:
`a sign reading "OPEN"`. See the field lessons about text quality.

---

## Part B - Full-reference mode (Ref2VA)

Use this when images, videos or audio are **guides** (a face, a place, a style, a voice, a camera
move), not exact first/last frames.

### B1. Six sections, in this order

```text
subject_definitions:
<one line per referenced item>

summary:
[<task types>] <one short paragraph>

retention_analysis:
<one line per label>

detailed_description:
<style sentence(s)>
[Shot 1] ...
[Shot 2] At 00:05.000, the shot cuts to ...

overall_soundscape:
...

non_diegetic_music:
...
```

All six sections in English. Dialogue, lyrics and visible text stay in their own language.

### B2. Labels

| Label | Use it for |
|---|---|
| `<Subject N>` | Visible content to reuse: a person, animal, object, place, costume, style, action, pose |
| `<Picture N>` | An image used as a real frame (first frame, key frame, last frame) or as a storyboard |
| `<Video N>` | A video used as a whole: to edit it, to continue it, or to copy its camera / cut rhythm |
| `<Audio N>` | An audio asset (or a video's sound track) that is copied or used as a guide |

- A label keeps one meaning in all six sections.
- If an image only defines a person or a place, do **not** give it its own line. Name it inside the
  `<Subject N>` line: `<Subject 1> is the woman in <Picture 1>, with short grey hair and a red coat.`
- One subject can come from several files: appearance from `<Picture 1>`, walk from `<Video 1>`.
- `<Video N>` and `<Audio N>` are numbered separately. A video with sound does not create an
  `<Audio N>` by itself.
- A voice reference uses the speaker ID: `<Audio 1> is the voice-timbre reference for <Subject 1> (S1).`

### B3. `summary` task types

Start with the task types in square brackets, joined with ` + `:

| Task type | When |
|---|---|
| `keyframe completion` | an image is a real frame of the target video |
| `reference generation` | files guide character, place, style, motion, storyboard |
| `video editing` | an existing video is changed (start with `The target video is an edited version of <Video 1>.`) |
| `video continuation` | new video continues from an existing video |
| `audio reuse` | the same audio signal is used |
| `audio reference` | only the style, voice, rhythm or words of the audio are used |

Example: `[reference generation + audio reference] ...`. Do not add new labels in the summary.

### B4. `retention_analysis` markers

One line per label. Do not write `(Sx)` here.

- Visual (`<Subject N>`, `<Picture N>`, `<Video N>`): `fully_preserved`, `partially_preserved`,
  `attribute_transfer`, `weak_reference`.
- Audio (`<Audio N>`): `fully_copy`, `partially_copy`, `reference`, `weak_reference`.

```text
<Subject 1> (appears in [Shot 1], [Shot 2]): fully_preserved - face, hair and red coat are kept.
<Picture 2> ([Shot 1] first frame): fully_preserved - the opening composition is kept.
<Audio 1>: reference - the speaker follows its voice timbre; the signal is not copied.
```

### B5. `detailed_description`

- Same shot, camera and dialogue rules as Part A.
- One or two style sentences **before** `[Shot 1]`.
- Put the label where the item first appears, and describe what is visible of it in that shot.
  Later, use the label again without redefining it.
- A speaking subject: `<Subject 2> (S1) says, <d>[English] ...</d>`
- Frame anchors: `the shot begins from <Picture 1>`, `the shot ends on <Picture 3>`.
- For generation, aim for **350-500 English words**. More detail per shot is better than a plot
  summary.

---

## Strict template: T2VA, 8 seconds, two shots

```text
integrated_multimodal_description: [Shot 1] Live-action, cinematic, a wide shot shows a small harbour at dawn, fishing boats rocking on grey water. The camera pushes in with small amplitude at slow speed toward an old fisherman in a yellow raincoat coiling a rope on the dock. [Shot 2] At 00:04.500, the camera cuts to a close-up of his weathered hands pulling the last loop tight while a gull lands on the post behind him.

overall_soundscape: Small waves slap against the hulls while ropes creak on the dock. A gull cries once, followed by the soft thud of the rope coil dropping onto wet planks.

non_diegetic_music: A slow solo accordion line over a low, steady double-bass pulse, fading out in the last second.
```

## Strict template: I2VA, 6 seconds

```text
For the target video, at 0.00 seconds into the target video, <Picture 1> (from [Shot 1]) is fully referenced.

integrated_multimodal_description: [Shot 1] Live-action, cinematic, the barista shown in <Picture 1> stands behind the counter with the same apron, hair and cup positions. The camera arcs right with small amplitude at slow speed as she lifts the milk jug and pours a slow white stream into the cup, the foam spreading into a leaf pattern. She slides the cup forward across the counter and is still reaching toward the camera at the last frame.

overall_soundscape: Low café room tone with a steam wand hissing briefly, then the soft pour of milk and the scrape of a ceramic cup on wood.

non_diegetic_music: N/A
```
