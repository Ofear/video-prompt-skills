#!/usr/bin/env bash
# Downloads MiniMax's official H3 guides into references/official/.
# Sources: https://huggingface.co/MiniMaxAI/MiniMax-H3 (MiniMax H3 Community License),
# https://github.com/MiniMax-AI/cli and https://platform.minimax.io/docs.
# The H3 Cookbook is a Notion page and cannot be downloaded this way. Open it in a browser:
# https://app.notion.com/p/MiniMax-H3-The-Next-Gen-Open-Weight-Multimodal-Generation-Model-5cdd99c3d331822397f18130e7b480a8
set -euo pipefail

dir="$(cd "$(dirname "$0")/.." && pwd)/references/official"
mkdir -p "$dir"

hf="https://huggingface.co/MiniMaxAI/MiniMax-H3/resolve/main/docs"
cli="https://raw.githubusercontent.com/MiniMax-AI/cli/main/skill/h3-video"
docs="https://platform.minimax.io/docs"

curl -fsSL "$hf/VIDEO_PROMPT_WRITING_GUIDE_base_en.md" -o "$dir/strict-base-guide.md"
curl -fsSL "$hf/VIDEO_PROMPT_WRITING_GUIDE_ref_en.md" -o "$dir/strict-ref-guide.md"
curl -fsSL "$cli/SKILL.md" -o "$dir/mmx-cli-h3-skill.md"
curl -fsSL "$cli/references/h3-video.md" -o "$dir/mmx-cli-h3-reference.md"
for page in api-reference/video-generation-v2-create pricing/overview api-reference/errorcode; do
  curl -fsSL --http1.1 "$docs/$page.md" -o "$dir/$(basename "$page").md"
done

echo "Saved to $dir:"
ls -1 "$dir"
