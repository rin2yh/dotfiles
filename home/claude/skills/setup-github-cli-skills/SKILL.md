---
name: setup-github-cli-skills
description: Claude Code と Codex で共用する GitHub CLI 公式スキルを導入・更新する。
---

初回導入時に実行する。既存のリンクがあれば参照先を確認し、不足分だけ作る。

```bash
(
  set -e
  bundle="$HOME/.local/share/claude/gh-official"
  mkdir -p "$bundle/.claude-plugin" "$bundle/skills" "$HOME/.claude/skills" "$HOME/.agents/skills"
  cat > "$bundle/.claude-plugin/plugin.json" <<'JSON'
{"name":"gh-official","description":"Official GitHub CLI skills"}
JSON

  gh skill install cli/cli gh@v2.106.1 --dir "$bundle/skills"
  gh skill install cli/cli gh-skill@v2.106.1 --dir "$bundle/skills"
  gh skill install github/gh-stack gh-stack@v0.3.0 --dir "$bundle/skills"
  gh skill install github/gh-actions-lock gh-actions-lock@v0.4.1 --dir "$bundle/skills"
  gh skill install github/gh-pr-artifact gh-pr-artifact@v0.5.1 --dir "$bundle/skills"

  ln -s "$bundle" "$HOME/.claude/skills/gh-official"
  for skill in gh gh-skill gh-stack gh-actions-lock gh-pr-artifact; do
    ln -s "$bundle/skills/$skill" "$HOME/.agents/skills/$skill"
  done
)
```

更新時は該当するタグを変更し、同じインストールコマンドに `--force` を付けて実行する。
