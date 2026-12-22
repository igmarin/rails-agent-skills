#!/usr/bin/env bash
# Review changes with ocr (open-code-review) and Claude Opus 5.6, medium effort.
# CI uses Sonnet 5.5 (.github/workflows/ocr-review.yml). Arguments go to `ocr review`:
#   scripts/ocr-review.sh                # uncommitted changes
#   scripts/ocr-review.sh --from main    # this branch
# Needs: npm i -g @alibaba-group/open-code-review, and OCR_CLAUDE_SVC_TOKEN.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# A home of our own, so ~/.opencodereview/config.json is neither used nor changed.
OCR_HOME="$(git rev-parse --absolute-git-dir)/ocr"
export OCR_HOME
export ANTHROPIC_API_KEY="${OCR_CLAUDE_SVC_TOKEN:?set OCR_CLAUDE_SVC_TOKEN to an Anthropic API key}"

mkdir -p "$OCR_HOME"
# "effort" is ocr's review rounds; "output_config.effort" is the model's own effort.
cat > "$OCR_HOME/config.json" << 'JSON'
{
  "provider": "anthropic",
  "effort": "medium",
  "providers": {
    "anthropic": {
      "model": "claude-opus-5-6",
      "extra_body": {"output_config": {"effort": "medium"}}
    }
  }
}
JSON
exec ocr review "$@"
