# Indikator yang tersedia

Tabel ini wajib diupdate tiap kali menambah/mengubah indikator.

| File | Nama | Kategori | Rumus utama | Referensi |
|---|---|---|---|---|
| [`pine/signals/confluence_pro.pine`](pine/signals/confluence_pro.pine) | Confluence Pro | signal | EMA + MACD + RSI + DMI/ADX + ATR + struktur + Fibonacci | Wilder (1978), Appel (1979), Fibonacci (1202) |

---

## Detail

### Confluence Pro

`pine/signals/confluence_pro.pine` — Pine v6, overlay.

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
