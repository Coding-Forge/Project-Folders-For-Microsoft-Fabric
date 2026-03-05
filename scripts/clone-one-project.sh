#!/usr/bin/env bash
set -euo pipefail

REPO_URL="${1:-}"
PROJECT="${2:-}"
DIR="${3:-}"

if [[ -z "$REPO_URL" || -z "$PROJECT" ]]; then
  echo "Usage: ./clone-one-project.sh <repo_url> <project> [directory]"
  echo "Example: ./clone-one-project.sh https://github.com/org/repo.git rti"
  exit 1
fi

if [[ -z "$DIR" ]]; then
  repo_name="$(basename "$REPO_URL" .git)"
  DIR="${repo_name}-${PROJECT}"
fi

echo "Cloning (no checkout) into ${DIR} ..."
git clone --no-checkout "$REPO_URL" "$DIR"
cd "$DIR"

echo "Enabling sparse checkout..."
git sparse-checkout init --cone

echo "Setting sparse paths to projects/${PROJECT} ..."
git sparse-checkout set "projects/${PROJECT}"

echo "Checking out main..."
git checkout main

echo "Done. Working tree contains only projects/${PROJECT}"