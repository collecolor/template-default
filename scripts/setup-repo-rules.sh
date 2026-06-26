#!/bin/bash
# 新規リポジトリにブランチ保護ルールを適用するスクリプト
# 使い方: ./scripts/setup-repo-rules.sh collecolor/repo-name

set -euo pipefail

REPO="${1:?Usage: $0 <owner/repo>}"

echo "==> $REPO にブランチ保護ルールを適用します..."

gh api -X POST "/repos/$REPO/rulesets" \
  --input - <<'EOF'
{
  "name": "main-branch-protection",
  "target": "branch",
  "enforcement": "active",
  "conditions": {
    "ref_name": {
      "include": ["~DEFAULT_BRANCH"],
      "exclude": []
    }
  },
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 1,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    }
  ],
  "bypass_actors": [
    {
      "actor_id": 5,
      "actor_type": "RepositoryRole",
      "bypass_mode": "always"
    }
  ]
}
EOF

echo "==> 完了: main ブランチ保護が有効になりました"
echo "    - 直接 push 禁止（PR 必須、1名以上のレビュー）"
echo "    - force push 禁止"
echo "    - ブランチ削除禁止"
echo "    - admin はバイパス可能"
