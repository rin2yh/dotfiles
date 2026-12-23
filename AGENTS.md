# Agent Instructions

## AI文体チェック

- `gh` でPRやIssueを投稿する前に、本文を`~/.config/textlint/lint.sh`で検査する。フックは`gh`での投稿を検査しない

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
