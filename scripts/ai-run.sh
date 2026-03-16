#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT_DIR/scripts/lib/common.sh"

ACTION="${1:-}"
REQ="${2:-}"
NAME="${3:-}"

if [[ -z "$ACTION" ]]; then
  echo "Usage: bash scripts/ai-run.sh <init|spec|design|implement|review|validate> [req] [name]"
  exit 1
fi

write_prompt() {
  local template="$1"
  local feature="$2"
  local req="$3"
  local out="$4"
  python3 "$ROOT_DIR/scripts/render_prompt.py" "$template" "$feature" "$req" > "$out"
}

do_init() {
  ensure_structure
  echo "[OK] project AI structure initialized"
}

do_spec() {
  ensure_structure
  local feature="$NAME"
  if [[ -z "$feature" ]]; then
    feature="$(slugify "$REQ")"
  fi
  ensure_spec "$feature"
  echo "$feature" > "$RESULT_DIR/last_feature.txt"
  local prompt_file="$PROMPT_DIR/$(timestamp)-${feature}-claude-spec.md"
  write_prompt "$ROOT_DIR/.ai/agents/claude-spec.md" "$feature" "$REQ" "$prompt_file"
  echo "[OK] spec initialized: $feature"
  echo "[INFO] Claude spec prompt: $prompt_file"
}

do_design() {
  local feature="$NAME"
  [[ -n "$feature" ]] || feature="$(cat "$RESULT_DIR/last_feature.txt")"
  local prompt_file="$PROMPT_DIR/$(timestamp)-${feature}-claude-design.md"
  write_prompt "$ROOT_DIR/.ai/agents/claude-design.md" "$feature" "$REQ" "$prompt_file"
  echo "[INFO] Claude design prompt: $prompt_file"
}

do_implement() {
  local feature="$NAME"
  [[ -n "$feature" ]] || feature="$(cat "$RESULT_DIR/last_feature.txt")"
  local prompt_file="$PROMPT_DIR/$(timestamp)-${feature}-codex-implement.md"
  write_prompt "$ROOT_DIR/.ai/agents/codex-implement.md" "$feature" "$REQ" "$prompt_file"
  echo "[INFO] Codex implement prompt: $prompt_file"
}

do_review() {
  local feature="$NAME"
  [[ -n "$feature" ]] || feature="$(cat "$RESULT_DIR/last_feature.txt")"
  collect_git_diff
  run_tests || true
  local prompt_file="$PROMPT_DIR/$(timestamp)-${feature}-claude-review.md"
  write_prompt "$ROOT_DIR/.ai/agents/claude-review.md" "$feature" "$REQ" "$prompt_file"
  echo "[INFO] Claude review prompt: $prompt_file"
}

do_validate() {
  local feature="$NAME"
  [[ -n "$feature" ]] || feature="$(cat "$RESULT_DIR/last_feature.txt")"
  collect_git_diff
  local prompt_file="$PROMPT_DIR/$(timestamp)-${feature}-claude-validate.md"
  write_prompt "$ROOT_DIR/.ai/agents/claude-review.md" "$feature" "$REQ" "$prompt_file"
  echo "[INFO] Claude validate prompt: $prompt_file"
}

case "$ACTION" in
  init) do_init ;;
  spec) do_spec ;;
  design) do_design ;;
  implement) do_implement ;;
  review) do_review ;;
  validate) do_validate ;;
  *)
    echo "[ERROR] unsupported action: $ACTION"
    exit 1
    ;;
esac
