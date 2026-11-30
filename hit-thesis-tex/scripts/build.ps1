# build.ps1 -- 编译 HIT 论文 LaTeX 工程：xelatex -> biber -> xelatex -> xelatex
# 用法：pwsh scripts/build.ps1 -Dir . -Job main
param(
  [string]$Dir = ".",
  [string]$Job = "main",
  [switch]$Clean
)

$ErrorActionPreference = "Stop"
$Dir = (Resolve-Path $Dir).Path
Push-Location $Dir
try {
  function Find-Tool([string]$name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $cand = Join-Path $env:APPDATA "TinyTeX\bin\windows\$name.exe"
    if (Test-Path $cand) { return $cand }
    throw "未找到 $name：请安装 TeX Live/TinyTeX 并加入 PATH"
  }

  $xelatex = Find-Tool "xelatex"
  $biber   = $null
  try { $biber = Find-Tool "biber" } catch { }

  if ($Clean) {
    Get-ChildItem -File | Where-Object { $_.Extension -in ".aux", ".log", ".toc", ".out", ".bcf", ".blg", ".run.xml", ".bbl", ".lof", ".lot" } |
      Remove-Item -Force -ErrorAction SilentlyContinue
  }

  $tex = "$Job.tex"
  if (-not (Test-Path $tex)) { throw "找不到源文件 $tex" }

  function Run-XeLaTeX([string]$label) {
    Write-Host "==> $label : xelatex $tex" -ForegroundColor Cyan
    & $xelatex -interaction=nonstopmode -file-line-error -synctex=0 $tex | Out-Null
    return $LASTEXITCODE
  }

  Run-XeLaTeX "第 1 遍" | Out-Null
  if ((Test-Path "$Job.bcf") -and $biber) {
    Write-Host "==> biber $Job" -ForegroundColor Cyan
    & $biber $Job | Out-Null
  }
  elseif ((Test-Path "$Job.bcf") -and -not $biber) {
    Write-Warning "存在 $Job.bcf 但未找到 biber，参考文献可能为空"
  }
  Run-XeLaTeX "第 2 遍" | Out-Null
  Run-XeLaTeX "第 3 遍" | Out-Null

  $pdf = "$Job.pdf"
  $log = "$Job.log"
  if (-not (Test-Path $pdf)) {
    Write-Host "`n[失败] 未生成 $pdf" -ForegroundColor Red
    if (Test-Path $log) {
      Write-Host "`n--- 日志中的错误（前 40 条）---" -ForegroundColor Yellow
      Select-String -Path $log -Pattern '^.*?:\d+: ' -AllMatches |
        Select-Object -First 40 |
        ForEach-Object { $_.Line }
      Select-String -Path $log -Pattern '^! ' | Select-Object -First 20 | ForEach-Object { $_.Line }
    }
    exit 1
  }

  $logText = Get-Content $log -Raw -Encoding UTF8
  $pages = "未知"
  if ($logText -match 'Output written on .*?\((\d+) pages?') { $pages = $Matches[1] }

  $errors   = @([regex]::Matches($logText, '(?m)^(.*?:\d+: .*)$')   | ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique)
  $bangErr  = @([regex]::Matches($logText, '(?m)^! .*$')            | ForEach-Object { $_.Value } | Select-Object -Unique)
  $missing  = @([regex]::Matches($logText, 'Missing character: There is no .*? in font') | ForEach-Object { $_.Value } | Select-Object -Unique)
  $overfull = @([regex]::Matches($logText, '(?m)^Overfull \\hbox') | ForEach-Object { $_.Value })

  Write-Host "`n===== 编译结果 =====" -ForegroundColor Green
  Write-Host ("PDF      : {0}  ({1} 页, {2:N1} KB)" -f $pdf, $pages, ((Get-Item $pdf).Length / 1KB))
  Write-Host ("错误     : {0}" -f ($errors.Count + $bangErr.Count))
  Write-Host ("缺字警告 : {0}" -f $missing.Count)
  Write-Host ("Overfull : {0}" -f $overfull.Count)

  if ($errors.Count + $bangErr.Count -gt 0) {
    Write-Host "`n--- 错误明细 ---" -ForegroundColor Yellow
    ($errors + $bangErr) | Select-Object -First 30 | ForEach-Object { Write-Host "  $_" }
  }
  if ($missing.Count -gt 0) {
    Write-Host "`n--- 缺字（会显示为空框，需换字体或换字符）---" -ForegroundColor Yellow
    $missing | Select-Object -First 15 | ForEach-Object { Write-Host "  $_" }
  }
}
finally {
  Pop-Location
}
