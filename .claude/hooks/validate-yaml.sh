#!/bin/sh
# PostToolUse hook: after Claude edits a YAML file, run `make validate`.
# Exit code 2 sends the errors back to Claude so it fixes them straight away.

file=$(jq -r '.tool_input.file_path // .tool_response.filePath // empty')

case "$file" in
  *.yml|*.yaml) ;;
  *) exit 0 ;;
esac

if ! output=$(make -s -C "$CLAUDE_PROJECT_DIR" validate 2>&1); then
  printf 'YAML validation failed after editing %s:\n%s\n' "$file" "$output" >&2
  exit 2
fi
