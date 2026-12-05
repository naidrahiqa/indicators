# Konvensi repo

## Penamaan file

- `snake_case.pine`
- Contoh: `confluence_pro.pine`, `auto_fibonacci.pine`
- Simpan indikator satuan di `pine/single/<kategori>/`,
  indikator gabungan di `pine/combined/`

## Struktur file

Setiap file indikator wajib berurutan seperti ini:

```
1.  Komentar kredit / @author
2.  //@version=6
3.  Blok komentar besar: nama, kategori, RUMUS, REFERENSI, JEBAKAN, PERUBAHAN
4.  indicator(...)
5.  INPUT (dikelompokkan per grup)
6.  HITUNGAN
7.  LOGIKA SINYAL
8.  PLOT
9.  DASHBOARD (opsional)
10. ALERT
```

## Rumus

Tulis rumusnya **eksplisit** di blok header. Ini aturan utama repo:

```pine
//  ── RUMUS ──────────────────────────────────────────────────────────────────
//      alpha = 2 / (n + 1)
//      EMA_t = alpha * P_t + (1 - alpha) * EMA_{t-1}
```

Kalau rumusnya sudah tercantum di [`docs/FORMULAS.md`](docs/FORMULAS.md),
cukup tulis nama bagiannya + tautan. Kalau belum, tambahkan ke FORMULAS.md.

## Referensi

Sebut penulis + tahun kalau ada:

```
//  ── REFERENSI ──────────────────────────────────────────────────────────────
//  J. Welles Wilder (1978), New Concepts in Technical Trading Systems
```

Kalau tidak ada rujukan (rumus karangan sendiri / pendekatan engineering),
tulis **kenapa** dipilih. Jangan mengarang nama penulis.

## Jebakan

Selalu tulis kapan indikator ini menipu:

```
//  ── JEBAKAN ────────────────────────────────────────────────────────────────
//  EMA selalu lagging. Bagus untuk filter arah, bukan untuk prediksi reversal.
```

## Parameter

- Semua angka yang bisa diubah harus lewat `input.*`, jangan angka mati.
- Kelompokkan pakai `group = ...`.
- Beri `tooltip` untuk input yang tidak jelas fungsinya.

## Sinyal

Jangan pakai `crossover`/`crossunder` mentah sebagai satu-satunya pemicu.
Pakai pola state + transisi:

```pine
wantLong  = score >= minScore and scoreOpp < minScore
longEntry = wantLong and not wantLong[1]
```

Alasan detail: [`docs/FORMULAS.md`](docs/FORMULAS.md) → bagian *Konfluensi*.

## Grafik (line / label / box)

Pine membatasi jumlah objek grafik. Aturan:

- Jangan bikin `line`/`label` baru di tiap bar kalau tidak perlu.
- Untuk objek yang "selamanya", simpan di `var` dan **hapus yang lama** sebelum
  membuat yang baru.
- Untuk garis yang menempel lama (fib, SL/TP), update pakai `line.set_x2()`
  bar per bar, bukan `extend = extend.right` untuk setiap sinyal.

## Cek sebelum commit

```bash
tools/check.sh
```

## Commit

Pakai format:

```
<kategori>: <apa yang berubah>

contoh:
combined: tambah filter ADX & exit otomatis
fibonacci: perbaiki pengambilan swing pakai satu window
```
