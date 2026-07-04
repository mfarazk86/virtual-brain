#!/usr/bin/env pwsh
# Virtual Brain environment setup: checks Node.js, registers the Ruflo MCP server,
# checks Python, and installs the docling package if missing.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Write-Host "=== Virtual Brain setup ===" -ForegroundColor Cyan

# Node.js check
try {
    $nodeVersion = node --version
    Write-Host "Node.js found: $nodeVersion"
} catch {
    Write-Host "Node.js not found. Install it from https://nodejs.org before continuing." -ForegroundColor Red
    exit 1
}

# Register Ruflo MCP server with Claude Code
try {
    claude mcp add claude-flow -- npx -y ruflo@latest mcp start
    Write-Host "Registered claude-flow MCP server."
} catch {
    Write-Host "Could not register claude-flow MCP server automatically. Run manually: claude mcp add claude-flow -- npx -y ruflo@latest mcp start" -ForegroundColor Yellow
}

# Python check
try {
    $pyVersion = python --version
    Write-Host "Python found: $pyVersion"
} catch {
    Write-Host "Python not found. Install Python 3.10+ from https://python.org before continuing." -ForegroundColor Red
    exit 1
}

# Docling install check
$doclingInstalled = (pip show docling 2>&1 | Select-String "Name: docling") -ne $null
if (-not $doclingInstalled) {
    Write-Host "Installing docling..."
    pip install docling
} else {
    Write-Host "docling already installed."
}

Write-Host "=== Setup complete ===" -ForegroundColor Green
Write-Host "Next: run 'npx ruflo@latest doctor --fix', then open this folder in Claude Code and in Obsidian."
