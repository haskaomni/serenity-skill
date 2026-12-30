# Changelog

All notable changes to **Serenity Skills** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- Bilingual flagship documentation: redesigned English [README.md](README.md) with architecture diagram, badges, skill catalog table, and prompt recipes, plus companion Simplified Chinese [README.zh-CN.md](README.zh-CN.md).
- Multi-skill playbook guide in [docs/workflows.md](docs/workflows.md).
- Cross-agent installer script (`scripts/install.sh`) supporting `--codex`, `--claude`, `--agents`, `--target`, `--mode copy|link`, `--list`, `--uninstall`, and `--dry-run`.
- Repository validator (`scripts/validate_skills.py`) checking skill layout, YAML frontmatter, `agents/openai.yaml`, disclaimers, README synchronization, and relative Markdown links.
- Developer `Makefile` with `help`, `validate`, `list`, `install`, `link`, `uninstall`, and `test` targets.
- GitHub Actions CI workflow (`.github/workflows/validate.yml`), issue templates (`.github/ISSUE_TEMPLATE/`), and pull request template (`.github/PULL_REQUEST_TEMPLATE.md`).
- Governance and hygiene files: [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [SECURITY.md](SECURITY.md), `.editorconfig`, and expanded `.gitignore`.

## [2026-07-15]

### Added
- Added `juglar-cycle-stock-stage` skill for Juglar fixed-asset investment cycle classification.
- Added adaptive Mermaid visualization guidelines across all six skills and `agents/openai.yaml` prompts.

## [2026-06-12]

### Added
- Added `buy-side-equity-research-memo` skill for source-backed buy-side stock memos with SOTP/valuation, Bull/Base/Bear scenarios, and Serenity cross-checks.

## [2026-06-10]

### Added
- Documented optional `edgartools` SEC EDGAR data assist across skills.

### Changed
- Refined `tam-adj-peg` TAM runway scoring for AI infrastructure and semiconductor cycles.

## [2026-06-08]

### Added
- Added `tam-adj-peg` skill for TAM-runway- and quality-adjusted PEG valuation.

### Changed
- Refined `gf-dma-health-index` asymmetric price-DMA divergence scoring.

## [2026-06-07]

### Added
- Added `gf-dma-health-index` skill for valuation/trend health scoring.

## [2026-06-05]

### Added
- Added `bayesian-intrinsic-growth-valuation` skill and reorganized the repository under the `skills/` layout.
- Added price-growth divergence analysis to `bayesian-intrinsic-growth-valuation`.

## [2026-06-01]

### Added
- Added hosted cloud edition notice (`@iamai_omni` / `app.k2ai.dev`) and subscription QR asset.

## [2026-05-31]

### Added
- Initial release featuring the `serenity-alpha` skill for translating news into testable alpha hypotheses.
