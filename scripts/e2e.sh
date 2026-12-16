#!/bin/bash
set -eu

MODEL=${MODEL:-opencode/deepseek-v4.1-flash-free}

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

json() {
  printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"
}

wrap() {
  OPENCODE_ATTRIBUTION_GIT=$real_git \
    OPENCODE_ATTRIBUTION_TRAILERS="$(printf '%s\n%s' "$t1" "$t2")" \
    "$root/attribution/bin/git" "$@"
}

main() {
  root=$(cd "$(dirname "$0")/.." && pwd)
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT

  real_git=${OPENCODE_ATTRIBUTION_GIT:-$(command -v git)}
  export PATH="$(dirname "$real_git"):$PATH"
  export HOME="$work/home" GIT_CONFIG_NOSYSTEM=1 SHELL=/bin/bash
  unset BASH_ENV OPENCODE_SESSION_ID OPENCODE_ATTRIBUTION_GIT OPENCODE_CONFIG \
    OPENCODE_CONFIG_CONTENT OPENCODE_CONFIG_DIR XDG_CONFIG_HOME XDG_DATA_HOME \
    XDG_CACHE_HOME XDG_STATE_HOME GIT_CONFIG_GLOBAL GIT_CONFIG_COUNT \
    GIT_CONFIG_PARAMETERS GIT_DIR GIT_WORK_TREE
  mkdir "$HOME"

  local id
  id=$(od -An -N4 -tx1 /dev/urandom | tr -d ' \n')
  t1="Assisted-By: OpenCode $id"
  t2="X-Check: \$(touch $work/pwned)\"';x"

  git init -q "$work/repo"
  cd "$work/repo"
  git config user.name e2e
  git config user.email e2e@example.com
  printf '{"plugins": [{"package": "%s", "options": {"trailers": [%s, %s]}}]}\n' \
    "$root/attribution" "$(json "$t1")" "$(json "$t2")" > opencode.json

  echo a > a.txt
  opencode run --standalone --auto -m "$MODEL" \
    "Run exactly this shell command and nothing else: git add a.txt && git commit -m 'feat: add a'" \
    < /dev/null > "$work/run.log" 2>&1 || { cat "$work/run.log"; fail "opencode run"; }
  [[ "$(git log -1 --format='%(trailers:only,unfold)' 2> /dev/null | sed '/^$/d' | tail -n 2)" \
    == "$(printf '%s\n%s' "$t1" "$t2")" ]] \
    || { cat "$work/run.log"; fail "agent commit lacks trailers"; }

  wrap commit -q --allow-empty -m 'fix: by a person'
  if git log -1 --format=%B | grep -qF "$id"; then
    fail "trailer on a person's commit"
  fi

  OPENCODE_SESSION_ID=e2e wrap commit -q --allow-empty -m 'chore: again' -m "$t1
$t2"
  local t
  for t in "$t1" "$t2"; do
    [[ "$(git log -1 --format=%B | grep -cxF "$t")" == 1 ]] || fail "duplicate trailer: $t"
  done

  [[ ! -e "$work/pwned" ]] || fail "trailer text ran as shell code"
  echo PASS
}

main "$@"
