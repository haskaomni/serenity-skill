# Contributing to Serenity Skills

Thank you for contributing to **Serenity Skills**! We welcome new research frameworks, framework refinements, documentation improvements, and developer-tooling enhancements.

## What You Can Contribute

- **New Skills:** Reusable, falsifiable buy-side or macro/cycle investment research frameworks.
- **Framework Improvements:** Sharper scoring rubrics, edge-case handling, citation rules, or better Mermaid visualization guidance.
- **Docs & Tooling:** Translations, workflow playbooks, installer improvements, and automated validation checks.

## Required Skill Anatomy

Every skill lives under `skills/<kebab-case-name>/` and must contain three files:

```text
skills/<kebab-case-name>/
├── SKILL.md
├── agents/
│   └── openai.yaml
└── references/
    └── original-framework.md
```

### 1. `SKILL.md`

Must begin with YAML frontmatter containing `name` (exact match to the directory name) and a descriptive `description` (>= 30 characters):

```markdown
---
name: your-skill-name
description: Concise summary of what the framework evaluates and when the agent should invoke it.
---

# Your Skill Name

...

Treat outputs as research hypotheses, not personalized investment advice.

## Mermaid Visualizations

...
```

### 2. `agents/openai.yaml`

Provides UI display metadata and a default invocation prompt referencing `$<skill-name>`:

```yaml
interface:
  display_name: "Your Skill Name"
  short_description: "One-line summary of the skill"
  default_prompt: "Use $your-skill-name to analyze ... with 2-4 adaptive Mermaid visualizations."
```

### 3. `references/original-framework.md`

Preserves the full source framework, scoring rubrics, or domain notes loaded only on demand to keep `SKILL.md` concise.

## Quality Standards

- **Observable evidence first:** Anchor claims in reported filings, observable demand, or primary sources rather than narrative vibes.
- **Source separation:** Clearly distinguish reported facts, management guidance, consensus estimates, and analyst inference.
- **Non-advice disclaimer:** Every skill must explicitly frame its outputs as research hypotheses, not personalized investment advice.
- **Adaptive Mermaid rules:** Recommend 2–4 decision-useful diagrams in full reports, prefer `flowchart`/`pie`/`stateDiagram`, and always retain adjacent Markdown tables when using `xychart-beta`, `quadrantChart`, or `timeline`.
- **No secrets or PII:** Never include personal emails, API keys, or proprietary/licensed vendor data dumps.

## Local Validation

Before submitting a pull request, update both `README.md` and `README.zh-CN.md` if you add or rename a skill, then run:

```bash
make test
```

You can also run the validator directly:

```bash
python3 scripts/validate_skills.py
```

## Pull Request Checklist

- [ ] Skill folder uses lowercase `kebab-case` and includes `SKILL.md`, `agents/openai.yaml`, and `references/original-framework.md`.
- [ ] `README.md` and `README.zh-CN.md` are updated (if skills or workflows changed).
- [ ] All local Markdown links and image paths resolve cleanly.
- [ ] `make test` passes locally with zero errors.
- [ ] Changes are scoped, focused, and described clearly in the PR summary.
