#!/usr/bin/env bash
#
# Copies the agent skill, skills/lpdf/, and the LICENSE from lpdfio/lpdf at a ref (a release tag, or a branch or a
# tag for a dry run) over this checkout, and stages them. A sparse clone takes the folder and the files at the root
# alone. A file the skill no longer has is removed with it.
#
# Usage: scripts/copy-skill.sh <core-ref>
set -euo pipefail

ref=${1:?usage: copy-skill.sh <core-ref>}
core="${RUNNER_TEMP:-$(mktemp -d)}/core"

rm -rf "$core"
git clone --quiet --depth 1 --branch "$ref" --filter=blob:none --sparse https://github.com/lpdfio/lpdf.git "$core"
git -C "$core" sparse-checkout set skills/lpdf

if [ ! -f "$core/skills/lpdf/SKILL.md" ] || [ ! -f "$core/LICENSE" ]; then
    echo "::error::lpdfio/lpdf at $ref has no skills/lpdf/SKILL.md or no LICENSE"
    exit 1
fi

rm -rf skills/lpdf
mkdir -p skills
cp -R "$core/skills/lpdf" skills/
cp "$core/LICENSE" LICENSE
git add -A skills LICENSE
echo "The skill and the LICENSE of lpdfio/lpdf at $ref, against main:"
git diff --cached --stat
