---
name: CLAUDE.md Templates
description: This skill activates when generating CLAUDE.md or AI_AGENT_GUIDE.md files, choosing documentation templates, or adapting documentation to specific project types. Use when user mentions "CLAUDE.md", "project documentation", "AI agent docs", "context-init", or needs templates for documenting their project.
version: 1.0.0
---

# CLAUDE.md Templates by Project Type

Pre-built documentation templates for all 7 project types from the cicd-standards system. Each template includes the correct sections, conventions, and framework-specific guidance.

## Template Selection

| Project Type | CLAUDE.md Focus | AI_AGENT_GUIDE.md Focus |
|-------------|----------------|------------------------|
| react-vite | Components, color palette, Vite config | Component patterns, Storybook, styling |
| nextjs | App Router, server/client components | Route conventions, data fetching, middleware |
| hono | API routes, middleware stack | Endpoint patterns, validation, error handling |
| pages | Content collections, island architecture | Page templates, SSR modes, adapter config |
| do | Durable Object classes, state management | DO lifecycle, migrations, WebSocket handling |
| r2 | Bucket config, upload/download patterns | Presigned URLs, multipart uploads, lifecycle |
| generic | Platform-specific deployment, Docker | Custom deploy scripts, environment management |

## Section Matrix

Which sections to include per project type:

| Section | react-vite | nextjs | hono | pages | do | r2 | generic |
|---------|-----------|--------|------|-------|----|----|---------|
| Color Palette | yes | yes | no | yes | no | no | maybe |
| API Endpoints | yes | yes | yes | maybe | yes | yes | maybe |
| Component Patterns | yes | yes | no | yes | no | no | maybe |
| Storybook | if configured | if configured | no | no | no | no | no |
| Middleware | no | if present | yes | no | no | no | maybe |
| Bindings (KV/R2/D1/DO) | if present | if present | if present | no | yes | yes | no |
| Migrations | no | no | no | no | yes | no | no |
| Static Assets | yes | yes | no | yes | no | no | maybe |
| Server Components | no | yes | no | maybe | no | no | no |

## React + Vite Template Specifics

### CLAUDE.md additions:
- Vite plugin configuration
- Static asset handling via Workers
- Worker entry point and API route pattern
- CSS variables / Tailwind theme

### AI_AGENT_GUIDE.md additions:
- Component file naming: `PascalCase.tsx`
- Story file naming: `ComponentName.stories.tsx`
- CSS module naming: `ComponentName.module.css`
- Import alias: `@/` maps to `src/`
- HMR behavior and dev server ports

## Next.js Template Specifics

### CLAUDE.md additions:
- App Router directory conventions
- Server vs Client component defaults
- Middleware configuration
- Image optimization settings
- OpenNext adapter configuration (if Cloudflare target)

### AI_AGENT_GUIDE.md additions:
- `'use client'` directive rules
- Data fetching patterns (Server Components, Route Handlers)
- Metadata API usage
- Loading/Error boundary conventions
- Edge runtime vs Node.js runtime selection

## Hono Template Specifics

### CLAUDE.md additions:
- Route organization pattern
- Middleware stack (CORS, auth, logging)
- Zod validation schemas
- Error response format

### AI_AGENT_GUIDE.md additions:
- Route handler pattern with typed context
- Middleware chaining order
- Request validation with Zod
- Structured error responses
- Testing endpoints locally with `wrangler dev`

## Cloudflare Pages Template Specifics

### CLAUDE.md additions:
- Framework adapter configuration
- Content collections (Astro)
- Island architecture / partial hydration
- Pages Functions structure

### AI_AGENT_GUIDE.md additions:
- Page creation patterns per framework
- Static vs SSR rendering modes
- `wrangler pages deploy` vs `wrangler deploy`
- Build output directory

## Workers + Durable Objects Template Specifics

### CLAUDE.md additions:
- DO class inventory with responsibilities
- Migration history
- State management approach
- WebSocket handling (if present)

### AI_AGENT_GUIDE.md additions:
- Creating new DO classes
- Writing migrations
- Alarm handling
- Storage API usage
- Testing DOs locally

## Workers + R2 Template Specifics

### CLAUDE.md additions:
- R2 bucket configuration
- Upload/download API patterns
- Presigned URL generation

### AI_AGENT_GUIDE.md additions:
- R2 binding usage patterns
- Multipart upload handling
- Object lifecycle management
- Error handling for storage operations

## Generic Template Specifics

### CLAUDE.md additions:
- Deployment target description
- Dockerfile documentation (if present)
- Custom deploy scripts

### AI_AGENT_GUIDE.md additions:
- Platform-specific deployment steps
- Environment variable management
- Container configuration (if Docker)
- Custom CI/CD steps

## Critical Rules (All Templates)

Every generated CLAUDE.md must include a "Critical Rules" section with:

1. **CI/CD rules** (from cicd-standards): No continue-on-error, Node 22, 3-job pattern
2. **Type safety**: Always run typecheck before pushing
3. **Documentation**: Update docs when adding features, endpoints, or dependencies
4. **Framework-specific rules**: Based on the detected project type

## Staleness Markers

Generated docs include these markers for the freshness-check hook:

```markdown
---
*Generated by project-context plugin. Run `/context-sync` to update.*
*Last updated: [ISO date]*
```

The freshness-check hook reads these timestamps to determine staleness.
