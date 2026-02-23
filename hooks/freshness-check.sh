#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# project-context — Freshness Check
# Lightweight staleness detection for CLAUDE.md and AI_AGENT_GUIDE.md.
# Compares file modification times against key config files.
# Non-blocking (informational only).
#
# Exit code: always 0 (never blocks)
# ─────────────────────────────────────────────────────────────────────────────
set -euo pipefail

PROJECT_DIR="${PWD}"
STALE_REASONS=()
STATUS="FRESH"

# ─────────────────────────────────────────────────────────────────────────────
# Helper: get file modification time (seconds since epoch)
# ─────────────────────────────────────────────────────────────────────────────
get_mtime() {
  if [ -f "$1" ]; then
    stat -f %m "$1" 2>/dev/null || stat -c %Y "$1" 2>/dev/null || echo 0
  else
    echo 0
  fi
}

# ─────────────────────────────────────────────────────────────────────────────
# Check if CLAUDE.md exists
# ─────────────────────────────────────────────────────────────────────────────
CLAUDE_MD="$PROJECT_DIR/CLAUDE.md"
GUIDE_MD="$PROJECT_DIR/docs/AI_AGENT_GUIDE.md"

if [ ! -f "$CLAUDE_MD" ] && [ ! -f "$GUIDE_MD" ]; then
  cat <<EOF
{
  "additionalContext": "Project Context — NO DOCS\nNo CLAUDE.md or AI_AGENT_GUIDE.md found.\nRun /context-init to generate AI documentation for this project."
}
EOF
  exit 0
fi

if [ ! -f "$CLAUDE_MD" ]; then
  STALE_REASONS+=("CLAUDE.md is missing (only AI_AGENT_GUIDE.md exists)")
  STATUS="STALE"
fi

if [ ! -f "$GUIDE_MD" ]; then
  STALE_REASONS+=("docs/AI_AGENT_GUIDE.md is missing (only CLAUDE.md exists)")
  STATUS="STALE"
fi

# ─────────────────────────────────────────────────────────────────────────────
# Compare modification times
# ─────────────────────────────────────────────────────────────────────────────
CLAUDE_MTIME=$(get_mtime "$CLAUDE_MD")
PKG_MTIME=$(get_mtime "$PROJECT_DIR/package.json")
WRANGLER_MTIME=$(get_mtime "$PROJECT_DIR/wrangler.toml")
WRANGLER_JSONC_MTIME=$(get_mtime "$PROJECT_DIR/wrangler.jsonc")
TSCONFIG_MTIME=$(get_mtime "$PROJECT_DIR/tsconfig.json")

# Check package.json freshness
if [ "$PKG_MTIME" -gt "$CLAUDE_MTIME" ] 2>/dev/null; then
  STALE_REASONS+=("package.json modified after CLAUDE.md")
  if [ "$STATUS" = "FRESH" ]; then STATUS="SLIGHTLY_STALE"; fi
fi

# Check wrangler.toml freshness
if [ "$WRANGLER_MTIME" -gt "$CLAUDE_MTIME" ] 2>/dev/null; then
  STALE_REASONS+=("wrangler.toml modified after CLAUDE.md")
  STATUS="STALE"
fi

# Check wrangler.jsonc freshness
if [ "$WRANGLER_JSONC_MTIME" -gt "$CLAUDE_MTIME" ] 2>/dev/null; then
  STALE_REASONS+=("wrangler.jsonc modified after CLAUDE.md")
  STATUS="STALE"
fi

# Check tsconfig freshness
if [ "$TSCONFIG_MTIME" -gt "$CLAUDE_MTIME" ] 2>/dev/null; then
  STALE_REASONS+=("tsconfig.json modified after CLAUDE.md")
  if [ "$STATUS" = "FRESH" ]; then STATUS="SLIGHTLY_STALE"; fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Check age threshold (14 days)
# ─────────────────────────────────────────────────────────────────────────────
NOW=$(date +%s)
FOURTEEN_DAYS=$((14 * 24 * 60 * 60))

if [ "$CLAUDE_MTIME" -gt 0 ] 2>/dev/null; then
  AGE=$(( NOW - CLAUDE_MTIME ))
  if [ "$AGE" -gt "$FOURTEEN_DAYS" ]; then
    DAYS_OLD=$(( AGE / 86400 ))
    STALE_REASONS+=("CLAUDE.md is ${DAYS_OLD} days old")
    if [ "$STATUS" != "STALE" ]; then STATUS="SLIGHTLY_STALE"; fi
  fi
fi

# ─────────────────────────────────────────────────────────────────────────────
# Build output
# ─────────────────────────────────────────────────────────────────────────────
if [ ${#STALE_REASONS[@]} -eq 0 ]; then
  cat <<EOF
{
  "additionalContext": "Project Context — FRESH\nDocumentation is up to date with project state."
}
EOF
else
  DETAILS=""
  for reason in "${STALE_REASONS[@]}"; do
    DETAILS="${DETAILS}\n  - ${reason}"
  done

  if [ "$STATUS" = "STALE" ]; then
    SUGGESTION="Run /context-sync to update."
  else
    SUGGESTION="Consider running /context-sync to refresh."
  fi

  cat <<EOF
{
  "additionalContext": "Project Context — ${STATUS}\nDocumentation may be outdated:${DETAILS}\n${SUGGESTION}"
}
EOF
fi

exit 0
