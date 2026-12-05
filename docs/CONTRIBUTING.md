# Repo conventions

## File naming

- `snake_case.pine`
- Examples: `confluence_pro.pine`, `auto_fibonacci.pine`
- Keep standalone indicators in `pine/single/<category>/`,
  combined indicators in `pine/combined/`

## File structure

Every indicator file must follow this order:

```
1.  Credit / @author comment
2.  //@version=6
3.  Large comment block: name, category, FORMULA, REFERENCE, PITFALLS, CHANGELOG
4.  indicator(...)
5.  INPUTS (grouped by group)
6.  CALCULATION
7.  SIGNAL LOGIC
8.  PLOTS
9.  DASHBOARD (optional)
10. ALERTS
```

## Formulas

Write the formula **explicitly** in the header block. This is the repo's main
rule:

```pine
//  ── FORMULA ────────────────────────────────────────────────────────────────
//      alpha = 2 / (n + 1)
//      EMA_t = alpha * P_t + (1 - alpha) * EMA_{t-1}
```

If the formula is already listed in [`docs/FORMULAS.md`](FORMULAS.md), just write
the section name plus a link. If it is not, add it to FORMULAS.md.

## References

Cite the author + year when one exists:

```
//  ── REFERENCE ──────────────────────────────────────────────────────────────
//  J. Welles Wilder (1978), New Concepts in Technical Trading Systems
```

If there is no reference (your own formula / an engineering approach), write
**why** it was chosen. Never invent an author name.

## Pitfalls

Always write down when the indicator deceives:

```
//  ── PITFALLS ───────────────────────────────────────────────────────────────
//  The EMA always lags. Good for filtering direction, not for predicting reversals.
```

## Parameters

- Every changeable number must come through `input.*`, never hardcoded.
- Group them with `group = ...`.
- Add a `tooltip` for inputs whose purpose is not obvious.

## Signals

Never use a raw `crossover`/`crossunder` as the only trigger. Use the state +
transition pattern:

```pine
wantLong  = score >= minScore and scoreOpp < minScore
longEntry = wantLong and not wantLong[1]
```

Full reasoning: [`docs/FORMULAS.md`](FORMULAS.md) → the *Confluence* section.

## Charts (line / label / box)

Pine limits the number of drawing objects. Rules:

- Do not create a new `line`/`label` on every bar unless needed.
- For objects that live "forever", keep them in a `var` and **delete the old
  one** before creating a new one.
- For lines that stay on the chart (fib, SL/TP), update them with
  `line.set_x2()` bar by bar instead of `extend = extend.right` for every signal.

## Check before committing

```bash
tools/check.sh
```

## Commit

Use the format:

```
<category>: <what changed>

examples:
combined: add ADX filter & automatic exit
fibonacci: fix swing capture with a single window
```
