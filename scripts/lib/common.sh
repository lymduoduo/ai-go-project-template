#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
AI_RUN_DIR="$PROJECT_ROOT/.ai-run"
PROMPT_DIR="$AI_RUN_DIR/prompts"
RESULT_DIR="$AI_RUN_DIR/results"

mkdir -p "$PROMPT_DIR" "$RESULT_DIR"

slugify() {
  python3 - <<'PY' "$1"
import re, sys
s = sys.argv[1].strip().lower()
s = re.sub(r"[^\w\s-]", "", s, flags=re.U)
s = re.sub(r"[\s_]+", "-", s)
s = re.sub(r"-+", "-", s).strip("-")
print(s or "feature")
PY
}

timestamp() {
  date +"%Y%m%d-%H%M%S"
}

ensure_structure() {
  mkdir -p "$PROJECT_ROOT/.ai/agents"
  mkdir -p "$PROJECT_ROOT/.ai/context"
  mkdir -p "$PROJECT_ROOT/openspec/project"
  mkdir -p "$PROJECT_ROOT/openspec/specs"
}

ensure_spec() {
  local feature="$1"
  local dir="$PROJECT_ROOT/openspec/specs/$feature"
  mkdir -p "$dir"
  [[ -f "$dir/requirements.md" ]] || cat > "$dir/requirements.md" <<'EOF'
# Requirements

## Background

## Goal

## Non-goals

## Acceptance Criteria
EOF
  [[ -f "$dir/design.md" ]] || cat > "$dir/design.md" <<'EOF'
# Design

## Current State

## Problem Analysis

## Final Design

## Risks

## Testing Strategy
EOF
  [[ -f "$dir/tasks.md" ]] || cat > "$dir/tasks.md" <<'EOF'
# Tasks

## Task 1

## Task 2
EOF
  [[ -f "$dir/validation.md" ]] || cat > "$dir/validation.md" <<'EOF'
# Validation
EOF
  [[ -f "$dir/archive.md" ]] || cat > "$dir/archive.md" <<'EOF'
# Archive
EOF
}

collect_git_diff() {
  git -C "$PROJECT_ROOT" diff -- . > "$RESULT_DIR/git.diff" || true
}

run_tests() {
  local test_cmd="${TEST_CMD:-go test ./... -v}"
  echo "[INFO] Running tests: $test_cmd"
  (
    cd "$PROJECT_ROOT"
    bash -lc "$test_cmd"
  ) | tee "$RESULT_DIR/test-output.txt"
}
