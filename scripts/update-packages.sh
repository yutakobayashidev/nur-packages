#!/usr/bin/env bash
# Update packages with nix-update, one commit per updated package.
#
#   scripts/update-packages.sh            every package of this flake
#   scripts/update-packages.sh foo bar    only the named attributes
#
# Each package is attempted on its own. nix-update writes the new version
# before it refreshes hashes, so a failed attempt leaves a half-updated file;
# the working tree is reset after every failure and the next package starts
# clean. Per-package arguments and exclusions live in update-overrides.txt.
#
# Environment:
#   GITHUB_TOKEN   raises the GitHub API rate limit for nix-update
#   UPDATE_BUILD   set to 1 to build each package before keeping its update
#   SUMMARY_FILE   where to write the Markdown summary (default: stdout only)
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"

if [ -n "$(git status --porcelain)" ]; then
  echo "error: the working tree has uncommitted changes" >&2
  exit 2
fi

overrides="$root/scripts/update-overrides.txt"
system="$(nix eval --raw --impure --expr builtins.currentSystem)"

if [ "$#" -gt 0 ]; then
  attrs=("$@")
else
  mapfile -t attrs < <(nix eval --json ".#packages.$system" --apply builtins.attrNames | jq -r '.[]')
fi

# Prints the override line for an attribute, without its "attr:" prefix.
override_for() {
  awk -v attr="$1" '
    /^[[:space:]]*(#|$)/ { next }
    {
      line = $0
      sub(/[[:space:]]+#.*$/, "", line)
      split(line, parts, ":")
      if (parts[1] == attr) {
        sub(/^[^:]*:[[:space:]]*/, "", line)
        print line
        exit
      }
    }
  ' "$overrides"
}

updated=()
unchanged=()
skipped=()
failed=()

for attr in "${attrs[@]}"; do
  override="$(override_for "$attr")"
  if [ "$override" = "skip" ]; then
    skipped+=("$attr")
    continue
  fi

  args=()
  if [ -n "$override" ]; then
    read -r -a args <<<"$override"
  fi
  if [ "${UPDATE_BUILD:-0}" = "1" ]; then
    args+=(--build)
  fi

  before="$(git rev-parse HEAD)"
  echo "::group::$attr"
  if nix-update --flake "$attr" --commit "${args[@]}"; then
    if [ "$(git rev-parse HEAD)" = "$before" ]; then
      unchanged+=("$attr")
    else
      updated+=("$attr: $(git log -1 --format=%s)")
    fi
  else
    failed+=("$attr")
  fi
  echo "::endgroup::"

  # Drop whatever a failed or partial attempt left behind.
  git reset --quiet --hard
  git clean --quiet -fd -- pkgs
done

summary() {
  echo "## Package updates"
  echo
  echo "| Result | Count |"
  echo "| --- | --- |"
  echo "| Updated | ${#updated[@]} |"
  echo "| Unchanged | ${#unchanged[@]} |"
  echo "| Failed | ${#failed[@]} |"
  echo "| Skipped | ${#skipped[@]} |"
  if [ "${#updated[@]}" -gt 0 ]; then
    echo
    echo "### Updated"
    echo
    printf -- '- %s\n' "${updated[@]}"
  fi
  if [ "${#failed[@]}" -gt 0 ]; then
    echo
    echo "### Failed"
    echo
    echo "These were left at their current version. See the job log for each."
    echo
    printf -- '- %s\n' "${failed[@]}"
  fi
}

summary
if [ -n "${SUMMARY_FILE:-}" ]; then
  summary >"$SUMMARY_FILE"
fi
