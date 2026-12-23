#!/usr/bin/env bash
# Linux/macOS equivalent of setup.ps1: virtual environment, dependencies, and the
# pinned python-kasa checkout with the EC71 compatibility fixes applied.
set -euo pipefail

root="$(cd "$(dirname "$0")" && pwd)"
python="${PYTHON:-python3}"
vendor="$root/.vendor/python-kasa"
# The pinned commit is no longer on any upstream branch, so a plain clone does
# not contain it. Fetch it by its full hash.
kasa_commit=43b779d45a6f76b733547f78fa06003ef4732495

"$python" -m venv "$root/.venv"
"$root/.venv/bin/python" -m pip install -r "$root/requirements.txt"

if [ ! -d "$vendor" ]; then
    git clone https://github.com/ZeliardM/python-kasa.git "$vendor"
fi
git -C "$vendor" fetch origin "$kasa_commit"
git -C "$vendor" checkout "$kasa_commit"
cp "$root/vendor/tpaptransport.py" "$vendor/kasa/transports/tpaptransport.py"
# kasa reads its own version from package metadata at import time, so the
# checkout has to be installed (dependencies come from requirements.txt).
"$root/.venv/bin/python" -m pip install --no-deps -e "$vendor"

echo 'Setup complete. See "Linux and macOS" in README.md for how to start the proxy.'
echo 'Set OPENSSL_PATH if openssl is not on PATH.'
