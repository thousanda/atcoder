# Python競プロ環境

NeovimでPythonの解答を書き、AtCoderの問題URLからサンプルを取得してテストする。
提出はブラウザで行うため、コンテナにAtCoderのログイン情報を渡す必要はない。

## ビルドと起動

Docker、Podman、Apple Containerのいずれかをインストールし、ホストの`python/container/`で実行する。

```bash
./run.sh build
./run.sh bash abc/abc086/a
```

`bash`の引数は`python/`からの相対パスで、ディレクトリがなければ自動で作成する。
引数を省略すると`python/`に対応する`/work`から始まる。
解答とサンプルはホストに残るので、コンテナを終了しても同じ場所から再開できる。

ランタイムは`docker`、`podman`、`container`の順に探す。
明示的に指定する場合は`./run.sh --runtime podman build`のように実行する。
DockerとPodmanでは、`Ctrl+p`で即座に上の行へ移動できるように、デタッチキーを`Ctrl+]`の2回押しに変更している。
環境設定を変更したら再度`./run.sh build`を実行する。
キャッシュを使わずにビルドする場合は`./run.sh rebuild`を使う。

## 実行ユーザーと配布物の検証

Neovimの設定と普段の作業には一般ユーザーの`ubuntu`を使う。
Podmanではホストのファイルの所有者を変えずに編集できるように、`--userns=keep-id`でホストのユーザーをコンテナ内の`ubuntu` (UIDとGIDはともに1000) に対応付ける。

Ubuntuのイメージをダイジェストで固定し、Neovim、プラグイン、パーサー、ojとその依存はビルド中にハッシュを検証してから導入する。
更新時は[配布物の検証と更新方法](../../container/README.md)を参照する。

## 1問解く

1. コンテナ内で`nvim main.py`を実行する。
2. ノーマルモードで`<Space>cd`を押し、[ABC086 A](https://atcoder.jp/contests/abc086/tasks/abc086_a)などの問題URLを貼り付けてEnterを押す。
3. 解答を書いて`:w`で保存し、`<Space>ct`でサンプルテストを行う。
4. ブラウザでAtCoderの提出画面に解答を貼り付ける。

B問題に進むときはNeovimで`:!mkdir -p ../b`を実行し、`:e ../b/main.py`で開く。
コンテナを起動し直す必要はない。

サンプルは編集中のファイルと同じ階層の`test/`に保存する。
テストには保存済みのファイルを使うため、解答を書き直すたびにサンプルを取得する必要はない。
ログインが必要な問題などで取得できない場合は、ブラウザから入力例を`test/sample-1.in`、出力例を`test/sample-1.out`に保存する。
複数ある場合は番号を変えてペアを追加する。

## Neovimの操作

OCamlと同じライトテーマ「Catppuccin Latte」を使い、カーソルにもテーマの色を適用する。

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
| `<Space>cc` | 構文をチェック |
| `<Space>cr` | ターミナルで実行 |
| `<Space>ct` | サンプルをテスト |
| `<Space>cf` | autopep8で整形 |
| `<Space>ff` | ファイルを検索 |
| `<Space>fg` | ファイルの内容を検索 |
| `gd` | 定義へ移動 |
| `K` | カーソル位置のシンボルの説明を表示 |

## PythonとPyPy

構文チェックと手動実行にはCPythonを使う。
サンプルテストも標準ではCPythonで実行する。
PyPyで提出する場合は、コンテナ内の問題ディレクトリで次のように処理系を指定して確認できる。

```bash
PYTHON=pypy3 ojt
```

Neovimでも`PYTHON=pypy3 nvim main.py`で起動すると、`<Space>ct`でPyPyを使える。
Ubuntu 24.04のパッケージを使うため、CPythonはPython 3.12、PyPyはPython 3.9に対応する。
AtCoderとバージョンや利用できるライブラリが異なる場合がある。

## 環境の構成

- コンテナには`python/`だけをマウントする。Gitの操作はホスト側で行う。
- 別の問題のサンプルと混ざらないように、1問につき1つのディレクトリを用意して`main.py`とサンプルをまとめる。
- 補完と診断にはpylsp、整形にはautopep8を使う。Neovimの共通設定は[`container/nvim/init.lua`](../../container/nvim/init.lua)、Python用の設定は[`config/nvim/language.lua`](config/nvim/language.lua)にある。
- サンプル取得とテストにはonline-judge-tools (oj) を使う。解答からojの依存ライブラリを誤って使わないよう、ojは専用の仮想環境に入れる。
- シェルでも`ojd <URL>`でサンプル取得、`ojt`でテストができる。既存の解答は`ojt a.py`のようにファイル名を指定できる。解答と同じ階層の`test/`がなければ`tests/`を探す。
