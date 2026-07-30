[CmdletBinding()]
param([switch]$Preview)

$ErrorActionPreference = 'Continue'
$failed = [System.Collections.Generic.List[string]]::new()
$wouldRemoveBytes = [int64]0
$systemDrive = if ($env:SystemDrive) { $env:SystemDrive.TrimEnd('\') } else { 'C:' }
$driveName = $systemDrive.TrimEnd(':')
$userProfile = $env:USERPROFILE
$localAppData = $env:LOCALAPPDATA
$roamingAppData = $env:APPDATA
$windowsRoot = $env:SystemRoot
$before = (Get-PSDrive -Name $driveName).Free

function Get-TreeBytes([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return [int64]0 }
    $measure = Get-ChildItem -LiteralPath $Path -Force -File -Recurse -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum
    return [int64]$measure.Sum
}

function Clear-ExactDirectory([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return }
    $resolved = (Resolve-Path -LiteralPath $Path).Path.TrimEnd('\')
    if ($resolved -ne $Path.TrimEnd('\')) { throw "Path validation failed: $Path" }

    $script:wouldRemoveBytes += Get-TreeBytes $resolved
    if ($Preview) { return }

    Get-ChildItem -LiteralPath $resolved -Force -ErrorAction SilentlyContinue | ForEach-Object {
        try {
            Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction Stop
        } catch {
            $script:failed.Add($_.FullName)
        }
    }
}

function Clear-AllowedLogs([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return }
    $expected = Join-Path $roamingAppData 'io.github.clash-verge-rev.clash-verge-rev\logs'
    $resolved = (Resolve-Path -LiteralPath $Path).Path.TrimEnd('\')
    if (-not $resolved.Equals($expected, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Path validation failed: $Path"
    }

    $logs = Get-ChildItem -LiteralPath $resolved -Force -File -Recurse -Filter '*.log' -ErrorAction SilentlyContinue
    foreach ($log in $logs) {
        $script:wouldRemoveBytes += $log.Length
        if (-not $Preview) {
            try {
                Remove-Item -LiteralPath $log.FullName -Force -ErrorAction Stop
            } catch {
                $script:failed.Add($log.FullName)
            }
        }
    }
}

$clashLogs = Join-Path $roamingAppData 'io.github.clash-verge-rev.clash-verge-rev\logs'
Clear-AllowedLogs $clashLogs

$exactDirectories = @(
    (Join-Path $userProfile '.cache\codex-runtimes'),
    (Join-Path $localAppData 'Temp'),
    (Join-Path $localAppData 'CrashDumps'),
    (Join-Path $windowsRoot 'Temp'),
    (Join-Path $windowsRoot 'SoftwareDistribution\Download'),
    (Join-Path $windowsRoot 'Logs')
)
foreach ($directory in $exactDirectories) {
    Clear-ExactDirectory $directory
}

$chromeRoot = Join-Path $localAppData 'Google\Chrome'
$cacheNames = @('Cache', 'Code Cache', 'GPUCache', 'GrShaderCache', 'DawnCache', 'ShaderCache')
if (Test-Path -LiteralPath $chromeRoot -PathType Container) {
    $resolvedChrome = (Resolve-Path -LiteralPath $chromeRoot).Path.TrimEnd('\')
    $cacheDirectories = Get-ChildItem -LiteralPath $resolvedChrome -Force -Directory -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $cacheNames -contains $_.Name }

    foreach ($directory in $cacheDirectories) {
        $resolvedDirectory = (Resolve-Path -LiteralPath $directory.FullName).Path.TrimEnd('\')
        $insideChrome = $resolvedDirectory.StartsWith(
            $resolvedChrome + '\',
            [System.StringComparison]::OrdinalIgnoreCase
        )
        if ($insideChrome -and ($cacheNames -contains $directory.Name)) {
            Clear-ExactDirectory $resolvedDirectory
        } else {
            $failed.Add($directory.FullName)
        }
    }
}

$remainingBytes = [int64]0
foreach ($directory in $exactDirectories) {
    $remainingBytes += Get-TreeBytes $directory
}
$remainingLogs = Get-ChildItem -LiteralPath $clashLogs -Force -File -Recurse -Filter '*.log' -ErrorAction SilentlyContinue |
    Measure-Object -Property Length -Sum
$remainingBytes += [int64]$remainingLogs.Sum
if (Test-Path -LiteralPath $chromeRoot -PathType Container) {
    $remainingChromeCaches = Get-ChildItem -LiteralPath $chromeRoot -Force -Directory -Recurse -ErrorAction SilentlyContinue |
        Where-Object { $cacheNames -contains $_.Name } |
        ForEach-Object {
            Get-ChildItem -LiteralPath $_.FullName -Force -File -Recurse -ErrorAction SilentlyContinue
        } |
        Measure-Object -Property Length -Sum
    $remainingBytes += [int64]$remainingChromeCaches.Sum
}

$after = (Get-PSDrive -Name $driveName).Free
[pscustomobject]@{
    Mode = if ($Preview) { 'Preview' } else { 'Clean' }
    CandidateGB = [math]::Round($wouldRemoveBytes / 1GB, 2)
    ReclaimedGB = if ($Preview) { 0 } else { [math]::Round(($after - $before) / 1GB, 2) }
    FreeNowGB = [math]::Round($after / 1GB, 2)
    RemainingAllowlistedGB = [math]::Round($remainingBytes / 1GB, 2)
    SkippedOrFailed = $failed.Count
}