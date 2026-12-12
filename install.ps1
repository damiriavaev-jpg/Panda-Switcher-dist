# Panda Switcher — установка одной командой (Win+R → powershell):
#   irm https://raw.githubusercontent.com/damiriavaev-jpg/Panda-Switcher-dist/main/install.ps1 | iex
# Скачивает установщик, сверяет размер и SHA-256 с setup.json и запускает «Установить».
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$base = 'https://raw.githubusercontent.com/damiriavaev-jpg/Panda-Switcher-dist/main'
$info = Invoke-RestMethod "$base/setup.json"
$tmp = Join-Path $env:TEMP ('panda-setup-' + [guid]::NewGuid())
New-Item -ItemType Directory $tmp | Out-Null
try {
  $zip = Join-Path $tmp 'setup.zip'
  Write-Host "Скачиваю Panda Switcher $($info.version)..."
  Invoke-WebRequest "$base/$($info.name)" -OutFile $zip -UseBasicParsing
  $sha = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
  if ($sha -ne $info.sha256 -or (Get-Item $zip).Length -ne [long]$info.size) {
    throw 'Файл не совпал с контрольной суммой — не устанавливаю. Попробуй через пару минут.'
  }
  Expand-Archive $zip $tmp
  $setup = Get-ChildItem (Join-Path $tmp 'PandaSwitcher') -Filter '*.cmd' | Where-Object { $_.Length -gt 1500 }
  cmd /c "`"$($setup.FullName)`""
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
