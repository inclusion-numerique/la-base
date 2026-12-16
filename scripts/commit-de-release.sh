#!/usr/bin/env bash
set -euo pipefail

version=$1

sortie=$(ghcommit \
  --repository "$GITHUB_REPOSITORY" \
  --branch main \
  --sha "$(git rev-parse HEAD)" \
  --message "chore(release): $version [skip ci]" \
  --add package.json \
  --add CHANGELOG.md 2>&1) || {
  echo "$sortie"
  exit 1
}
echo "$sortie"

commit=${sortie##*/}

for _ in 1 2 3 4 5 6; do
  git fetch --quiet --no-tags origin "$commit" && break
  sleep 5
done

git reset --quiet --hard "$commit"
