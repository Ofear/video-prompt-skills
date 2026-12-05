# Video Prompt Skills

Two agent skills that help an AI coding agent (Claude Code, Codex, and similar) write good prompts
and API calls for AI video models.

| Skill | Model | What it helps with |
|---|---|---|
| [`h3-prompting/`](h3-prompting/) | MiniMax H3 (Hailuo 3.0) | Both official prompt styles, the v2 API (models, limits, roles, errors, prices), community tips with sources, and field lessons from real paid runs |
| [`seedance-prompting/`](seedance-prompting/) | ByteDance Seedance 2.5 / 2.0 | BytePlus ModelArk API, reference roles, timestamped beats, camera / light / audio wording, the real-face content policy, provider comparison, error codes |

Each skill is a folder with a `SKILL.md` file. The agent reads the short description at the top
and loads the skill when you ask for a matching task, for example "write an H3 prompt for this
shot list" or "turn this storyboard into a Seedance request".

## Install

Copy a skill folder into your agent's skills folder.

Claude Code:

```bash
mkdir -p ~/.claude/skills
cp -r h3-prompting seedance-prompting ~/.claude/skills/
```

Other agents that read `~/.agents/skills/`:

```bash
mkdir -p ~/.agents/skills
cp -r h3-prompting seedance-prompting ~/.agents/skills/
```

Start a new agent session after you copy, so it finds the new skills.

### Optional: MiniMax's own guides

`h3-prompting` summarizes MiniMax's official guides but does not include copies of them.
To download them next to the skill:

```bash
bash h3-prompting/scripts/fetch_official_guides.sh
```

## Status

- Facts were checked against the official docs in November 2026. Prices, limits and model IDs
  change often. Check the vendor docs before you spend money.
- These skills write prompts and plan API calls. They do not include API keys. Use your own key
  and never paste it into a prompt.
- Using real people's faces: follow each vendor's policy and get the people's consent.

## Author

Ofir Hadad
