# Indikator yang tersedia

Tabel ini wajib diupdate tiap kali menambah/mengubah indikator.

| File | Nama | Kategori | Rumus utama | Referensi |
|---|---|---|---|---|
| [`pine/signals/gold_confluence_pro.pine`](pine/signals/gold_confluence_pro.pine) | Gold Confluence Pro | signal | EMA + MACD + RSI + DMI/ADX + ATR + struktur + Fibonacci | Wilder (1978), Appel (1979), Fibonacci (1202) |

---

## Detail

### Gold Confluence Pro

`pine/signals/gold_confluence_pro.pine` — Pine v6, overlay.

**Faktor skor (8, dipilih via `minScore`, default 5):**

1. `EMA21 > EMA50` — tren menengah
2. `close > EMA200` — posisi vs tren makro
3. `slope(EMA200) > 0` — arah tren makro
4. `MACD histogram naik` — momentum menguat
5. `DI+ > DI-` — tekanan beli (Wilder DMI)
6. `ADX >= 20` — pasar trending, bukan chop
7. `RSI > 50 dan menanjak` — momentum harga
8. `struktur HH/HL` — struktur swing

**Aturan sinyal:**

```
wantLong  = bullScore >= minScore and bearScore < minScore
longEntry = wantLong and not wantLong[1]     // transisi, bukan event
```

`wantLong` dan `wantShort` saling eksklusif → tidak pernah tabrakan di bar
yang sama, dan hanya 1 sinyal per perubahan state → tidak numpuk.

**Manajemen posisi:** SL/TP berbasis ATR (default `1.5 ATR`, RR `2.0`),
breakeven setelah `1.0 ATR`, batas hold `60` bar, exit otomatis saat arah
berbalik. Statistik win-rate dihitung dari trade yang tereksekusi.

**Fibonacci:** `SwingHigh`/`SwingLow` diambil dari **satu window yang sama**
via `ta.highestbars` / `ta.lowestbars` — menjamin `fibHi > fibLo`, tidak
mungkin nyambung ke dua swing yang berbeda waktu.
