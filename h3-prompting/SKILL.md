---
name: h3-prompting
description: Write prompts and API calls for MiniMax H3 (Hailuo 3.0) video generation - text-to-video, image-to-video (first frame, last frame, first + last frame) and reference-to-video (images, videos, audio). Covers both official prompt styles (the Cookbook 3-part style for the hosted API, and the strict integrated_multimodal_description / six-section format for open weights), the v2 API (4 models, limits, roles, errors, Context-IR, 2K regeneration, polling), current prices, community tips with sources, and field lessons from real paid runs. Use whenever writing or fixing an H3 prompt, planning an H3 API call or local run, turning a shot list into H3 clips, or debugging a bad H3 result.
---

# MiniMax H3 Prompting

H3 makes 4-15 second video **with sound** from text, plus optional images, videos and audio.
Facts here were checked against official MiniMax docs on **2026-11-05**.

| File | What is in it |
|---|---|
| `references/prompt-format.md` | **Both** official prompt styles, with templates |
| `references/api.md` | Endpoints, 4 models, limits, prices, errors, CLI, other sites |
| `references/field-lessons.md` | Measured lessons from our own paid runs |
| `research/H3-RESEARCH-2026-11-05.md` | Web research: ~200 sources, tips by topic, where sources disagree |
| `scripts/fetch_official_guides.sh` | Downloads MiniMax's own guides and CLI skill into `references/official/` (not stored in this repo; MiniMax owns them) |

## Step 0 - Pick the prompt style

MiniMax publishes **two** official styles. Pick by where the video is made.

| Where you generate | Style | Source |
|---|---|---|
| **Hosted API or app** (platform.minimax.io, Hailuo app, Replicate, fal, Runware, ...) | **Cookbook style**: reference roles + one-line core concept + shot list, plain language, `@Image 1` names | Official H3 Cookbook, section 4; MiniMax CLI skill |
| **Open weights on your own GPU** (ComfyUI, diffusers, SGLang, vLLM) with no rewriter | **Strict style**: alignment line + `integrated_multimodal_description` / `overall_soundscape` / `non_diegetic_music`, or the six-section reference format | Official HF prompt guides |

Why two: on the hosted API, MiniMax's prompt rewriter (Context-IR) turns your text into the strict
format for you. The open weights do not include that rewriter, so you must write the strict format
yourself (or run a community rewriter).

Not yet proven which style gives better results on the hosted API. If quality matters, run a small
A/B test first: same idea, both styles, cheap model (see Step 5).

## Workflow

1. **Pick the mode** from the inputs you have:

   | You have | Mode | API roles |
   |---|---|---|
   | Text only | T2VA | `text` only. `ratio` is required and cannot be `adaptive` |
   | A start image | I2VA | `image_url`, `role: first_frame` |
   | An end image | L2VA | `image_url`, `role: last_frame` |
   | Start + end images | FL2VA | `first_frame` + `last_frame` |
   | Images / videos / audio as guides | Ref2VA | `reference_image` / `reference_video` / `reference_audio` |

   - **Frame roles and reference roles cannot be mixed** in one request (official API).
   - Reference **audio needs at least one reference image or video** with it.
   - Max 9 images, 3 videos, 3 audio, 12 files in total.

2. **Write the prompt** in the chosen style (`references/prompt-format.md`).

3. **Check it against the rules below** and `references/field-lessons.md`.

4. **Show the user the prompt and a beat table** (time - what is in frame - what moves - camera -
   sound) before any paid call. It catches mistakes before they cost money.

5. **Test small.** 1-3 clips, short, at 768P. For prompt-structure tests only, `MiniMax-H3-Lite`
   480P ($0.025/s) is cheapest - but judge final quality only on the model you will ship with.

6. **Poll, download, and check by measurement**, not by one frame. A frozen tail looks fine in a
   still image. Watch every clip with sound before you call it good.

7. **2K last.** Approve the 768P clip, then regenerate it to 2K.

## Rules that most sources agree on

**Structure**
- Use concrete, visible words. No metaphors, no "beautiful" / "cinematic" as the only description.
- One main action and one camera move per short clip.
- Match the amount of action and speech to the clip length.
- **H3 adds cuts by default.** For one shot, write "one continuous take, no cuts" and do **not**
  also write a shot list.
- With first + last frame, H3 adds no cut.
- Times in the prompt are rough, not exact (3.5 s came out as 5.8 s in one measured test).
- Do not mention things you do not want. Naming them can bring them in. Short, exact "no cuts" /
  "no background music" lines are OK; long "do not" lists hurt.

**Speech**
- **Write every spoken word exactly.** "He says something" gives random speech.
- About **30 words or fewer per 15 s**. Long speech in a short shot breaks lip-sync.
- End each spoken line with a period.
- Name who speaks in each shot. Off-screen voices must be marked as off-screen / voice-over.
- Two speakers of the same gender often get one voice. Give each a clear, different voice trait,
  or use a voice reference audio.
- For silence: "No one speaks; lips stay closed", plus real sounds. "No dialogue" alone is ignored.

**Sound and music**
- No background music: end with `Non-diegetic music: N/A`. Do not also ask for music.
- Speech uses the sound "budget" first. Short clips with dialogue often get no music.
- Tie sounds to visible moments ("as the door closes, ...").

**Pictures and references**
- Give every file one job (face, place, motion, camera, voice, style, keyframe) and say what must
  stay the same.
- Use a reference image for any face that must stay the same. Character sheets work better than one portrait.
- On-screen text: write the exact words in quotes. Spelling is weak; add titles in the edit when you can.

## Quick API facts

- `POST https://api.minimax.io/v2/video_generation` (China: `api.minimaxi.com`),
  `Authorization: Bearer <key>`. Needs a **pay-as-you-go** key. Returns `task_id`.
- Poll `GET /v2/query/video_generation/{task_id}`. Result URL expires; download soon.
- Models and price per second of output:

  | Model | Resolution | $/s |
  |---|---|---|
  | `MiniMax-H3` | 2K / 768P | 0.13 / 0.08 |
  | `MiniMax-H3-Highspeed` | 768P / 480P | 0.06 / 0.04 |
  | `MiniMax-H3-Lite` | 768P / 480P | 0.04 / 0.025 |
  | `MiniMax-H3-Max` | 768P / 480P (5-15 s) | 0.08 / 0.05 |
  | Regeneration 768P → 2K | 2K | 0.05 |

- Duration: whole seconds 4-15. Prompt: up to 7000 characters.
- Errors: `1026` input flagged, `1027` output flagged, `1040` audio flagged, `1008` no balance,
  `2013` bad parameters. Check balance before a batch.
- Limits: 300 requests per minute, 30 tasks at the same time.
- Full details: `references/api.md`.

## Hard rules

- Restate the full visual spec on every call. Nothing carries over between calls.
- The same prompt gives different results each time. Keep good takes. To get a look again, send
  the take back as `reference_video`.
- **Never pay twice for one video.** If polling or download breaks, query or re-download the same
  task. Do not submit again.
- Never put an API key in a prompt, a shared file, or a printed command.
