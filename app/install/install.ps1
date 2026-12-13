# install.ps1: install emrys on Windows, with no Node and no administrator
# (client record 0007). Each release carries this script with its version, and
# the program of emrys for Windows:
#
#   irm https://github.com/asmorger/emrys/releases/latest/download/install.ps1 | iex
#
# It puts emrys.exe in %LOCALAPPDATA%\Programs\emrys, and that folder first in
# the PATH of the user. It changes nothing else, and asks no question.
# EMRYS_DOWNLOAD gives another place for the programs, a folder or a URL: the
# release workflow uses it. It runs in Windows PowerShell 5.1 and later, and
# uses no "exit", which would close the window of "iex".

function Install-Emrys {
  $ErrorActionPreference = 'Stop'
  $version = '0.0.0-source'
  $download = $env:EMRYS_DOWNLOAD
  if (-not $download) { $download = "https://github.com/asmorger/emrys/releases/download/v$version" }
  $bin = Join-Path $env:LOCALAPPDATA 'Programs\emrys'
  $asset = "emrys-v$version-windows-x64.zip"

  # Windows on Arm runs the x64 program.
  if (-not [Environment]::Is64BitOperatingSystem) {
    Write-Host "FAIL  emrys has no program for 32-bit Windows. With Node, run: npm install -g emrys"
    return
  }

  # Download and unpack into a folder of its own, then move into place, so
  # that a failed download keeps the emrys that was there.
  New-Item -ItemType Directory -Force -Path $bin | Out-Null
  $part = Join-Path $bin '.download'
  if (Test-Path $part) { Remove-Item -Recurse -Force $part }
  New-Item -ItemType Directory -Force -Path $part | Out-Null
  $zip = Join-Path $part $asset
  try {
    if ($download -match '^https?://') {
      $ProgressPreference = 'SilentlyContinue'
      Invoke-WebRequest -UseBasicParsing -Uri "$download/$asset" -OutFile $zip
    } else {
      Copy-Item -Path (Join-Path $download $asset) -Destination $zip
    }
    Expand-Archive -Path $zip -DestinationPath $part -Force
    Move-Item -Force -Path (Join-Path $part 'emrys.exe') -Destination (Join-Path $bin 'emrys.exe')
  } catch {
    Write-Host "FAIL  could not install $download/$asset : $($_.Exception.Message)"
    return
  } finally {
    if (Test-Path $part) { Remove-Item -Recurse -Force $part }
  }
  Write-Host "ok    installed emrys $version for Windows (x64) in $bin\emrys.exe"

  # The PATH of the user, in the registry: no administrator. A new window
  # reads it.
  $user = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (-not $user) { $user = '' }
  $folders = @($user -split ';' | Where-Object { $_ -ne '' })
  if ($folders -contains $bin) {
    Write-Host "ok    $bin is on the PATH of the user already"
  } else {
    [Environment]::SetEnvironmentVariable('Path', (@($bin) + $folders) -join ';', 'User')
    Write-Host "ok    added $bin to the PATH of the user"
  }

  # The emrys that comes first on the PATH of a new window: the PATH of the
  # system, then the one of the user.
  $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
  $path = "$machine;$([Environment]::GetEnvironmentVariable('Path', 'User'))"
  $first = $null
  foreach ($folder in ($path -split ';' | Where-Object { $_ -ne '' })) {
    foreach ($file in @('emrys.exe', 'emrys.cmd', 'emrys.ps1', 'emrys.bat')) {
      $candidate = Join-Path $folder $file
      if (Test-Path -PathType Leaf $candidate) { $first = $candidate; break }
    }
    if ($first) { break }
  }
  if ($first -and ($first -ne (Join-Path $bin 'emrys.exe'))) {
    Write-Host "warn  Another emrys comes first on the PATH: $first"
    Write-Host "      This install is $bin\emrys.exe. The two are kept."
    Write-Host "      If the other one is the package of npm, remove it: npm uninstall -g emrys"
  }
  Write-Host "Open a new PowerShell window, then run: emrys"
}

Install-Emrys
