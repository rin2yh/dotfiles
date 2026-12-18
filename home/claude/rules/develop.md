# 開発ルール

- タスク終了前に、各プロジェクトのCI関連コマンド（`lint`、`format`、`test`など）を実行する
- utilsフォルダ、ファイルの作成は禁止
- プロジェクトのメモリ（`~/.claude/projects/*/memory/`）には書き込まない
- GitHub のリポジトリは SSH の URL（`git@github.com:owner/repo.git`）で clone・push する。HTTPS の URL での clone や remote の設定はしない。HTTPS の認証設定（`gh auth setup-git`、`credential.helper` の追加、`git -c credential.helper=...`）も使わない
