#!/bin/bash
set -e

REPO="${INPUT_REPO}"
URL="${INPUT_URL}"
TEMPLATE="${INPUT_TEMPLATE:-auto}"
TITLE="${INPUT_TITLE}"
DESCRIPTION="${INPUT_DESCRIPTION}"
SITE="${INPUT_SITE}"
OUTPUT="${INPUT_OUTPUT:-public/og-image.png}"
BASE_URL="${INPUT_REPOOG_URL:-https://repoog.fly.dev}"
GEMINI_KEY="${INPUT_GEMINI_KEY}"
BUST="${INPUT_BUST:-false}"

# Build query string
QUERY="repo=${REPO}"
[ -n "$URL" ] && QUERY="${QUERY}&url=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$URL")"
[ "$TEMPLATE" != "auto" ] && QUERY="${QUERY}&template=${TEMPLATE}"
[ -n "$TITLE" ] && QUERY="${QUERY}&title=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$TITLE")"
[ -n "$DESCRIPTION" ] && QUERY="${QUERY}&desc=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$DESCRIPTION")"
[ -n "$SITE" ] && QUERY="${QUERY}&site=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$SITE")"
[ "$BUST" = "true" ] && QUERY="${QUERY}&bust=1"

ENDPOINT="${BASE_URL}/v1/generate-og?${QUERY}"
echo "[repoog] Generating OG image from: $ENDPOINT"

# Build headers
HEADERS=(-H "User-Agent: repoog-action/1.0")
[ -n "$GEMINI_KEY" ] && HEADERS+=(-H "X-Gemini-Key: ${GEMINI_KEY}")

# Create output directory
mkdir -p "$(dirname "$OUTPUT")"

# Download
HTTP_STATUS=$(curl -s -w "%{http_code}" "${HEADERS[@]}" "$ENDPOINT" --output "$OUTPUT")

if [ "$HTTP_STATUS" != "200" ]; then
  echo "::error::RepoOG request failed with status $HTTP_STATUS"
  cat "$OUTPUT" || true
  exit 1
fi

# Validate PNG
file_type=$(file "$OUTPUT" 2>/dev/null || echo "unknown")
if ! echo "$file_type" | grep -q "PNG"; then
  echo "::error::Output is not a valid PNG: $file_type"
  cat "$OUTPUT" || true
  exit 1
fi

echo "::notice::OG image generated at $OUTPUT ($file_type)"
echo "image_path=$OUTPUT" >> "$GITHUB_OUTPUT"
