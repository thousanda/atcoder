# OCaml競プロ環境

OCamlでAtCoderを解くためのコンテナ環境。コンパイラ、Neovim、AtCoder用CLIが一通り入っている。

## 含まれるもの

- **OCamlツールチェイン**: OCaml 5.3.0 (flambda、ジャッジと同じ), dune, ocamlfind, utop
- **ライブラリ**: ジャッジ (2025/10) で使えるもの一式 (str, num, zarith, containers, core, iter, batteries)
- **エディタ**: Neovim + LSP (ocaml-lsp-server) + ocamlformat + 補完 + シンタックスハイライト
- **AtCoderツール**: online-judge-tools (oj), atcoder-cli (acc), aclogin

## ビルドと起動

```bash
# イメージをビルド (コンパイラをソースから作るので初回は20分程度かかる)
./run.sh build

# bash に入る (引数でサブディレクトリを指定でき、なければ作成される)
./run.sh bash
./run.sh bash abc/abc413
```

docker, podman, Apple Container (container) のいずれかが必要。インストール済みのものを自動検出する。
明示したい場合は `--runtime` で指定する。

```bash
./run.sh --runtime podman build
```

## 問題ディレクトリの構成

LSP (ocaml-lsp-server) がまともに動くように、問題ディレクトリごとに小さなduneプロジェクトを置く。
`mlinit` (または acc のテンプレート) が main.ml, dune, dune-project, .ocamlformat を配置する。
ビルド成果物は `_build/` に入り、実行ファイルは `_build/default/main.exe`。
提出するのは main.ml だけ。

## 問題を解く

```bash
# コンテナ内で。問題ごとにディレクトリを切る
mkdir -p abc/abc999/a && cd abc/abc999/a

# duneプロジェクト一式を配置
mlinit

# テストケースを取得 (ojd = oj d)
ojd https://atcoder.jp/contests/abc999/tasks/abc999_a

# 編集
nvim main.ml

# ビルドしてテスト (ojt = dune build + oj t)
ojt

# 提出
oj s https://atcoder.jp/contests/abc999/tasks/abc999_a main.ml
```

`mlinit` / `ojt` / `ojd` はコンテナに入れてあるヘルパー。素の `oj`, `dune`, `ocamlfind` ももちろん使える。

## acc でまとめて解く

atcoder-cli (acc) を使うと、コンテストの全問題ディレクトリ作成・サンプル取得・提出をまとめて行える。

### 初回だけの設定

ログイン状態とテンプレートはホスト側 (`~/.local/share/atcoder-ocaml/`) に永続化されるので、設定は一度だけでよい。

AtCoder が Cloudflare Turnstile を導入した (2025/04) ため、`acc login` / `oj login` の
パスワードログインは失敗する。代わりに aclogin でブラウザのセッションを移植する:

1. ブラウザで atcoder.jp にログインする
2. 開発者ツール → Application → Cookies → `https://atcoder.jp` → `REVEL_SESSION` の値をコピーする
3. コンテナ内で以下を実行する

```bash
aclogin                            # プロンプトに REVEL_SESSION を貼ると oj と acc の両方に書き込まれる
acc config default-template ocaml  # duneプロジェクトの雛形を自動配置する
```

セッションは半年程度有効。ブラウザ側でログアウトすると無効になるので注意
(切れたら aclogin をやり直す)。

### 普段の流れ

```bash
# コンテストの作業ディレクトリを一括生成 (対話で問題を選ぶ。サンプルも取得される)
acc new abc999
cd abc999/a

# 編集 (main.ml などは雛形から生成済み)
nvim main.ml

# ビルドしてテスト (ojt は test/ と acc の tests/ 両方に対応)
ojt

# 提出
acc submit main.ml
```

テンプレートの実体は `acc-template/` (main.ml, dune, dune-project, .ocamlformat, template.json)。
`run.sh` が初回起動時に acc の設定ディレクトリへ配置する。

### エイリアス・ヘルパー

`shell/bashrc.sh` をシェル起動時に読み込んでいる。主なもの:

- `mlinit` - duneプロジェクト一式をカレントディレクトリに配置 (既にあるファイルは触らない)
- `mlb` - `dune build ./main.exe`
- `ojt` - ビルドして `oj t` でサンプルテスト
- `ojd <url>` - サンプルケースを `test/` にダウンロード (`oj d`)
- `mlc [src.ml]` - ジャッジと同じ `ocamlfind ocamlopt` コマンドでコンパイル (提出前の確認用)
- ほかに `ll`, `la`, `..`, `cdgitroot`, `cp/mv/rm -i` など

`EDITOR` / `VISUAL` は `nvim` に設定済み。

### Neovimのキーバインド

`<leader>` = Space。

- `<Space>cc` - ビルド (dune build)
- `<Space>cr` - 実行
- `<Space>ct` - ビルドして oj でテスト
- `<Space>cf` - フォーマット (ocamlformat)
- `<Space>ff` - ファイル検索
- `<Space>fg` - grep検索
- `gd` - 定義へジャンプ
- `K` - ホバー

## ファイル構成

- `CONTAINERFILE` - コンテナ定義
- `run.sh` - ビルド・起動スクリプト
- `config/nvim/init.lua` - Neovim設定 (lazy.nvim, ocamllsp, nvim-cmp, treesitter, telescope, catppuccin)
- `shell/bashrc.sh` - エイリアス・エディタ設定・競プロ用ヘルパー (mlinit, mlb, ojt, ojd, mlc)
- `acc-template/` - 問題ディレクトリの雛形 (main.ml, dune, dune-project, .ocamlformat, template.json)。
  acc 用であると同時に、`mlinit` もイメージ内のコピー (`/opt/atcoder-template`) を使う
