# Indikator yang tersedia

Tabel ini wajib diupdate tiap kali menambah/mengubah indikator.

Indikator komponen dipisah per kategori dan bisa dipakai sendiri di TradingView.
`Confluence Pro` adalah satu-satunya **indikator gabungan** untuk trading.

| File | Nama | Kategori | Rumus utama | Referensi |
|---|---|---|---|---|
| [`pine/single/trend/ema_trend.pine`](pine/single/trend/ema_trend.pine) | EMA Trend | trend | EMA + slope regresi | standar TA; slope: engineering |
| [`pine/single/trend/dmi_adx.pine`](pine/single/trend/dmi_adx.pine) | DMI / ADX | trend | Wilder DMI/ADX | Wilder (1978) |
| [`pine/single/momentum/rsi.pine`](pine/single/momentum/rsi.pine) | RSI Pro | momentum | Wilder RSI | Wilder (1978) |
| [`pine/single/momentum/macd.pine`](pine/single/momentum/macd.pine) | MACD Pro | momentum | Appel MACD | Appel (1979) |
| [`pine/single/volatility/atr.pine`](pine/single/volatility/atr.pine) | ATR Pro | volatility | Wilder ATR + rasio | Wilder (1978) |
| [`pine/single/structure/swing_structure.pine`](pine/single/structure/swing_structure.pine) | Swing Structure | structure | pivot HH/HL/LH/LL | Dow Theory |
| [`pine/single/fibonacci/auto_fibonacci.pine`](pine/single/fibonacci/auto_fibonacci.pine) | Auto Fibonacci | fibonacci | retracement/extension + zona emas | Fibonacci (1202) |
| [`pine/combined/confluence_pro.pine`](pine/combined/confluence_pro.pine) | Confluence Pro | signal | gabungan 9 faktor | Wilder (1978), Appel (1979), Fibonacci (1202) |

---

## Detail

### EMA Trend

`pine/single/trend/ema_trend.pine` — Pine v6, overlay.

EMA fast/slow/macro + slope EMA macro. Bias dihitung dari 3 syarat (fast > slow,
close > macro, slope > 0): semua terpenuhi = **BULL**, tidak ada yang terpenuhi =
**BEAR**, selain itu **MIXED**. Alert memakai state + transisi, bukan crossing mentah.

### DMI / ADX

`pine/single/trend/dmi_adx.pine` — Pine v6, pane terpisah.

`DI+` vs `DI-` menunjukkan arah, `ADX` menunjukkan kekuatan. `ADX >= 20` = trend,
`>= 25` = trend kuat, di bawahnya = chop (hindari sinyal trend-following).

### RSI Pro

`pine/single/momentum/rsi.pine` — Pine v6, pane terpisah.

RSI Wilder. `50` dipakai sebagai batas bull/bear (bukan cuma 70/30), karena di
trend kuat RSI bisa lama di zona overbought/oversold.

### MACD Pro

`pine/single/momentum/macd.pine` — Pine v6, pane terpisah.

MACD Appel 12/26/9. State momentum: `MACD > signal` dan histogram naik = bull,
sebaliknya bear. Histogram lebih awal dari cross, tapi lebih berisik.

### ATR Pro

`pine/single/volatility/atr.pine` — Pine v6, pane terpisah.

ATR Wilder + rata-rata ATR. `ATR / SMA(ATR, m) > 1.15` = volatilitas memuai
(breakout / news), `< 0.85` = menyusut (konsolidasi).

### Swing Structure

`pine/single/structure/swing_structure.pine` — Pine v6, overlay.

Pivot high/low (left/right bars), label `HH/HL/LH/LL` di bar pivot, dan
`structScore` dari -2 (LH+LL, bearish) sampai +2 (HH+HL, bullish). Pivot baru
dikonfirmasi `pivR` bar kemudian, jadi selalu telat.

### Auto Fibonacci

`pine/single/fibonacci/auto_fibonacci.pine` — Pine v6, overlay.

SwingHigh/SwingLow diambil dari **satu window** via `ta.highestbars` /
`ta.lowestbars` — menjamin `fibHi > fibLo`. Rate level:

```
r = { 0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0, 1.272, 1.618 }
```

`r > 1.0` = extension, `0.382 .. 0.618` = zona emas. Label reaksi candle muncul
kalau close berada dalam `x ATR` dari level kunci (0.382 / 0.5 / 0.618).

### Confluence Pro

`pine/combined/confluence_pro.pine` — Pine v6, overlay.

Indikator gabungan (satu-satunya untuk trading): menggabungkan EMA, MACD, RSI,
DMI/ADX, ATR, struktur swing, Fibonacci, dan bias HTF jadi skor konfluensi.

Indikator ini market-agnostic: bisa dipakai di saham Indonesia (IDX),
saham AS (US), crypto spot, crypto future, dan XAUUSD.

**Faktor skor (9, dipilih via `minScore`, default 5):**

1. `EMA21 > EMA50` — tren menengah
2. `close > EMA200` — posisi vs tren makro
3. `slope(EMA200) > 0` — arah tren makro
4. `MACD histogram naik` — momentum menguat
5. `DI+ > DI-` — tekanan beli (Wilder DMI)
6. `ADX >= 20` — pasar trending, bukan chop
7. `RSI > 50 dan menanjak` — momentum harga
8. `struktur HH/HL` — struktur swing (opsional, `useStruct`)
9. `bias HTF` — `EMA fast > EMA slow` di timeframe HTF (opsional, `useHTF`)

Kalau `useStruct` / `useHTF` dimatikan, jumlah faktor aktif berkurang dan
`minScore` otomatis diturunkan ke jumlah faktor yang tersedia (tidak mungkin
minta skor yang tidak bisa dicapai).

**Aturan sinyal:**

```
wantLong  = bullScore >= minScore and bearScore < minScore
longEntry = wantLong and not wantLong[1]     // transisi, bukan event
```

`wantLong` dan `wantShort` saling eksklusif → tidak pernah tabrakan di bar
yang sama, dan hanya 1 sinyal per perubahan state → tidak numpuk.

**Manajemen posisi:** SL/TP berbasis ATR (default `1.5 ATR`, RR `2.0`),
breakeven setelah `1.0 ATR` (berlaku mulai bar berikutnya), batas hold `60` bar,
exit otomatis saat arah berbalik. Trade dicatat exit di harga SL/TP, dan
statistik di dashboard adalah **perkiraan** — SL & TP yang kena di bar yang sama
dihitung loss, tanpa komisi/slippage.

**Fibonacci:** `SwingHigh`/`SwingLow` diambil dari **satu window yang sama**
via `ta.highestbars` / `ta.lowestbars` — menjamin `fibHi > fibLo`, tidak
mungkin nyambung ke dua swing yang berbeda waktu. Level yang dianggap "dekat"
untuk label reaksi diatur lewat `Toleransi ... (x ATR)` (default `0.35`).

Rate level yang dipakai (satu definisi di kode): `r = {0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0, 1.272, 1.618}`
(lihat [`docs/FORMULAS.md`](FORMULAS.md) -> *Fibonacci Retracement*).
