# Rumus & Referensi

Dokumen ini jadi **satu-satunya tempat** semua rumus yang dipakai di repo.
Setiap indikator wajib menunjuk ke bagian di sini (atau menambah bagian baru).

Cara menulis entri:

```
## Nama Indikator
**Rujukan:** Penulis (Tahun), judul/karya
**Kategori:** trend | momentum | volatility | structure | fibonacci | signal

Rumus:
    ...

Catatan pemakaian / jebakan:
    ...
```

---

## EMA — Exponential Moving Average

**Rujukan:** standar technical analysis (exponential smoothing).
**Kategori:** trend

```
alpha = 2 / (n + 1)
EMA_t = alpha * P_t + (1 - alpha) * EMA_{t-1}
```

- `n` = periode, `P_t` = harga (biasanya `close`).
- EMA lebih responsif dari SMA karena bobot eksponensial yang menurun.
- **Jebakan:** EMA selalu *lagging*. Dia bagus untuk filter arah, bukan untuk
  memprediksi pembalikan.

---

## Slope — kemiringan garis regresi

**Rujukan:** pendekatan engineering (least squares); tidak ada nama penulis.
**Kategori:** trend

```
slope_t = linreg(P, n, 0) - linreg(P, n, 1)
```

`linreg(P, n, offset)` = nilai garis regresi least-squares pada `offset` bar ke
belakang. Selisih nilai sekarang dengan satu bar sebelumnya = kemiringan
(poin/bar).

- **Kenapa bukan `ta.slope`?** Pine v6 tidak punya fungsi itu. `ta.linreg`
  adalah built-in resmi, jadi slope dihitung dari selisihnya.
- Dipakai di Confluence Pro untuk `slopeM` (slope EMA macro).
- **Jebakan:** `slopeLen` terlalu kecil = slope goyang dan balik arah tiap bar.
  Ini pengukur arah/kecepatan, bukan sinyal entry.

---

## SMA — Simple Moving Average

**Rujukan:** standar.
**Kategori:** trend

```
SMA_n = (1/n) * sum(P_{t-i}),  i = 0 .. n-1
```

---

## RSI — Relative Strength Index

**Rujukan:** J. Welles Wilder (1978), *New Concepts in Technical Trading Systems*.
**Kategori:** momentum

```
change = C_t - C_{t-1}
gain   = max(change, 0)
loss   = max(-change, 0)

avgGain = RMA(gain, n)      // RMA = Wilder smoothing
avgLoss = RMA(loss, n)

RS      = avgGain / avgLoss
RSI     = 100 - 100 / (1 + RS)
```

`RMA(x, n)` (Wilder smoothing) = EMA dengan `alpha = 1/n`.

- Ambang klasik: **70 overbought / 30 oversold**. Banyak yang pakai 80/20 di
  timeframe tinggi, atau **50 sebagai batas bull/bear**.
- **Jebakan:** di tren kuat, RSI bisa "overbought" lama sekali. Jangan pakai
  RSI tunggal sebagai sinyal jual di uptrend.

---

## MACD — Moving Average Convergence Divergence

**Rujukan:** Gerald Appel (1979).
**Kategori:** momentum

```
MACD      = EMA_fast(C) - EMA_slow(C)
Signal    = EMA_sig(MACD)
Histogram = MACD - Signal
```

Default klasik: fast 12, slow 26, signal 9.

- **Cross MACD/Signal** = momentum berubah arah.
- **Histogram naik/turun** = momentum menguat/melemah — sering lebih awal
  daripada cross.
- **Jebakan:** cross MACD di market *chop* akan berulang banyak kali.
  Filter dengan ADX atau struktur swing.

---

## ATR — Average True Range

**Rujukan:** J. Welles Wilder (1978).
**Kategori:** volatility

```
TR  = max( H-L , |H - C_{t-1}| , |L - C_{t-1}| )
ATR = RMA(TR, n)
```

Dipakai untuk:
- **SL/TP dinamis:** `SL = entry ± k * ATR`, `TP = entry ± k * r * ATR`
- **Ukuran volatilitas relatif:** `ratio = ATR / SMA(ATR, m)`
  - `ratio > 1.15` → volatilitas **memuai** (breakout / rilis berita)
  - `ratio < 0.85` → volatilitas **menyusut** (konsolidasi)

**Kenapa ATR, bukan persentase tetap?** Karena emas dan saham punya volatilitas
yang beda order of magnitude. Angka tetap = SL terlalu rapat di satu instrumen,
terlalu lebar di instrumen lain.

---

## DMI / ADX — Directional Movement Index

**Rujukan:** J. Welles Wilder (1978).
**Kategori:** trend / strength

```
+DM = H_t - H_{t-1}      jika (H_t - H_{t-1}) > (L_{t-1} - L_t) dan > 0, else 0
-LM = L_{t-1} - L_t      jika (L_{t-1} - L_t) > (H_t - H_{t-1}) dan > 0, else 0

DI+ = 100 * RMA(+DM, n) / ATR
DI- = 100 * RMA(-DM, n) / ATR

DX  = 100 * |DI+ - DI-| / (DI+ + DI-)
ADX = RMA(DX, n)
```

- `ADX >= 20` → pasar sedang **trending** (konsensus umum).
- `ADX >= 25..30` → trend **kuat**.
- `ADX < 20` → **chop / sideways** — hindari sinyal trend-following.
- `DI+ > DI-` → tekanan beli; sebaliknya jual.

**Ini filter paling berguna** untuk mencegah sinyal numpuk di market sideways.

---

## Fibonacci Retracement

**Rujukan:** Leonardo of Pisa (Fibonacci), *Liber Abaci* (1202).
**Kategori:** fibonacci

```
Level(r) = SwingLow + r * (SwingHigh - SwingLow)

r = { 0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0,
      1.272, 1.618 }        // >1.0 = extension
```

Setiap indikator yang memakai level ini harus memakai **satu set yang sama** (Confluence Pro mendefinisinya sekali di kode).

Asal-usul angkanya:

| r | Cara dapat |
|---|---|
| `0.618` | Golden Ratio (`phi - 1`), `phi = (1+sqrt(5))/2 ≈ 1.618` |
| `0.382` | `1 - 0.618` |
| `0.236` | `0.382 * 0.618` |
| `0.5` | midpoint (bukan Fibonacci asli — dipopulerkan Gann/arket) |
| `1.618` | `phi` |
| `1.272` | `sqrt(1.618)` |

**Zona emas:** `0.382 .. 0.618` — area pullback paling sering ditest.

### Cara mengambil swing (PENTING)

Ambil `SwingHigh` dan `SwingLow` dari **window yang sama**:

```pine
hiOff = ta.highestbars(high, len)   // offset negatif
loOff = ta.lowestbars(low,  len)
fibHi = high[0 - hiOff]
fibLo = low[0 - loOff]
// jaminan: fibHi > fibLo selalu benar
```

**Jangan** pakai `ta.pivothigh()` dan `ta.pivotlow()` yang di-update terpisah.
Pivot high dan pivot low terakhir bisa berasal dari waktu yang berbeda jauh,
sehingga `SwingHigh < SwingLow` → fib mati, atau range-nya nyambung ke dua
swing yang tidak nyambung.

### Arah leg

```
loIdx > hiIdx  →  low lebih tua dari high  →  LEG NAIK   (cari support)
hiIdx > loIdx  →  high lebih tua dari low  →  LEG TURUN  (cari resistance)
```

---

## Struktur pasar — HH / HL / LH / LL

**Rujukan:** Dow Theory; konsep *market structure* (price action).
**Kategori:** structure

Dari pivot high/low yang dikonfirmasi:

```
HH = swingHigh > swingHigh_prev
LH = swingHigh < swingHigh_prev
HL = swingLow  > swingLow_prev
LL = swingLow  < swingLow_prev

structScore = (HH ? 1 : 0) + (HL ? 1 : 0) - (LH ? 1 : 0) - (LL ? 1 : 0)
//  +2 = HH+HL bullish,  -2 = LH+LL bearish,  0 = campur/mixed
```

**Jebakan:** pivot butuh `right bars` untuk konfirmasi, jadi selalu *lagging*
beberapa bar. Struktur adalah **konteks**, bukan pemicu entry.

---

## Konfluensi (skor multi-faktor)

**Rujukan:** tidak ada — ini pendekatan engineering, bukan indikator klasik.
**Kategori:** signal

```
bullScore = sum(f_i untuk i = 1..N yang sejalan beli)
bearScore = sum(f_i untuk i = 1..N yang sejalan jual)

wantLong  = bullScore >= minScore and bearScore < minScore
wantShort = bearScore >= minScore and bullScore < minScore

// TRANSISI — hanya 1 sinyal per perubahan state
longEntry  = wantLong  and not wantLong[1]
shortEntry = wantShort and not wantShort[1]
```

**Kenapa state + transisi, bukan `crossover` mentah?**

`crossover` itu *event*: bisa terjadi 10 bar berturut-turut kalau nilai
melingkar-lingkar di sekitar ambang → sinyal berderet (kumpulan SHORT/BUY
yang numpuk). Dengan state + transisi, sinyal hanya muncul **sekali** saat
keadaan berubah, dan `wantLong`/`wantShort` saling eksklusif sehingga tidak
pernah tabrakan di bar yang sama.

---

## Manajemen posisi berbasis ATR

**Rujukan:** pendekatan umum *position sizing* / volatilitas-based stops.
**Kategori:** signal

```
SL = entry -/+ k_SL * ATR
TP = entry +/- k_SL * rr * ATR        // rr = reward:risk

// breakeven: setelah harga bergerak k_BE * ATR sesuai arah posisi
long : if close > entry + k_BE * ATR  ->  SL = max(SL, entry)
short: if close < entry - k_BE * ATR  ->  SL = min(SL, entry)

// batas holding -> force close, supaya posisi tidak menggantung
if barsHeld >= maxHold -> close at market
```

Catatan implementasi (Confluence Pro):

- Trade dicatat exit di harga `SL`/`TP`, bukan di `close` saat bar itu.
- Kalau `SL` dan `TP` kena di bar yang sama, urutan intrabar tidak bisa
diketahui di Pine → dihitung **loss** (konservatif).
- Pergeseran breakeven dievaluasi setelah pengecekan SL/TP, jadi SL breakeven
baru berlaku **bar berikutnya**.
- Tidak ada komisi/slippage → win-rate di dashboard hanya perkiraan.

---

## Checklist review indikator baru

- [ ] Rumus ditulis di header, bukan cuma nama indikator
- [ ] Rujukan (penulis/tahun) disebut, atau alasan dipilih ditulis
- [ ] Semua parameter keluar lewat `input`, bukan angka mati di kode
- [ ] Tidak ada sinyal yang bisa saling tabrakan di bar yang sama
- [ ] Ada penjelasan *jebakan* (kapan indikator ini menipu)
- [ ] Diuji di minimal 1 timeframe dan 1 instrumen
