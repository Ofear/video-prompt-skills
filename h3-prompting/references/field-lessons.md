# Field lessons from real H3 runs

These come from about two weeks of paid H3 work (August 2026): one 2-3 minute photo-based film,
built as many short clips joined end to end. Each lesson cost real takes. Numbers are
measured, not guessed. Most of the work used `MiniMax-H3` at 768P.

These lessons add to the official format. They do not replace it.

---

## 1. The rule that matters most

**A scene change needs a solid, opaque object moving across the lens.**

If nothing solid covers the lens when the place changes, H3 makes a **cross-dissolve**. We hit this
four times from four directions (confetti, a bare scene change, a light bloom, a sky swap) before
we understood it. Light, colour, brightness, smoke, steam and "the world transforms" all count as
"not solid".

Transition devices we measured:

| Device | Dissolved? | Dead hold | Frozen tail |
|---|---|---|---|
| **Whip pan / motion blur** | no | none | none |
| White cloth blowing across the lens | no | none | 0.3 s |
| Camera climbs through a cloud | no | none | 1.5 s (trim) |
| Wall edge passes the lens | no | none | none |
| Walk through a doorway | no | none | 0.7 s |
| Door frame edge | no | **0.67 s fully black** | 0.35 s |
| Light / brightness bloom | **yes - rejected** | - | - |
| Confetti "curtain" | **yes - rejected** | - | - |
| Scene simply changes | **yes - rejected** | - | - |

The **whip pan** is the safest: motion blur is fully opaque (no dissolve) and never rests (no hold).

Also:
- **One occluder, one material.** A gold balloon that turned into gold foil was rejected. Keep the
  object the same thing all the way and let it leave the frame.
- **Do not repeat the same transition.** Viewers notice the fourth wall-edge wipe.

---

## 2. Prompt rules (each one from a failed take)

1. **Never ask for stillness.** "She stays almost still" was read as idle time. One 7 s shot came
   back 36% frozen. When you want less movement, ask for **small continuous** movement: a slow
   breath, a slow blink, a hand rising slowly. Something must still move at the last frame.

2. **Never end with "settles into / matches / holds on the final composition".** That one sentence
   caused every frozen tail in the project. Describe motion that is **still happening** at the end.

3. **When the brief says something stops**, let that thing stop - and say clearly what still moves
   (the person, the camera, their eyes).

4. **A prohibition does not beat a structure that invites the problem.** A clip cut to a new camera
   position at 0.96 s in two takes. The prompt had a beat boundary at exactly 1.0 s. Adding
   "never cuts, never re-frames" made it **worse** (jump size 11.6x → 14.5x). Removing the boundary
   fixed it. Fix the cause. Do not add "never".

5. **Do not put a timed beat boundary in the middle of one continuous action.** Timed beats are fine
   in general (our best shot used `0-4s:` blocks). A boundary inside a single movement becomes a cut.

6. **Direction written in prose is not obeyed.** "Enters frame from the left" came in from the right
   twice. It only worked as a separate rule in capitals, repeated for each part of the object, and
   then checked by measuring. Anything two clips must agree on (direction, screen side, which hand,
   which way a door opens) is a contract between clips. Write it as a rule.

7. **At most three different human actions at the same time.** A brief with eleven activities lost
   eight of them, and you do not choose which. A crowd of similar things (twenty floating windows)
   counts as one thing.

8. **Always name the shot size, and choose it by what must be visible.** A close-up shows a face and
   nothing else. If the room matters, use a wide or over-the-shoulder shot. Describing a hand, a brow
   and a blink pulls the shot toward a portrait.

9. **A reference image is a look, not a layout.** Storyboard panels with neat columns of labels come
   back as a neat slide. Take place, person, palette and mood from them, not their arrangement.

10. **Do not fake speech.** If you have no real lines, do not ask for talking. A mouth moving with
    no matching words looks wrong. Show the exchange with action and eyelines: a look, a hand-over,
    a gesture at a screen. (If you do want speech, use the official `(S1)` + `<d>` format.)

11. **Do not claim a prop is "already in the frame"** when the `first_frame` image does not show it.
    The model trusts the pixels: twice it skipped the whole action and used an object that really
    was in the image. Bring the prop in **from outside the frame**, carried by a hand. Describe the
    opening from the real first frame, not from what you planned.

12. **Do not morph one group of people into a different group in view.** The people lost their
    heads for 0.8 s. Travel between them (walk through a door) or hide the change behind an occluder.

13. **Use negative space on purpose.** "For the first four seconds nobody is in frame - no legs, no
    shoes, no shadow" worked. List what must be absent, not only what is present.

14. **State the camera position once, then forbid the opposite.** "The camera is IN FRONT of him
    and moves backward at his pace. It is never behind him." Earlier takes flipped the camera.

15. **Restate everything on every call.** Nothing carries over. Leaving out the exact text on a
    sign once made the model invent different text.

---

## 3. Text on screen

- **Latin text: use CAPITALS.** Capitals came out right; lowercase was scrambled.
- **Non-Latin text needed 2K** in our tests (Hebrew was garbled at 768P).
- For titles and captions, add text in the edit, not in the prompt.

---

## 4. Frames, references and joining clips

**Frame mode vs reference mode (measured):**

| | First + last frame | Reference (`reference_video` + `reference_image`) |
|---|---|---|
| Join to the previous clip (lower is better) | **2.6-3.7** | 11.65 |
| Photos per shot | 2 | up to 9 |
| Face / style lock | weak | **strong** |

Use frame mode unless one take must pass through 3+ photos, or you must lock a face or a look.
Reference mode does not pin the first frame, so it always costs a visible join.

- **`first_frame` is followed closely. `last_frame` is only a suggestion.** Landing error was
  about 12-18 against 2.6-5.3 for the start.
- **Chaining fix (biggest single win):** take the **real last frame** of clip N and use it as the
  `first_frame` of clip N+1. Keep the planned photo as `last_frame`. Joins went from 12.5-17.7 to
  2.6-3.7. Drift does not build up. The cost: clips must be made one after another.
- **A good take is an asset.** The same prompt gives very different results. To keep a look, send
  the good take back as `reference_video`. Lock the face with 2-3 `reference_image` photos.
- **The model does not fail at objects; it fails at objects that have a correct version.** A truck
  drawn wrong three times from words came out right first time from a reference video.
- **Frame images must all have the same ratio.** In frame mode the output takes its ratio from them.
- **Do not pad an image with a blurred copy of itself** to reach 16:9. The blurred bands show up in
  the video. Extend with a plain, believable surface (ceiling colour, table colour) instead.
- `middle_frame` does not exist. There is no keyframe in the middle.

---

## 5. Sound

Every clip makes its own ambience. When you join clips, you hear a jump in the background sound
at every join. Plan to replace or smooth the sound in the edit.

---

## 6. Running jobs safely

- **Check the balance before a batch.** We hit `402 (1008)` three times mid-run. A failed task
  showed `usage: {}` and was not charged, but the chain broke.
- **A long `running` is not a failure.** One task was still running at 33 minutes. Query it before
  you give up.
- **Stalled tasks:** one task sat `running` for 47 minutes with no change to `updated_at` while
  others finished in about 3. If `updated_at` does not change for about 10 minutes, submit again.
- **Downloads need a timeout and resume.** A download hung at exactly 262144 bytes. Another got
  67 KB of 7.16 MB five times. An HTTP `Range` request that continues from the saved bytes worked
  first time. **Never pay to regenerate a video that already succeeded.**
- **Lost task IDs:** use the list endpoint (`GET /v2/query/video_generation`).
- `ffmpeg -c copy` cannot trim these files cleanly (one keyframe). Re-encode to trim.

---

## 7. Checking results

- **Never judge motion from one frame.** A frozen tail looks great in a still image. One clip we
  praised was 41% frozen. Measure frame-to-frame motion over the whole clip.
- **Passing your checks does not mean the viewer will like it.** Eight clips passed all eleven of
  our automatic checks. A human rejected four. The faults were: a sudden re-frame in one frame, a
  stall in the middle of a move, blurry bands at the edges, a background that changed mid-shot,
  and an object that reversed direction across a join.
- **Test a new check before you trust it.** Run it on takes you know are bad (it must fire) and on
  takes you know are good (it must stay quiet).

---

## 8. Working with the person who directs

- **Show the prompt and a beat table before you spend money.** It caught many mistakes early.
- People direct like a camera operator. Ask for four things: where the camera is; what is in frame
  and what is **not**; what moves, and whether it is one move; and the **last thing on screen**.
  The last one makes the next clip easy.
- **Short clips joined together beat long multi-scene generations.**
- Focus on the people and the content of the photos, not on effects.
