#!/usr/bin/env bash
# On-box visual QA capture: gs-game's shot tool runs tools/visual_qa.gd (gs-game docs/visual-qa.md). Normally started by the
# driver or tools/visual_judge.sh:
#   bash addons/gs_game/tools/gs_game_visual_qa.sh --shot tools/visual_qa_shot.sh -- [--only bow] [--clips idle,swing]
exec bash "$(dirname "$0")/../addons/gs_game/tools/gs_game_visual_qa_shot.sh" --script tools/visual_qa.gd -- "$@"
