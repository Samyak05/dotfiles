#!/usr/bin/env bash
# Copy local project notes, reports and Claude's memory into the Project-Notes repo and push if anything changed (Lab-Setup/SETUP.md is edited in the repo itself).
set -euo pipefail
repo="$HOME/claude-stuff/project-notes"
project="$HOME/claude-stuff/projects"
# Only adds and updates: a file deleted in the project stays in the backup.
for item in NOTES.md INTERVIEW_NOTES.md reports research_notes; do
  if [ -e "$project/$item" ]; then
    cp -r "$project/$item" "$repo/Vitaldrop/"
  fi
done
# Claude's memory, kept as <project folder>/memory/ so one cp restores it.
for file in "$HOME"/.claude/projects/*/memory/*.md; do
  if [ -e "$file" ]; then
    rel=${file#"$HOME/.claude/projects/"}
    mkdir -p "$repo/Claude-Memory/${rel%/*}"
    cp "$file" "$repo/Claude-Memory/$rel"
  fi
done
cd "$repo"
git add -A
git diff --cached --quiet && exit 0
git commit -q -m "Update notes $(date '+%Y-%m-%d %H:%M')"
git push -q
