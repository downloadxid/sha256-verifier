<#
.SYNOPSIS
  Verifikator checksum SHA-256 lokal untuk file installer (Windows PowerShell).
.EXAMPLE
  .\verify-hash.ps1 -File ".\VeraCrypt_Setup_x64_1.26.31.msi" -Online
#>
param(
  [Parameter(Mandatory = $true, Position = 0)]
  [string]$File,

  [Parameter(Mandatory = $false)]
  [string]$Expected = "",

  [Parameter(Mandatory = $false)]
  [switch]$Online,

  [Parameter(Mandatory = $false)]
  [string]$ApiBase = "https://downloadx.id"
)

if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
  Write-Error "Berkas tidak ditemukan: $File"
  exit 1
}

$resolved = (Resolve-Path -LiteralPath $File).Path
$sizeBytes = (Get-Item -LiteralPath $resolved).Length
$hashObj = Get-FileHash -LiteralPath $resolved -Algorithm SHA256
$actual = $hashObj.Hash.ToLowerInvariant()

Write-Host ""
Write-Host "Berkas  : $resolved"
Write-Host "Ukuran  : $sizeBytes byte"
Write-Host "SHA-256 : $actual"
Write-Host "VT Link : https://www.virustotal.com/gui/file/$actual"

if ($Expected) {
  $cleanExp = $Expected.Trim().ToLowerInvariant() -replace '^sha256:', ''
  if ($actual -eq $cleanExp) {
    Write-Host "[COCOK] Nilai SHA-256 identik dengan checksum pembanding." -ForegroundColor Green
  } else {
    Write-Host "[TIDAK COCOK] Nilai SHA-256 berbeda! Jangan jalankan file jika sumber meragukan." -ForegroundColor Red
    exit 2
  }
}

if ($Online) {
  $lookupUrl = "$($ApiBase.TrimEnd('/'))/api/hash/lookup?sha256=$actual"
  try {
    $resp = Invoke-RestMethod -Uri $lookupUrl -Method Get -TimeoutSec 15
    if ($resp.ok -and $resp.match) {
      Write-Host "[TERVERIFIKASI DOWNLOADX]" -ForegroundColor Green
      Write-Host "  Software : $($resp.match.software_name) v$($resp.match.version)"
      Write-Host "  Platform : $($resp.match.os) ($($resp.match.arch) $($resp.match.file_format))"
      Write-Host "  Katalog  : $($ApiBase.TrimEnd('/'))$($resp.match.software_url)"
    } else {
      Write-Host "[TIDAK DITEMUKAN] Hash belum tercatat di arsip aktif DownloadX." -ForegroundColor Yellow
    }
  } catch {
    Write-Warning "Gagal menghubungi API lookup DownloadX: $($_.Exception.Message)"
  }
}
Write-Host ""
