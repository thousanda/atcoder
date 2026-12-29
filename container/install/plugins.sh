#!/bin/bash
# lazy.nvim自身も含め、Luaの読み込みやCのコンパイルより先にアーカイブを検証する。
set -euo pipefail
cd "$(dirname "$0")"
data="$HOME/.local/share/nvim"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# コミットを指定したGitHubのソースアーカイブを検証してから展開する。
extract_source() {
    local repo=$1 revision=$2 sha=$3 dest=$4
    echo "Installing $repo@$revision"
    download "https://codeload.github.com/$repo/tar.gz/$revision" "$sha" "$tmp/source.tar.gz"
    mkdir -p "$dest"
    tar -xzf "$tmp/source.tar.gz" --strip-components=1 -C "$dest"
}

# 取得済みの生成済みCソースだけを使い、インストーラーによる追加ダウンロードを避ける。
compile_parser() {
    local name=$1 src=$2
    local files=("$src/parser.c")
    if [[ -f "$src/scanner.c" ]]; then
        files+=("$src/scanner.c")
    fi
    cc -O2 -fPIC -shared -I"$src" "${files[@]}" -o "$data/site/parser/$name.so"
}

while read -r repo revision sha; do
    extract_source "$repo" "$revision" "$sha" "$data/lazy/${repo##*/}"
done < plugins.lock

mkdir -p "$data/site/parser"
for name in lua "$@"; do
    read -r repo revision sha < <(grep "/tree-sitter-$name " parsers.lock)
    src="$tmp/$name"
    extract_source "$repo" "$revision" "$sha" "$src"
    if [[ $name == ocaml ]]; then
        compile_parser ocaml "$src/grammars/ocaml/src"
        compile_parser ocaml_interface "$src/grammars/interface/src"
    else
        compile_parser "$name" "$src/src"
    fi
done
