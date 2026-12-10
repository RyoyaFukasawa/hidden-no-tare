#!/bin/bash
set -euo pipefail

SOURCE_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd "$SOURCE_DIR/../../../.." && pwd)

fail=0

need_bin() {
  local bin=$1
  if command -v "$bin" >/dev/null 2>&1; then
    printf 'ok %s %s\n' "$bin" "$(command -v "$bin")"
  else
    printf 'missing %s\n' "$bin"
    fail=1
  fi
}

need_file() {
  local path=$1
  if [ -f "$ROOT/$path" ]; then
    printf 'ok file %s\n' "$path"
  else
    printf 'missing file %s\n' "$path"
    fail=1
  fi
}

need_bin git
need_bin node
need_bin pnpm
need_bin npx
need_bin swift
need_bin swiftlint
need_bin realpath

if command -v node >/dev/null 2>&1; then
  printf 'node %s\n' "$(node -v)"
fi
if command -v pnpm >/dev/null 2>&1; then
  printf 'pnpm %s\n' "$(pnpm -v)"
fi
if command -v swift >/dev/null 2>&1; then
  swift --version
fi
if command -v swiftlint >/dev/null 2>&1; then
  printf 'swiftlint %s\n' "$(swiftlint version)"
fi

need_file implants/no-comments/package.json
need_file implants/no-comments/index.js
need_file implants/no-comments/no-comments.js
need_file implants/no-comments/README.md
need_file implants/no-comments-swift/.swiftlint.yml
need_file implants/no-comments-swift/README.md
need_file implants/pr-why/README.md
need_file implants/pr-why/pr-why.md
need_file implants/pr-why/skills/pr-why/SKILL.md
need_file implants/pr-why/skills/pr-why/related-prs.sh

printf 'root %s\n' "$ROOT"
exit "$fail"
