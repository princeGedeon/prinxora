param([string]$Version = '0.2.1', [string]$InnoCompiler = '')
$ErrorActionPreference = 'Stop'
if ($Version -notmatch '^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$') { throw 'Version invalide.' }
$Root = Split-Path $PSScriptRoot -Parent
$Release = Join-Path $Root 'build\windows\x64\runner\Release'
$Output = Join-Path $Root 'dist'
if (!(Test-Path (Join-Path $Release 'prinxora.exe'))) { throw 'Compile first: flutter build windows --release' }
$BinaryVersion = (Get-Item (Join-Path $Release 'prinxora.exe')).VersionInfo.ProductVersion.Trim()
if ($BinaryVersion -notmatch ('^' + [regex]::Escape($Version) + '(?:[+.].*)?$')) {
  throw "Release binary version '$BinaryVersion' does not match '$Version'. Rebuild Windows before packaging."
}
New-Item -ItemType Directory -Force $Output | Out-Null
# Bundle the MSVC runtime app-locally when the build machine provides it.
$VSWhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (Test-Path $VSWhere) {
  $VSPath = & $VSWhere -latest -products '*' -property installationPath
  $CRT = Get-ChildItem (Join-Path $VSPath 'VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT') -Directory -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
  if ($CRT) {
    foreach ($Library in (Get-ChildItem (Join-Path $CRT.FullName '*.dll') -File)) {
      $Destination = Join-Path $Release $Library.Name
      # An open app can hold these DLLs. Do not overwrite identical runtimes.
      if ((Test-Path $Destination) -and
          ((Get-FileHash $Library.FullName -Algorithm SHA256).Hash -eq (Get-FileHash $Destination -Algorithm SHA256).Hash)) {
        continue
      }
      Copy-Item $Library.FullName $Destination -Force
    }
  }
}
$Zip = Join-Path $Output "Prinxora-$Version-windows-x64.zip"
Compress-Archive -Path (Join-Path $Release '*') -DestinationPath $Zip -Force
$ISCC = Get-Command ISCC.exe -ErrorAction SilentlyContinue
if ($InnoCompiler) {
  if (!(Test-Path -LiteralPath $InnoCompiler -PathType Leaf)) { throw 'Inno compiler not found.' }
  $Compiler = $InnoCompiler
} elseif (!$ISCC -and (Test-Path "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe")) {
  $Compiler = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe"
} elseif ($ISCC) { $Compiler = $ISCC.Source } else { $Compiler = $null }
if ($Compiler) {
  & $Compiler "/DAppVersion=$Version" (Join-Path $PSScriptRoot 'windows-installer.iss')
  if ($LASTEXITCODE -ne 0) { throw 'Installer build failed.' }
} else { Write-Warning 'Inno Setup not found: portable archive created, installer skipped.' }
Get-ChildItem $Output -File | Where-Object { $_.Name -like "Prinxora-$Version-*" -and $_.Extension -in '.zip', '.exe' } | ForEach-Object {
  $Hash = Get-FileHash $_.FullName -Algorithm SHA256
  "$($Hash.Hash.ToLower())  $($_.Name)"
} | Set-Content (Join-Path $Output 'SHA256SUMS.txt') -Encoding ascii
Write-Output "Fichiers disponibles dans $Output"
