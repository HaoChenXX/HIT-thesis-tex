# new_project.ps1 -- 从 skill 资源新建一个 HIT 论文 LaTeX 工程目录
# 用法：pwsh scripts/new_project.ps1 -Target D:\thesis\my-paper
#        -Parts cover,cnabstract,toc,refs       只保留指定部分（逗号分隔）
#        -Parts none                            只保留正文与结论，其余全删（课程报告常用）
#        -ListParts                             列出可选部分名后退出
param(
  [string]$Target,
  [string]$Job = "main",
  [string[]]$Parts = @(),
  [switch]$ListParts,
  [switch]$Force
)

$ErrorActionPreference = "Stop"
$assets = Join-Path (Split-Path -Parent $PSScriptRoot) "assets"

# 部分名 -> 中文说明（顺序即模板中的出现顺序）
$PART_INFO = [ordered]@{
  cover           = "封面"
  cnabstract      = "中文摘要+关键词"
  enabstract      = "英文摘要+Keywords"
  toc             = "目录"
  refs            = "参考文献"
  appendix        = "附录"
  acknowledgement = "致谢"
  declaration     = "原创性声明与使用授权书"
}

if ($ListParts) {
  Write-Host "可选部分（-Parts 后跟逗号分隔的名字）：`n"
  foreach ($k in $PART_INFO.Keys) { Write-Host ("  {0,-16} {1}" -f $k, $PART_INFO[$k]) }
  Write-Host "`n示例：-Parts cover,cnabstract,toc,refs"
  Write-Host "      -Parts none        （全部删除，只留正文）"
  Write-Host "      不传 -Parts        （保留全部，等同整篇毕设）"
  exit 0
}

if (-not $ListParts -and -not $Target) {
  throw "缺少 -Target 参数。用法：pwsh scripts/new_project.ps1 -Target <目录> [-Parts ...]`n查看可选部分：pwsh scripts/new_project.ps1 -ListParts"
}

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

#--------------------------------------------------------------------
# 按 -Parts 剥离未选部分
#--------------------------------------------------------------------
$texPath = Join-Path $Target "$Job.tex"

# 解析选择：空 => 全部保留；含 none => 全部删除
$remove = @()
$all = @($PART_INFO.Keys)
if ($Parts.Count -gt 0) {
  $norm = @()
  foreach ($p in $Parts) {
    if ($null -eq $p) { continue }
    foreach ($q in ($p -split ',')) {
      $t = $q.Trim().ToLower()
      if ($t) { $norm += $t }
    }
  }
  if ($norm -contains 'none') {
    $remove = $all
  }
  elseif ($norm -contains 'all') {
    $remove = @()
  }
  else {
    $unknown = @($norm | Where-Object { $all -notcontains $_ })
    if ($unknown.Count -gt 0) {
      throw ("未知部分名：{0}`n可用：{1}`n或 none / all" -f ($unknown -join ', '), ($all -join ', '))
    }
    $remove = @($all | Where-Object { $norm -notcontains $_ })
  }
}

# 无论是否删减，都走一遍：把 %%PART 标记本身从交付物中清理掉
$lines = [IO.File]::ReadAllLines($texPath, [Text.Encoding]::UTF8)
$out = New-Object 'System.Collections.Generic.List[string]'
$skip = ""
$removed = @{}
foreach ($ln in $lines) {
  $m = [regex]::Match($ln, '^%%PART:([A-Za-z]+)-(起|止)')
  if ($m.Success) {
    $name = $m.Groups[1].Value
    $edge = $m.Groups[2].Value
    if ($edge -eq '起') {
      if ($remove -contains $name) { $skip = $name }
      continue
    }
    else {
      if ($skip -eq $name) { $skip = ""; $removed[$name] = $true }
      continue
    }
  }
  if ($skip) { continue }
  $out.Add($ln)
}

# 删除后可能残留连续空行，压缩成最多一个空行
$clean = New-Object 'System.Collections.Generic.List[string]'
$prevBlank = $false
foreach ($ln in $out) {
  $isBlank = ($ln.Trim() -eq '')
  if ($isBlank -and $prevBlank) { continue }
  $clean.Add($ln)
  $prevBlank = $isBlank
}

[IO.File]::WriteAllLines($texPath, $clean, (New-Object Text.UTF8Encoding $false))
if ($remove.Count -gt 0) {
  Write-Host ("已按 -Parts 移除：{0}" -f (($remove | ForEach-Object { "$_($($PART_INFO[$_]))" }) -join '、')) -ForegroundColor Cyan
}
else {
  Write-Host "已保留全部结构（封面/摘要/目录/参考文献/附录/致谢/声明）" -ForegroundColor Cyan
}

Write-Host "`n已创建工程：$Target" -ForegroundColor Green
Write-Host "  $Job.tex        <- 替换导言区论文信息与正文"
Write-Host "  hithesis.sty    <- 版式实现，勿改（如需调整字号改这里）"
Write-Host "  refs.bib        <- 参考文献库"
Write-Host ""
Write-Host "编译：pwsh `"$PSScriptRoot\build.ps1`" -Dir `"$Target`" -Job $Job"
