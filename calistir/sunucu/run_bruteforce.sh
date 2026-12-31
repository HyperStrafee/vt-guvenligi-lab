#!/bin/bash
# sa hesabina N adet hatali giris dener (brute force saldirisi)
N=${1:-250}
echo "[*] $N hatali giris gonderiliyor - sa hesabi..."
for i in $(seq 1 "$N"); do
  /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "YANLIS_SIFRE_$i" -C -l 1 -Q "SELECT 1" >/dev/null 2>&1
done
echo "[+] bitti: $N hatali giris gonderildi"
