$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$python = if ($env:PYTHON) { $env:PYTHON } else { 'python' }
$vendor = Join-Path $root '.vendor\python-kasa'

& $python -m venv "$root\.venv"
& "$root\.venv\Scripts\python.exe" -m pip install -r "$root\requirements.txt"

# PowerShell does not stop when git fails, so check every call. Declare no
# parameters here: a name starting with C would capture git's -C.
function Invoke-Git {
    git @args
    if ($LASTEXITCODE -ne 0) { throw "git $args failed with exit code $LASTEXITCODE." }
}

# The pinned commit is no longer on any upstream branch, so a plain clone does
# not contain it. Fetch it by its full hash.
$kasaCommit = '43b779d45a6f76b733547f78fa06003ef4732495'
if (-not (Test-Path $vendor)) {
    Invoke-Git clone https://github.com/ZeliardM/python-kasa.git $vendor
}
Invoke-Git -C $vendor fetch origin $kasaCommit
Invoke-Git -C $vendor checkout $kasaCommit
$head = Invoke-Git -C $vendor rev-parse HEAD
if ($head -ne $kasaCommit) { throw "python-kasa is at commit '$head', expected $kasaCommit." }
Copy-Item "$root\vendor\tpaptransport.py" "$vendor\kasa\transports\tpaptransport.py" -Force
# kasa reads its own version from package metadata at import time, so the
# checkout has to be installed (dependencies come from requirements.txt).
& "$root\.venv\Scripts\python.exe" -m pip install --no-deps -e $vendor
if ($LASTEXITCODE -ne 0) { throw "pip install of python-kasa failed with exit code $LASTEXITCODE." }

Write-Host 'Setup complete. Copy config.example.json to config.json and edit your camera IPs.'
Write-Host 'Set OPENSSL_PATH if openssl is not on PATH.'
