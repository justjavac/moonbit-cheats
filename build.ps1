$ErrorActionPreference = "Stop"
Set-Location -Path $PSScriptRoot

moon run --target native tools/prepare.mbtx
fus check --root .
fus build --root .

Write-Host "已生成 public/ 下四个语言页面（由 Fus 构建）"
