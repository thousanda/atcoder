# コンテナのシェル設定 (エイリアス・環境変数・競プロ用ヘルパー)。.bashrc から読み込む。

# opam (OCaml のツール群を PATH などに反映)
eval "$(opam env)"

# ls
alias ls='ls -F --color=auto'
alias ll='ls -l'
alias la='ls -a'
alias lla='ls -l -a'
alias l='ls -1'
alias s='ls'
alias sl='ls'

# cd
alias ..='cd ../'
alias ...='cd ../../'
alias ....='cd ../../../'
alias cdgitroot='cd "$(git rev-parse --show-toplevel)"'

# ファイル操作 (上書き・削除前に確認)
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'

# その他
alias ks='pwd'
alias grep='grep --color=auto'

# エディタ
export EDITOR=nvim
export VISUAL=nvim

# ---- 競プロ用ヘルパー ----

# mlinit   カレントディレクトリに dune プロジェクト一式を配置する
#          (main.ml, dune, dune-project, .ocamlformat。既にあるファイルは触らない)。
#          acc new を使う場合はテンプレートから配置されるので不要。
mlinit() {
    local f
    for f in main.ml dune dune-project .ocamlformat; do
        [ -e "$f" ] || command cp "/opt/atcoder-template/$f" .
    done
}

# mlb   dune でビルドする。実行ファイルは ./_build/default/main.exe。
mlb() {
    dune build ./main.exe
}

# ojt   ビルドしてから oj でサンプルテストを回す。
#       テストの置き場所は oj d なら test/、acc new なら tests/ なので両対応。
ojt() {
    mlb || return
    local dir=test
    [ -d test ] || { [ -d tests ] && dir=tests; }
    oj t -c ./_build/default/main.exe -d "$dir"
}

# ojd <url>   サンプルケースを test/ にダウンロードする。
alias ojd='oj d'

# mlc [src.ml]   AtCoder のジャッジと同じコマンドでコンパイルする (提出前の確認用)。
#                dune を経由しないので、成果物 (*.cmi など) がカレントに散らかる点に注意。
mlc() {
    local src="${1:-main.ml}"
    ocamlfind ocamlopt -O2 -o "${src%.*}" "$src" -linkpkg -thread \
        -package str,num,zarith,threads,containers,core,iter,batteries
}
