@echo off
setlocal

REM ============================================
REM Project dump generator
REM Dumps file contents + project tree into one txt
REM ============================================

set "OUT=project_dump.txt"

REM If you pass a path as argument, it uses that path.
REM Otherwise it uses the current folder.
if "%~1"=="" (
    set "PROJECT_PATH=%CD%"
) else (
    set "PROJECT_PATH=%~1"
)

powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -Command ^
  "$root = (Resolve-Path -LiteralPath $env:PROJECT_PATH).Path;" ^
  "$outPath = Join-Path (Get-Location) $env:OUT;" ^
  "$excludedDirs = @('.git','__pycache__','pycache','venv','.venv','env','node_modules','.idea','.vscode','dist','build','.pytest_cache','.next','Lib','Include','Scripts','site-packages','dist-info','etc');" ^
  "$excludedFiles = @($env:OUT,'tree.txt','tree_gen.bat','dump_project.bat','.env','.env.local');" ^
  "$binaryExt = @('.png','.jpg','.jpeg','.gif','.webp','.ico','.pdf','.zip','.rar','.7z','.exe','.dll','.pyd','.pyc','.db','.sqlite','.mp4','.mp3','.wav','.ttf','.woff','.woff2','.otf','.xlsx','.xls','.docx','.pptx');" ^
  "'' | Out-File -LiteralPath $outPath -Encoding utf8;" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('PROJECT DUMP');" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('ROOT: ' + $root);" ^
  "Add-Content -LiteralPath $outPath -Encoding utf8 -Value ('=' * 100);" ^
  "Get-ChildItem -LiteralPath $root -Recurse -File -Force | Where-Object {" ^
  "  $rel = $_.FullName.Substring($root.Length).TrimStart([char[]]'\/');" ^
  "  $parts = $rel -split '[\\/]';" ^
  "  -not ($parts | Where-Object { $excludedDirs -contains $_ }) -and -not ($excludedFiles -contains $_.Name) -and -not ($binaryExt -contains $_.Extension.ToLower())" ^
  "} | Sort-Object FullName | ForEach-Object {" ^
  "  try {" ^
  "    $content = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 -ErrorAction Stop;" ^
  "    $rel = $_.FullName.Substring($root.Length).TrimStart([char[]]'\/');" ^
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
  "Show-Tree -path $root;"

echo Created %OUT% from:
echo %PROJECT_PATH%
echo.

REM ============================================
REM =============== DONE ASCII =================
REM ============================================

for /f "delims=" %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"

set "GREEN=%ESC%[92m"
set "CYAN=%ESC%[96m"
set "RESET=%ESC%[0m"

echo %CYAN% DDDDD    U     U M     M PPPPPP %GREEN%
echo %CYAN% D   DD   U     U MM   MM P     P%GREEN%
echo %CYAN% D    D   U     U M M M M PPPPPP %GREEN%
echo %CYAN% D   DD   U     U M  M  M P      %GREEN%
echo %CYAN% DDDDD     UUUUU  M     M P      %GREEN%
echo.
echo %GREEN%==================== DONE ====================%RESET%
echo.

pause