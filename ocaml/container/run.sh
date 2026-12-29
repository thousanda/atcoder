#!/bin/bash
# 呼び出し元のパスからイメージ名とマウント先を決めるため、共通スクリプトを同じシェルで読み込む。
source "$(dirname "$0")/../../container/run.sh"
