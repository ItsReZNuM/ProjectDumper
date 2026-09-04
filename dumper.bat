@echo off
setlocal

set "TARGET_PATH=%~1"
if "%TARGET_PATH%"=="" set "TARGET_PATH=%CD%"

powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$content = [System.IO.File]::ReadAllText('%~f0', [System.Text.Encoding]::UTF8); $code = ($content -split ':::POWERSHELL_START:::\r?\n', 2)[1]; Invoke-Expression $code"

echo.
pause
exit /b %ERRORLEVEL%

:::POWERSHELL_START:::
$root = (Resolve-Path -LiteralPath $env:TARGET_PATH).Path
$outPath = Join-Path (Get-Location) "project_dump.txt"

$excludedDirs = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
@(
    ".agents", ".agent", ".git", ".svn", ".hg", ".idea", ".vscode", ".vs", ".settings",
    "node_modules", "bower_components", "__pycache__", "pycache",
    "venv", ".venv", "env", ".tox", ".pytest_cache",
    "target", "build", "dist", "out", "bin", "obj",
    "packages", "vendor", "Pods", ".gradle", ".m2",
    ".next", ".nuxt", ".output", ".svelte-kit", ".astro", ".angular",
    "DerivedData", "Release", "Debug", "Lib", "Include", "Scripts",
    "site-packages", "dist-info", ".cache", ".turbo",
    ".parcel-cache", ".vite", "coverage", "tmp", "temp",
    ".temp", ".tmp", ".webpack", ".rollup.cache", ".serverless",
    ".vercel", ".netlify", ".storybook", "storybook-static", ".yarn", ".pnpm-store"
) | ForEach-Object { [void]$excludedDirs.Add($_) }

$exactExcludedFiles = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
@(
    "project_dump.txt", "tree.txt", ".DS_Store", "Thumbs.db", "desktop.ini",
    "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb",
    "composer.lock", "Cargo.lock", "Gemfile.lock", "poetry.lock", "Pipfile.lock", "flake.lock",
    ".eslintcache", "tsconfig.tsbuildinfo"
) | ForEach-Object { [void]$exactExcludedFiles.Add($_) }

$binaryExt = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
@(
    ".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".pdf",
    ".zip", ".rar", ".7z", ".tar", ".gz", ".br", ".exe", ".dll", ".so",
    ".dylib", ".class", ".jar", ".war", ".o", ".obj", ".pyd", ".pyc", ".db",
    ".sqlite", ".sqlite3", ".mp4", ".mp3", ".wav", ".ttf", ".woff",
    ".woff2", ".otf", ".eot", ".xlsx", ".xls", ".docx", ".doc",
    ".pptx", ".ppt", ".wasm", ".map", ".lock"
) | ForEach-Object { [void]$binaryExt.Add($_) }

$gitIgnorePatterns = [System.Collections.Generic.List[string]]::new()
$gitIgnorePath = Join-Path $root ".gitignore"
if (Test-Path -LiteralPath $gitIgnorePath) {
    foreach ($line in [System.IO.File]::ReadAllLines($gitIgnorePath)) {
        $trimmed = $line.Trim()
        if ($trimmed -and -not $trimmed.StartsWith("#")) {
            $pattern = $trimmed.TrimStart("/").TrimEnd("/")
            if ($pattern) { $gitIgnorePatterns.Add($pattern) }
        }
    }
}

function Test-ExcludedDir([string]$name) {
    if ($excludedDirs.Contains($name)) { return $true }
    foreach ($pattern in $gitIgnorePatterns) {
        if ($name -like $pattern) { return $true }
    }
    return $false
}

function Test-ExcludedFile([System.IO.FileInfo]$file) {
    if ($exactExcludedFiles.Contains($file.Name)) { return $true }
    if ($file.Name.StartsWith(".env")) { return $true }
    if ($file.Extension -like "*log*") { return $true }
    if ($file.Name.EndsWith(".bat", [System.StringComparison]::OrdinalIgnoreCase) -or $file.Name.EndsWith(".ps1", [System.StringComparison]::OrdinalIgnoreCase)) {
        if ($file.Name -in @("tree_gen.bat", "dump_project.bat", "dumper.bat")) { return $true }
    }
    foreach ($pattern in $gitIgnorePatterns) {
        if ($file.Name -like $pattern) { return $true }
    }
    return $false
}

function Test-IsBinary([System.IO.FileInfo]$file) {
    if ($binaryExt.Contains($file.Extension)) { return $true }
    if ($file.Length -gt 1572864) { return $true }
    if ($file.Length -eq 0) { return $false }
    try {
        $fs = [System.IO.File]::OpenRead($file.FullName)
        $buffer = [byte[]]::new(512)
        $bytesRead = $fs.Read($buffer, 0, 512)
        $fs.Close()
        for ($i = 0; $i -lt $bytesRead; $i++) {
            if ($buffer[$i] -eq 0) { return $true }
        }
    } catch {
        return $true
    }
    return $false
}

function Get-EligibleFiles([System.IO.DirectoryInfo]$dir, [System.Collections.Generic.List[System.IO.FileInfo]]$collector) {
    try {
        foreach ($subDir in $dir.EnumerateDirectories()) {
            if (-not (Test-ExcludedDir $subDir.Name)) {
                Get-EligibleFiles -dir $subDir -collector $collector
            }
        }
        foreach ($file in $dir.EnumerateFiles()) {
            if (-not (Test-ExcludedFile $file) -and -not (Test-IsBinary $file)) {
                $collector.Add($file)
            }
        }
    } catch {}
}

[Console]::ForegroundColor = [ConsoleColor]::Cyan
Write-Host "Analyzing and collecting files..."
[Console]::ResetColor()

$fileList = [System.Collections.Generic.List[System.IO.FileInfo]]::new()
Get-EligibleFiles -dir ([System.IO.DirectoryInfo]::new($root)) -collector $fileList
$totalFiles = $fileList.Count

[Console]::ForegroundColor = [ConsoleColor]::Green
Write-Host "Target files found: $totalFiles"
[Console]::ResetColor()
Write-Host ""

if ($totalFiles -eq 0) {
    Write-Host "No files found to process." -ForegroundColor Yellow
    return
}

$writer = [System.IO.StreamWriter]::new($outPath, $false, [System.Text.Encoding]::UTF8)
$writer.WriteLine("=" * 100)
$writer.WriteLine("PROJECT DUMP")
$writer.WriteLine("ROOT: $root")
$writer.WriteLine("TIMESTAMP: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
$writer.WriteLine("TOTAL FILES: $totalFiles")
$writer.WriteLine("=" * 100)

$sw = [System.Diagnostics.Stopwatch]::StartNew()
$current = 0
$processed = 0
$totalLines = 0

foreach ($file in $fileList) {
    $current++
    $rel = $file.FullName.Substring($root.Length).TrimStart([char[]]"\/")
    
    $elapsedSec = [math]::Max($sw.Elapsed.TotalSeconds, 0.001)
    $speed = [math]::Round($current / $elapsedSec)
    $pct = [math]::Round(($current / $totalFiles) * 100, 1)
    
    $barFilled = [math]::Round(($current / $totalFiles) * 25)
    $bar = ("#" * $barFilled) + ("-" * (25 - $barFilled))
    
    $displayName = $file.Name
    if ($displayName.Length -gt 24) { $displayName = $displayName.Substring(0, 21) + "..." }
    
    $statusLine = "[$bar] $pct% ($current/$totalFiles) | $speed f/s | $displayName"
    $consoleWidth = try { [Console]::WindowWidth } catch { 80 }
    $maxLen = [math]::Max(10, $consoleWidth - 1)
    if ($statusLine.Length -gt $maxLen) { $statusLine = $statusLine.Substring(0, $maxLen) } else { $statusLine = $statusLine.PadRight($maxLen) }
    
    [Console]::Write("`r$statusLine")
    
    try {
        $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
        $lines = ($content -split "`r`n|`r|`n").Length
        $totalLines += $lines
        
        $writer.WriteLine("")
        $writer.WriteLine("=" * 100)
        $writer.WriteLine("FILE: $rel")
        $writer.WriteLine("LINES: $lines | SIZE: $([math]::Round($file.Length / 1KB, 2)) KB")
        $writer.WriteLine("=" * 100)
        $writer.WriteLine("")
        $writer.WriteLine($content)
        $writer.WriteLine("")
        $processed++
    } catch {}
}

$writer.WriteLine("")
$writer.WriteLine("=" * 100)
$writer.WriteLine("PROJECT STRUCTURE TREE")
$writer.WriteLine("=" * 100)
$writer.WriteLine($root)

function Write-UnicodeTree([System.IO.DirectoryInfo]$dir, [string]$prefix, [System.IO.StreamWriter]$tw) {
    try {
        $entries = [System.Collections.Generic.List[System.IO.FileSystemInfo]]::new()
        foreach ($d in $dir.EnumerateDirectories()) {
            if (-not (Test-ExcludedDir $d.Name)) { $entries.Add($d) }
        }
        foreach ($f in $dir.EnumerateFiles()) {
            if (-not (Test-ExcludedFile $f) -and -not (Test-IsBinary $f)) { $entries.Add($f) }
        }
        
        $sorted = $entries | Sort-Object { -not ($PSItem -is [System.IO.DirectoryInfo]) }, Name
        $count = $sorted.Count
        
        for ($i = 0; $i -lt $count; $i++) {
            $isLast = ($i -eq ($count - 1))
            $connector = if ($isLast) { "+-- " } else { "|-- " }
            $childPrefix = if ($isLast) { "    " } else { "|   " }
            $item = $sorted[$i]
            
            $tw.WriteLine("$prefix$connector$($item.Name)")
            if ($item -is [System.IO.DirectoryInfo]) {
                Write-UnicodeTree -dir $item -prefix "$prefix$childPrefix" -tw $tw
            }
        }
    } catch {}
}

Write-UnicodeTree -dir ([System.IO.DirectoryInfo]::new($root)) -prefix "" -tw $writer
$writer.Close()
$sw.Stop()

$consoleWidth = try { [Console]::WindowWidth } catch { 80 }
[Console]::Write("`r" + (" " * [math]::Max(10, $consoleWidth - 1)) + "`r")

$outInfo = [System.IO.FileInfo]::new($outPath)
$outSizeKB = [math]::Round($outInfo.Length / 1KB, 2)
$outSizeMB = [math]::Round($outInfo.Length / 1MB, 2)
$estimatedTokens = [math]::Round($outInfo.Length / 4)

[Console]::ForegroundColor = [ConsoleColor]::Green
Write-Host "=================================================="
Write-Host "                SUMMARY REPORT                    "
Write-Host "=================================================="
[Console]::ResetColor()

Write-Host "Files Processed   : $processed / $totalFiles"
Write-Host "Total Source Lines: $totalLines"
Write-Host "Estimated Tokens  : ~$estimatedTokens"
if ($outSizeMB -ge 1) {
    Write-Host "Output Size       : $outSizeMB MB"
} else {
    Write-Host "Output Size       : $outSizeKB KB"
}
Write-Host "Duration          : $([math]::Round($sw.Elapsed.TotalSeconds, 2)) seconds"
Write-Host "Saved To          : $outPath"