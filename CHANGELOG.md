# Changelog

## 1.0.0 — 2026-02-22

### Added

- `/context-init` command — Generate CLAUDE.md and AI_AGENT_GUIDE.md from project analysis
- `/context-sync` command — Incrementally update docs when project changes
- `context-scanner` agent — Deep project structure analysis
- `doc-writer` agent — Documentation generation and patching
- `claude-md-templates` skill — Templates for all 7 project types
- `staleness-detection` skill — Freshness rules and detection signals
- SessionStart hook — Lightweight freshness check every session
- Support for React+Vite, Next.js, Hono, Pages, DO, R2, and Generic project types
