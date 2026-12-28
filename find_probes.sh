#!/bin/sh
# Lists workflow runs whose workflow file is not the one on the default branch.
# Usage: sh find_probes.sh owner/repo 2026-12-20
# Exit 0: none found. Exit 1: runs to read. Exit 2: could not check everything, or checked nothing.
# Exit 0 does not clear a repository. It misses:
#  - a deleted run
#  - a probe already on the default branch
#  - an unchanged workflow that calls a changed script or action
repo=$1 since=$2
[ -n "$repo" ] && [ -n "$since" ] || { echo "usage: $0 owner/repo YYYY-MM-DD" >&2; exit 2; }
valid_date() {
  case $1 in [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;; *) return 1 ;; esac
  echo "$1" | awk -F- '{ split("31 28 31 30 31 30 31 31 30 31 30 31", days, " "); if ($1 % 4 == 0 && ($1 % 100 != 0 || $1 % 400 == 0)) days[2] = 29; exit !($2 >= 1 && $2 <= 12 && $3 >= 1 && $3 <= days[$2 + 0]) }'
}
valid_date "$since" || { echo "INCOMPLETE: '$since' is not a date in the form YYYY-MM-DD" >&2; exit 2; }
default=$(gh api "repos/$repo" --jq .default_branch) || { echo INCOMPLETE; exit 2; }
query="repos/$repo/actions/runs?created=%3E%3D$since&per_page=100"
total=$(gh api "$query" --jq .total_count) || { echo INCOMPLETE; exit 2; }
runs=$(gh api --paginate "$query" --jq '.workflow_runs[] | [.id, .created_at, .event, .actor.login, .head_sha, (.path | split("@")[0]), .head_branch] | @tsv') || { echo INCOMPLETE; exit 2; }
checked=0 found=0 unread=0
blob() {
  if out=$(gh api "repos/$repo/contents/$1?ref=$2" --jq .sha 2>&1); then echo "$out"
  elif echo "$out" | grep -q "HTTP 404"; then echo absent
  else echo error; fi
}
while IFS="$(printf '\t')" read -r id when event actor sha path branch; do
  [ -n "$id" ] || continue
  case $path in .github/*) ;; *) continue ;; esac
  ran=$(blob "$path" "$sha")
  now=$(blob "$path" "$default")
  if [ "$ran" = error ] || [ "$ran" = absent ] || [ "$now" = error ]; then
    unread=$((unread + 1)); echo "UNREAD run $id $path"; continue
  fi
  checked=$((checked + 1))
  [ "$ran" = "$now" ] && continue
  found=$((found + 1))
  [ "$now" = absent ] && kind="not on $default" || kind="differs from $default"
  echo "READ run $id $when $event by $actor on $branch: $path ($kind)"
done <<RUNS
$runs
RUNS
echo "$checked runs checked, $found to read, $unread unread, $total runs since $since"
[ "$total" -le 1000 ] || { echo "INCOMPLETE: GitHub returns at most 1000; use a later date"; exit 2; }
[ "$unread" -eq 0 ] || exit 2
[ "$checked" -gt 0 ] || { echo "INCOMPLETE: no workflow run was checked; use an earlier date"; exit 2; }
[ "$found" -eq 0 ] || exit 1
