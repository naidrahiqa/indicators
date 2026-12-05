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
.
├── pine/
│   ├── trend/                    # arah & kekuatan tren
│   │   ├── ema_trend.pine
│   │   └── dmi_adx.pine
│   ├── momentum/                 # kecepatan/perubahan harga
│   │   ├── rsi.pine
│   │   └── macd.pine
│   ├── volatility/               # rentang/lebar harga
│   │   └── atr.pine
│   ├── structure/                # swing & struktur pasar
│   │   └── swing_structure.pine
│   ├── fibonacci/                # retracement & extension
│   │   └── auto_fibonacci.pine
│   └── signals/                  # indikator gabungan
│       └── confluence_pro.pine
├── templates/                    # template indikator baru
│   └── indicator.pine
├── docs/                         # rumus, referensi, catatan desain
├── tools/                        # cek & validasi
└── README.md
```

Indikator komponen dipisah per kategori dan bisa dipakai sendiri di TradingView.
`pine/signals/confluence_pro.pine` adalah **satu-satunya indikator gabungan**
yang menggabungkan semua komponen untuk dipakai trading.

Folder kategori baru dibuat saat indikator pertamanya ditambahkan — jangan
commit folder kosong.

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
3. Tulis file-nya `snake_case.pine`, contoh: `confluence_pro.pine`.
4. Update tabel di `docs/INDICATORS.md`.
5. Commit.

## Instalasi ke TradingView

Buka file `.pine` → copy seluruh isi → Pine Editor → tempel → **Add to chart**.

> Pine Script v6. Kalau indikator kamu versi lain, tulis `//@version=`
> di baris pertama.

## Dokumentasi

- [`docs/FORMULAS.md`](docs/FORMULAS.md) — daftar rumus & referensi
- [`docs/INDICATORS.md`](docs/INDICATORS.md) — daftar indikator yang tersedia
