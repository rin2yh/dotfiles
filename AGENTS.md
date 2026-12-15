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

- タスク終了前に各プロジェクトに存在する`lint`と`format`、`test`などCIに関するコマンドを実行する
- utilsフォルダ、ファイルの作成は禁止

## GitHub Actions dependencies

- Keep remote GitHub Actions references on version tags and record their verified commits in `.github/workflows/actions.lock`.
- After adding, removing, or changing a remote `uses:` reference, install the GitHub CLI extension once with `gh extension install github/gh-actions-lock`, then run `gh actions-lock` and `gh actions-lock --verify` from the repository root.
- Do not edit `actions.lock` by hand; regenerate it with `gh actions-lock`.
- Renovate's `github-actions` manager is disabled because it updates workflow references without regenerating `actions.lock`. Update Action versions and the lockfile together by hand.
- Workflow files can differ between `main` and `for-business`. Verify and update the lockfile on the branch being changed.
