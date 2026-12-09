#!/bin/sh
# Runs when Claude ends its turn, so YAML changed by any tool (Bash included) is validated.
# Exit code 2 keeps Claude working and feeds the errors back.

cd "$CLAUDE_PROJECT_DIR" || exit 0

[ -n "$(git status --porcelain -- '*.yml' '*.yaml')" ] || exit 0

if ! output=$(make -s validate 2>&1); then
  printf 'YAML validation failed for uncommitted changes:\n%s\n' "$output" >&2
  exit 2
fi
