---
name: context-init
description: Generate CLAUDE.md and AI_AGENT_GUIDE.md from project analysis
argument-hint: "[--type react-vite|nextjs|hono|pages|do|r2|generic]"
allowed-tools:
  - Read
  - Write
  - Bash
  - Glob
  - Grep
  - Task
  - AskUserQuestion
---

# Context Init

Generate comprehensive AI documentation for the current project by analyzing its actual structure, dependencies, and configuration.

## What This Command Does

1. **Deep-scans** the project to extract real data (dependencies, colors, endpoints, scripts, architecture)
2. **Detects** project type using the same 7-type system as cicd-standards
3. **Generates** two documentation files tailored to the detected type
4. **Backs up** existing documentation before overwriting

## Implementation Steps

### Step 1: Dispatch Context Scanner

Use the Task tool to launch the `context-scanner` agent:

```
Task with subagent_type="project-context:context-scanner"
Description: "Deep-scan project structure for documentation"
Prompt: "Analyze the project at the current directory. Extract: project type, dependencies, color palette, API endpoints, npm scripts, directory structure, configuration files, testing setup, and deployment target. Return a structured report."
```

The agent returns a comprehensive project analysis.

### Step 2: Confirm Project Type

If the `--type` argument was provided, use that type. Otherwise, show the detected type and confirm:

```
AskUserQuestion:
  "Detected project type: [type] ([confidence]). Is this correct?"
  Options: "Yes", "No, it's [react-vite|nextjs|hono|pages|do|r2|generic]"
```

### Step 3: Dispatch Doc Writer

Use the Task tool to launch the `doc-writer` agent:

```
Task with subagent_type="project-context:doc-writer"
Description: "Generate CLAUDE.md and AI_AGENT_GUIDE.md"
Prompt: Include the full project analysis from Step 1 and confirmed project type
```

The agent generates both files.

### Step 4: Review and Confirm

Show the user what will be created:

```markdown
**Files to create:**
- `CLAUDE.md` (~[N] lines) — Project overview for AI agents
- `docs/AI_AGENT_GUIDE.md` (~[N] lines) — Operational guide

**Data extracted:**
- [X] dependencies documented
- [X] npm scripts documented
- [X] API endpoints found
- [X] color tokens extracted
- [X] configuration files analyzed

Create these files? Existing files will be backed up.
```

### Step 5: Write Files

1. Back up existing files (if they exist):
   ```bash
   cp CLAUDE.md CLAUDE.md.bak 2>/dev/null || true
   cp docs/AI_AGENT_GUIDE.md docs/AI_AGENT_GUIDE.md.bak 2>/dev/null || true
   ```

2. Create `docs/` directory if needed:
   ```bash
   mkdir -p docs
   ```

3. Write both files using the Write tool.

### Step 6: Summary

```markdown
## Context Initialized

**Created:**
- `CLAUDE.md` — [N] lines
- `docs/AI_AGENT_GUIDE.md` — [N] lines

**Extracted:**
- Project type: [type]
- Dependencies: [N] production, [N] dev
- API endpoints: [N]
- Color tokens: [N]
- Scripts: [N]

**Backups:** [Created at CLAUDE.md.bak / None needed]

**Next steps:**
1. Review generated docs for accuracy
2. Commit to version control
3. Run `/context-sync` after making project changes
```

## Error Handling

**No package.json:**
> Cannot analyze project without package.json. Create one first or specify project type with `--type`.

**Empty project:**
> Project has minimal structure. Generated docs will be templates — fill in project-specific details manually.

## See Also

- `/context-sync` — Update existing docs when project changes
- `claude-md-templates` skill — Template library for all 7 project types
- `staleness-detection` skill — How freshness is determined
