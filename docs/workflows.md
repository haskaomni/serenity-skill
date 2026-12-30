# Multi-Skill Research Workflows

This guide explains how to choose the right Serenity Skill and combine multiple skills into end-to-end buy-side research workflows.

## Quick Selection Matrix

| Starting Situation | First Skill | Good Follow-Up |
| --- | --- | --- |
| Breaking news, product launch, procurement signal, supply-chain rumor | [`serenity-alpha`](../skills/serenity-alpha/SKILL.md) | `bayesian-intrinsic-growth-valuation` |
| Want to test whether valuation reflects true 3–5Y growth vs. FOMO | [`bayesian-intrinsic-growth-valuation`](../skills/bayesian-intrinsic-growth-valuation/SKILL.md) | `gf-dma-health-index` |
| Want to check if a stock's price trend is fundamentally healthy | [`gf-dma-health-index`](../skills/gf-dma-health-index/SKILL.md) | `buy-side-equity-research-memo` |
| High-growth name where traditional PEG looks misleading | [`tam-adj-peg`](../skills/tam-adj-peg/SKILL.md) | `bayesian-intrinsic-growth-valuation` |
| Cyclical industry (semis, memory, power, industrials, shipping, chemicals) | [`juglar-cycle-stock-stage`](../skills/juglar-cycle-stock-stage/SKILL.md) | `gf-dma-health-index` or `buy-side-equity-research-memo` |
| Need a complete Investment Committee note on a ticker | [`buy-side-equity-research-memo`](../skills/buy-side-equity-research-memo/SKILL.md) | Runs selective cross-checks automatically |

## Playbook 1: News-Driven Alpha Discovery

**Goal:** Move from a headline to a falsifiable, properly priced, trend-verified candidate.

```mermaid
flowchart LR
  N["Market News / Signal"] --> SA["serenity-alpha"]
  SA --> BG["bayesian-intrinsic-growth-valuation"]
  BG --> GF["gf-dma-health-index"]
  GF --> D["Watch / Test / Add / Pass"]
```

1. Run `$serenity-alpha` to separate narrative from already-observable demand and isolate 1 primary small-cap/pure-play beneficiary.
2. Run `$bayesian-intrinsic-growth-valuation` on that ticker to verify whether the market already prices in the H3–H5 upside.
3. Run `$gf-dma-health-index` before acting to confirm price is not in an extreme FOMO escape above 20/50DMA.

## Playbook 2: Institutional Deep-Dive Memo

**Goal:** Build a decision-ready buy-side memo anchored in SEC filings, cycle position, and growth runway.

```mermaid
flowchart LR
  JC["juglar-cycle-stock-stage"] --> BM["buy-side-equity-research-memo"]
  TP["tam-adj-peg"] --> BM
  BM --> IC["IC Note + Monitoring Dashboard"]
```

1. Run `$juglar-cycle-stock-stage` to lock in where the industry capex, ASP, and inventory cycle sit (preventing peak-earnings extrapolation).
2. Run `$tam-adj-peg` to separate structural runway from business quality and dilution/AI-commoditization risk.
3. Run `$buy-side-equity-research-memo` to synthesize SOTP/valuation, Bull/Base/Bear targets, variant perception, catalysts, and thesis breakpoints.

## Playbook 3: Cyclical Inflection & Entry Health

**Goal:** Avoid buying "cheap P/E" cyclicals into a downturn or chasing late-stage overheating.

1. Run `$juglar-cycle-stock-stage` to separate **industry cycle stage**, **company operating stage**, and **stock pricing stage**.
2. Run `$gf-dma-health-index` to check whether downward price divergence is a healthy pullback (stable/rising revisions) or a breakdown (estimate cuts below 100/200DMA).

## Playbook 4: Post-Earnings Thesis Update

**Goal:** Update probabilities objectively after a quarterly print or guidance change.

1. Feed the new revenue, margin, backlog, and guidance deltas into `$bayesian-intrinsic-growth-valuation` to update H0–H5 posterior probabilities (prior → likelihood → posterior).
2. Run `$gf-dma-health-index` with updated next-quarter guidance, 30-day consensus revisions, and fresh DMA/ATR readings to classify trend health.

## SEC EDGAR Data Assist (`edgartools`) Best Practices

All six skills optionally use [`edgartools`](https://github.com/dgunning/edgartools) for U.S.-listed reported fundamentals:

```bash
pip install edgartools
export EDGAR_IDENTITY="Your Name you@example.com"
```

```python
from edgar import Company

company = Company("MSFT")
financials = company.get_financials()
income = financials.income_statement()
latest_10q = company.get_filings(form="10-Q").latest()
```

**Citation hygiene checklist:**
- Always state the form (`10-K`, `10-Q`, `8-K`, `20-F`, `6-K`), filing date, and access date.
- Label **reported facts** separately from **management guidance**, **consensus estimates**, and **analyst inference**.
- Never use SEC filings as a substitute for live share prices, forward multiples, consensus revisions, ATR/DMA technicals, or TAM estimates.
- Never commit your personal `EDGAR_IDENTITY` email or API keys inside `.env` files or PRs.
