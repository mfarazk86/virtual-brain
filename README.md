# Virtual Brain

A persistent, compounding personal knowledge base maintained by an LLM agent, inspired by [Andrej Karpathy](https://github.com/karpathy)'s "LLM wiki" concept. You curate sources and ask questions; the LLM writes and maintains all wiki content, cross-references, and the index — using [Ruflo](https://github.com/ruvnet/claude-flow) (`claude-flow`) for multi-agent task coordination and [Docling](https://github.com/DS4SD/docling) for converting PDFs/DOCX into markdown before ingest.

The wiki is the codebase. The LLM is the programmer. Obsidian is the IDE.

## Prerequisites

- [Claude Code](https://claude.com/claude-code) (or another agent harness that reads a `CLAUDE.md` file at the project root)
- [Node.js](https://nodejs.org) 18+ (required to run the Ruflo/claude-flow MCP server via `npx`)
- [Python](https://python.org) 3.10+ (required for the Docling ingest script)
- [Obsidian](https://obsidian.md) — recommended, not required, for browsing the wiki's graph view and wikilinks

## Quickstart

1. Clone this repo:
   ```bash
   git clone <your-fork-url> virtual-brain
   cd virtual-brain
   ```
2. Run the setup script for your platform:
   ```bash
   # macOS/Linux
   bash scripts/init-setup.sh

   # Windows
   pwsh scripts/init-setup.ps1
   ```
   This registers the Ruflo MCP server with Claude Code and installs `docling` via pip if it isn't already present.
3. Open the folder in Claude Code. It reads `CLAUDE.md` automatically at session start and announces how many wiki pages it found.
4. (Optional) Open the same folder as a vault in Obsidian to browse the wiki's graph view and wikilinks.

## Architecture

```
raw/  --[Docling conversion, if needed]-->  (markdown)  --[LLM ingest]-->  wiki/
                                                                              |
                                                              index.md <-----+-----> log.md
```

- `raw/` holds source documents exactly as you dropped them in. Never edited by the LLM.
- Non-markdown files in `raw/` (PDF, DOCX, PPTX) are converted in place by `scripts/docling-ingest.py` before the LLM reads them.
- `wiki/` is entirely LLM-owned: entities, concepts, sources, projects, regulations, and synthesis pages, each following the templates defined in `CLAUDE.md`.
- `index.md` catalogs every wiki page by category; `log.md` is an append-only history of every ingest/query/lint operation.
- Ruflo (`claude-flow` MCP server) coordinates multi-step work — spawning sub-agents on cheaper models for extraction/formatting, persisting learned patterns across sessions. See `CLAUDE.md`'s "Agent Execution Policy" section for the exact sequence the LLM follows.

This repo ships with a small **fictional** sample wiki (Acme PAM Suite, a fictional PAM vendor; XYZ Framework 2024, a fictional regulation; etc.) so you can see every page type populated before you ingest your own first source.

## Customization guide

- **Replace the fictional sample wiki**: delete or edit the pages under `wiki/`, `index.md`, and `log.md` once you've ingested your own first real source. They exist only to demonstrate the format.
- **`CLAUDE.md` → "[CUSTOMIZE] Tag taxonomy"**: replace the placeholder domain/vendor/context tags with your own.
- **`CLAUDE.md` → "[CUSTOMIZE] Domain Priorities"**: reorder/replace with the subject areas you actually want the wiki to prioritize.
- **`CLAUDE.md` → "[CUSTOMIZE] Active Projects Example"**: replace the fictional Acme PAM Rollout project with your own ongoing work.
- **Adding your own domain agents**: this repo ships only generic claude-flow coordination agents (`.claude/agents/browser`, `consensus`, `core`, `sparc`, `swarm`, `testing`). If you work in a specialized domain, add your own agent definitions under `.claude/agents/<your-domain>/` following the same markdown-with-frontmatter format as the existing ones, then reference them by name in Ruflo's `agent_spawn` calls.

## Troubleshooting

- **Ruflo/claude-flow MCP won't connect**: run `npx ruflo@latest doctor --fix`, then re-run `claude mcp add claude-flow -- npx -y ruflo@latest mcp start`. Confirm with `claude mcp list`.
- **Docling import error**: confirm `pip show docling` succeeds. If Python maps to Python 2 on your system, use `pip3 install docling` and invoke the script with `python3 scripts/docling-ingest.py`.
- **Obsidian graph view is empty**: confirm you opened the *repo root* as the vault, not a subfolder — Obsidian needs to see `wiki/` and `.obsidian/` in the same directory.

## License

MIT — see `LICENSE`.
