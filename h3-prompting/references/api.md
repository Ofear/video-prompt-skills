# H3 API reference (v2)

Checked against MiniMax's official docs on **2026-11-05**. Prices and models change; re-check
https://platform.minimax.io/docs/pricing/overview before a big batch.

Docs index (machine-readable): https://platform.minimax.io/docs/llms.txt
Any doc page can be read as markdown by adding `.md`, for example
`https://platform.minimax.io/docs/api-reference/video-generation-v2-create.md`.

## Base

| | |
|---|---|
| Global host | `https://api.minimax.io` |
| China host | `https://api.minimaxi.com` |
| Auth header | `Authorization: Bearer <API key>` |
| Billing | H3 needs the **Pay-as-you-go** plan |
| Style | Async. Create returns `task_id`. Poll or use `callback_url` |
| Rate limits (H3) | 300 requests per minute, 30 tasks at the same time |
| Plans | Video packages do **not** cover H3. Token Plan / OAuth keys do not work for H3 |

## Endpoints

| Call | Method + path | What it does |
|---|---|---|
| Create video | `POST /v2/video_generation` | Starts a generation task |
| Query task | `GET /v2/query/video_generation/{task_id}` | Status + result URL (tasks from the last 7 days) |
| List tasks | `GET /v2/query/video_generation?page_num=1&page_size=20` | Recent tasks. Filters: `filter.status`, `filter.task_ids`, `filter.model`, `filter.task_type` |
| Context-IR | `POST /v2/h3_context_ir` | Rewrites your request into a structured H3 prompt. **Makes no video** |
| Regenerate 2K | `POST /v2/video_regeneration` | Re-renders a `MiniMax-H3` 768P result at 2K |
| Cancel / delete | `DELETE /v2/video_generation/{task_id}` | `queued` → cancelled, no charge. `succeeded` / `failed` → record deleted. `running` → cannot cancel |
| Upload file | `POST /v1/files/upload` with `purpose=video_generation_input` | Gives a `file_id` for `mm_file://{file_id}`. Kept 7 days |

The list call is useful when your script lost its task IDs.

## Models

| Model | Use | Resolution | Duration |
|---|---|---|---|
| `MiniMax-H3` | Best quality | `768P`, `2K` | 4-15 s |
| `MiniMax-H3-Highspeed` | Quality / speed balance | `480P`, `768P` | 4-15 s |
| `MiniMax-H3-Lite` | Cheapest, for tests and batches | `480P`, `768P` | 4-15 s |
| `MiniMax-H3-Max` | Many reference files | `480P`, `768P` | **5**-15 s |

All four support text-to-video, first/last frame, and reference mode.
`MiniMax-H3-Max` also takes `extra: {"prompt_expansion_mode": "disabled" | "balanced" | "quality"}`
(default `balanced`). Do not send `extra` to other models.

Note: MiniMax's pages describe Max in different ways ("fast generation variant", "post-trained on
H3", "for multi-asset video creation"). fal also sells its own "H3 Max", "Max Turbo" and "Max
Director". These may not be the same model as MiniMax's `MiniMax-H3-Max`.

## Request body

Required: `model`, `content`, `resolution`, `duration`. Optional: `ratio`, `callback_url`, `extra`.

`content` is an array. Every request needs **one non-empty `text` item** (max 7000 characters).

| `type` | Object | `role` values |
|---|---|---|
| `text` | `"text": "..."` | - |
| `image_url` | `"image_url": {"url": "..."}` | `first_frame`, `last_frame`, `reference_image` |
| `video_url` | `"video_url": {"url": "..."}` | `reference_video` |
| `audio_url` | `"audio_url": {"url": "..."}` | `reference_audio` |

`url` can be a public URL, `mm_file://{file_id}` (an uploaded file or an earlier output), or a
`data:<mime>;base64,...` URI. The whole body must be **64 MB or less**, so use URLs for big files.

**Allowed combinations**

- Text only.
- Text + 1 image as `first_frame` (a single image with no role is treated as `first_frame`).
- Text + 1 image as `last_frame`.
- Text + `first_frame` + `last_frame`.
- Text + any mix of `reference_image`, `reference_video`, `reference_audio`.
- **Not allowed:** any `reference_*` together with `first_frame` / `last_frame`.

**Ratio**

- Values: `adaptive`, `21:9`, `16:9`, `4:3`, `1:1`, `3:4`, `9:16`. No `4:5`.
- Text only: required, and **cannot** be `adaptive`.
- First/last frame: always `adaptive` (comes from the image). Other values are ignored.
- Reference mode: optional, default `adaptive`. `MiniMax-H3-Lite` needs a real ratio here.

## Input limits

| | Images | Videos (reference only) | Audio (reference only) |
|---|---|---|---|
| Formats | JPG, JPEG, PNG, WEBP, HEIC, HEIF | MP4, MOV (H.264/H.265, AAC/MP3 audio) | WAV, MP3 |
| Max file size | 30 MB | 50 MB | 15 MB |
| Count | first ≤ 1, last ≤ 1, reference ≤ 9 | ≤ 3 | ≤ 3 |
| Length | - | 2-15 s each, 15 s total | 2-15 s each, 15 s total |
| Size | 256-5760 px per side | 256-5760 px per side, 23.976-60 fps | - |
| Aspect (w/h) | 0.4-2.5 | 0.4-2.5 | - |

The H3 model card also says reference mode takes at most **12 files in total**.

## Examples

Text to video:

```json
{
  "model": "MiniMax-H3",
  "content": [{"type": "text", "text": "integrated_multimodal_description: [Shot 1] ..."}],
  "resolution": "768P",
  "duration": 6,
  "ratio": "16:9"
}
```

First + last frame:

```json
{
  "model": "MiniMax-H3",
  "content": [
    {"type": "text", "text": "How the reference pictures align with the target video — ..."},
    {"type": "image_url", "image_url": {"url": "https://example.com/start.png"}, "role": "first_frame"},
    {"type": "image_url", "image_url": {"url": "https://example.com/end.png"}, "role": "last_frame"}
  ],
  "resolution": "768P",
  "duration": 8
}
```

Reference mode (face from photos, look from a video, voice from audio):

```json
{
  "model": "MiniMax-H3",
  "content": [
    {"type": "text", "text": "subject_definitions:\n<Subject 1> is ..."},
    {"type": "image_url", "image_url": {"url": "https://example.com/face1.jpg"}, "role": "reference_image"},
    {"type": "image_url", "image_url": {"url": "https://example.com/face2.jpg"}, "role": "reference_image"},
    {"type": "video_url", "video_url": {"url": "https://example.com/look.mp4"}, "role": "reference_video"},
    {"type": "audio_url", "audio_url": {"url": "https://example.com/voice.mp3"}, "role": "reference_audio"}
  ],
  "resolution": "768P",
  "duration": 10,
  "ratio": "16:9"
}
```

curl:

```bash
curl -sS https://api.minimax.io/v2/video_generation \
  -H "Authorization: Bearer $MINIMAX_API_KEY" \
  -H "Content-Type: application/json" \
  -d @request.json
```

## Result

Query response (shortened):

```json
{
  "task": {
    "id": "424010985738629",
    "model": "MiniMax-H3",
    "status": "succeeded",
    "content": {"url": "https://.../output.mp4"},
    "resolution": "768P",
    "duration": 6,
    "ratio": "16:9",
    "usage": {"total_seconds": 6, "input_seconds": 0, "output_seconds": 6, "input_image_count": 0},
    "task_type": "generation"
  }
}
```

- `status`: `queued`, `running`, `succeeded`, `failed`, `cancelled`.
- The result URL **expires**. Download it soon. Query again for a fresh URL.
- `task_type`: `generation`, `h3_context_ir`, `regeneration`.
- A Context-IR task returns the prompt in `content.prompt`, not a video.

## 2K regeneration

Make and approve the 768P clip first. Then:

```json
{"model": "MiniMax-H3", "source_task_id": "424010985738629", "resolution": "2K"}
```

Or send the 768P video as `base_video` in `content`. Give exactly one of the two.

- **`source_task_id` needs whitelist access.** The task must be yours, `succeeded`, under 7 days old,
  and made by `MiniMax-H3` at 768P.
- **`base_video` rules:** it must have an audio track; 24 fps; width and height divisible by 32;
  107-362 frames in steps of 17 (about 4-15 s).
- The `text` must be the **final prompt** the model actually got. If you used Context-IR, send its
  output, not your first draft. Send the same reference files again.
- `aigc_watermark` (true / false, default false) exists here only.
- This is a new render from the original inputs, not an upscale. It recovers small text and fine detail.

## Context-IR (prompt rewriter)

`POST /v2/h3_context_ir` with `model: "MiniMax-H3"`, `content` (same item types as above) and
`duration`. It returns a task. When it succeeds, `content.prompt` holds a structured H3 prompt.
Use it to get a first draft in the official format, then edit it and send it to
`/v2/video_generation`. Real calls used about 8.5k-39k tokens (about $0.005-$0.04 each).

## Prices (pay-as-you-go, USD)

| Model | Resolution | Output video / s | Input video / s | Image after the free ones |
|---|---|---|---|---|
| `MiniMax-H3` | 2K | 0.13 | 0.13 | 0.04 |
| `MiniMax-H3` | 768P | 0.08 | 0.08 | 0.04 |
| `MiniMax-H3-Highspeed` | 768P | 0.06 | 0.06 | 0.03 |
| `MiniMax-H3-Highspeed` | 480P | 0.04 | 0.04 | 0.03 |
| `MiniMax-H3-Lite` | 768P | 0.04 | 0.04 | 0.02 |
| `MiniMax-H3-Lite` | 480P | 0.025 | 0.025 | 0.02 |
| `MiniMax-H3-Max` | 768P | 0.08 | 0.143 | 0.074 |
| `MiniMax-H3-Max` | 480P | 0.05 | 0.0553 | 0.074 |
| Regeneration | 768P → 2K | 0.05 | 0.05 | 0.025 |
| Context-IR | - | $0.90 / M input tokens | $3.60 / M output tokens | - |

- The first **5 images** per task are free (`MiniMax-H3-Max`: first **2**).
- Audio input is free.
- Input video is charged by its length.
- Regeneration charges the original inputs again.
- Example: 10 clips × 6 s at `MiniMax-H3` 768P = 60 s × $0.08 = **$4.80**.

## Errors

The HTTP status is the real error. The internal code is in brackets at the end of `message`.

| HTTP | `error.type` | Example message | Do this |
|---|---|---|---|
| 400 | `bad_request_error` | `... must include a non-empty text item ... (2013)` | Fix the body |
| 401 | `authorized_error` | `login fail ... (1004)` | Check the key |
| 402 | `insufficient_balance_error` | `insufficient balance (1008)` | Top up. Check balance **before** a batch |
| 422 | `unprocessable_entity_error` | `video description contains sensitive content (1026)` | Input flagged. Change the text or media |
| - | - | code `1027` (output sensitive) | The **result** was flagged. Change the request |
| - | - | code `1040` (input audio sensitive) | Change the audio file |
| 429 | `rate_limit_error` | `rate limit, please retry later (1002)` | Wait and retry |
| 529 | `overloaded_error` | - | Retry later |
| 500 | `server_error` | `internal error (1000)` | Retry |

A free way to test a key: `GET /v2/query/video_generation/000000000000000000`. A 401 means the
key is bad.

## Official CLI (optional)

Docs: https://platform.minimax.io/docs/token-plan/minimax-cli

MiniMax's own agent skill for it: https://github.com/MiniMax-AI/cli (folder `skill/h3-video/`).

```bash
npm install -g mmx-cli
mmx auth login
mmx video generate --model MiniMax-H3 --prompt "..." --duration 8 --ratio 16:9 \
  --download ./result.mp4 --poll-interval 10 --timeout 1800 --non-interactive
```

- First / last frame: `--image start.png --last-frame end.png`.
- References: repeat `--reference-image`, `--reference-video`, `--reference-audio` once per file.
  The order of the flags is the order of `@Image 1`, `@Image 2`, ...
- Always pass `--model MiniMax-H3`. Use `--async` only if you want just the task ID.
- The CLI waits and downloads in one command. If the wait breaks, do **not** submit again.
- `mmx video generate --help` shows all flags.

## Other sites that run H3

Many sites resell or host H3. Prices and field names differ. Check each site's own docs.

| Field | Names used |
|---|---|
| First frame | `image_url` (fal), `first_frame_image` (Replicate), `frameImages` (Runware), `image_start` (Evolink), `first_frame_url` (Kie) |
| Aspect ratio | `ratio`, `aspect_ratio`, `aspectRatio` |
| Resolution | `resolution`, `quality` (Evolink), `width` + `height` (Runware) |

Notes seen on 2026-11-05 (not official):
- fal sells H3 up to "4K" (an upscale of 768P), and its own H3 Max models with a middle keyframe.
- Some pages are wrong for H3 (for example "no audio", or "30 s"). Trust the official docs.
- The full list with links is in `research/H3-RESEARCH-2026-11-05.md`.

## Content policy notes

- Moderation checks text, images, video and the rewritten prompt. It blocks unlawful, sexual, and
  rights-infringing content. MiniMax says false positives and false negatives can happen.
- A text prompt that names a copyrighted character was reported to fail with `1026`.
- In our own runs, reference photos of real, ordinary people passed moderation.
  That is our experience, not a promise from MiniMax. Get the people's consent.
- Check the MiniMax H3 licence and terms yourself before commercial use of real people's faces.
