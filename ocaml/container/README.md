# OCaml競プロ環境

NeovimでOCamlの解答を書き、問題URLからサンプルを取得してテストする。
提出はブラウザで行うので、コンテナにAtCoderのログイン情報を渡す必要はない。

## ビルドと起動

初回はOCaml 5.3.0をFlambda有効でソースからビルドし、ライブラリもインストールするため時間がかかる。
イメージがないときは`./run.sh bash`でも自動的にビルドが始まる。

Docker、Podman、Apple Containerのいずれかを用意し、ホストの`ocaml/container/`で実行する。

```bash
./run.sh build
./run.sh bash abc/abc086
```

`bash`の引数は`ocaml/`からの相対パスで、ディレクトリがなければ自動で作成する。
コンテナ内の`/work`がホストの`ocaml/`に対応するので、コンテナを終了しても解答やサンプルは残る。
Gitの操作はホスト側で行う。

## 実行ユーザー

システムパッケージの導入にはrootを使い、普段の作業とopam・Neovimのセットアップには一般ユーザーの`ubuntu`を使う。
Podmanでは`--userns=keep-id`でホストのユーザーをコンテナ内の`ubuntu` (UIDとGIDはともに1000) に対応付ける。
これにより、ホストのファイルの所有者や権限を変更せずにコンテナ内から解答を編集できる。

opamのパッケージとNeovimの設定は`/home/ubuntu`に置く。
起動後に追加したパッケージはコンテナの終了時に消えるため、毎回使いたいものは`CONTAINERFILE`に追加して再ビルドする。

## ランタイムと再ビルド

ランタイムは`docker`、`podman`、`container`の順に探す。
明示的に指定する場合は`./run.sh --runtime podman build`のように実行する。
DockerとPodmanでは、`Ctrl+p`で即座に上の行へ移動できるように、デタッチキーを`Ctrl+]`の2回押しに変更している。
設定変更を反映するには`./run.sh build`を使う。
`./run.sh rebuild`はコンパイラも含めてキャッシュを使わずに作り直す。

opam本体は開発チームの署名とSHA-256を確認してからインストールする。
パッケージ定義も固定しているため、新しいライブラリを導入する際は[配布物の検証と更新方法](../../container/README.md)を参照する。

## A問題からB問題に進む

コンテナ内で、まず問題ごとのディレクトリを準備する。

```bash
mlinit a
mlinit b
nvim a/main.ml
```

1. ノーマルモードで`<Space>cd`を押し、[ABC086 A](https://atcoder.jp/contests/abc086/tasks/abc086_a)の問題URLを貼り付けてEnterを押す。
2. 解答を書いて`:w`で保存し、`<Space>ct`でビルドとサンプルテストを行う。
3. ブラウザでAtCoderの提出画面に`main.ml`の内容を貼り付ける。
4. `:e b/main.ml`でB問題に切り替える。以降の操作はB問題のディレクトリが対象になる。

問題を後から追加する場合はNeovimから`:!mlinit c`を実行し、`:e c/main.ml`で開く。
`mlinit`は既存のファイルを上書きしない。

サンプルは解答と同じ階層の`test/`に保存する。
ログインが必要な問題などで取得できない場合は、ブラウザから入力例を`test/sample-1.in`、出力例を`test/sample-1.out`に保存する。
複数ある場合は番号を変えてペアを追加する。
既存の解答で`test/`がない場合は`tests/`も探す。

## Neovimの操作

### インサートモード

補完候補を表示している間も、Emacsと同じキーでカーソルを移動できる。

| キー | 操作 |
| --- | --- |
| `Ctrl+f` / `Ctrl+b` | 右 / 左に1文字移動 |
| `Ctrl+n` / `Ctrl+p` | 下 / 上に1行移動 |
| `Ctrl+a` / `Ctrl+e` | 行頭 / 行末に移動 |
| `Ctrl+d` / `Ctrl+h` | カーソルの右 / 左の1文字を削除 |
| `Ctrl+k` | カーソル位置から行末まで削除。行末では次の行とつなげる |
| `Ctrl+Space` | 補完候補を表示 |
| `Tab` / `Shift+Tab` | 次 / 前の補完候補を選択 |
| `Enter` | 補完候補を確定 |

### ノーマルモード

| キー | 操作 |
| --- | --- |
| `<Space>cd` | 問題URLを入力してサンプルを取得 |
| `<Space>cc` | Duneでビルド |
| `<Space>cr` | Duneで実行 |
| `<Space>ct` | ビルドしてサンプルをテスト |
| `<Space>cf` | ocamlformatで整形 |
| `<Space>ff` | ファイルを検索 |
| `<Space>fg` | ファイルの内容を検索 |
| `gd` | 定義へ移動 |
| `K` | カーソル位置のシンボルの説明を表示 |

## 環境の構成

- 2025年10月のジャッジ環境に合わせ、コンパイラと解答用ライブラリのバージョンを`CONTAINERFILE`で指定している。エディタの更新時にもこの部分のキャッシュを再利用できるようにインストール順を分けている。
- OCamlの言語サーバーが問題ごとのライブラリやビルド設定を認識できるように、1問につき1つのDuneプロジェクトを用意する。`mlinit`は`template/`から`main.ml`、`dune`、`dune-project`、`.ocamlformat`を配置する。
- Neovimの共通設定は[`container/nvim/init.lua`](../../container/nvim/init.lua)、OCaml用の設定は[`config/nvim/language.lua`](config/nvim/language.lua)にある。起動時に未検証のコードを取得しないように、プラグインとパーサーはビルド中に検証して配置する。
- シェルでは問題ディレクトリ内で`ojd <URL>`、`mlb`、`ojt`を使える。`mlb`と`ojt`はNeovimからも呼び出すので、対話シェル専用の設定から分離して`bin/`に置いている。
- 提出前にDuneを介さずにコンパイルしたい場合は、問題ディレクトリ内で`mlc`を実行する。
