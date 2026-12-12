# Panda Switcher - one-line install (Win+R, powershell):
#   irm https://raw.githubusercontent.com/damiriavaev-jpg/Panda-Switcher-dist/main/install.ps1 | iex
# Downloads the installer, checks size and SHA-256 against setup.json, runs the setup script.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
function T($s) { [regex]::Unescape($s) }
$base = 'https://raw.githubusercontent.com/damiriavaev-jpg/Panda-Switcher-dist/main'
$info = Invoke-RestMethod "$base/setup.json"
$tmp = Join-Path $env:TEMP ('panda-setup-' + [guid]::NewGuid())
New-Item -ItemType Directory $tmp | Out-Null
try {
  $zip = Join-Path $tmp 'setup.zip'
  Write-Host ((T '\u0421\u043a\u0430\u0447\u0438\u0432\u0430\u044e Panda Switcher') + ' ' + $info.version + '...')
  Invoke-WebRequest "$base/$($info.name)" -OutFile $zip -UseBasicParsing
  $sha = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
  if ($sha -ne $info.sha256 -or (Get-Item $zip).Length -ne [long]$info.size) {
    throw (T '\u0424\u0430\u0439\u043b \u043d\u0435 \u0441\u043e\u0432\u043f\u0430\u043b \u0441 \u043a\u043e\u043d\u0442\u0440\u043e\u043b\u044c\u043d\u043e\u0439 \u0441\u0443\u043c\u043c\u043e\u0439 \u2014 \u043d\u0435 \u0443\u0441\u0442\u0430\u043d\u0430\u0432\u043b\u0438\u0432\u0430\u044e. \u041f\u043e\u043f\u0440\u043e\u0431\u0443\u0439 \u0447\u0435\u0440\u0435\u0437 \u043f\u0430\u0440\u0443 \u043c\u0438\u043d\u0443\u0442.')
  }
  Expand-Archive $zip $tmp
  $setup = Get-ChildItem (Join-Path $tmp 'PandaSwitcher') -Filter '*.cmd' | Where-Object { $_.Length -gt 1500 }
  cmd /c "`"$($setup.FullName)`""
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
