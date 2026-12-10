#!/usr/bin/env zsh
# 2つのチェックアウトについて、Neovimの起動時間（--startuptime の NVIM STARTED まで）を比較し、
# 結果をMarkdownで出力する。設定・データは作業ディレクトリ内に閉じるので $HOME は汚さない。
#
#   bench.zsh <base-dir> <head-dir> [rounds]

emulate -L zsh
setopt err_exit pipe_fail

typeset -A dirs=(base ${${1:?base dir}:A} head ${${2:?head dir}:A})
rounds=${3:-15}

state=${RUNNER_TEMP:-/tmp}/nvim-startup-bench
mkdir -p $state
warmup=${0:A:h}/warmup.lua

user=$(nix eval --raw --file $dirs[head]/machine.nix --apply 'm: m.username')

# base と head の home.packages（nvim, tree-sitter など）をビルドする
typeset -A pkgs
for name in base head; do
  print -u2 "==> build $name"
  pkgs[$name]=$(
    nix build --no-link --print-out-paths \
      "$dirs[$name]#darwinConfigurations.default.config.home-manager.users.$user.home.path" |
      head -n 1
  )
  [[ -x $pkgs[$name]/bin/nvim ]] || { print -u2 "nvim not found in $pkgs[$name]"; exit 1 }
done

# 両方で同じファイルを開く。FileType で treesitter や LSP の設定が動く
file=$dirs[head]/home/nvim/init.lua
typeset -A cases=(
  empty ''
  file $file
)
metrics=(empty file)
typeset -A labels=(
  empty '引数なし'
  file 'Luaファイルを開く'
)

# 設定ごとに XDG ディレクトリを分け、プラグインやパーサーを独立して持つ
run_nvim() {
  local name=$1
  shift
  env \
    PATH=$pkgs[$name]/bin:$PATH \
    XDG_CONFIG_HOME=$state/$name/config \
    XDG_DATA_HOME=$state/$name/data \
    XDG_STATE_HOME=$state/$name/state \
    XDG_CACHE_HOME=$state/$name/cache \
    nvim "$@"
}

for name in base head; do
  print -u2 "==> setup $name"
  mkdir -p $state/$name/config
  ln -sfn $dirs[$name]/home/nvim $state/$name/config/nvim
  # プラグインとtreesitterパーサーを導入しきってから計測する
  run_nvim $name --headless --cmd "luafile $warmup" </dev/null >&2
done

measure() {
  local name=$1 target=$2 log=$state/startuptime.log
  rm -f $log
  run_nvim $name --headless --startuptime $log \
    +'lua vim.schedule(function() vim.cmd("qall!") end)' ${target:+$target} </dev/null >/dev/null 2>&1
  awk '/NVIM STARTED/ { t = $1 } END { print t + 0 }' $log
}

median() {
  local -a v=(${(on)=1})
  print -- ${v[(( ($#v + 1) / 2 ))]}
}

# ラウンド0はウォームアップとして捨てる
typeset -A samples
for i in {0..$rounds}; do
  print -u2 "==> round $i/$rounds"
  for name in base head; do
    for m in $metrics; do
      t=$(measure $name $cases[$m])
      if (( i > 0 )); then
        samples[$name:$m]+=" $t"
      fi
    done
  done
done

print -- '### Neovim 起動時間'
print
print -- "\`--startuptime\` の NVIM STARTED までの時間（${rounds}回の中央値）"
print
print -- '| 起動方法 | base | PR | 差分 |'
print -- '|---|---:|---:|---:|'
for m in $metrics; do
  b=$(median $samples[base:$m])
  h=$(median $samples[head:$m])
  d=$(( h - b ))
  printf '| %s | %.1f ms | %.1f ms | %+.1f ms (%+.1f%%) |\n' $labels[$m] $b $h $d $(( d * 100.0 / b ))
done
print
print -- "CIランナーでの計測値なので、実機の値とは異なる。base: \`$(git -C $dirs[base] rev-parse --short HEAD)\`"
