#!/usr/bin/env bash
# Runs gs-game's visual judge on this pack's weapons (gs-game docs/visual-judge-brief.md): a GPU capture of tools/visual_qa.gd on
# staging02/staging (the driver routes it through gpu.sh, and heavy when no box takes it), then 3 consecutive fresh judges. Run it as gamedev from the checkout or a ~/wt worktree (the addon links
# must exist):
#   bash tools/visual_judge.sh [--only bow,longsword] [--clips swing,block] [--out DIR] [-- extra judge args]
# Exit 0 = production ready (3 clean passes, audit agrees); 1 = defects in <out>/verdict.json: fix the weapon at its source, rerun.
# Post with nightly assets verdict --file (CLAUDE.md "Visual judge"). Never write or edit verdict.json by hand.
set -euo pipefail
cd "$(dirname "$0")/.."
only= clips= out=screenshots/judge
while (($#)); do
  case $1 in
    --only) only=$2; shift 2 ;;
    --clips) clips=$2; shift 2 ;;
    --out) out=$2; shift 2 ;;
    --) shift; break ;;
    *) echo "visual_judge.sh: unknown argument $1" >&2; exit 2 ;;
  esac
done
cap="bash addons/gs_game/tools/gs_game_visual_qa.sh --shot tools/visual_qa_shot.sh --out screenshots/visual_qa --fresh ${only:-all} --no-report"
cap+=" --${only:+ --only $only}${clips:+ --clips $clips}"  # after --: the capture script's own filter
args=(--capture "$cap" --clips screenshots/visual_qa --out "$out" --subject "zz-medieval-weapons")
[[ -z $only ]] || args+=(--only "$only")
[[ -z $clips ]] || args+=(--anims "$clips")
exec bash addons/gs_game/tools/gs_game_visual_judge.sh "${args[@]}" "$@"
