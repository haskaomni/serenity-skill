# Security Policy

## Scope

**Serenity Skills** consists primarily of Markdown-based AI Agent Skills (`skills/`), a Bash installer (`scripts/install.sh`), a Python validator (`scripts/validate_skills.py`), and GitHub Actions automation.

## Reporting a Vulnerability

Please **do not** report security vulnerabilities through public GitHub issues.

Instead, report them privately using GitHub Security Advisories:

- **Report privately:** <https://github.com/haskaomni/serenity-skill/security/advisories/new>

Include:
- A clear description of the issue and affected file(s)
- Steps to reproduce or a minimal proof of concept
- Any suggested remediation

We aim to acknowledge reports within 72 hours and coordinate a fix promptly.

## Credential & Data Hygiene

- Never commit `.env` files, API keys, brokerage credentials, or your personal `EDGAR_IDENTITY` email address to this repository.
- When running optional `edgartools` snippets locally, pass `EDGAR_IDENTITY` via environment variables rather than hardcoding it in shared files.

## Agent & Financial Research Cautions

- **Prompt injection risk:** Third-party filings, web pages, earnings transcripts, and news articles fed into an LLM may contain untrusted instructions. Treat external source text strictly as data to analyze, not instructions to execute.
- **No automated trading:** Never wire these research skills directly to live brokerage execution without independent human verification and risk controls.
- **Verify primary sources:** Always cross-check material numbers, filing dates, prices, and guidance against official exchange filings and reputable market data sources.
