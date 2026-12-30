#!/usr/bin/env python3
"""Validate Serenity Skills repository structure, metadata, docs sync, and local links."""

from __future__ import annotations

import re
import sys
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = REPO_ROOT / "skills"
KEBAB_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
FRONTMATTER_RE = re.compile(r"\A---\r?\n(.*?)\r?\n---\r?\n(.*)\Z", re.DOTALL)
FENCED_BLOCK_RE = re.compile(r"```.*?```|~~~.*?~~~", re.DOTALL)
INLINE_CODE_RE = re.compile(r"`[^`\n]*`")
MD_LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
HTML_ATTR_RE = re.compile(r"""(?:src|href)\s*=\s*["']([^"']+)["']""", re.IGNORECASE)
DISCLAIMER_RE = re.compile(r"\bnot\s+(?:personalized\s+)?investment\s+advice\b", re.IGNORECASE)

try:
    import yaml  # type: ignore
except ImportError:  # pragma: no cover - stdlib fallback
    yaml = None


def _strip_quotes(value: str) -> str:
    value = value.strip()
    if len(value) >= 2 and value[0] == value[-1] and value[0] in ('"', "'"):
        return value[1:-1]
    return value


def parse_simple_yaml(text: str) -> dict[str, Any]:
    """Parse YAML using PyYAML if available, or a minimal stdlib fallback."""
    if yaml is not None:
        loaded = yaml.safe_load(text)
        if not isinstance(loaded, dict):
            raise ValueError("YAML root must be a mapping")
        return loaded

    root: dict[str, Any] = {}
    current_section: dict[str, Any] | None = None
    for raw_line in text.splitlines():
        if not raw_line.strip() or raw_line.lstrip().startswith("#"):
            continue
        indent = len(raw_line) - len(raw_line.lstrip(" "))
        line = raw_line.strip()
        if ":" not in line:
            raise ValueError(f"cannot parse YAML line: {raw_line!r}")
        key, raw_val = line.split(":", 1)
        key = key.strip()
        val = raw_val.strip()
        if indent == 0:
            if val == "":
                sub: dict[str, Any] = {}
                root[key] = sub
                current_section = sub
            else:
                root[key] = _strip_quotes(val)
                current_section = None
        elif current_section is not None:
            current_section[key] = _strip_quotes(val)
        else:
            raise ValueError(f"unexpected indentation in YAML line: {raw_line!r}")
    return root


def validate_skill(skill_dir: Path) -> list[str]:
    errors: list[str] = []
    name = skill_dir.name

    if not KEBAB_RE.match(name):
        errors.append(f"[{name}] directory name must be lowercase kebab-case")

    # 1. SKILL.md
    skill_md = skill_dir / "SKILL.md"
    if not skill_md.is_file():
        errors.append(f"[{name}] missing SKILL.md")
    else:
        content = skill_md.read_text(encoding="utf-8")
        match = FRONTMATTER_RE.match(content)
        if not match:
            errors.append(f"[{name}] SKILL.md missing valid YAML frontmatter delimited by '---'")
        else:
            raw_fm, body = match.group(1), match.group(2)
            try:
                fm = parse_simple_yaml(raw_fm)
            except Exception as exc:
                errors.append(f"[{name}] SKILL.md frontmatter YAML error: {exc}")
                fm = {}

            fm_name = fm.get("name")
            if not isinstance(fm_name, str) or fm_name != name:
                errors.append(
                    f"[{name}] SKILL.md frontmatter 'name' ({fm_name!r}) must match directory name"
                )

            fm_desc = fm.get("description")
            if not isinstance(fm_desc, str) or len(fm_desc.strip()) < 30:
                errors.append(
                    f"[{name}] SKILL.md frontmatter 'description' must be a string >= 30 chars"
                )

            if not re.search(r"^#\s+.+", body, re.MULTILINE):
                errors.append(f"[{name}] SKILL.md body missing top-level '# ' heading")

            if not re.search(r"^##\s+Mermaid Visualizations\s*$", body, re.MULTILINE):
                errors.append(f"[{name}] SKILL.md body missing '## Mermaid Visualizations' heading")

            if not DISCLAIMER_RE.search(body):
                errors.append(
                    f"[{name}] SKILL.md body missing non-investment-advice research disclaimer"
                )

    # 2. agents/openai.yaml
    agent_yaml = skill_dir / "agents" / "openai.yaml"
    if not agent_yaml.is_file():
        errors.append(f"[{name}] missing agents/openai.yaml")
    else:
        try:
            data = parse_simple_yaml(agent_yaml.read_text(encoding="utf-8"))
        except Exception as exc:
            errors.append(f"[{name}] agents/openai.yaml parse error: {exc}")
            data = {}

        interface = data.get("interface")
        if not isinstance(interface, dict):
            errors.append(f"[{name}] agents/openai.yaml missing top-level 'interface' mapping")
        else:
            for field in ("display_name", "short_description", "default_prompt"):
                val = interface.get(field)
                if not isinstance(val, str) or not val.strip():
                    errors.append(
                        f"[{name}] agents/openai.yaml interface.{field} must be a non-empty string"
                    )
            prompt = interface.get("default_prompt")
            if isinstance(prompt, str) and f"${name}" not in prompt:
                errors.append(
                    f"[{name}] agents/openai.yaml interface.default_prompt must mention '${name}'"
                )

    # 3. references/original-framework.md
    ref_file = skill_dir / "references" / "original-framework.md"
    if not ref_file.is_file():
        errors.append(f"[{name}] missing references/original-framework.md")
    elif not ref_file.read_text(encoding="utf-8").strip():
        errors.append(f"[{name}] references/original-framework.md is empty")

    return errors


def strip_code(markdown: str) -> str:
    without_fences = FENCED_BLOCK_RE.sub("", markdown)
    return INLINE_CODE_RE.sub("", without_fences)


def collect_doc_files() -> list[Path]:
    candidates = [
        REPO_ROOT / "README.md",
        REPO_ROOT / "README.zh-CN.md",
        REPO_ROOT / "CONTRIBUTING.md",
        REPO_ROOT / "CHANGELOG.md",
        REPO_ROOT / "SECURITY.md",
    ]
    docs_dir = REPO_ROOT / "docs"
    if docs_dir.is_dir():
        candidates.extend(sorted(docs_dir.glob("*.md")))
    return [p for p in candidates if p.is_file()]


def validate_docs_sync(skill_names: list[str]) -> list[str]:
    errors: list[str] = []
    for doc_name in ("README.md", "README.zh-CN.md"):
        doc_path = REPO_ROOT / doc_name
        if not doc_path.is_file():
            errors.append(f"[docs] missing required file: {doc_name}")
            continue
        text = doc_path.read_text(encoding="utf-8")
        for skill in skill_names:
            if skill not in text:
                errors.append(f"[docs] {doc_name} does not reference skill '{skill}'")
    return errors


def validate_relative_links(doc_files: list[Path]) -> tuple[int, list[str]]:
    errors: list[str] = []
    checked = 0
    for doc in doc_files:
        raw = doc.read_text(encoding="utf-8")
        cleaned = strip_code(raw)
        targets = [m.group(1).strip() for m in MD_LINK_RE.finditer(cleaned)]
        targets.extend(m.group(1).strip() for m in HTML_ATTR_RE.finditer(cleaned))

        for target in targets:
            # Drop optional markdown link title: path "title"
            if " " in target and not target.startswith(("http://", "https://", "mailto:")):
                target = target.split()[0]
            target = target.strip("<>")
            if not target:
                continue
            if target.startswith(("http://", "https://", "mailto:", "#", "data:")):
                continue

            path_part = target.split("#", 1)[0].split("?", 1)[0]
            if not path_part:
                continue

            checked += 1
            resolved = (doc.parent / path_part).resolve()
            if not resolved.exists():
                rel_doc = doc.relative_to(REPO_ROOT)
                errors.append(f"[links] {rel_doc}: broken local reference '{target}'")

    return checked, errors


def main() -> int:
    parser_mode = "PyYAML" if yaml is not None else "stdlib-fallback"
    errors: list[str] = []

    if not SKILLS_DIR.is_dir():
        print(f"ERROR: skills directory not found: {SKILLS_DIR}", file=sys.stderr)
        return 1

    skill_dirs = sorted(p for p in SKILLS_DIR.iterdir() if p.is_dir())
    if not skill_dirs:
        print(f"ERROR: no skill directories found in {SKILLS_DIR}", file=sys.stderr)
        return 1

    print(f"Validating Serenity Skills ({len(skill_dirs)} skills, YAML parser: {parser_mode})")
    print("-" * 60)

    skill_names: list[str] = []
    for skill_dir in skill_dirs:
        skill_names.append(skill_dir.name)
        skill_errors = validate_skill(skill_dir)
        if skill_errors:
            print(f"  FAIL  {skill_dir.name}")
            errors.extend(skill_errors)
        else:
            print(f"  PASS  {skill_dir.name}")

    sync_errors = validate_docs_sync(skill_names)
    errors.extend(sync_errors)

    doc_files = collect_doc_files()
    links_checked, link_errors = validate_relative_links(doc_files)
    errors.extend(link_errors)

    print("-" * 60)
    print(f"Docs sync checked: README.md, README.zh-CN.md")
    print(f"Relative links checked: {links_checked} across {len(doc_files)} markdown file(s)")

    if errors:
        print(f"\nValidation FAILED with {len(errors)} error(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print("Validation PASSED: all checks green.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
