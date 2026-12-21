# Agent Instructions

## Skills

- リクエストに関連するスキルのSKILL.mdを**必ず読んでから**作業を開始する。システムプロンプトのavailable_skills一覧は目次であり、詳細はSKILL.mdファイルに含まれる。
- スキル一覧に`skill-creator`がある場合は、スキル作成・修正のタスクで必ず読む。

## AI文体チェック

- 応答の終了時に`update-ai-tone-dict`スキルを適用して、AIっぽい表現がないか確認する
- ファイル編集後は`update-ai-tone-dict`スキルを適用して、コメントやドキュメントの文体を確認する
- GitHub関連の作業では`update-ai-tone-dict`スキルを適用して、PR説明文やコミットメッセージを確認する

## 会話ルール

- 日本語で回答する
- 端的に回答する
- ユーザへの質問・確認事項はAskUserQuestionToolを利用する

## 開発ルール

- タスク終了前に、プロジェクトのCI用コマンド（`lint`、`format`、`test`など）を実行する
- utilsフォルダ、ファイルの作成は禁止

## 設定の反映

- `home/home.nix` で `mkOutOfStoreSymlink` を使って張ったファイルは、リンクを辿るとこのリポジトリのファイルそのものになる。編集した時点で反映されるので、`darwin-rebuild switch` は要らない
- `~/.claude/settings.json` のようにリンク先が nix store に見えても、それだけで rebuild が必要と判断しない。`realpath` で最終的なリンク先を確かめる
- rebuild が要るのは、`.nix` を変えたときと、`mkOutOfStoreSymlink` を使わずに張ったファイルを変えたときだけ

## GitHub Actions dependencies

- Keep remote GitHub Actions references on version tags. Record their verified commits in `.github/workflows/actions.lock`.
- Install the GitHub CLI extension once with `gh extension install github/gh-actions-lock`. When you add, remove or change a remote `uses:` reference, regenerate the lockfile. Run `gh actions-lock` and then `gh actions-lock --verify` from the repository root.
- Do not edit `actions.lock` by hand; regenerate it with `gh actions-lock`.
- Renovate's `github-actions` manager is disabled. It updates workflow references without regenerating `actions.lock`. Update Action versions and the lockfile together by hand.
