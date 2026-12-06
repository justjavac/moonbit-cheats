#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

moon run --target native tools/prepare.mbtx
fus check --root .
fus build --root .

echo "已生成 public/ 下四个语言页面（由 Fus 构建）"
