#!/usr/bin/env bash
# Init the KB project submodules that have a publication entry, shallow.
# Only these can become project pages (same filter as prepare-content.sh),
# so unpublished projects are never cloned or named in the public CI log.
# Rewrites SSH URLs to HTTPS+token when KB_PAT is set (CI). Without it the
# SSH URLs are used as-is.
set -euo pipefail

cd _kb
if [ -n "${KB_PAT:-}" ]; then
  sed -i "s|git@github.com:|https://x-access-token:${KB_PAT}@github.com/|g" .gitmodules
fi

# Uncommented `project: "<name>"` entries only.
grep -oE '^ +project: *"?[A-Za-z0-9._-]+' cv/publications.yaml | sed -E 's/.*project: *"?//' | sort -u |
while IFS= read -r name; do
  git config -f .gitmodules --get "submodule.projects/$name.url" > /dev/null || continue
  if git submodule --quiet update --init --depth 1 "projects/$name"; then
    echo "Submodule: $name"
  else
    echo "  Skipped $name (no access)"
  fi
done
