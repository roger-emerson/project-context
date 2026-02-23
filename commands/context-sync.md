---
name: context-sync
description: Update existing CLAUDE.md and AI_AGENT_GUIDE.md when project structure changes
argument-hint: "[--full]"
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Glob
  - Grep
  - Task
  - AskUserQuestion
---

# Context Sync

Incrementally update AI documentation to reflect current project state. Unlike `/context-init` which regenerates from scratch, sync compares existing docs against the project and patches only what changed.

## What This Command Does

1. **Reads** existing CLAUDE.md and AI_AGENT_GUIDE.md
2. **Scans** current project state for changes since docs were last updated
3. **Diffs** documentation against current state to find stale sections
4. **Patches** only the sections that need updating
5. **Reports** what was changed and why

If `--full` is passed, regenerates completely (same as `/context-init`).

## Implementation Steps

### Step 1: Check Existing Documentation

Read both documentation files. If either is missing, suggest running `/context-init` instead:

```bash
# Check existence
test -f CLAUDE.md && echo "CLAUDE.md exists" || echo "CLAUDE.md missing"
test -f docs/AI_AGENT_GUIDE.md && echo "Guide exists" || echo "Guide missing"
```

If both are missing, redirect:
> No documentation found. Run `/context-init` to generate from scratch.

### Step 2: Detect Changes

Dispatch the context-scanner agent for a lightweight scan focused on changes:

```
Task with subagent_type="project-context:context-scanner"
Description: "Scan for project changes since last doc update"
Prompt: "Compare current project state against existing CLAUDE.md. Focus on: new/removed dependencies in package.json, new/removed routes or API endpoints, changed npm scripts, new environment variables, wrangler.toml binding changes, new directories or major file additions."
```

### Step 3: Identify Stale Sections

Compare scanner results against existing docs. Flag sections that are outdated:

- **Tech Stack**: New or removed dependencies
- **API Endpoints**: New routes, removed endpoints
- **Commands**: Changed npm scripts
- **Project Structure**: New directories
- **Environment Variables**: New bindings or env vars
- **Color Palette**: Theme file changes
- **Configuration**: wrangler.toml, tsconfig.json changes

### Step 4: Show Diff

Present the changes to the user:

```markdown
## Documentation Sync — Changes Detected

**CLAUDE.md updates needed:**
- **Tech Stack**: Added `zustand` v5.0.0, removed `redux`
- **API Endpoints**: New `POST /api/analytics` endpoint
- **Commands**: Added `npm run test:e2e` script

**AI_AGENT_GUIDE.md updates needed:**
- **Common Tasks**: New "Adding Analytics Events" task
- **File Locations**: New `src/analytics/` directory

Apply these updates? [Yes / No / Edit first]
```

### Step 5: Apply Patches

Use the Edit tool to update specific sections in each file. Do NOT rewrite the entire file — patch only changed sections.

For each change:
1. Find the section in the existing file
2. Replace the stale content with updated content
3. Preserve all unchanged sections and any custom content the user added

### Step 6: Summary

```markdown
## Context Synced

**Updated sections in CLAUDE.md:**
- Tech Stack (added 1 dep, removed 1 dep)
- API Endpoints (added 1 endpoint)
- Commands (added 1 script)

**Updated sections in AI_AGENT_GUIDE.md:**
- Common Tasks (added 1 task)
- File Locations (added 1 directory)

**Unchanged sections:** 8 sections preserved as-is

Docs are now current with project state.
```

## Sync vs Init

| Aspect | `/context-init` | `/context-sync` |
|--------|-----------------|-----------------|
| Starting state | No docs or full regeneration | Existing docs |
| Operation | Full generation | Incremental patch |
| Custom content | Lost (backed up) | Preserved |
| Speed | Slower (full scan) | Faster (diff only) |
| When to use | First time or major refactor | Regular updates |

## Error Handling

**Docs exist but are not in expected format:**
> Documentation format is non-standard. Run `/context-init --full` to regenerate with proper structure.

**No changes detected:**
> Documentation is up to date. No changes needed.

## See Also

- `/context-init` — Full documentation generation from scratch
- `staleness-detection` skill — Rules for detecting stale docs
