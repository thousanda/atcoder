# コンテナの共通設定

各言語の`container/run.sh`から共通の起動処理を読み込む。
共有する設定や検証用のファイルを参照するため、ビルドコンテキストはリポジトリのルートにしている。
解答やGitの履歴までビルダーに送らないよう、[.dockerignore](../.dockerignore)で対象を絞っている。
実行時には各言語のディレクトリだけを`/work`にマウントする。

## 配布物の検証

ダウンロードしたファイルは実行や展開の前に検証し、不一致の場合はビルドを止める。
配布物と一緒にチェックサムが差し替えられても検出できるよう、期待値をこのリポジトリに記録する。

| 対象 | 検証方法 | 更新箇所 |
| --- | --- | --- |
| Ubuntu | ARM64とx86_64を含むイメージインデックスをダイジェストで固定 | 各言語の`CONTAINERFILE` |
| Ubuntuのパッケージ | [APTの署名付きメタデータとパッケージのハッシュ](https://manpages.debian.org/unstable/apt/apt-secure.8.en.html) | 各言語の`CONTAINERFILE` |
| Neovim | [公式リリース](https://github.com/neovim/neovim/releases/tag/v0.12.3)のアーカイブのSHA-256をCPUごとに照合 | [tools.sh](install/tools.sh) |
| NeovimプラグインとTreesitter | GitのコミットとソースアーカイブのSHA-256を固定 | [plugins.lock](install/plugins.lock)と[parsers.lock](install/parsers.lock) |
| online-judge-tools | 推移的な依存も含めてバージョンを固定し、[pipのハッシュ検証](https://pip.pypa.io/en/stable/topics/secure-installs/)を有効化 | [oj-requirements.txt](install/oj-requirements.txt) |
| opam本体 | 開発チームの公開鍵のSHA-256と指紋を固定し、配布バイナリのSHA-256とOpenPGP署名を検証 | [install-opam.sh](../ocaml/container/install-opam.sh) |
| OCamlのコンパイラとライブラリ | パッケージ定義のスナップショットをSHA-256で確認し、[opamのチェックサム必須設定](https://opam.ocaml.org/doc/man/opam-install.html)を使用 | [install-opam.sh](../ocaml/container/install-opam.sh)と[CONTAINERFILE](../ocaml/container/CONTAINERFILE) |

ハッシュで確認できるのは、レビューした配布物と同じ内容かどうかまで。
Neovim、プラグイン、パーサー、Pythonのwheel、個々のOCamlライブラリについては、配布者の署名を個別に検証していない。
APTは更新を取り込むため、各パッケージのバージョンを固定していない。
起動後に手動で追加したプラグインやパッケージはビルド時の検証の対象外になる。

## 更新の手順

1. 更新先の公式リリースと変更履歴を確認する。署名鍵が変わる場合は、新しい鍵の指紋を別経路でも確認する。
2. 取得先と検証値を一緒に更新する。単に検証が失敗しただけの場合は、期待値を書き換える前に原因を調べる。
3. 対象言語の`container/`で`./run.sh build`を実行し、起動、補完、サンプルテストを確認する。

### GitHubの配布物

リリースアセットのダイジェストは、たとえば次のコマンドで確認できる。

```bash
gh api repos/neovim/neovim/releases/tags/v0.12.3 --jq '.assets[] | [.name, .digest] | @tsv'
gh api repos/ocaml/opam/releases/tags/2.6.1 --jq '.assets[] | [.name, .digest] | @tsv'
```

opamの署名鍵の指紋は[公式リリースの案内](https://github.com/ocaml/opam/releases/tag/2.6.1)と照合する。
opam-repositoryにはパッケージのビルド手順とチェックサムが含まれるので、更新時は対象コミットの変更も確認する。

プラグインとパーサーのロックファイルは1行にリポジトリ、コミットID、SHA-256を空白区切りで記載する。
パーサーのリビジョンは固定したnvim-treesitterの`lockfile.json`と揃える。
レビューしたコミットのアーカイブを次のように取得し、内容とハッシュを確認する。

```bash
curl -fLsS "https://codeload.github.com/$repo/tar.gz/$revision" -o source.tar.gz
shasum -a 256 source.tar.gz
```

### Pythonの依存

oj用の仮想環境を使い、Pythonのソース配布物から追加のビルド処理が走らないようにwheelだけを許可している。
更新時はPyPIの各リリースでPython 3.12に対応するLinuxのARM64・x86_64向けwheelと共通wheelを確認する。
対象ファイルのSHA-256を`pip hash`でも照合し、推移的な依存を含めて更新する。
