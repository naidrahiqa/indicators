# indicators

Repo kumpulan indikator trading — **Pine Script (TradingView)**, dengan rumus
matematika yang ditulis eksplisit dan dirujuk ke sumber aslinya, bukan karangan.

## Prinsip

1. **Rumus harus jelas.** Setiap indikator wajib menyebut definisi/formula yang
   dipakai di komentar header — bukan cuma "pakai EMA".
2. **Rujukan harus nyata.** Sebut paper/penulis/tahun kalau ada
   (mis. Wilder 1978, Appel 1979, Bollinger 1983). Kalau tidak ada rujukan,
   tulis kenapa rumusnya dipilih.
3. **Tidak ada kotak hitam.** Parameter, ambang, dan skor harus terbuka
   dan bisa diubah lewat `input`.
4. **Logika state, bukan event.** Sinyal yang pakai `crossover` mentah itu
   rawan numpuk di market chop. Pakai ambang + transisi state.

## Struktur

```
indicators/
├── pine/                  # source Pine Script, dikelompokkan per kategori
│   ├── trend/             # EMA, SMA, SuperTrend, Ichimoku, ...
│   ├── momentum/          # RSI, MACD, Stochastic, CCI, ...
│   ├── volatility/        # ATR, Bollinger, Keltner, ...
│   ├── structure/         # swing high/low, HH/HL/LH/LL, market structure
│   ├── fibonacci/         # retracement, extension, auto-fib
│   ├── signals/           # indikator gabungan / sistem sinyal
│   └── lib/               # fungsi bersama (helper, warna, formatting)
├── templates/             # template indikator baru
├── docs/                  # rumus, referensi, catatan desain
├── tools/                 # cek & validasi
└── README.md
```

## Kategori

| Folder | Isi |
|---|---|
| `pine/trend/` | indikator arah tren |
| `pine/momentum/` | indikator kecepatan/perubahan harga |
| `pine/volatility/` | indikator rentang/lebar harga |
| `pine/structure/` | deteksi swing & pola struktur pasar |
| `pine/fibonacci/` | retracement & extension otomatis |
| `pine/signals/` | sistem sinyal yang menggabungkan beberapa faktor |
| `pine/lib/` | fungsi yang dipakai lintas indikator |

## Menambah indikator baru

1. Salin `templates/indicator.pine` ke kategori yang sesuai.
2. Isi bagian **RUMUS & REFERENSI** di header — wajib.
3. Tulis file-nya `snake_case.pine`, contoh: `gold_confluence_pro.pine`.
4. Update tabel di `docs/INDICATORS.md`.
5. Commit.

## Instalasi ke TradingView

Buka file `.pine` → copy seluruh isi → Pine Editor → tempel → **Add to chart**.

> Pine Script v6. Kalau indikator kamu versi lain, tulis `//@version=`
> di baris pertama.

## Dokumentasi

- [`docs/FORMULAS.md`](docs/FORMULAS.md) — daftar rumus & referensi
- [`docs/INDICATORS.md`](docs/INDICATORS.md) — daftar indikator yang tersedia
