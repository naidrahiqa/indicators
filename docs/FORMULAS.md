# Formulas & References

This document is the **single place** for every formula used in the repo.
Every indicator must point to a section here (or add a new one).

How to write an entry:

```
## Indicator Name
**Reference:** Author (Year), title/work
**Category:** trend | momentum | volatility | structure | fibonacci | signal

Formula:
    ...

Usage notes / pitfalls:
    ...
```

---

## Component indicator -> formula map

| Indicator | File | Formula section |
|---|---|---|
| EMA Trend | `pine/single/trend/ema_trend.pine` | EMA, Slope |
| DMI / ADX | `pine/single/trend/dmi_adx.pine` | DMI / ADX |
| RSI Pro | `pine/single/momentum/rsi.pine` | RSI |
| MACD Pro | `pine/single/momentum/macd.pine` | MACD |
| ATR Pro | `pine/single/volatility/atr.pine` | ATR |
| Swing Structure | `pine/single/structure/swing_structure.pine` | Market structure |
| Auto Fibonacci | `pine/single/fibonacci/auto_fibonacci.pine` | Fibonacci Retracement |
| Confluence Pro | `pine/combined/confluence_pro.pine` | Confluence + every section above |

---

## EMA — Exponential Moving Average

**Reference:** standard technical analysis (exponential smoothing).
**Category:** trend

```
alpha = 2 / (n + 1)
EMA_t = alpha * P_t + (1 - alpha) * EMA_{t-1}
```

- `n` = period, `P_t` = price (usually `close`).
- EMA reacts faster than SMA thanks to its decaying exponential weight.
- **Pitfall:** the EMA is always *lagging*. It is good for filtering direction,
  not for predicting reversals.

### Trend bias (`pine/single/trend/ema_trend.pine`)

```
trendUp = EMA_fast > EMA_slow
aboveM  = close > EMA_macro
slopeUp = slope(EMA_macro) > 0

scoreUp = trendUp + aboveM + slopeUp        // 0..3
BULL    = scoreUp == 3
BEAR    = scoreUp == 0
MIXED   = otherwise
```

Alerts fire only when the bias changes (state + transition), not on every bar.

---

## Slope — regression line steepness

**Reference:** engineering approach (least squares); no named author.
**Category:** trend

```
slope_t = linreg(P, n, 0) - linreg(P, n, 1)
```

`linreg(P, n, offset)` = the value of the least-squares regression line at
`offset` bars back. The difference between the current value and one bar earlier
is the slope (points/bar).

- **Why not `ta.slope`?** Pine v6 has no such function. `ta.linreg` is an
  official built-in, so the slope is derived from its difference.
- Used in `pine/single/trend/ema_trend.pine` (`slopeMacro`) and in Confluence
  Pro (`slopeM`, the macro EMA slope).
- **Pitfall:** too small a `slopeLen` makes the slope jitter and flip every bar.
  This measures direction/speed, not an entry signal.

---

## SMA — Simple Moving Average

**Reference:** standard.
**Category:** trend

```
SMA_n = (1/n) * sum(P_{t-i}),  i = 0 .. n-1
```

---

## RSI — Relative Strength Index

**Reference:** J. Welles Wilder (1978), *New Concepts in Technical Trading Systems*.
**Category:** momentum

```
change = C_t - C_{t-1}
gain   = max(change, 0)
loss   = max(-change, 0)

avgGain = RMA(gain, n)      // RMA = Wilder smoothing
avgLoss = RMA(loss, n)

RS      = avgGain / avgLoss
RSI     = 100 - 100 / (1 + RS)
```

`RMA(x, n)` (Wilder smoothing) = an EMA with `alpha = 1/n`.

- Classic thresholds: **70 overbought / 30 oversold**. Many traders use 80/20 on
  high timeframes, or **50 as the bull/bear line**.
- **Pitfall:** in a strong trend, RSI can stay "overbought" for a very long
  time. Never use RSI alone as a sell signal in an uptrend.

### Momentum state (`pine/single/momentum/rsi.pine`)

```
bull = RSI > 50 and RSI_t > RSI_{t-1}
bear = RSI < 50 and RSI_t < RSI_{t-1}
```

50 is the bull/bear line used by the indicator; 70/30 are only visual zones.

---

## MACD — Moving Average Convergence Divergence

**Reference:** Gerald Appel (1979).
**Category:** momentum

```
MACD      = EMA_fast(C) - EMA_slow(C)
Signal    = EMA_sig(MACD)
Histogram = MACD - Signal
```

Classic defaults: fast 12, slow 26, signal 9.

- **MACD/Signal cross** = momentum changes direction.
- **Histogram rising/falling** = momentum strengthening/weakening — often
  earlier than the cross.
- **Pitfall:** MACD crosses repeat many times in a choppy market. Filter them
  with ADX or swing structure.

### Momentum state (`pine/single/momentum/macd.pine`)

```
momUp = MACD > Signal and Hist_t > Hist_{t-1}
momDn = MACD < Signal and Hist_t < Hist_{t-1}
```

---

## ATR — Average True Range

**Reference:** J. Welles Wilder (1978).
**Category:** volatility

```
TR  = max( H-L , |H - C_{t-1}| , |L - C_{t-1}| )
ATR = RMA(TR, n)
```

Used for:
- **Dynamic SL/TP:** `SL = entry ± k * ATR`, `TP = entry ± k * r * ATR`
- **Relative volatility measure:** `ratio = ATR / SMA(ATR, m)`
  - `ratio > 1.15` → volatility **expanding** (breakout / news release)
  - `ratio < 0.85` → volatility **contracting** (consolidation)

**Why ATR instead of a fixed percentage?** Because gold and stocks have
volatility that differs by orders of magnitude. A fixed number means SL is too
tight on one instrument and too wide on another.

### Volatility regime (`pine/single/volatility/atr.pine`)

```
ratio  = ATR / SMA(ATR, m)
volExp = ratio > expMult        // default 1.15
volCon = ratio < conMult        // default 0.85
```

`expMult` and `conMult` come from inputs, not hardcoded numbers.

---

## DMI / ADX — Directional Movement Index

**Reference:** J. Welles Wilder (1978).
**Category:** trend / strength

```
+DM = H_t - H_{t-1}      if (H_t - H_{t-1}) > (L_{t-1} - L_t) and > 0, else 0
-DM = L_{t-1} - L_t      if (L_{t-1} - L_t) > (H_t - H_{t-1}) and > 0, else 0

DI+ = 100 * RMA(+DM, n) / ATR
DI- = 100 * RMA(-DM, n) / ATR

DX  = 100 * |DI+ - DI-| / (DI+ + DI-)
ADX = RMA(DX, n)
```

- `ADX >= 20` → the market is **trending** (common consensus).
- `ADX >= 25..30` → **strong** trend.
- `ADX < 20` → **chop / sideways** — avoid trend-following signals.
- `DI+ > DI-` → buying pressure; the opposite means selling.

**This is the most useful filter** for preventing signals from piling up in a
sideways market.

### Direction & regime state (`pine/single/trend/dmi_adx.pine`)

```
trending = ADX >= adxMin        // default 20
strong   = ADX >= adxMax        // default 25
wantBull = trending and DI+ > DI-
wantBear = trending and DI- > DI+
```

---

## Fibonacci Retracement

**Reference:** Leonardo of Pisa (Fibonacci), *Liber Abaci* (1202).
**Category:** fibonacci

```
Level(r) = SwingLow + r * (SwingHigh - SwingLow)

r = { 0, 0.236, 0.382, 0.5, 0.618, 0.786, 1.0,
      1.272, 1.618 }        // >1.0 = extension
```

Every indicator that uses these levels must use **the same set**
(`pine/single/fibonacci/auto_fibonacci.pine` and `pine/combined/confluence_pro.pine`
define it once in code).

Where the numbers come from:

| r | How it is derived |
|---|---|
| `0.618` | Golden Ratio (`phi - 1`), `phi = (1+sqrt(5))/2 ≈ 1.618` |
| `0.382` | `1 - 0.618` |
| `0.236` | `0.382 * 0.618` |
| `0.5` | midpoint (not a true Fibonacci ratio — popularized by Gann/market lore) |
| `1.618` | `phi` |
| `1.272` | `sqrt(1.618)` |

**Golden zone:** `0.382 .. 0.618` — the pullback area most often tested.

### How to take the swing (IMPORTANT)

Take `SwingHigh` and `SwingLow` from **the same window**:

```pine
hiOff = ta.highestbars(high, len)   // negative offset
loOff = ta.lowestbars(low,  len)
fibHi = high[0 - hiOff]
fibLo = low[0 - loOff]
// guarantee: fibHi > fibLo always holds
```

**Do not** use `ta.pivothigh()` and `ta.pivotlow()` updated separately. The last
pivot high and pivot low can come from very different times, so
`SwingHigh < SwingLow` → the fib dies, or the range connects two swings that are
not related.

### Leg direction

```
loIdx > hiIdx  →  low is older than high  →  UP LEG    (look for support)
hiIdx > loIdx  →  high is older than low  →  DOWN LEG  (look for resistance)
```

### Candle reaction at a level (`pine/single/fibonacci/auto_fibonacci.pine`)

A reaction label is drawn only when close is near a key level (0.382 / 0.5 / 0.618):

```
near    = |close - Level(r)| <= tolerance * ATR     // tolerance default 0.35
bullRej = near and close > open and lowerWick  >= body and close >= Level(r)
bearRej = near and close < open and upperWick >= body and close <= Level(r)
```

The golden zone uses the 0.382 .. 0.618 bounds from the same rate set
(`fibKey`), so there are no separate numbers in the code.

---

## Market structure — HH / HL / LH / LL

**Reference:** Dow Theory; the *market structure* concept (price action).
**Category:** structure

From confirmed pivot highs/lows:

```
HH = swingHigh > swingHigh_prev
LH = swingHigh < swingHigh_prev
HL = swingLow  > swingLow_prev
LL = swingLow  < swingLow_prev

structScore = (HH ? 1 : 0) + (HL ? 1 : 0) - (LH ? 1 : 0) - (LL ? 1 : 0)
//  +2 = HH+HL bullish,  -2 = LH+LL bearish,  0 = mixed
```

**Pitfall:** a pivot needs `right bars` to confirm, so it always *lags* by a few
bars. Structure is **context**, not an entry trigger.

### Pivots used (`pine/single/structure/swing_structure.pine`)

```
pivotHigh = high[pivR] == max(high[0 .. pivL + pivR])   // confirmed pivR bars later
pivotLow  = low[pivR]  == min(low[0 .. pivL + pivR])
```

HH/HL/LH/LL labels are drawn back at the pivot bar (`bar_index - pivR`), because
a pivot is only detected after `pivR` bars.

---

## Confluence (multi-factor score)

**Reference:** none — this is an engineering approach, not a classic indicator.
**Category:** signal

```
bullScore = sum(f_i for i = 1..N that align with buying)
bearScore = sum(f_i for i = 1..N that align with selling)

wantLong  = bullScore >= minScore and bearScore < minScore
wantShort = bearScore >= minScore and bullScore < minScore

// MODE A · CONFIRMED TREND — 1 signal per state change, full score (latest)
confLong  = wantLong  and not wantLong[1]
confShort = wantShort and not wantShort[1]

// MODE B · PULLBACK (default) — price comes back to the fast EMA inside a trend,
// then closes back in the trend direction. One score point less is enough because
// the entry is already located at the EMA instead of at the breakout extreme.
pullLong  = EMA_f > EMA_s and close > EMA_m and ADX >= ADX_min and hist > hist[1]
            and bullScore >= minScore - 1
            and low <= EMA_f + 0.25*ATR and close > EMA_f
pullShort = EMA_f < EMA_s and close < EMA_m and ADX >= ADX_min and hist < hist[1]
            and bearScore >= minScore - 1
            and high >= EMA_f - 0.25*ATR and close < EMA_f

rawLong  = entryMode == pullback ? pullLong  : confLong
rawShort = entryMode == pullback ? pullShort : confShort

// LOCATION FILTER — do not chase the end of a move
chaseLong  = close > EMA_fast + k_chase * ATR      // buying too far above the fast EMA
chaseShort = close < EMA_fast - k_chase * ATR      // selling too far below the fast EMA

// COOLDOWN — pause after an exit
coolOk = bar_index - lastExitBar >= n_cool

// FINAL SIGNAL — confirmed bar only, so realtime markers do not repaint
longEntry  = barstate.isconfirmed and coolOk and rawLong  and not chaseLong
shortEntry = barstate.isconfirmed and coolOk and rawShort and not chaseShort
```

Because every trend factor (EMA, MACD, RSI, structure, HTF) is lagging, a signal
by definition arrives *after* the move has started. Three things reduce that lag
without turning the tool into a predictor:

1. **Pullback mode** enters where the price meets the fast EMA instead of waiting
   for the full score — the fill is closer to the swing, not at the breakout
   extreme.
2. **Anti-chase** refuses entries that are already stretched `k_chase x ATR`
   away from the fast EMA in the trade direction (selling the low, buying the
   high).
3. **Cooldown** stops signal piles when the market chops.

The score threshold, ADX minimum, SL, RR, hold and anti-chase distance come from
the market preset (IDX / US / CRYPTO / XAU) when `usePreset` is on — see
[`docs/INDICATORS.md`](INDICATORS.md) for the table. Prices are all expressed in
ATR or in bars, so the values are scale-free across instruments.

The factors use the component formulas above: EMA + slope, MACD, RSI, DMI/ADX,
ATR, swing structure, Fibonacci, and HTF bias.

**Why state + transition instead of a raw `crossover`?**

`crossover` is an *event*: it can fire 10 bars in a row when the value hovers
around the threshold → a run of back-to-back signals (a pile of SHORT/BUY
labels). With state + transition, a signal appears **once** when the state
changes, and `wantLong`/`wantShort` are mutually exclusive so they never collide
on the same bar.

---

## ATR-based position management

**Reference:** the general *position sizing* / volatility-based stops approach.
**Category:** signal

```
SL = entry -/+ k_SL * ATR
TP = entry +/- k_SL * rr * ATR        // rr = reward:risk

// breakeven: after price moves k_BE * ATR in the position's direction
long : if close > entry + k_BE * ATR  ->  SL = max(SL, entry)
short: if close < entry - k_BE * ATR  ->  SL = min(SL, entry)

// hold limit -> force close, so a position never hangs open
if barsHeld >= maxHold -> close at market
```

Implementation notes (Confluence Pro):

- A trade is booked at the `SL`/`TP` price, not at that bar's `close`.
- If `SL` and `TP` are both hit on the same bar, the intrabar order cannot be
  known in Pine → it is counted as a **loss** (conservative).
- The breakeven shift is evaluated after the SL/TP check, so a new breakeven SL
  only applies from the **next bar**.
- No commission or slippage → the win rate on the dashboard is an estimate only.
- Exits at breakeven (`pnl == 0`, SL already moved to entry) are counted as `BE`,
  not as losses, and the win rate is `wins / (wins + losses)`.

---

## New indicator review checklist

- [ ] The formula is written in the header, not just the indicator name
- [ ] A reference (author/year) is cited, or the reason for the choice is stated
- [ ] Every parameter comes from an `input`, not a hardcoded number
- [ ] No two signals can collide on the same bar
- [ ] *Pitfalls* are explained (when this indicator deceives)
- [ ] Tested on at least 1 timeframe and 1 instrument
