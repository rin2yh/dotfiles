---
name: nix-switch
description: この dotfiles リポジトリの nix-darwin / home-manager 設定を反映する手順（`nix run .#switch` の後に必ず `nix run .#clean` でストアを掃除する）。「switch して」「ビルドして」「darwin-rebuild して」「設定を反映して」と言われたとき、または machine.nix・darwin/ 配下・flake.nix / flake.lock・home.packages・Homebrew の cask・home.file / xdg.configFile の symlink 追加を変えて反映が要るときに使う。ただし mkOutOfStoreSymlink で張った既存ファイル（.zshrc・nvim/・claude/ 配下・ghostty/ など）の中身を書き換えただけなら保存した時点で反映済みなので、ビルドは走らせない。
---

# nix-switch

## ビルドが要るかを先に判断する

`home/` 配下の多くは `mkOutOfStoreSymlink` でリポジトリを直接指しているので、既存ファイルの編集は保存した時点で反映されている。次のどれにも当たらなければビルドしない。

- `machine.nix` の変更
- `darwin/` 配下の変更（Homebrew の cask / brew を含む）
- `flake.nix` / `flake.lock` の更新
- `home/*.nix` の変更（`home.packages` の追加・削除、`home.file` / `xdg.configFile` の symlink 追加など）

迷ったら `git diff --name-only` で変えたファイルを見て、`.nix` / `flake.lock` を含むかで決める。

## 手順

リポジトリのルートで、順に実行する。

```bash
nix run .#switch   # nix-darwin + home-manager を反映（内部で sudo を使う）
nix run .#clean    # nh clean all --keep-since 30d --keep-one
```

- switch が成功したら、毎回続けて clean まで実行する。ストアが膨らみやすいため。
- switch が失敗したら clean は実行せず、エラーを報告する。
- 実行時間が長いので、Bash の timeout は長め（最大値）にする。
- 完了後、シェルの設定が変わった場合は `exec zsh -l` で読み直すよう伝える。
