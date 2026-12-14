# github actions rules

- 利用するActionsのversionは最新のバージョンを使う
- バージョンは workflow lockfile（`.github/workflows/actions.lock`）で固定する
  - `uses:` を追加・変更したら `gh actions-lock` を実行し、lockfile を一緒にコミットする。lockfile は手で編集しない
  - `uses:` は full semver tag（例: `actions/checkout@v7.0.1`）で書く。SHA を書いても `gh actions-lock` が tag に書き換え、SHA は lockfile 側で固定される
  - CI に `gh actions-lock --verify` を入れ、lockfile の更新漏れを検知する
