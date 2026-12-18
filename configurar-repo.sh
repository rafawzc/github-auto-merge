#!/usr/bin/env bash
# Liga o auto-merge num repo e protege a branch principal exigindo os checks de CI.
# Uso: ./configurar-repo.sh <dono/repo> "<check 1>" ["<check 2>" ...]
# Os nomes dos checks sao os `name:` dos jobs de CI (como aparecem na PR).
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "uso: $0 <dono/repo> \"<check>\" [\"<check>\" ...]" >&2
  exit 1
fi

repo="$1"; shift
if [[ ! "$repo" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]]; then
  echo "repo invalido: $repo (esperado dono/repo)" >&2
  exit 1
fi

branch=$(gh api "repos/$repo" --jq .default_branch)
checks=$(printf '%s\n' "$@" | jq -R . | jq -s .)

gh api -X PATCH "repos/$repo" -F allow_auto_merge=true -F delete_branch_on_merge=true \
  --jq '"auto-merge: \(.allow_auto_merge), apagar branch apos merge: \(.delete_branch_on_merge)"'

jq -n --argjson checks "$checks" '{
  required_status_checks: { strict: true, contexts: $checks },
  enforce_admins: true,
  required_pull_request_reviews: null,
  restrictions: null,
  allow_force_pushes: false,
  allow_deletions: false
}' | gh api -X PUT "repos/$repo/branches/$branch/protection" --input - \
  --jq '"protecao de '"$branch"': checks \(.required_status_checks.contexts | join(", "))"'
