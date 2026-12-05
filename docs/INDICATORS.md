# Available indicators

This table must be updated whenever an indicator is added or changed.

Component indicators are split by category and can be used on their own in
TradingView. `Confluence Pro` is the only **combined indicator** meant for
trading.

| File | Name | Category | Main formula | Reference |
|---|---|---|---|---|
| [`pine/single/trend/ema_trend.pine`](../pine/single/trend/ema_trend.pine) | EMA Trend | trend | EMA + regression slope | standard TA; slope: engineering |
| [`pine/single/trend/dmi_adx.pine`](../pine/single/trend/dmi_adx.pine) | DMI / ADX | trend | Wilder DMI/ADX | Wilder (1978) |
| [`pine/single/momentum/rsi.pine`](../pine/single/momentum/rsi.pine) | RSI Pro | momentum | Wilder RSI | Wilder (1978) |
| [`pine/single/momentum/macd.pine`](../pine/single/momentum/macd.pine) | MACD Pro | momentum | Appel MACD | Appel (1979) |
| [`pine/single/volatility/atr.pine`](../pine/single/volatility/atr.pine) | ATR Pro | volatility | Wilder ATR + ratio | Wilder (1978) |
| [`pine/single/structure/swing_structure.pine`](../pine/single/structure/swing_structure.pine) | Swing Structure | structure | HH/HL/LH/LL pivots | Dow Theory |
| [`pine/single/fibonacci/auto_fibonacci.pine`](../pine/single/fibonacci/auto_fibonacci.pine) | Auto Fibonacci | fibonacci | retracement/extension + golden zone | Fibonacci (1202) |
| [`pine/combined/confluence_pro.pine`](../pine/combined/confluence_pro.pine) | Confluence Pro | signal | 9-factor confluence | Wilder (1978), Appel (1979), Fibonacci (1202) |

---

## Details

### EMA Trend

`pine/single/trend/ema_trend.pine` — Pine v6, overlay.

Fast/slow/macro EMA plus the macro EMA slope. Bias is derived from 3 conditions
(fast > slow, close > macro, slope > 0): all true = **BULL**, none true =
**BEAR**, anything else = **MIXED**. Alerts use state + transition, not a raw
cross.

### DMI / ADX

`pine/single/trend/dmi_adx.pine` — Pine v6, separate pane.

`DI+` vs `DI-` shows direction, `ADX` shows strength. `ADX >= 20` = trending,
`>= 25` = strong trend, below that = chop (avoid trend-following signals).

### RSI Pro

`pine/single/momentum/rsi.pine` — Pine v6, separate pane.

Wilder RSI. `50` is used as the bull/bear line (not just 70/30), because in a
strong trend RSI can stay overbought/oversold for a long time.

### MACD Pro

`pine/single/momentum/macd.pine` — Pine v6, separate pane.

Appel MACD 12/26/9. Momentum state: `MACD > signal` and a rising histogram =
bull, the opposite = bear. The histogram turns earlier than the cross, but it
is noisier.

### ATR Pro

`pine/single/volatility/atr.pine` — Pine v6, separate pane.

Wilder ATR plus average ATR. `ATR / SMA(ATR, m) > 1.15` = expanding volatility
(breakout / news), `< 0.85` = contracting (consolidation).

### Swing Structure

`pine/single/structure/swing_structure.pine` — Pine v6, overlay.

Pivot high/low (left/right bars), `HH/HL/LH/LL` labels on the pivot bar, and
`structScore` from -2 (LH+LL, bearish) to +2 (HH+HL, bullish). A pivot is only
confirmed `pivR` bars later, so it always lags.

### Auto Fibonacci

`pine/single/fibonacci/auto_fibonacci.pine` — Pine v6, overlay.

SwingHigh/SwingLow are taken from **one window** via `ta.highestbars` /
`ta.lowestbars` — this guarantees `fibHi > fibLo`. Level rates:

```
r = { 0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0, 1.272, 1.618 }
```

`r > 1.0` = extension, `0.382 .. 0.618` = golden zone. A candle reaction label
appears when close is within `x ATR` of a key level (0.382 / 0.5 / 0.618).

### Confluence Pro

`pine/combined/confluence_pro.pine` — Pine v6, overlay.

Combined indicator (the only one for trading): it merges EMA, MACD, RSI,
DMI/ADX, ATR, swing structure, Fibonacci, and HTF bias into a confluence score.

It is market-agnostic: usable on Indonesian stocks (IDX), US stocks, crypto
spot, crypto futures, and XAUUSD.

**Score factors (9, selected via `minScore`, default 5):**

1. `EMA21 > EMA50` — medium-term trend
2. `close > EMA200` — position vs the macro trend
3. `slope(EMA200) > 0` — macro trend direction
4. `MACD histogram rising` — momentum strengthening
5. `DI+ > DI-` — buying pressure (Wilder DMI)
6. `ADX >= 20` — trending market, not chop
7. `RSI > 50 and rising` — price momentum
8. `HH/HL structure` — swing structure (optional, `useStruct`)
9. `HTF bias` — `EMA fast > EMA slow` on the HTF (optional, `useHTF`)

If `useStruct` / `useHTF` is turned off, the number of active factors drops and
`minScore` is automatically lowered to the number of available factors (you
cannot ask for a score that is impossible to reach).

**Signal rules:**

```
wantLong  = bullScore >= minScore and bearScore < minScore
longEntry = wantLong and not wantLong[1]     // transition, not an event
```

`wantLong` and `wantShort` are mutually exclusive → they never collide on the
same bar, and there is only 1 signal per state change → signals do not pile up.

**Entry modes (`entryMode`):**

```
// A) Confirmed trend — full score, 1 signal per state change (latest)
confLong = wantLong and not wantLong[1]

// B) Pullback (default) — buy the dip into the fast EMA inside a trend
pullLong = EMA21 > EMA50 and close > EMA200 and ADX >= ADX_min and hist rising
           and bullScore >= minScore - 1
           and low <= EMA21 + 0.25*ATR and close > EMA21
```

Mode B fires **earlier** because the entry is located at the fast EMA instead of
waiting for the full confluence to stack up — the price is better, at the cost of
slightly more signals. Mode A is the conservative one (fewer, later signals).

Both modes then go through the same filters:

```
chaseLong  = useChase and close > EMA_fast + chaseAtr * ATR     // no buying the top
chaseShort = useChase and close < EMA_fast - chaseAtr * ATR     // no selling the bottom
coolOk     = bar_index - lastExitBar >= coolBars                // pause after an exit
longEntry  = barstate.isconfirmed and coolOk and rawLong  and not chaseLong
shortEntry = barstate.isconfirmed and coolOk and rawShort and not chaseShort
```

- **Anti-chase** (`useChase`, default on, `chaseAtr` default `1.0`): the entry is
  cancelled when close is already more than `chaseAtr x ATR` beyond the fast EMA
  in the trade's direction.
- **Cooldown** (`coolBars`, default `3` bars): after a position closes, no new
  entry for `coolBars` bars — prevents back-to-back signals when the market chops.
- **Bar confirmation**: signals are only evaluated on closed bars
  (`barstate.isconfirmed`), so realtime markers do not change mid-bar.

**Market presets (`presetIn` / `usePreset`):** one set of defaults cannot fit
every market — crypto is far noisier, IDX stocks are thin and gap-prone. With
`usePreset` on (default), these values come from the preset instead of the manual
inputs. `Auto` detects the preset from the symbol: ticker ends with `.JK` → IDX,
`syminfo.type == "crypto"` → CRYPTO, ticker contains `XAU` → XAU, otherwise US.

| Preset | minScore | ADX min | SL (ATR) | RR | max hold | anti-chase (ATR) |
|---|---|---|---|---|---|---|
| IDX | 5 | 18 | 2.0 | 2.0 | 40 | 1.0 |
| US | 5 | 20 | 1.5 | 2.0 | 60 | 1.0 |
| CRYPTO | 6 | 22 | 2.0 | 2.0 | 80 | 1.5 |
| XAU | 5 | 20 | 1.5 | 2.0 | 60 | 1.0 |

Presets are a starting point, not an optimisation result. Turn `usePreset` off to
use the manual inputs, and always re-check on the instrument and timeframe you
trade.

**Dashboard:** `Posisi dashboard` (any of the 9 table positions) and
`Ukuran teks dashboard` (`tiny` / `small` / `normal`) are inputs, so the table can
be moved out of the candles on any chart or screen size. The header shows the
active preset and timeframe, and row 12 shows the active entry mode (`PB` =
pullback, `TREN` = confirmed).

**Position management:** ATR-based SL/TP (default `1.5 ATR`, RR `2.0`),
breakeven after `1.0 ATR` (effective from the next bar), hold limit `60` bars,
automatic exit when the direction flips. Trades are booked at the SL/TP price,
and the dashboard statistics are **estimates** — when SL and TP are both hit on
the same bar the trade is counted as a loss, with no commission or slippage.
Exits that end at breakeven (SL already moved to entry) are counted separately
as `BE`, not as losses, and the win rate uses decisive trades only
(`wins / (wins + losses)`).

**Fibonacci:** `SwingHigh`/`SwingLow` are taken from the **same window** via
`ta.highestbars` / `ta.lowestbars` — this guarantees `fibHi > fibLo` and avoids
connecting two swings from different times. Which levels count as "near" for
reaction labels is controlled by `Tolerance ... (x ATR)` (default `0.35`).

Level rates used (a single definition in code):
`r = {0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0, 1.272, 1.618}`
(see [`docs/FORMULAS.md`](FORMULAS.md) -> *Fibonacci Retracement*).
