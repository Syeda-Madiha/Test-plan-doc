#!/usr/bin/env bash
# store-plan.sh <TICKET> <PLAN_FILE> <SURFACE>
# Run from inside a clone of this repo. Writes the plan, commits, pushes.
set -euo pipefail
TICKET="${1:?ticket required}"; PLAN_FILE="${2:?plan file required}"; SURFACE="${3:?surface required}"
PROJECT="${TICKET%%-*}"                                  # JARKSA-4592 -> JARKSA
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$REPO_ROOT/plans/$PROJECT/$TICKET"
mkdir -p "$DEST"
cp "$PLAN_FILE" "$DEST/$SURFACE.md"
cd "$REPO_ROOT"
git add "plans/$PROJECT/$TICKET/$SURFACE.md"
git commit -m "$TICKET: $SURFACE plan" || { echo "store-plan: no changes for $TICKET/$SURFACE"; exit 0; }
git push
echo "store-plan: pushed plans/$PROJECT/$TICKET/$SURFACE.md"
