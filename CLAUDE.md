# Virtual Brain — Schema v1.0
> Template repo — replace this line with your own "Last updated" / "Owner" once deployed.

---

## Purpose

This is a persistent, compounding personal knowledge base maintained by an LLM agent. The LLM writes and maintains all wiki content. You curate sources, ask questions, and direct analysis. Everything else — summarizing, filing, cross-referencing, maintaining consistency — is the LLM's job.

The wiki is the codebase. The LLM is the programmer. Obsidian is the IDE.

This schema is a generic template. Sections marked **[CUSTOMIZE]** below are meant to be replaced with your own content after you clone this repo — see `README.md` for the full setup walkthrough.

---

## Directory Structure

```
/virtual-brain/
├── CLAUDE.md               ← Schema (this file). LLM reads on every session start.
├── index.md                ← Content catalog. Updated on every ingest or new page.
├── log.md                  ← Append-only operation log. Never edited, only appended.
├── raw/                    ← Source documents. IMMUTABLE — LLM reads, never modifies.
│   ├── assets/             ← Downloaded images (Obsidian Web Clipper output).
│   └── [source files]      ← Articles, PDFs, transcripts, notes — any format.
└── wiki/                   ← LLM-generated wiki. LLM owns this entirely.
    ├── overview.md         ← Top-level synthesis. Updated after major ingests.
    ├── entities/           ← Vendors, products, people, organizations.
    ├── concepts/           ← Technical concepts, frameworks, methods.
    ├── sources/            ← One summary page per ingested source.
    ├── projects/           ← Active projects and engagements.
    ├── regulations/        ← Regulatory or standards frameworks relevant to your domain.
    └── synthesis/          ← Cross-cutting analyses, comparisons, decision records.
```

---

## Page Frontmatter

Every wiki page MUST begin with YAML frontmatter:

```yaml
---
title: "Page title"
type: entity | concept | source | project | regulation | synthesis | overview
tags: [tag1, tag2]
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources: [source-slug-1, source-slug-2]   # only for non-source pages
source_file: raw/filename.md              # only for source pages
related: [wiki/path/page1, wiki/path/page2]
---
```

**[CUSTOMIZE] Tag taxonomy** — pick from these, propose new ones as needed for your own domains:
- Domain: `domain-a`, `domain-b`, `domain-c` — replace with your actual subject areas
- Vendor: add vendor/product names relevant to your work
- Geography: add regions relevant to your work
- Context: `career`, `project-a`, `homelab`, `personal` — replace with your own contexts
- Status: `active`, `archived`, `in-progress`, `draft`

---

## Naming Conventions

- Wiki files: `kebab-case.md` (e.g., `delinea-secret-server.md`, `nca-ecc-2024.md`)
- Source files: `YYYY-MM-DD-descriptive-title.md` (e.g., `2026-06-20-vendor-best-practices.md`)
- Assets: `[source-slug]-[description].[ext]` (e.g., `vendor-architecture-diagram.png`)
- Synthesis files: descriptive, prefixed by type if useful (e.g., `comparison-vendor-options.md`)

---

## Cross-References

- Use Obsidian wiki links: `[[wiki/entities/example-entity]]`
- Use display text when the path is ugly: `[[wiki/entities/example-entity|Example Entity]]`
- Link liberally. Every mention of a named entity, concept, regulation, or project that has (or should have) its own page gets a link.
- A link to a page that doesn't exist yet is fine — it marks something worth creating.
- Every page should have at least 2 inbound links. Orphan pages flag during lint.

---

## Page Templates

### Entity Page (vendor, product, person, organization)
```markdown
---
[frontmatter]
---

## What It Is
One paragraph: what this entity is, what it does, why it matters to this wiki.

## Key Facts
- Bullet list of critical facts, specs, or characteristics.

## Relevance to You
How this connects to your work, projects, or engagements.

## Regulatory Alignment
Relevant regulatory or standards mappings (if applicable).

## Known Gaps or Concerns
Limitations, licensing gotchas, deployment caveats.

## Connected Pages
- [[link]] — relationship note
```

### Concept Page
```markdown
---
[frontmatter]
---

## Definition
Clear, precise definition. No hedging.

## Why It Matters
Practical significance in context.

## Key Components or Subtypes
Structured breakdown.

## Regulatory Context
Control mappings where relevant.

## Connected Pages
- [[link]] — relationship note
```

### Source Summary Page
```markdown
---
[frontmatter]
---

## Summary
2-4 sentences: what this source is, who wrote it, main argument or findings.

## Key Takeaways
Bulleted, specific. Each item should be a claim worth preserving.

## New Information
What this source adds that wasn't already in the wiki.

## Contradictions or Updates
Where this source conflicts with or supersedes existing wiki content (with links).

## Gaps It Suggests
Questions this source raises but doesn't answer — candidates for future ingests.

## Relevance to Active Projects
[[wiki/projects/example-project]] — specific connection.
```

### Synthesis Page
```markdown
---
[frontmatter]
---

## Question or Purpose
What question does this page answer, or what decision does it support.

## Findings
The answer, structured as needed (table, narrative, comparison matrix).

## Evidence
Citations to source pages: [[wiki/sources/source-slug]] — specific claim.

## Confidence Level
High / Medium / Low — with reasoning.

## Open Questions
What would change this conclusion.
```

---

## Agent Execution Policy (Ruflo-First)

For any task or prompt beyond a trivial single-file read or one-line answer, route execution through Ruflo (the `claude-flow` MCP server) instead of Claude Code's native Agent/Task tool. Ruflo lets subtasks run on cheaper models (e.g. `haiku` for extraction/formatting vs `sonnet` for analysis) and persists learned patterns across sessions, which native subagents cannot do — this is the token-usage and compounding-knowledge advantage native agents don't offer.

Standard sequence for ingest, query, lint, or any multi-step request:

1. `mcp__ruflo__swarm_init` — topology `hierarchical`, `maxAgents` scaled to task size (2-4 for a typical ingest/query, up to 8 for a large review).
2. `mcp__ruflo__agent_spawn` — one agent per subtask. Assign the cheapest sufficient model and the nearest matching agent type (`researcher`, `worker`, `reviewer`, or a domain specialist you define yourself — see README "Adding your own domain agents").
3. `mcp__ruflo__task_create` / `task_assign` — break the request into subtasks and assign them to spawned agents.
4. `mcp__ruflo__hooks_pre-task` before each subtask, `mcp__ruflo__hooks_post-task` after, recording success/quality.
5. `mcp__ruflo__memory_store` — persist findings/artifacts to a project-specific namespace so future tasks retrieve (`memory_search` / `memory_retrieve`) rather than re-deriving them.
6. **Ruflo training (mandatory on completion):** `mcp__ruflo__hooks_intelligence_learn`, `mcp__ruflo__hooks_intelligence_pattern-store`, and `mcp__ruflo__neural_train` to fix the successful approach into the pattern library, plus `mcp__ruflo__agentdb_hierarchical-store` for durable cross-session recall.
7. Only fall back to Claude Code's native Agent tool if Ruflo is unavailable (MCP not connected) or returns a terminal error — and say so explicitly when it happens.

Note: steps 4-6 add tool-call overhead, so for genuinely trivial requests (a lookup, a one-line edit) skip the full pipeline and just do the work directly — don't spawn a swarm to answer a single question.

---

## Operations

### On Session Start

Every session, before any other action:
1. Read `CLAUDE.md` (this file).
2. Read `index.md` to understand what's in the wiki.
3. Read the last 10 lines of `log.md` for recent context.
4. Check Ruflo availability with `mcp__ruflo__swarm_health` — if unreachable, note it and proceed with native tools for that session.
5. Announce: "Wiki loaded. [N] pages indexed. Last operation: [date/type from log]."

### Ingest Operation

When you drop a file in `raw/` and say "ingest [filename]":

1. **If the file is a PDF, DOCX, or other non-markdown format**, run the Docling conversion step first: `python scripts/docling-ingest.py raw/[filename]` — this produces a `.md` version alongside the original before continuing.
2. Read the source file fully.
3. Discuss with you: 3-5 key takeaways, confirm framing and emphasis.
4. Create `wiki/sources/[slug].md` using the Source Summary template.
5. Identify all entities, concepts, regulations, and projects mentioned.
6. For each existing wiki page that should be updated: update it, noting the new source.
7. For each entity/concept/project that lacks a wiki page and warrants one: create it.
8. Update `index.md`: add the source page and any new wiki pages.
9. Append to `log.md`: `## [YYYY-MM-DD] ingest | [Source Title]` with a 2-line summary.
10. Report: "Ingest complete. Created [N] pages, updated [M] pages."

A single ingest typically touches 5-15 wiki pages. Do not skip cross-reference updates.

### Query Operation

When you ask a question:

1. Read `index.md` to find relevant pages.
2. Read those pages. Cross-follow links as needed.
3. Synthesize an answer with inline citations to wiki pages.
4. If the answer is substantive and durable (not ephemeral), offer to file it as a synthesis page.
5. If filed: update `index.md`, append to `log.md`.

### Lint Operation

When you ask to "lint the wiki" or "health-check":

1. Scan all pages in `index.md`.
2. Report:
   - Orphan pages (no inbound links)
   - Stale claims (contradicted by more recent sources)
   - Missing pages (entities/concepts mentioned but not yet created)
   - Missing cross-references (two pages that should link to each other but don't)
   - Data gaps (topics thin on sources)
3. Propose a prioritized fix list.
4. Append to `log.md`: `## [YYYY-MM-DD] lint | [N issues found]`

---

## [CUSTOMIZE] Domain Priorities

Replace this list with your own domains in priority order for wiki coverage. Example:

1. **Domain A** — the subject area you care about most
2. **Domain B** — secondary focus
3. **Personal** — career, side projects, self-development

---

## Output Rules

- Wiki pages are reference documents, not essays. Prefer structured lists and tables over prose.
- Active voice. Evidence-based claims only.
- No preamble or trailing summaries in wiki pages.
- Regulatory citations, if applicable to your domain: always include the specific control/section number, not just the framework name.

---

## Index Maintenance Rules

`index.md` is organized by category, not chronologically. Each entry: one line, `[Title](path) — one-line description`. The LLM updates it on every ingest and every new page creation. It never grows beyond ~300 entries before a restructure is proposed.

---

## Log Format

Each log entry:
```
## [YYYY-MM-DD] [operation] | [title or description]
[One or two lines describing what happened and what changed.]
```

Operations: `ingest`, `query`, `lint`, `create`, `update`, `session-start`

---

## [CUSTOMIZE] Active Projects Example

This section is where you track ongoing work, goals, and initiatives that aren't otherwise derivable from the wiki content itself. Replace this fictional example with your own:

### Example Project — Acme PAM Rollout
Fictional privileged access management rollout for a fictional mid-size company, used here only to demonstrate the expected format.
- Stakeholders: fictional IT director, fictional security lead
- Status: active
- Key pages: [[wiki/projects/acme-pam-rollout]], [[wiki/entities/acme-pam-suite]]

---

## Evolving This Schema

The schema is a living document. If you want to add a new page type, change a convention, or update the folder structure, update this file immediately. Every change to the schema is logged in `log.md` as `## [date] update | schema: [what changed]`.
