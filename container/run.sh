#!/bin/bash
set -euo pipefail

CONTAINER_DIR="$(cd "$(dirname "$0")" && pwd)"
LANGUAGE_DIR="$(dirname "$CONTAINER_DIR")"
REPO_DIR="$(dirname "$LANGUAGE_DIR")"
IMAGE_NAME="atcoder-$(basename "$LANGUAGE_DIR")"

# 明示的な指定がなければ、利用可能なコンテナランタイムを順に探す。
detect_runtime() {
    for cmd in docker podman container; do
        if command -v "$cmd" &>/dev/null; then
            echo "$cmd"
            return
        fi
    done
    echo "Error: docker, podman, or container not found" >&2
    exit 1
}

# コマンドと引数の使い方を表示して終了する。
usage() {
    cat <<EOF
Usage: $0 [--runtime <docker|podman|container>] <command> [args]

Commands:
  build              Build the container image (uses cache)
  rebuild            Rebuild from scratch (--no-cache)
  bash [dir]         Start bash in the container
                     dir: optional subdirectory to start in (e.g. abc/abc413)

Examples:
  $0 build
  $0 --runtime podman build
  $0 bash abc/abc413
EOF
    exit 1
}

RUNTIME=""
POSITIONAL=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --runtime)
            RUNTIME="${2:?--runtime requires a value}"
            shift 2
            ;;
        --runtime=*)
            RUNTIME="${1#*=}"
            shift
            ;;
        --*)
            echo "Error: unknown option '$1'" >&2
            usage
            ;;
        *)
            POSITIONAL+=("$1")
            shift
            ;;
    esac
done
# Expand safely even when empty (bash 3.2 on macOS errors on "${arr[@]}" under set -u).
set -- ${POSITIONAL[@]+"${POSITIONAL[@]}"}

# No command -> show help (before resolving the runtime, so help works anywhere).
if [[ $# -eq 0 ]]; then
    usage
fi

RUNTIME="${RUNTIME:-$(detect_runtime)}"

# buildとrebuildで共通のイメージをビルドする。
cmd_build() {
    # $1: optional extra build flag (e.g. --no-cache)
    echo "Building image with $RUNTIME..."
    $RUNTIME build ${1:+"$1"} -t "$IMAGE_NAME" -f "$CONTAINER_DIR/CONTAINERFILE" "$REPO_DIR"
}

# 解答とサンプルをホストに残すため、対象言語のディレクトリだけをマウントしてシェルを起動する。
cmd_bash() {
    if ! $RUNTIME image inspect "$IMAGE_NAME" &>/dev/null; then
        echo "Image not found. Building..."
        cmd_build
    fi

    local workdir="/work"
    if [[ -n "${1:-}" ]]; then
        mkdir -p "$LANGUAGE_DIR/$1"
        workdir="/work/$1"
    fi

    local run_args=(-it --rm)
    # 既定のデタッチキーでは次の入力までCtrl+pがコンテナに届かない。
    if [[ "$RUNTIME" == docker || "$RUNTIME" == podman ]]; then
        run_args+=(--detach-keys="ctrl-],ctrl-]")
    fi

    # Podmanではホストの所有者をubuntuに対応付け、マウント元の権限を変えずに解答を編集する。
    # dockerがPodmanのラッパーになっている環境でも同じ設定を使う。
    if [[ "$RUNTIME" == podman || ( "$RUNTIME" == docker && "$(docker --version)" == "podman version "* ) ]]; then
        run_args+=(--userns=keep-id:uid=1000,gid=1000)
    fi

    "$RUNTIME" run "${run_args[@]}" \
        -v "$LANGUAGE_DIR:/work" \
        -w "$workdir" \
        "$IMAGE_NAME" \
        bash
}

case "${1:-}" in
    build)   cmd_build ;;
    rebuild) cmd_build --no-cache ;;
    bash)    cmd_bash "${2:-}" ;;
    *)       usage ;;
esac
