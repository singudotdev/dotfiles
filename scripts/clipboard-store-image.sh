#!/bin/bash
# cliphist store for images, run by `wl-paste --type image --watch`: stores the
# new image, then drops all but the newest MAX_IMAGES images from the history
# so screenshots don't bloat the db. The overall limit is in cliphist/config.
set -euo pipefail

MAX_IMAGES=10

cliphist store
cliphist list | grep -P '^\d+\t\[\[ binary data ' | tail -n +$((MAX_IMAGES + 1)) | cliphist delete || true
