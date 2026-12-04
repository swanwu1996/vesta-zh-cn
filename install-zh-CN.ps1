[CmdletBinding()]
param(
    [string] $ProgramDirectory,
    [string] $Destination = (Join-Path $env:LOCALAPPDATA 'Programs\VESTA-3.5.8-zh-CN')
)

$ErrorActionPreference = 'Stop'
$sourceHash = 'F6A56CE799F46E6CA3B9864753C87BD7371B2726723CF45023C1AC83A0A200E7'
$patchedHash = '02A247421EB20DE32C0C35B92F3FB4B8ED992C67045BF7C1E485F2D4939C793F'
if (-not $ProgramDirectory) {
    $packages = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'
    $ProgramDirectory = Join-Path $packages 'KoichiMomma.VESTA_Microsoft.Winget.Source_8wekyb3d8bbwe\VESTA-win64'
}
$sourceDir = (Resolve-Path -LiteralPath $ProgramDirectory).ProviderPath.TrimEnd('\')
$sourceExe = Join-Path $sourceDir 'VESTA.exe'
if ((Get-FileHash -LiteralPath $sourceExe).Hash -ne $sourceHash) {
    throw '原版文件校验失败。请选择官方 Windows x64 3.5.8 的 VESTA.exe 所在目录。'
}
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination).TrimEnd('\')
if ($target.Equals($sourceDir, [StringComparison]::OrdinalIgnoreCase) -or
    $target.StartsWith($sourceDir + '\', [StringComparison]::OrdinalIgnoreCase)) {
    throw '请选择官方安装目录之外的目标目录。'
}
$targetExe = Join-Path $target 'VESTA.exe'
if (Test-Path -LiteralPath $target) {
    if ((Test-Path -LiteralPath $targetExe -PathType Leaf) -and
        (Get-FileHash -LiteralPath $targetExe).Hash -eq $patchedHash) {
        Write-Output "已检测到相同的汉化主程序：$targetExe"
        return
    }
    throw '目标目录已存在。请用 -Destination 指定新的目录。'
}

$rows = @(Get-Content -LiteralPath (Join-Path $PSScriptRoot 'translations.json') -Raw -Encoding UTF8 | ConvertFrom-Json)
if ($rows.Count -ne 608) { throw '译文条目数与本版补丁不符。' }
$bytes = [IO.File]::ReadAllBytes($sourceExe)
$encodings = @{ gbk = [Text.Encoding]::GetEncoding(936); utf16le = [Text.Encoding]::Unicode }
foreach ($row in $rows) {
    $encoder = $encodings[[string]$row.encoding]
    if (-not $encoder) { throw "未知编码：$($row.encoding)" }
    $original = $encoder.GetBytes([string]$row.source)
    $translation = $encoder.GetBytes([string]$row.translation)
    $offset = [int]$row.offset
    $length = [Math]::Max($original.Length, $translation.Length) + $encoder.GetByteCount([string][char]0)
    if ($offset -lt 0 -or $offset -gt $bytes.Length - $length) { throw "偏移越界：$offset" }
    for ($i = 0; $i -lt $length; $i++) {
        $expected = if ($i -lt $original.Length) { $original[$i] } else { 0 }
        if ($bytes[$offset + $i] -ne $expected) { throw "原文或填充字节校验失败：$offset" }
    }
    [Array]::Clear($bytes, $offset, $length)
    [Array]::Copy($translation, 0, $bytes, $offset, $translation.Length)
}

$parent = Split-Path -Parent $target
[void][IO.Directory]::CreateDirectory($parent)
$stage = Join-Path $parent ('vesta-stage-' + [Guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $stage -ErrorAction Stop)
try {
    foreach ($item in (Get-ChildItem -LiteralPath $sourceDir -Force)) {
        Copy-Item -LiteralPath $item.FullName -Destination $stage -Recurse
    }
    $stagedExe = Join-Path $stage 'VESTA.exe'
    [IO.File]::WriteAllBytes($stagedExe, $bytes)
    if ((Get-FileHash -LiteralPath $stagedExe).Hash -ne $patchedHash) {
        throw '生成的主程序校验失败。'
    }
    [IO.Directory]::Move($stage, $target)
} finally {
    if ((Test-Path -LiteralPath $stage) -and
        ([IO.Path]::GetDirectoryName([IO.Path]::GetFullPath($stage)) -eq $parent) -and
        ([IO.Path]::GetFileName($stage) -match '^vesta-stage-[a-f0-9]{32}$')) {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
Write-Output "汉化完成：$targetExe"
