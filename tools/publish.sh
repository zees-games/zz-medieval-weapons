#!/bin/bash
# Publishes this pack to the gs-cloud CDN. Linked addons and README art stay out.
# Give --lock a file outside the repo: content.lock.json here pins no pack (a whole-repo pack mounted into assets crashed FC on 2026-12-09); it only lists "remove" paths the old pin left behind.
#   tools/publish.sh VERSION [extra publish_pack.sh flags, e.g. --token-file F --dry-run]
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
V=${1:?usage: tools/publish.sh VERSION [flags]}; shift
exec "$HERE/../gs-cloud/tools/publish_pack.sh" publish --source "$HERE" --id zz-medieval-weapons --version "$V" \
    --exclude-dir addons --exclude-dir examples --exclude-dir tools --exclude-dir screenshots --exclude-dir docs --exclude-dir art-src --exclude-dir reports \
    --lock "$HERE/content.lock.json" "$@"
