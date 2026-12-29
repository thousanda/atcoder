# opam (OCaml のツール群を PATH などに反映)
eval "$(opam env)"

# mlc [src.ml]   AtCoder のジャッジと同じコマンドでコンパイルする (提出前の確認用)。
#                dune を経由しないので、成果物 (*.cmi など) がカレントに散らかる点に注意。
mlc() {
    local src="${1:-main.ml}"
    ocamlfind ocamlopt -O2 -o "${src%.*}" "$src" -linkpkg -thread \
        -package str,num,zarith,threads,containers,core,iter,batteries
}
