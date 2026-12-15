#!/bin/sh
# 辞書を当てて textlint を呼ぶ。引数はそのまま textlint に渡る。
#
# mise は npm パッケージごとに別の prefix へ入れるため、textlint は隣に置かれた
# ルールを自力では見つけられない。NODE_PATH で場所を渡す。
# 置き場所は入れた時期で違う。古いものは <prefix>/lib/node_modules、
# 新しいものは <prefix>/node_modules に入るので、両方を渡す。
# ルール名を知っているのはこのファイルだけにする。フック側には持たせない。
# aube の起動スクリプトは NODE_PATH を上書きするため、Node.js で直接起動する。

set -u

DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd) || exit 1

textlint_prefix=$(mise where npm:textlint) || exit 1
NODE_PATH=
for pkg in textlint-rule-prh textlint-rule-preset-ja-technical-writing; do
  prefix=$(mise where "npm:$pkg") || exit 1
  NODE_PATH="${NODE_PATH:+$NODE_PATH:}$prefix/lib/node_modules:$prefix/node_modules"
done
export NODE_PATH

textlint_cli="$textlint_prefix/node_modules/textlint/bin/textlint.js"
if [ ! -f "$textlint_cli" ]; then
  textlint_cli="$textlint_prefix/lib/node_modules/textlint/bin/textlint.js"
fi
exec node "$textlint_cli" --config "$DIR/.textlintrc.json" --format compact "$@"
