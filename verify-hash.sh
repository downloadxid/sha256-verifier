#!/usr/bin/env bash
set -euo pipefail

# Verifikator checksum SHA-256 lokal untuk macOS & Linux.
# Penggunaan: ./verify-hash.sh <path-file> [--expected <sha256>] [--online]

usage() {
  echo "Penggunaan: $0 <path-file> [--expected <sha256>] [--online]"
  exit 1
}

if [[ $# -lt 1 ]]; then
  usage
fi

FILE_PATH=""
EXPECTED=""
ONLINE=0
API_BASE="${DOWNLOADX_API_BASE:-https://downloadx.id}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --expected|-e)
      EXPECTED="${2:-}"
      shift 2
      ;;
    --online|-o)
      ONLINE=1
      shift
      ;;
    --help|-h)
      usage
      ;;
    *)
      if [[ -z "$FILE_PATH" ]]; then
        FILE_PATH="$1"
        shift
      else
        echo "Argumen tidak dikenal: $1" >&2
        usage
      fi
      ;;
  esac
done

if [[ -z "$FILE_PATH" || ! -f "$FILE_PATH" ]]; then
  echo "Error: berkas tidak ditemukan: ${FILE_PATH:-'(kosong)'}" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL=$(sha256sum "$FILE_PATH" | awk '{print tolower($1)}')
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL=$(shasum -a 256 "$FILE_PATH" | awk '{print tolower($1)}')
else
  echo "Error: perintah sha256sum atau shasum tidak tersedia." >&2
  exit 1
fi

echo ""
echo "Berkas  : $FILE_PATH"
echo "SHA-256 : $ACTUAL"
echo "VT Link : https://www.virustotal.com/gui/file/$ACTUAL"

if [[ -n "$EXPECTED" ]]; then
  CLEAN_EXP=$(printf '%s' "$EXPECTED" | tr '[:upper:]' '[:lower:]' | sed 's/^sha256://; s/[[:space:]]//g')
  if [[ "$ACTUAL" == "$CLEAN_EXP" ]]; then
    echo "[COCOK] Nilai SHA-256 identik dengan checksum pembanding."
  else
    echo "[TIDAK COCOK] Nilai SHA-256 berbeda! Jangan jalankan berkas." >&2
    exit 2
  fi
fi

if [[ "$ONLINE" -eq 1 ]]; then
  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl dibutuhkan untuk opsi --online." >&2
    exit 1
  fi
  LOOKUP_URL="${API_BASE%/}/api/hash/lookup?sha256=${ACTUAL}"
  RESP=$(curl -fsSL --max-time 15 "$LOOKUP_URL" || true)
  if [[ -z "$RESP" ]]; then
    echo "Peringatan: gagal menghubungi API lookup DownloadX ($LOOKUP_URL)." >&2
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$RESP" "$API_BASE" << 'PYEOF'
import sys, json
try:
    data = json.loads(sys.argv[1])
    base = sys.argv[2].rstrip("/")
    m = data.get("match") if data.get("ok") else None
    if m:
        print("[TERVERIFIKASI DOWNLOADX]")
        print(f"  Software : {m.get('software_name')} v{m.get('version')}")
        print(f"  Platform : {m.get('os')} ({m.get('arch')} {m.get('file_format')})")
        print(f"  Katalog  : {base}{m.get('software_url')}")
    else:
        print("[TIDAK DITEMUKAN] Hash belum tercatat di arsip aktif DownloadX.")
except Exception as exc:
    print(f"Gagal memproses respons API: {exc}")
PYEOF
  else
    echo "Respons API: $RESP"
  fi
fi
echo ""
