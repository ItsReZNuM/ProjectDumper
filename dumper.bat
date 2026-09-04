@echo off
setlocal

set "OUT=project_dump.txt"

if "%~1"=="" (
    set "PROJECT_PATH=%CD%"
) else (
    set "PROJECT_PATH=%~1"
)

powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -Command ^
  "$root = (Resolve-Path -LiteralPath $env:PROJECT_PATH).Path;" ^
  "$outPath = Join-Path (Get-Location) $env:OUT;" ^
  "$excludedDirs = @('.git','.svn','.hg','.idea','.vscode','.vs','.settings','node_modules','bower_components','__pycache__','pycache','venv','.venv','env','.tox','.pytest_cache','target','build','dist','out','bin','obj','packages','vendor','Pods','.gradle','.m2','.next','.nuxt','.svelte-kit','.astro','.turbo','.angular','.parcel-cache','.cache','.output','.vercel','.netlify','coverage','.nyc_output','storybook-static','DerivedData','Release','Debug','Lib','Include','Scripts','site-packages','dist-info');" ^
  "$excludedFiles = @($env:OUT,'tree.txt','tree_gen.bat','dump_project.bat','dumper.bat','.env','.env.local','.env.development','.env.test','.env.production','.env.staging','.DS_Store','Thumbs.db','package-lock.json','yarn.lock','pnpm-lock.yaml','bun.lockb','composer.lock','Cargo.lock','Gemfile.lock','.eslintcache','tsconfig.tsbuildinfo');" ^
  "$binaryExt = @('.png','.jpg','.jpeg','.gif','.webp','.ico','.pdf','.zip','.rar','.7z','.tar','.gz','.exe','.dll','.so','.dylib','.class','.o','.obj','.pyd','.pyc','.db','.sqlite','.sqlite3','.mp4','.mp3','.wav','.ttf','.woff','.woff2','.otf','.eot','.xlsx','.xls','.docx','.doc','.pptx','.ppt','.map','.wasm');" ^
  "'' | Out-File -LiteralPath $outPath -Encoding utf8;" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('PROJECT DUMP');" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('ROOT: ' + $root);" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "Write-Host 'Scanning project files...' -ForegroundColor Cyan;" ^
  "$files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force | Where-Object {" ^
  "  $rel = $_.FullName.Substring($root.Length).TrimStart([char[]]'\/');" ^
  "  $parts = $rel -split '[\\/]';" ^
  "  -not ($parts | Where-Object { $excludedDirs -contains $_ }) -and -not ($excludedFiles -contains $_.Name) -and -not ($binaryExt -contains $_.Extension.ToLower())" ^
  "} | Sort-Object FullName);" ^
  "$total = $files.Count;" ^
  "Write-Host ('Total target files found: ' + $total) -ForegroundColor Green;" ^
  "$current = 0;" ^
  "$files | ForEach-Object {" ^
  "  $current++;" ^
  "  $pct = if ($total -gt 0) { [math]::Floor(($current / $total) * 100) } else { 100 };" ^
  "  $rel = $_.FullName.Substring($root.Length).TrimStart([char[]]'\/');" ^
  "  Write-Progress -Activity 'Dumping Project' -Status ('[' + $current + '/' + $total + '] ' + $rel) -PercentComplete $pct;" ^
  "  Write-Host ('[' + $current + '/' + $total + '] (' + $pct + [char]37 + ') Dumping: ' + $rel) -ForegroundColor DarkGray;" ^
  "  try {" ^
  "    $content = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 -ErrorAction Stop;" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value '';" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('FILE: ' + $rel);" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value '';" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value $content;" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value '';" ^
  "    Add-Content -LiteralPath $outPath -Encoding utf8 -Value '';" ^
  "  } catch {}" ^
  "};" ^
  "Write-Progress -Activity 'Dumping Project' -Status 'Building project tree...' -PercentComplete 100;" ^
  "Write-Host 'Building project tree...' -ForegroundColor Cyan;" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value '';" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value 'PROJECT TREE';" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value '';" ^
  "function Show-Tree([string]$path, [string]$prefix='') {" ^
  "  Get-ChildItem -LiteralPath $path -Force | Where-Object {" ^
  "    $excludedDirs -notcontains $_.Name -and $excludedFiles -notcontains $_.Name" ^
  "  } | Sort-Object @{Expression='PSIsContainer';Descending=$true}, Name | ForEach-Object {" ^
  "    if ($_.PSIsContainer) {" ^
  "      Add-Content -LiteralPath $outPath -Encoding utf8 -Value ($prefix + '|-- ' + $_.Name);" ^
  "      Show-Tree -path $_.FullName -prefix ($prefix + '    ');" ^
  "    } else {" ^
  "      if ($binaryExt -notcontains $_.Extension.ToLower()) {" ^
  "        Add-Content -LiteralPath $outPath -Encoding utf8 -Value ($prefix + '|-- ' + $_.Name);" ^
  "      }" ^
  "    }" ^
  "  }" ^
  "};" ^
  "Show-Tree -path $root;" ^
  "Write-Progress -Activity 'Dumping Project' -Completed;"

echo Created %OUT% from:
echo %PROJECT_PATH%
echo.

for /f "delims=" %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"

set "GREEN=%ESC%[92m"
set "CYAN=%ESC%[96m"
set "RESET=%ESC%[0m"

echo %CYAN% DDDDD    U     U M     M PPPPPP %GREEN%
echo %CYAN% D   DD   U     U MM   MM P    P%GREEN%
echo %CYAN% D    D   U     U M M M M PPPPPP %GREEN%
echo %CYAN% D   DD   U     U M  M  M P      %GREEN%
echo %CYAN% DDDDD     UUUUU  M     M P      %GREEN%
echo.
echo %GREEN%==================== DONE ====================%RESET%
echo.

pause