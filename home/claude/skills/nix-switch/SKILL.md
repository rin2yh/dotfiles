---
name: nix-switch
description: この dotfiles リポジトリの nix-darwin / home-manager 設定を反映する手順（`nix run .#switch` の後に必ず `nix run .#clean` でストアを掃除する）。「switch して」「ビルドして」「darwin-rebuild して」「設定を反映して」と言われたとき、または machine.nix・darwin/ 配下・flake.nix / flake.lock・home.packages・Homebrew の cask・home.file / xdg.configFile の symlink 追加を変えて反映が要るときに使う。ただし mkOutOfStoreSymlink で張った既存ファイル（.zshrc・nvim/・claude/ 配下・ghostty/ など）の中身を書き換えただけなら保存した時点で反映済みなので、ビルドは走らせない。
---

## ビルドが要るかを先に判断する

`home/` 配下の多くは `mkOutOfStoreSymlink` でリポジトリを直接指しているので、既存ファイルの編集は保存した時点で反映されている。変更に `.nix` か `flake.lock` が含まれないならビルドしない。

## 手順

Bash の timeout を最大にして、リポジトリのルートで実行する。switch が失敗したら clean は走らない。

```bash
nix run .#switch && nix run .#clean
```

完了後、シェルの設定が変わった場合は `exec zsh -l` で読み直すよう伝える。
