#!/usr/bin/env bash
# Prints the version the settings screen shows (#161): the number of the pull
# request whose merge is being built, such as 166. Any other commit, such as one
# of a branch that is not merged yet, has no such number: its short hash is
# printed instead.
#
# It reads GitHub's own "Merge pull request #166 from ..." and nothing else. A
# "(#165)" at the end of a title is the number of an issue here. Only the last
# commit is needed, so a shallow clone will do.
set -euo pipefail
cd "$(dirname "$0")/.."

subject=$(git log -1 --format=%s)
if [[ $subject =~ ^Merge\ pull\ request\ \#([0-9]+)\ from\  ]]; then
  echo "${BASH_REMATCH[1]}"
else
  git rev-parse HEAD | cut -c 1-7
fi
