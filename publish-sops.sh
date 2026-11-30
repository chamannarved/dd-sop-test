#!/usr/bin/env bash
set -euo pipefail

# Path to your Obsidian vault or dedicated SOPs subfolder (keep trailing slash)
VAULT_SOURCE="$HOME/Documents/dummy-vault/"

# Path to your local Quartz repository
QUARTZ_DIR="$HOME/Documents/GitHub/dd-sop-test"

# Mirror notes & assets into Quartz content/, removing deleted files
rsync -av --delete \
  --exclude '.obsidian/' \
  --exclude '.git/' \
  --exclude '.trash/' \
  "$VAULT_SOURCE" "$QUARTZ_DIR/content/"

cd "$QUARTZ_DIR"

# Stage changes and only commit/push when something actually changed
git add content/
if git diff --cached --quiet; then
  echo "No SOP changes to publish."
  exit 0
fi

git commit -m "Sync SOPs from Obsidian vault ($(date '+%Y-%m-%d %H:%M'))"
git push origin main
