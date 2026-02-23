---
name: Staleness Detection
description: This skill activates when checking if project documentation is up to date, determining when docs need refresh, or diagnosing why a freshness warning was triggered. Use when user mentions "stale docs", "outdated documentation", "freshness check", "context-sync", or when the session-start hook reports stale documentation.
version: 1.0.0
---

# Staleness Detection Rules

How to determine when CLAUDE.md and AI_AGENT_GUIDE.md are out of date and need a `/context-sync`.

## Detection Signals

Documentation is considered **stale** when any of these conditions are true:

### Signal 1: Dependency Changes

**Check:** Compare `package.json` modified time against CLAUDE.md modified time.

**Trigger conditions:**
- New production dependency added (not in CLAUDE.md Tech Stack)
- Production dependency removed (still listed in CLAUDE.md)
- Major version bump of a key framework (React, Next.js, Vite, Hono, etc.)

**Ignore:**
- Patch version bumps
- Dev dependency changes (unless test framework changes)
- `package-lock.json` changes alone

### Signal 2: Route/Endpoint Changes

**Check:** Scan for new or removed API route files.

**Trigger conditions:**
- New `src/app/api/*/route.ts` file (Next.js)
- New route handler in Hono app
- Removed endpoint file that's still documented
- New route directory created

**Detection method:**
```bash
# Count API route files
find src/app/api -name "route.ts" 2>/dev/null | wc -l
# Compare against endpoints listed in CLAUDE.md
```

### Signal 3: Wrangler Binding Changes

**Check:** Compare `wrangler.toml` modified time against CLAUDE.md.

**Trigger conditions:**
- New KV namespace binding
- New R2 bucket binding
- New D1 database binding
- New Durable Object binding
- New environment variable or secret reference
- Changed compatibility_date

### Signal 4: Script Changes

**Check:** Compare npm scripts in `package.json` against documented commands.

**Trigger conditions:**
- New npm script added
- Script command changed
- Script removed

### Signal 5: Directory Structure Changes

**Check:** Scan for new top-level source directories.

**Trigger conditions:**
- New directory under `src/` that isn't documented
- Removed directory that's still in the structure diagram

### Signal 6: Environment Variable Changes

**Check:** Scan for new env var usage in source code.

**Trigger conditions:**
- New `process.env.X` or `env.X` reference not in docs
- New `.env.example` entry not documented
- Removed env var still documented

### Signal 7: Time-Based Threshold

**Check:** How old is the documentation?

**Trigger:** CLAUDE.md or AI_AGENT_GUIDE.md not updated in 14+ days while `package.json` or source files have been modified.

## Severity Levels

| Level | Meaning | Action |
|-------|---------|--------|
| **FRESH** | Docs match project state | No action needed |
| **SLIGHTLY_STALE** | Minor drift (new script, patch versions) | Suggest `/context-sync` |
| **STALE** | Significant drift (new deps, routes, bindings) | Warn and recommend `/context-sync` |
| **VERY_STALE** | Major drift (missing sections, wrong project type) | Strongly recommend `/context-init` |

## Lightweight vs Deep Check

### Lightweight (SessionStart hook)

The freshness-check.sh hook performs a fast check using file modification times only:

```bash
# Compare mod times
CLAUDE_MTIME=$(stat -f %m CLAUDE.md 2>/dev/null || echo 0)
PKG_MTIME=$(stat -f %m package.json 2>/dev/null || echo 0)
WRANGLER_MTIME=$(stat -f %m wrangler.toml 2>/dev/null || echo 0)

# If config files are newer than docs, flag as potentially stale
```

This is fast (< 1 second) and runs every session.

### Deep Check (/context-sync)

The full sync reads file contents and compares:
- Listed deps vs actual deps
- Listed endpoints vs actual route files
- Listed scripts vs actual scripts
- Listed bindings vs actual wrangler config

This takes 5-15 seconds and runs on demand.

## Integration with cicd-standards

The cicd-standards plugin's session-audit already checks for CLAUDE.md and AI_AGENT_GUIDE.md existence. The project-context plugin extends this by checking **freshness**, not just existence.

When both plugins are installed:
- cicd-standards reports: "CLAUDE.md: present" or "No CLAUDE.md"
- project-context reports: "CLAUDE.md: stale (package.json changed 3 days ago)"

## Freshness Check Output

The SessionStart hook produces:

```json
{
  "additionalContext": "Project Context — [FRESH|STALE] ...\n\n[details about what's stale]"
}
```

Examples:

**Fresh:**
```
Project Context — FRESH
Documentation is up to date with project state.
```

**Stale:**
```
Project Context — STALE
CLAUDE.md may be outdated:
  - package.json modified 3 days after CLAUDE.md
  - wrangler.toml modified 1 day after CLAUDE.md
Run /context-sync to update.
```

**Missing:**
```
Project Context — NO DOCS
No CLAUDE.md found. Run /context-init to generate.
```
