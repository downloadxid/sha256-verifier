# DownloadX SHA-256 Verifier CLI

Skrip utilitas ringan dan bebas dependensi (*zero third-party dependency*) untuk memverifikasi integritas file installer (`EXE`, `MSI`, `DMG`, `PKG`, `DEB`, `AppImage`, `ZIP`) sebelum dijalankan di **Windows**, **macOS**, atau **Linux**.

Alternatif berbasis browser (100% lokal di perangkat Anda): **[downloadx.id/cek-hash/](https://downloadx.id/cek-hash/)**.

## Fitur

- Menghitung checksum **SHA-256** berkas secara lokal tanpa mengunggah file ke server mana pun.
- Mode offline: bandingkan langsung dengan nilai SHA-256 resmi dari pengembang (`-Expected` / `--expected`).
- Mode online opsional (`-Online` / `--online`): hanya mengirim string hash SHA-256 (bukan isi file) ke API publik `https://downloadx.id/api/hash/lookup` untuk mencocokkan apakah file tersebut tercatat pada rilis resmi di direktori DownloadX.

---

## Cara Pakai di Windows (PowerShell)

```powershell
# 1. Hitung SHA-256 file lokal
.\verify-hash.ps1 -File "C:\Users\Nama\Downloads\Firefox Setup.exe"

# 2. Bandingkan langsung dengan hash resmi vendor (Offline)
.\verify-hash.ps1 -File ".\7z2408-x64.msi" -Expected "abc123..."

# 3. Cocokkan hash ke arsip resmi DownloadX.id (Online lookup, file tetap lokal)
.\verify-hash.ps1 -File ".\VeraCrypt_Setup_x64_1.26.31.msi" -Online
```

---

## Cara Pakai di macOS & Linux (Bash)

```bash
chmod +x verify-hash.sh

# 1. Hitung SHA-256 file lokal
./verify-hash.sh ~/Downloads/jitsi-meet.dmg

# 2. Bandingkan langsung dengan hash resmi vendor (Offline)
./verify-hash.sh ~/Downloads/BleachBit-6.0.6-x86_64.AppImage --expected "ca65448766879a5c777a371c6521ca715dfe3eaa7bffa1461feb41b042996519"

# 3. Cocokkan hash ke arsip resmi DownloadX.id
./verify-hash.sh ~/Downloads/VeraCrypt_Setup_x64_1.26.31.msi --online
```

## Dokumentasi & Panduan Terkait

- [Panduan Cek Keaslian File Download dengan SHA-256](https://downloadx.id/panduan/cara-cek-keaslian-keamanan-file-download-hash-sha256/)
- [Cara Menghindari Tombol Download Palsu & Adware Installer](https://downloadx.id/panduan/cara-membedakan-tombol-download-palsu-adware-installer/)

## Lisensi

[MIT License](LICENSE)
