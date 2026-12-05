#!/usr/bin/env bash
set -euo pipefail

# Sync EFI from 'main' (private) into 'public' (orphan branch)
# and sanitize sensitive SMBIOS data + remove backup plists/logs.

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO_DIR"

if ! git rev-parse --verify main >/dev/null 2>&1; then
  echo "Error: branch 'main' belum ada. Commit dulu di branch 'main'."
  exit 1
fi

if [ -n "$(git status --porcelain)" ]; then
  echo "Error: masih ada perubahan belum di-commit. Commit atau stash dulu sebelum sync."
  exit 1
fi

# Switch to existing 'public' branch or create an orphan one (no private history)
if git rev-parse --verify public >/dev/null 2>&1; then
  git checkout public
  git rm -rf --quiet EFI || true
else
  git checkout --orphan public
  git rm -rf --cached --quiet . || true
  rm -rf EFI
fi

# Copy clean files from main without merging history
git checkout main -- .gitignore EFI

# Remove personal/backup files that shouldn't be shared publicly
rm -rf EFI/Dell
find EFI/OC -maxdepth 1 -type f -name '*.plist' ! -name 'config.plist' -delete

# Sanitize PlatformInfo -> Generic in EFI/OC/config.plist
python3 - << 'PY'
import plistlib
from pathlib import Path

cfg_path = Path("EFI/OC/config.plist")
with cfg_path.open("rb") as f:
    data = plistlib.load(f)

generic = data.get("PlatformInfo", {}).get("Generic")
if not isinstance(generic, dict):
    raise SystemExit("Error: PlatformInfo -> Generic tidak ditemukan di config.plist")

generic["MLB"] = "M0000000000000001"
generic["ROM"] = bytes([0x11, 0x22, 0x33, 0x44, 0x55, 0x66])
generic["SystemSerialNumber"] = "W00000000001"
generic["SystemUUID"] = "00000000-0000-0000-0000-000000000000"

with cfg_path.open("wb") as f:
    plistlib.dump(data, f, sort_keys=True)

print("Sanitasi PlatformInfo -> Generic selesai.")
PY

echo ""
echo "Status perubahan di branch 'public':"
git status -s
echo ""
echo "Jika sudah dicek, jalankan:"
echo "  git add . && git commit -m 'Update public EFI' && git push public public:main"
echo "Lalu kembali ke branch pribadi dengan: git checkout main"
