#Requires -Version 5.1
<#
.SYNOPSIS
    将 starwishes bucket 中追踪上游仓库的 manifest 定义（checkver / autoupdate / bin / scripts 路径）与本地上游 bucket 同步。
    自建或已重写的 manifest（arke、mailx、winshun、codeg、edgeever、reviva、wandao、wenlanai、bitcomet、lindo、closure、cineflow、misterdownloadmanager、qview-nightly、PixPin）不会被覆盖。
#>
param(
    [string]$ScoopBucketsDir = (Split-Path $PSScriptRoot -Parent | Split-Path -Parent)
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$bucketDir = Join-Path $repoRoot 'bucket'

$customApps = @(
    'arke', 'bitcomet', 'cineflow', 'closure', 'codeg', 'edgeever', 'lindo', 'mailx', 'misterdownloadmanager',
    'PixPin', 'qview-nightly', 'reviva', 'wandao', 'wenlanai', 'winshun'
)

$upstreamBuckets = @('main', 'extras', 'versions', 'nerd-fonts', 'dorado')

Get-ChildItem $bucketDir -Filter *.json | ForEach-Object {
    $app = $_.BaseName
    if ($customApps -contains $app) { return }
    foreach ($ub in $upstreamBuckets) {
        $upPath = Join-Path $ScoopBucketsDir "$ub\bucket\$($_.Name)"
        if (Test-Path $upPath) {
            $raw = Get-Content $upPath -Raw -Encoding UTF8
            # 将固定上游 bucket 名替换为动态 $bucket，确保使用本仓库 scripts/ 目录
            $raw = [regex]::Replace($raw, '\$bucketsdir\\\\(?:main|extras|versions)\\\\scripts', '$$bucketsdir\\$$bucket\\scripts')
            [System.IO.File]::WriteAllText($_.FullName, $raw, (New-Object System.Text.UTF8Encoding($false)))
            break
        }
    }
}

$formatJson = Join-Path (Split-Path $ScoopBucketsDir -Parent) 'apps\scoop\current\bin\formatjson.ps1'
if (Test-Path $formatJson) {
    & $formatJson -Dir $bucketDir
}
