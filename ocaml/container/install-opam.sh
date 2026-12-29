#!/bin/bash
# opam本体のリリース署名とSHA-256を確認し、同じビルドで使うパッケージ定義も固定する。
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

# https://github.com/ocaml/opam/releases/tag/2.6.1 に掲載された開発チームの鍵だけを信頼する。
fingerprint=92C526AE50DF39470EB2911BED4CF1CA67CBAA92
download https://opam.ocaml.org/opam-dev-pubkey.pgp \
    d6f2efcb9d76fb490db8dd955f5f87d18907cf1b5c286c6c47cb1c1363bf5cb7 key.asc
export GNUPGHOME="$tmp"
gpg --batch --dearmor -o opam.gpg key.asc
test "$(gpg --batch --show-keys --with-colons key.asc | awk -F: '/^fpr:/ {print $10; exit}')" = "$fingerprint"

case "$(uname -m)" in
    aarch64|arm64) arch=arm64; sha=8b24ef2f3f44a31763f54878454fb52afa1f2db7e00abed58b8d4e7ee7e290a6 ;;
    x86_64) arch=x86_64; sha=b533d393a6967150d6ef41cb3d71e147e93ecbabeb59e921aa412c0ae79ebe3d ;;
    *) echo "Unsupported architecture" >&2; exit 1 ;;
esac
url="https://github.com/ocaml/opam/releases/download/2.6.1/opam-2.6.1-$arch-linux"
download "$url" "$sha" opam
curl --proto '=https' --proto-redir '=https' --retry 3 -fsSL "$url.sig" -o opam.sig
gpgv --keyring "$tmp/opam.gpg" opam.sig opam
install -m 0755 opam /usr/local/bin/opam

# パッケージのチェックサムとビルド手順を含むため、リポジトリのスナップショットも展開前に検証する。
revision=ac159f7c492b4c204c8a477786afc3fcad505dbf
download "https://codeload.github.com/ocaml/opam-repository/tar.gz/$revision" \
    cb983a674fc8f60593ad8eb075e89b067e94ff67b4e9f48aea93c6711180bc14 repo.tar.gz
mkdir /opt/opam-repository
tar -xzf repo.tar.gz --strip-components=1 -C /opt/opam-repository
