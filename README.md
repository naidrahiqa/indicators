# indicators

A collection of trading indicators — **Pine Script (TradingView)** — with the
math written out explicitly and referenced to its original source, not made up.

## Principles

1. **Formulas must be clear.** Every indicator must state the definition/formula
   used in its header comment — not just "uses EMA".
2. **References must be real.** Cite the paper/author/year when available
   (e.g. Wilder 1978, Appel 1979, Bollinger 1983). If there is no reference,
   write why that formula was chosen.
3. **No black boxes.** Parameters, thresholds, and scores must be exposed and
   adjustable through `input`.
4. **State logic, not events.** Signals based on raw `crossover` pile up in
   choppy markets. Use thresholds + state transitions.

## Structure

```
.
├── pine/
│   ├── single/                   # standalone indicators (one per file)
│   │   ├── trend/                # trend direction & strength
│   │   │   ├── ema_trend.pine
│   │   │   └── dmi_adx.pine
│   │   ├── momentum/             # price speed / momentum
│   │   │   ├── rsi.pine
│   │   │   └── macd.pine
│   │   ├── volatility/           # price range / volatility
│   │   │   └── atr.pine
│   │   ├── structure/            # swing detection & market structure
│   │   │   └── swing_structure.pine
│   │   └── fibonacci/            # retracement & extension
│   │       └── auto_fibonacci.pine
│   └── combined/                 # combined indicator (used on TradingView)
│       └── confluence_pro.pine
├── templates/                    # new indicator template
│   └── indicator.pine
├── docs/                         # formulas, references, design notes
├── tools/                        # checks & validation
└── README.md
```

Standalone indicators live in `pine/single/<category>/`; each one can be applied
on TradingView on its own. `pine/combined/confluence_pro.pine` is the **only
combined indicator** — it merges all components into one script for trading.

Category folders are created when their first indicator is added — do not commit
empty folders.

## Categories

| Folder | Contents |
|---|---|
| `pine/single/trend/` | trend direction indicators |
| `pine/single/momentum/` | price speed / momentum indicators |
| `pine/single/volatility/` | price range / volatility indicators |
| `pine/single/structure/` | swing detection & market structure patterns |
| `pine/single/fibonacci/` | automatic retracement & extension |
| `pine/combined/` | combined indicators applied on TradingView |
| `pine/lib/` | functions shared across indicators (when needed) |

## Adding a new indicator

1. Copy `templates/indicator.pine` into the matching `pine/single/<category>/`
   folder (use `pine/combined/` for a combined indicator).
2. Fill in the **RUMUS** (formulas) and **REFERENSI** (references) header
   blocks — mandatory.
3. Name the file `snake_case.pine`, e.g. `confluence_pro.pine`.
4. Update the table in `docs/INDICATORS.md`.
5. Commit.

## Installing into TradingView

Open the `.pine` file → copy its full contents → Pine Editor → paste →
**Add to chart**.

> Pine Script v6. If your indicator uses another version, put `//@version=`
> on the first line.

## Documentation

- [`docs/FORMULAS.md`](docs/FORMULAS.md) — formulas & references
- [`docs/INDICATORS.md`](docs/INDICATORS.md) — available indicators
