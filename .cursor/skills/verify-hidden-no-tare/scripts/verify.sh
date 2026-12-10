#!/bin/bash
set -euo pipefail

export DISABLE_TELEMETRY=1
export DO_NOT_TRACK=1
export GIT_TERMINAL_PROMPT=0

SOURCE_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd "$SOURCE_DIR/../../../.." && pwd)
RUN_ID=${RUN_ID:-$(date -u +%Y%m%dT%H%M%SZ)-$$}
EVIDENCE=${EVIDENCE:-$ROOT/.cursor/skills/verify-hidden-no-tare/evidence/$RUN_ID}
SAMPLE=${SAMPLE:-/tmp/verify-hidden-no-tare-$RUN_ID}
MESSAGE='コメントは禁止です。回避策を説明したくなったら、まず症状を再現して根本原因を直してください。'
GITHUB_SPEC='github:RyoyaFukasawa/hidden-no-tare#path:/implants/no-comments'
REMOTE_CONFIG='https://raw.githubusercontent.com/RyoyaFukasawa/hidden-no-tare/main/implants/no-comments-swift/.swiftlint.yml'
SKILL_SOURCE='RyoyaFukasawa/hidden-no-tare'

fail=0

cleanup() {
  if [ -n "${SAMPLE:-}" ] && [ -d "$SAMPLE" ]; then
    rm -rf "$SAMPLE"
  fi
}
trap cleanup EXIT

mkdir -p "$EVIDENCE"
: >"$EVIDENCE/summary.txt"

note() {
  printf '%s\n' "$*" | tee -a "$EVIDENCE/summary.txt"
}

mark_pass() {
  note "PASS $*"
}

mark_fail() {
  note "FAIL $*"
  fail=1
}

record() {
  local name=$1
  shift
  {
    printf 'cwd %q\n' "$PWD"
    printf '%q ' "$@"
    printf '\n'
  } >"$EVIDENCE/$name.command"
  set +e
  "$@" >"$EVIDENCE/$name.stdout" 2>"$EVIDENCE/$name.stderr"
  local status=$?
  set -e
  printf '%s\n' "$status" >"$EVIDENCE/$name.exit"
}

exit_of() {
  tr -d '[:space:]' <"$EVIDENCE/$1.exit"
}

outputs_have_message() {
  cat "$EVIDENCE/$1.stdout" "$EVIDENCE/$1.stderr" | grep -F -q -- "$MESSAGE"
}

require_exit() {
  local name=$1
  local expected=$2
  local code
  code=$(exit_of "$name")
  if [ "$code" = "$expected" ]; then
    mark_pass "$name exit $code"
  else
    mark_fail "$name exit $code expected $expected"
  fi
}

require_forbidden() {
  local name=$1
  local code
  code=$(exit_of "$name")
  if [ "$code" = 0 ]; then
    mark_fail "$name exit 0"
  else
    mark_pass "$name exit $code"
  fi
  if outputs_have_message "$name"; then
    mark_pass "$name message"
  else
    mark_fail "$name message missing"
  fi
}

require_clean() {
  local name=$1
  local code
  code=$(exit_of "$name")
  if [ "$code" = 0 ]; then
    mark_pass "$name exit 0"
  else
    mark_fail "$name exit $code"
  fi
  if outputs_have_message "$name"; then
    mark_fail "$name message present"
  else
    mark_pass "$name no message"
  fi
}

write_js_package() {
  local name=$1
  cat >package.json <<EOF
{
  "name": "$name",
  "private": true
}
EOF
  cp package.json "$EVIDENCE/$name-package.json"
  cat >eslint.config.mjs <<'EOF'
import noComments from "eslint-plugin-no-comments";

export default [
  {
    plugins: {
      "no-comments": noComments,
    },
    rules: {
      "no-comments/no-comments": "error",
    },
  },
];
EOF
  mkdir -p src
  cat >src/commented.js <<'EOF'
// 残った
const value = 1;
/* 残った */
EOF
  cat >src/clean.js <<'EOF'
const value = 1;
const text = "// コメント";
const block = "/* も */";
EOF
  cp eslint.config.mjs "$EVIDENCE/$name-eslint.config.mjs"
  cp src/commented.js "$EVIDENCE/$name-commented.js"
  cp src/clean.js "$EVIDENCE/$name-clean.js"
}

write_swift_sources() {
  cat >Forbidden.swift <<'EOF'
// 残った
let value = 1
EOF
  cat >Clean.swift <<'EOF'
let value = 1
let url = "https://example.com/a"

func greet(name: String) -> String {
    return name
}
EOF
}

record doctor "$SOURCE_DIR/doctor.sh"
require_exit doctor 0
if [ "$(exit_of doctor)" != 0 ]; then
  note "result: fail"
  printf 'evidence %s\n' "$EVIDENCE"
  exit 1
fi

if git -C "$ROOT" diff --quiet origin/main -- implants/no-comments implants/no-comments-swift implants/pr-why; then
  SOURCE=readme
else
  SOURCE=checkout
fi
{
  printf 'source=%s\n' "$SOURCE"
  printf 'head=%s\n' "$(git -C "$ROOT" rev-parse HEAD)"
  git -C "$ROOT" diff --stat origin/main -- implants/no-comments implants/no-comments-swift implants/pr-why || true
} >"$EVIDENCE/source.txt"
note "source $SOURCE"

mkdir -p "$SAMPLE/no-comments" "$SAMPLE/no-comments-eslint10" "$SAMPLE/swift-local" "$SAMPLE/swift-remote" "$SAMPLE/pr-why"

pushd "$SAMPLE/no-comments" >/dev/null
write_js_package no-comments
if [ "$SOURCE" = readme ]; then
  record no-comments-add pnpm add -D "$GITHUB_SPEC"
else
  record no-comments-add pnpm add -D "git+file://${ROOT}#path:/implants/no-comments"
fi
record no-comments-list pnpm list --depth 1
record no-comments-forbidden pnpm exec eslint src/commented.js
record no-comments-clean pnpm exec eslint src/clean.js
popd >/dev/null
require_exit no-comments-add 0
require_forbidden no-comments-forbidden
require_clean no-comments-clean

pushd "$SAMPLE/no-comments-eslint10" >/dev/null
write_js_package no-comments-eslint10
if [ "$SOURCE" = readme ]; then
  record no-comments-eslint10-add pnpm add -D "$GITHUB_SPEC" eslint@10
else
  record no-comments-eslint10-add pnpm add -D "git+file://${ROOT}#path:/implants/no-comments" eslint@10
fi
record no-comments-eslint10-list pnpm list --depth 1
record no-comments-eslint10-forbidden pnpm exec eslint src/commented.js
record no-comments-eslint10-clean pnpm exec eslint src/clean.js
popd >/dev/null
require_exit no-comments-eslint10-add 0
require_forbidden no-comments-eslint10-forbidden
require_clean no-comments-eslint10-clean
if cat "$EVIDENCE/no-comments-eslint10-add.stdout" "$EVIDENCE/no-comments-eslint10-add.stderr" | grep -F -q 'unmet peer eslint@^9.0.0'; then
  note "NOTE no-comments eslint10 unmet peer recorded"
else
  note "NOTE no-comments eslint10 peer warning absent"
fi

pushd "$SAMPLE/swift-local" >/dev/null
write_swift_sources
rel=$(realpath --relative-to "$SAMPLE/swift-local" "$ROOT/implants/no-comments-swift/.swiftlint.yml")
printf 'parent_config: %s\n' "$rel" >.swiftlint.yml
cp .swiftlint.yml "$EVIDENCE/swift-local.swiftlint.yml"
cp Forbidden.swift "$EVIDENCE/swift-local-Forbidden.swift"
cp Clean.swift "$EVIDENCE/swift-local-Clean.swift"
record swift-local-forbidden swiftlint lint --config .swiftlint.yml Forbidden.swift --no-cache
record swift-local-clean swiftlint lint --config .swiftlint.yml Clean.swift --no-cache
popd >/dev/null
require_forbidden swift-local-forbidden
require_clean swift-local-clean

if [ "$SOURCE" = readme ]; then
  pushd "$SAMPLE/swift-remote" >/dev/null
  write_swift_sources
  cat >.swiftlint.yml <<EOF
parent_config: $REMOTE_CONFIG
remote_timeout: 10
remote_timeout_if_cached: 10
EOF
  cp .swiftlint.yml "$EVIDENCE/swift-remote.swiftlint.yml"
  record swift-remote-forbidden swiftlint lint --config .swiftlint.yml Forbidden.swift --no-cache
  record swift-remote-clean swiftlint lint --config .swiftlint.yml Clean.swift --no-cache
  {
    printf 'gitignore:\n'
    cat .gitignore
    printf '\ncache:\n'
    find .swiftlint -type f
  } >"$EVIDENCE/swift-remote-side-effects.txt"
  popd >/dev/null
  require_forbidden swift-remote-forbidden
  require_clean swift-remote-clean
  if [ -f "$SAMPLE/swift-remote/.gitignore" ] && grep -F -q '.swiftlint/RemoteConfigCache' "$SAMPLE/swift-remote/.gitignore" && [ -d "$SAMPLE/swift-remote/.swiftlint/RemoteConfigCache/v1" ]; then
    mark_pass "swift-remote cache and gitignore"
  else
    mark_fail "swift-remote cache and gitignore"
  fi
else
  note "SKIP swift-remote checkout differs from origin/main"
  mark_fail "swift-remote not run"
fi

pushd "$SAMPLE/pr-why" >/dev/null
record pr-why-init git init -b main
record pr-why-config-email git config user.email verify@example.invalid
record pr-why-config-name git config user.name verify
record pr-why-config-sign git config commit.gpgsign false
printf 'seed\n' >README.md
record pr-why-seed git add README.md
record pr-why-seed-commit git commit -m init
record pr-why-branch-old git checkout -b old-decision
printf 'keep this decision\n' >decision.txt
record pr-why-add-decision git add decision.txt
record pr-why-old-commit env GIT_AUTHOR_DATE=2020-01-15T00:00:00Z GIT_COMMITTER_DATE=2020-01-15T00:00:00Z git commit -m "record the old decision"
record pr-why-checkout-main git checkout main
record pr-why-merge git merge --no-ff old-decision -m "Merge pull request #7 from example/old-decision"
record pr-why-origin git update-ref refs/remotes/origin/main HEAD
record pr-why-old-date git log -1 --format=%cI old-decision
record pr-why-branch-add git checkout -b add-only
printf 'added only\n' >>decision.txt
record pr-why-stage-add git add decision.txt
record pr-why-commit-add git commit -m "add a line"
record pr-why-back-main git checkout main
record pr-why-branch-rewrite git checkout -b rewrite
printf 'replaced the decision\n' >decision.txt
record pr-why-stage-rewrite git add decision.txt
record pr-why-commit-rewrite git commit -m "change the old decision"
record pr-why-back-main-2 git checkout main
if [ "$SOURCE" = readme ]; then
  record pr-why-skills npx --yes skills add "$SKILL_SOURCE" --skill pr-why -a cursor -y
else
  record pr-why-skills npx --yes skills add "$ROOT" --skill pr-why -a cursor -y
fi
cp "$ROOT/implants/pr-why/pr-why.md" AGENTS.md
cp AGENTS.md "$EVIDENCE/pr-why-AGENTS.md"
record pr-why-graph git log --oneline --graph --all
record pr-why-use-add git checkout add-only
record pr-why-add-only .agents/skills/pr-why/related-prs.sh origin/main
record pr-why-use-rewrite git checkout rewrite
record pr-why-rewrite .agents/skills/pr-why/related-prs.sh origin/main
popd >/dev/null

require_exit pr-why-skills 0
require_exit pr-why-add-only 0
require_exit pr-why-rewrite 0
require_exit pr-why-old-commit 0
if [ -x "$SAMPLE/pr-why/.agents/skills/pr-why/related-prs.sh" ]; then
  mark_pass "pr-why script installed"
else
  mark_fail "pr-why script installed"
fi
if cmp -s "$ROOT/implants/pr-why/pr-why.md" "$SAMPLE/pr-why/AGENTS.md"; then
  mark_pass "pr-why AGENTS.md"
else
  mark_fail "pr-why AGENTS.md"
fi
if [ ! -s "$EVIDENCE/pr-why-add-only.stdout" ] && [ ! -s "$EVIDENCE/pr-why-add-only.stderr" ]; then
  mark_pass "pr-why add-only empty"
else
  mark_fail "pr-why add-only empty"
fi
if grep -F -q 'Merge pull request #7 from example/old-decision' "$EVIDENCE/pr-why-rewrite.stdout"; then
  mark_pass "pr-why rewrite prints #7"
else
  mark_fail "pr-why rewrite prints #7"
fi
if grep -F -q '2020-01-15' "$EVIDENCE/pr-why-old-date.stdout"; then
  mark_pass "pr-why old decision date"
else
  mark_fail "pr-why old decision date"
fi

implant_result() {
  local id=$1
  local pattern=$2
  if grep -E -q "$pattern" "$EVIDENCE/summary.txt"; then
    printf '%s: fail\n' "$id"
  else
    printf '%s: pass\n' "$id"
  fi
}

{
  implant_result no-comments '^FAIL no-comments'
  implant_result no-comments-swift '^FAIL swift-'
  implant_result pr-why '^FAIL pr-why'
} | tee -a "$EVIDENCE/summary.txt"

if [ "$fail" -eq 0 ]; then
  note "result: pass"
else
  note "result: fail"
fi

cleanup
trap - EXIT
if [ -d "$SAMPLE" ]; then
  note "FAIL cleanup sample remains"
  fail=1
fi
if [ ! -f "$EVIDENCE/summary.txt" ] || [ ! -f "$EVIDENCE/no-comments-forbidden.exit" ] || [ ! -f "$EVIDENCE/swift-local-forbidden.exit" ] || [ ! -f "$EVIDENCE/pr-why-rewrite.exit" ]; then
  printf 'FAIL evidence missing after cleanup\n' | tee -a "$EVIDENCE/summary.txt"
  fail=1
fi

printf 'evidence %s\n' "$EVIDENCE"
exit "$fail"
