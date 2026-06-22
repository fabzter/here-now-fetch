#!/usr/bin/env bash
set -euo pipefail

# here-now-fetch: Extract raw file content from a here.now HTML viewer page.
#
# here.now renders .md files as HTML with the raw markdown embedded in
# <pre class="md-raw" id="raw">...</pre>. This script extracts and decodes it.
#
# Usage: fetch.sh <url> [--output <path>]

usage() {
  cat <<'USAGE'
Usage: fetch.sh <url> [--output <path>]

Arguments:
  <url>              Full URL to the file on here.now
  --output <path>    Write extracted content to a file (default: stdout)
  -h, --help         Show this help

Examples:
  fetch.sh https://example.here.now/SOUL.md
  fetch.sh https://example.here.now/SOUL.md --output ~/soul/SOUL.md
USAGE
  exit 1
}

die() { echo "error: $1" >&2; exit 1; }

URL=""
OUTPUT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --output) OUTPUT="$2"; shift 2 ;;
    -h|--help) usage ;;
    -*) die "unknown option: $1" ;;
    *) [[ -z "$URL" ]] && URL="$1" || die "unexpected argument: $1"; shift ;;
  esac
done

[[ -n "$URL" ]] || usage

command -v curl >/dev/null 2>&1 || die "requires curl"
command -v sed >/dev/null 2>&1 || die "requires sed"

# Fetch the page
HTML=$(curl -fsS "$URL") || die "failed to fetch: $URL"

# Check if this is an HTML viewer page (has the md-raw block)
if echo "$HTML" | grep -q '<pre class="md-raw"'; then
  # Extract content between <pre class="md-raw" id="raw"> and </pre>
  # Use sed to strip the opening tag line and the closing </pre> tag
  RAW=$(echo "$HTML" | sed -n '/<pre class="md-raw" id="raw">/,/<\/pre>/p' \
    | sed '1s/.*<pre class="md-raw" id="raw">//' \
    | sed '$s/<\/pre>.*//')

  # Decode HTML entities
  RAW=$(echo "$RAW" | sed \
    -e 's/&lt;/</g' \
    -e 's/&gt;/>/g' \
    -e 's/&amp;/\&/g' \
    -e "s/&#039;/'/g" \
    -e "s/&#39;/'/g" \
    -e 's/&quot;/"/g' \
    -e 's/&nbsp;/ /g')

  CONTENT="$RAW"
else
  # Not a markdown viewer page — return the raw response
  CONTENT="$HTML"
fi

# Output
if [[ -n "$OUTPUT" ]]; then
  mkdir -p "$(dirname "$OUTPUT")"
  echo "$CONTENT" > "$OUTPUT"
  echo "fetched: $URL → $OUTPUT" >&2
else
  echo "$CONTENT"
fi
