<div align="center">

# Serenity Skills

**Institutional-grade AI Agent Skills for translating market signals into testable buy-side investment research.**

[![Validate](https://github.com/haskaomni/serenity-skill/actions/workflows/validate.yml/badge.svg)](https://github.com/haskaomni/serenity-skill/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Skills: 6 Frameworks](https://img.shields.io/badge/Skills-6%20Frameworks-0ea5e9.svg)](#skill-catalog)
[![Standard: Agent Skills](https://img.shields.io/badge/Standard-Agent%20Skills%20%2F%20Codex-10b981.svg)](#quick-start)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

**English** | [简体中文](README.zh-CN.md)

[Skill Catalog](#skill-catalog) · [Architecture](#research-architecture) · [Quick Start](#quick-start) · [Prompt Recipes](#prompt-recipes) · [Hosted App](#hosted-version-zero-setup) · [Contributing](#contributing)

</div>

---

## Why Serenity Skills?

Most LLM stock prompts produce generic summaries. **Serenity Skills** encodes six repeatable, falsifiable research frameworks as portable Agent Skills (`SKILL.md` + `agents/openai.yaml` + `references/`):

- **Buy-side rigor:** Forces observable demand, financial-statement transmission, probabilistic scenarios, counter-evidence, and explicit thesis breakpoints instead of bullish/bearish storytelling.
- **Source discipline:** Anchors U.S. reported fundamentals in SEC filings (with optional `edgartools` support) and keeps reported facts separate from guidance, consensus estimates, and inference.
- **Composable by design:** Run any single skill standalone, or chain them from news discovery → cycle positioning → valuation → trend health → investment committee memo.
- **Decision-useful visuals:** Generates 2–4 adaptive Mermaid diagrams per full report, always paired with adjacent Markdown tables as compatibility fallbacks.

## Research Architecture

```mermaid
flowchart LR
  subgraph Discovery["1. Signal & Cycle"]
    SA["serenity-alpha"]
    JC["juglar-cycle-stock-stage"]
  end

  subgraph Valuation["2. Growth & Valuation"]
    BG["bayesian-intrinsic-growth-valuation"]
    TP["tam-adj-peg"]
  end

  subgraph Timing["3. Trend Health"]
    GF["gf-dma-health-index"]
  end

  subgraph Synthesis["4. IC Decision Memo"]
    BM["buy-side-equity-research-memo"]
  end

  SA --> BG
  JC --> TP
  BG --> GF
  TP --> GF
  BG --> BM
  TP --> BM
  GF --> BM
  JC --> BM
  SA --> BM
```

## Skill Catalog

| Skill | Core Question | Key Outputs | Invoke |
| --- | --- | --- | --- |
| [`serenity-alpha`](skills/serenity-alpha/SKILL.md) | Can an already-observable demand change rewrite a smaller company's financial statements? | Primary candidate call, financial transmission map, small-cap elasticity screen, 1–4Q validation path, conditional sizing | `$serenity-alpha` |
| [`bayesian-intrinsic-growth-valuation`](skills/bayesian-intrinsic-growth-valuation/SKILL.md) | Does current market value under- or over-price 3–5 year intrinsic growth? | H0–H5 posterior probabilities, weighted CAGR, market-implied growth, price-growth divergence, FOMO vs. fundamental split | `$bayesian-intrinsic-growth-valuation` |
| [`gf-dma-health-index`](skills/gf-dma-health-index/SKILL.md) | Is the stock's price trend supported by fundamental speed and DMA structure? | 0–100 Health Score, fundamental vs. 20/50/100/200DMA match, asymmetric divergence, escape ratio, revision confirmation | `$gf-dma-health-index` |
| [`tam-adj-peg`](skills/tam-adj-peg/SKILL.md) | How long can high growth last, and can it convert into durable profits? | TAM Runway Factor, Quality Factor, TAM-Adj-PEG ratio, valuation tier, position-type framing | `$tam-adj-peg` |
| [`juglar-cycle-stock-stage`](skills/juglar-cycle-stock-stage/SKILL.md) | Where are the industry and company in the fixed-asset investment cycle? | Stage 1–5 probabilities, 8-dimension `-2` to `+2` scorecard, evidence vs. counter-evidence, migration triggers | `$juglar-cycle-stock-stage` |
| [`buy-side-equity-research-memo`](skills/buy-side-equity-research-memo/SKILL.md) | Is this stock mispriced, what breaks the thesis, and what do we track next? | Rating bias, SOTP/valuation, Bull/Base/Bear targets, variant perception, 3–6M catalysts, Serenity cross-checks | `$buy-side-equity-research-memo` |

Each subdirectory under `skills/` is a self-contained skill. Agents discover each skill via `SKILL.md`; `references/original-framework.md` is loaded only when deeper reference text is needed.

## Quick Start

### Option 1: Installer Script (Recommended)

Use [`scripts/install.sh`](scripts/install.sh) to install all or selected skills to Codex, Claude Code, generic Agent Skills directories, or any custom path:

```bash
# Clone the repository
git clone https://github.com/haskaomni/serenity-skill.git
cd serenity-skill

# List available skills
./scripts/install.sh --list

# Install all skills to Codex (${CODEX_HOME:-$HOME/.codex}/skills)
./scripts/install.sh

# Symlink instead of copy (stay updated with `git pull`)
./scripts/install.sh --mode link

# Install specific skills to Claude Code (~/.claude/skills)
./scripts/install.sh --claude serenity-alpha buy-side-equity-research-memo

# Install to generic ~/.agents/skills or a custom directory
./scripts/install.sh --agents
./scripts/install.sh --target /path/to/skills --dry-run

# Uninstall
./scripts/install.sh --uninstall
```

You can also use the `Makefile` shortcuts (`make list`, `make install`, `make link`, `make uninstall`, `make test`).

### Option 2: Manual Installation

Copy all skills into your Codex skills directory:

```bash
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
cp -R skills/* "${CODEX_HOME:-$HOME/.codex}/skills/"
```

Or copy a single skill:

```bash
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
cp -R skills/buy-side-equity-research-memo "${CODEX_HOME:-$HOME/.codex}/skills/"
```

Restart Codex (or your agent) if newly installed skills do not appear immediately.

### Optional: SEC EDGAR Data Assist (`edgartools`)

For U.S.-listed equities, all skills support anchoring reported historical fundamentals in SEC filings (`10-K`, `10-Q`, `8-K`, XBRL statements) via [`edgartools`](https://github.com/dgunning/edgartools):

```bash
pip install edgartools
# or
uv pip install edgartools

export EDGAR_IDENTITY="Your Name you@example.com"
```

> Note: The Python import package is `edgar`, not `edgartools`. Keep SEC-reported facts separate from forward estimates, market pricing, consensus revisions, and TAM assumptions.

## Prompt Recipes

```text
# News-to-alpha hypothesis
Use $serenity-alpha to analyze this procurement news and identify the highest-elasticity small-cap beneficiary: <paste news>.

# Bayesian valuation check
Use $bayesian-intrinsic-growth-valuation to evaluate NVDA: estimate H0-H5 posterior growth probabilities vs. market-implied growth.

# Trend & valuation health
Use $gf-dma-health-index to score MU using the latest quarterly guidance, 20/50/100/200DMA, ATR20, and 30-day estimate revisions.

# Growth runway & quality
Use $tam-adj-peg to evaluate AVGO with forward PE, EPS CAGR, TAM runway, and quality adjustments.

# Fixed-asset cycle phase
Use $juglar-cycle-stock-stage to classify WDC and the NAND/HDD storage industry across Juglar cycle stages.

# Full buy-side memo
Use $buy-side-equity-research-memo to write a deep IC memo for MSFT with SOTP/valuation, Bull/Base/Bear scenarios, and Serenity cross-checks.
```

For multi-skill playbooks (news discovery, deep-dive IC memo, cyclical inflection, post-earnings updates), see [docs/workflows.md](docs/workflows.md).

## Hosted Version (Zero-Setup)

If you prefer not to install, configure, or maintain local Agent Skills yourself, subscribe to [@iamai_omni](https://x.com/iamai_omni/creator-subscriptions/subscribe) and use the managed cloud version directly at [app.k2ai.dev](https://app.k2ai.dev). It requires zero local setup and includes additional features for ongoing Serenity-style research.

<p align="left">
  <a href="https://x.com/iamai_omni/creator-subscriptions/subscribe">
    <img src="docs/assets/iamai-omni-subscribe-qr.png" alt="Subscribe to @iamai_omni QR code" width="200">
  </a>
</p>

## Mermaid Visualizations

All six skills emit adaptive Mermaid visualizations in full reports (default target: 2–4 decision-useful diagrams; fewer when inputs are incomplete):

- Prefer broadly supported `flowchart`, `pie`, and `stateDiagram` syntax for structural relationships, probabilities, and transition gates.
- Use `xychart-beta`, `quadrantChart`, or `timeline` as progressive enhancement only—always keeping the adjacent Markdown table as the fallback.
- Use only values already stated in the report; never fabricate data points to fill a chart.
- Place each diagram next to the section it explains, followed by a concise one-sentence takeaway.

## Repository Structure

```text
serenity-skill/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.yml
│   │   ├── config.yml
│   │   └── skill_proposal.yml
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── workflows/
│       └── validate.yml
├── docs/
│   ├── assets/
│   │   └── iamai-omni-subscribe-qr.png
│   └── workflows.md
├── scripts/
│   ├── install.sh
│   └── validate_skills.py
├── skills/
│   ├── serenity-alpha/
│   │   ├── SKILL.md
│   │   ├── agents/openai.yaml
│   │   └── references/original-framework.md
│   ├── bayesian-intrinsic-growth-valuation/
│   ├── gf-dma-health-index/
│   ├── tam-adj-peg/
│   ├── buy-side-equity-research-memo/
│   └── juglar-cycle-stock-stage/
├── .editorconfig
├── .gitignore
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── LICENSE
├── Makefile
├── README.md
├── README.zh-CN.md
└── SECURITY.md
```

## Validation & Development

Run all checks locally before opening a pull request:

```bash
# Run skill validator, shell syntax check, and isolated installer smoke tests
make test

# Or run the validator directly
python3 scripts/validate_skills.py
```

`scripts/validate_skills.py` verifies:
- `kebab-case` directory naming and required files (`SKILL.md`, `agents/openai.yaml`, `references/original-framework.md`)
- Valid YAML frontmatter (`name` matches directory, `description` length), required headings, and non-advice disclaimer
- Valid `agents/openai.yaml` metadata and `$<skill-name>` invocation reference
- Synchronization across `README.md` and `README.zh-CN.md`
- Integrity of all relative local Markdown links and image paths

## Contributing & Governance

- [CONTRIBUTING.md](CONTRIBUTING.md) — Skill anatomy, quality bar, and pull request checklist
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) — Community standards
- [SECURITY.md](SECURITY.md) — Responsible disclosure and credential hygiene
- [CHANGELOG.md](CHANGELOG.md) — Release notes and repository history

## Disclaimer

Outputs generated by Serenity Skills are **structured research hypotheses for educational and analytical purposes only—not personalized investment advice**, solicitation, or fiduciary guidance. Always verify current prices, filings, guidance, and market data from primary sources before making investment decisions.

## License

Released under the [MIT License](LICENSE). Copyright (c) 2026 haskaomni.
