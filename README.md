# project-context

**A Claude Code plugin that generates, syncs, and maintains AI documentation across all your projects.**

Your CLAUDE.md and AI_AGENT_GUIDE.md should reflect the actual state of your codebase — not what it looked like three weeks ago. This plugin generates docs from real project data and tells you when they drift out of date.

---

## Installation

### Step 1: Add the marketplace

```
/plugin marketplace add roger-emerson/project-context
```

### Step 2: Install the plugin

```
/plugin install project-context@roger-emerson-project-context
```

### Step 3: Restart Claude Code

---

## Commands

### `/context-init`

Generate CLAUDE.md and AI_AGENT_GUIDE.md from a deep project analysis.

```
/context-init                    # Auto-detect project type
/context-init --type nextjs      # Specify type explicitly
```

**What it does:**
1. Scans your project: dependencies, scripts, colors, endpoints, config, directory structure
2. Detects project type (React+Vite, Next.js, Hono, Pages, DO, R2, Generic)
3. Generates two documentation files with real extracted data
4. Backs up existing docs before overwriting

### `/context-sync`

Incrementally update existing docs when your project changes.

```
/context-sync          # Patch only changed sections
/context-sync --full   # Full regeneration (same as /context-init)
```

**What it does:**
1. Reads existing CLAUDE.md and AI_AGENT_GUIDE.md
2. Scans for changes: new deps, new routes, changed scripts, binding updates
3. Shows a diff of what will change
4. Patches only the stale sections, preserving custom content

---

## Staleness Detection

Every session, the plugin checks if your docs are fresh:

- **FRESH** — Docs match project state. No action needed.
- **SLIGHTLY_STALE** — Minor drift (new script, config changes). Consider syncing.
- **STALE** — Significant drift (new deps, routes, bindings). Sync recommended.

**What triggers staleness:**

| Signal | Detection Method |
|--------|-----------------|
| Dependency changes | `package.json` modified after `CLAUDE.md` |
| Binding changes | `wrangler.toml` modified after `CLAUDE.md` |
| Config changes | `tsconfig.json` modified after `CLAUDE.md` |
| Age threshold | Documentation older than 14 days with source changes |

---

## Supported Project Types

Templates for all 7 types from the cicd-standards system:

| Type | Template Focus |
|------|---------------|
| React + Vite | Components, color palette, Vite config, Storybook |
| Next.js | App Router, server/client components, middleware |
| Hono | API routes, middleware stack, validation patterns |
| Cloudflare Pages | Content collections, island architecture, Pages Functions |
| Workers + DO | Durable Object classes, migrations, state management |
| Workers + R2 | Bucket config, upload/download, presigned URLs |
| Generic | Platform-specific deployment, Docker, custom scripts |

---

## Plugin Architecture

```
project-context/
├── .claude-plugin/
│   ├── plugin.json              # Plugin manifest
│   └── marketplace.json         # Distribution config
├── commands/
│   ├── context-init.md          # /context-init — full generation
│   └── context-sync.md          # /context-sync — incremental update
├── agents/
│   ├── context-scanner.md       # Deep project analysis
│   └── doc-writer.md            # Documentation generation
├── skills/
│   ├── claude-md-templates/
│   │   └── SKILL.md             # Templates for all 7 project types
│   └── staleness-detection/
│       └── SKILL.md             # Freshness rules and signals
├── hooks/
│   ├── hooks.json               # SessionStart hook registration
│   └── freshness-check.sh       # Lightweight staleness check
├── README.md
└── CHANGELOG.md
```

---

## Integration

- **cicd-standards** — project-context uses the same 7-type detection system. cicd-standards checks doc existence; project-context checks doc freshness.
- **branch-pilot** — The `/ship` command can trigger `/context-sync` before pushing.

---

## License

MIT
