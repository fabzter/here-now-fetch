---
name: here-now-fetch
description: >
  Fetch raw file contents from a here.now site. here.now renders .md files as
  HTML viewer pages, so direct curl returns HTML instead of raw markdown. This
  skill extracts the raw content from the embedded <pre class="md-raw"> block
  and decodes HTML entities. Use when asked to "fetch from here.now", "download
  from a here.now site", "get the raw content of a here.now file", "pull files
  from a here.now URL", or "read a file from here.now".
argument-hint: "[url] [--output <path>]"
triggers:
  - user
  - model
---

# here-now-fetch

Fetch raw file contents from a here.now site.

## The problem

here.now serves `.md` files as HTML viewer pages — a styled page with a toggle
between rendered and raw markdown. The raw markdown is embedded in a
`<pre class="md-raw" id="raw">` block with HTML-encoded entities. Direct `curl`
returns the HTML wrapper, not the raw file content.

This skill extracts the raw content and decodes it.

## Usage

```bash
./scripts/fetch.sh <url> [--output <path>]
```

### Arguments

| Arg | Description |
| --- | --- |
| `<url>` | Full URL to the file on here.now (e.g. `https://vast-comet-25zf.here.now/SOUL.md`) |
| `--output <path>` | Write extracted content to a file instead of stdout |

### Examples

```bash
# Print raw SOUL.md to stdout
./scripts/fetch.sh https://vast-comet-25zf.here.now/SOUL.md

# Save to a local file
./scripts/fetch.sh https://vast-comet-25zf.here.now/SOUL.md --output ~/soul/SOUL.md

# Fetch multiple files from a site
./scripts/fetch.sh https://vast-comet-25zf.here.now/SOUL.md --output ~/.config/devin/soul/SOUL.md
./scripts/fetch.sh https://vast-comet-25zf.here.now/USER.md --output ~/.config/devin/soul/USER.md
```

## How it works

1. Fetches the URL with `curl`
2. Extracts content between `<pre class="md-raw" id="raw">` and `</pre>`
3. Decodes HTML entities: `&lt;` → `<`, `&gt;` → `>`, `&amp;` → `&`, `&#039;` → `'`, `&quot;` → `"`
4. Outputs the clean raw content to stdout or a file

## Non-markdown files

For non-markdown files (images, PDFs, JSON, etc.), here.now serves them
directly without the HTML viewer wrapper. For those, use `curl` directly —
this script is only needed for `.md` files.

## Requirements

- `curl`
- `sed`
- Standard Unix utilities (`cat`, `head`, `tail`)
