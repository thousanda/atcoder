#!/bin/bash
# Neovimとojを固定した配布物から導入する。管理者権限で実行するのはイメージの作成時だけ。
set -euo pipefail
cd "$(dirname "$0")"

case "$(uname -m)" in
    aarch64|arm64) arch=arm64; sha=e055af73fa9c72b37456da8d204fa5c09850bc07e80e9176fe3b87d4afb7a3fc ;;
    x86_64) arch=x86_64; sha=c441b547142860bf01bcce39e36cbed185c41112813e15443b16e5237750724d ;;
    *) echo "Unsupported architecture" >&2; exit 1 ;;
esac
download "https://github.com/neovim/neovim/releases/download/v0.12.3/nvim-linux-$arch.tar.gz" \
    "$sha" /tmp/nvim.tar.gz
tar -C /opt -xzf /tmp/nvim.tar.gz
ln -s "/opt/nvim-linux-$arch/bin/nvim" /usr/local/bin/nvim
rm /tmp/nvim.tar.gz

# ソース配布のビルド時に追加の依存を取得しないよう、ハッシュを確認できるwheelだけを使う。
python3 -m venv /opt/oj
/opt/oj/bin/pip install --disable-pip-version-check --no-cache-dir --require-hashes \
    --only-binary=:all: -r oj-requirements.txt
ln -s /opt/oj/bin/oj /usr/local/bin/oj
oj --help >/dev/null
