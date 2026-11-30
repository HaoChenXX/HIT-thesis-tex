# new_project.ps1 -- 从 skill 资源新建一个 HIT 论文 LaTeX 工程目录
# 用法：pwsh scripts/new_project.ps1 -Target D:\thesis\my-paper [-Title "论文题目"]
param(
  [Parameter(Mandatory=$true)][string]$Target,
  [string]$Job = "main",
  [switch]$Force
)

$ErrorActionPreference = "Stop"
$assets = Join-Path (Split-Path -Parent $PSScriptRoot) "assets"

if (-not (Test-Path $assets)) { throw "找不到 assets 目录：$assets" }
if (Test-Path $Target) {
  if (-not $Force -and (Get-ChildItem $Target -File | Where-Object { $_.Extension -eq ".tex" })) {
    throw "目标目录已有 .tex 文件，如需覆盖请加 -Force：$Target"
  }
} else {
  New-Item -ItemType Directory -Force $Target | Out-Null
}

Copy-Item (Join-Path $assets "hithesis.sty") $Target -Force
Copy-Item (Join-Path $assets "refs.bib")     $Target -Force
Copy-Item (Join-Path $assets "template.tex") (Join-Path $Target "$Job.tex") -Force

Write-Host "已创建工程：$Target"
Write-Host "  $Job.tex        <- 替换导言区论文信息与正文"
Write-Host "  hithesis.sty    <- 版式实现，勿改（如需调整字号改这里）"
Write-Host "  refs.bib        <- 参考文献库"
Write-Host ""
Write-Host "编译：pwsh `"$PSScriptRoot\build.ps1`" -Dir `"$Target`" -Job $Job"
