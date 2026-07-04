#!/usr/bin/env bash
# Virtual Brain environment setup: checks Node.js, registers the Ruflo MCP server,
# checks Python, and installs the docling package if missing.
set -euo pipefail

echo "=== Virtual Brain setup ==="

if command -v node >/dev/null 2>&1; then
  echo "Node.js found: $(node --version)"
else
  echo "Node.js not found. Install it from https://nodejs.org before continuing."
  exit 1
fi

if claude mcp add claude-flow -- npx -y ruflo@latest mcp start; then
  echo "Registered claude-flow MCP server."
else
  echo "Could not register claude-flow MCP server automatically. Run manually: claude mcp add claude-flow -- npx -y ruflo@latest mcp start"
fi

if command -v python3 >/dev/null 2>&1; then
  echo "Python found: $(python3 --version)"
else
  echo "Python not found. Install Python 3.10+ from https://python.org before continuing."
  exit 1
fi

if pip show docling >/dev/null 2>&1; then
  echo "docling already installed."
else
  echo "Installing docling..."
  pip install docling
fi

echo "=== Setup complete ==="
echo "Next: run 'npx ruflo@latest doctor --fix', then open this folder in Claude Code and in Obsidian."
