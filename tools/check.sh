#!/usr/bin/env bash
# Cek kesehatan file .pine di repo ini.
# Pakai:  tools/check.sh            # cek semua
#         tools/check.sh path.pine  # cek satu file
set -uo pipefail

cd "$(dirname "$0")/.."

files=()
if [ "$#" -gt 0 ]; then
  files=("$@")
else
  while IFS= read -r f; do files+=("$f"); done < <(find pine templates -name '*.pine' | sort)
fi

fail=0

for f in "${files[@]}"; do
  errs=()

  # 1) harus ada direktif versi
  head -n 5 "$f" | grep -q '^//@version=' || errs+=("tidak ada //@version= di 5 baris pertama")

  # 2) versi Pine harus 6
  ver=$(grep -m1 -o '^//@version=[0-9]*' "$f" | cut -d= -f2)
  [ "$ver" = "6" ] || errs+=("versi Pine = ${ver:-?}, repo ini pakai 6")

  # 3) harus memanggil indicator() atau strategy() atau library()
  grep -qE '^(indicator|strategy|library)\(' "$f" || errs+=("tidak ada pemanggilan indicator()/strategy()/library()")

  # 4) template wajib diisi (kalau masih ada placeholder)
  if [[ "$f" == templates/* ]]; then
    grep -q '<Nama Indikator>' "$f" || errs+=("template sudah tidak menyisakan placeholder <Nama Indikator>")
  else
    # file indikator asli: wajib punya blok RUMUS dan REFERENSI
    grep -q 'RUMUS'  "$f" || errs+=("header tidak menyebut blok RUMUS")
    grep -q 'REFERENSI\|Rujukan' "$f" || errs+=("header tidak menyebut REFERENSI/Rujukan")
  fi

  # 5) jangan ada karakter non-ASCII yang bisa bikin kompiler ngambek
  #    (komentar unicode aman, tapi angka/variabel unicode tidak)
  if LC_ALL=C grep -nP '[\x{00C0}-\x{024F}\x{0400}-\x{04FF}]' "$f" >/dev/null 2>&1; then
    errs+=("ada karakter latin/cyrillic non-ASCII yang mencurigakan (cek ejaan fungsi)")
  fi

  if [ "${#errs[@]}" -eq 0 ]; then
    printf '  ok    %s\n' "$f"
  else
    printf '  FAIL  %s\n' "$f"
    for e in "${errs[@]}"; do printf '         - %s\n' "$e"; done
    fail=1
  fi
done

echo
if [ "$fail" -ne 0 ]; then
  echo "Ada file yang gagal cek."
  exit 1
fi
echo "Semua file lolos."
