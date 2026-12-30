<div align="center">

# Serenity Skills

**面向买方投研的开源 AI Agent Skills，将市场信息转化为可检验、可证伪的投资研究框架。**

[![Validate](https://github.com/haskaomni/serenity-skill/actions/workflows/validate.yml/badge.svg)](https://github.com/haskaomni/serenity-skill/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Skills: 6 Frameworks](https://img.shields.io/badge/Skills-6%20Frameworks-0ea5e9.svg)](#技能目录)
[![Standard: Agent Skills](https://img.shields.io/badge/Standard-Agent%20Skills%20%2F%20Codex-10b981.svg)](#快速开始)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

[English](README.md) | **简体中文**

[技能目录](#技能目录) · [研究架构](#研究架构) · [快速开始](#快速开始) · [常用提示词](#常用提示词) · [托管版](#直接使用托管版) · [参与贡献](#参与贡献与治理)

</div>

---

## 为什么选择 Serenity Skills？

大多数通用投研 Prompt 容易产出空泛的新闻摘要或情绪化观点。**Serenity Skills** 将六套结构化、可复现、可证伪的投研框架封装为标准的 Agent Skills（`SKILL.md` + `agents/openai.yaml` + `references/`）：

- **买方研究纪律**：强制聚焦可观察的需求变化、财务报表传导、概率化情景、反证检验与明确证伪点，而非表面多空叙事。
- **信源分层清晰**：美股历史财务优先锚定 SEC 披露文件（可选配合 `edgartools`），严格区分已披露事实、管理层指引、市场一致预期与分析推断。
- **支持组合编排**：既可单独调用某一个 Skill，也可以从“新闻发现 → 周期定位 → 估值增长 → 趋势健康度 → 投委会备忘录”串联使用。
- **自适应可视化**：完整报告默认输出 2–4 张高决策价值的 Mermaid 图表，并保留相邻 Markdown 表格作为兼容性回退。

## 研究架构

```mermaid
flowchart LR
  subgraph Discovery["1. 信号与周期"]
    SA["serenity-alpha"]
    JC["juglar-cycle-stock-stage"]
  end

  subgraph Valuation["2. 增长与估值"]
    BG["bayesian-intrinsic-growth-valuation"]
    TP["tam-adj-peg"]
  end

  subgraph Timing["3. 趋势健康度"]
    GF["gf-dma-health-index"]
  end

  subgraph Synthesis["4. 投委会备忘录"]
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

## 技能目录

| Skill | 核心研究问题 | 关键输出 | 调用命令 |
| --- | --- | --- | --- |
| [`serenity-alpha`](skills/serenity-alpha/SKILL.md) | 已发生的需求变化能否改写中小市值公司的财务报表？ | 首选验证标的、需求-财务传导链、小盘弹性筛选、1–4 季验证路径、条件化仓位建议 | `$serenity-alpha` |
| [`bayesian-intrinsic-growth-valuation`](skills/bayesian-intrinsic-growth-valuation/SKILL.md) | 当前市值是否低估、合理或高估了未来 3–5 年的内在增速？ | H0–H5 后验概率、加权 CAGR、市场隐含增速、股价与基本面背离、FOMO 拆分 | `$bayesian-intrinsic-growth-valuation` |
| [`gf-dma-health-index`](skills/gf-dma-health-index/SKILL.md) | 当前股价趋势是否得到基本面速度与均线结构的支撑？ | 0–100 健康分、基本面与 20/50/100/200DMA 匹配、非对称背离、逃逸率、预期修正 | `$gf-dma-health-index` |
| [`tam-adj-peg`](skills/tam-adj-peg/SKILL.md) | 高增长能持续多久？能否转化为高质量、可持续的利润？ | TAM Runway Factor、Quality Factor、TAM-Adj-PEG、估值档位、仓位类型映射 | `$tam-adj-peg` |
| [`juglar-cycle-stock-stage`](skills/juglar-cycle-stock-stage/SKILL.md) | 行业与公司分别处于朱格拉固定资产投资周期的哪个阶段？ | Stage 1–5 概率、8 维 `-2` 到 `+2` 评分表、核心证据与反证、阶段迁移触发条件 | `$juglar-cycle-stock-stage` |
| [`buy-side-equity-research-memo`](skills/buy-side-equity-research-memo/SKILL.md) | 标的定价是否错误？什么是核心破题点？接下来跟踪什么？ | 评级倾向、SOTP/估值、Bull/Base/Bear 目标价、预期差、3–6 个月催化剂、Serenity 交叉检验 | `$buy-side-equity-research-memo` |

`skills/` 下的每个子目录都是独立的 Agent Skill。代理工具通过 `SKILL.md` 自动发现技能；`references/original-framework.md` 仅在需要回溯原始完整框架时按需加载。

## 快速开始

### 方式一：使用安装脚本（推荐）

使用 [`scripts/install.sh`](scripts/install.sh) 一键安装全部或指定技能到 Codex、Claude Code、通用 Agent Skills 目录或自定义路径：

```bash
# 克隆仓库
git clone https://github.com/haskaomni/serenity-skill.git
cd serenity-skill

# 查看全部可用技能
./scripts/install.sh --list

# 安装全部技能到 Codex（默认 ${CODEX_HOME:-$HOME/.codex}/skills）
./scripts/install.sh

# 使用软链接安装（后续只需 git pull 即可同步更新）
./scripts/install.sh --mode link

# 仅安装指定技能到 Claude Code（~/.claude/skills）
./scripts/install.sh --claude serenity-alpha buy-side-equity-research-memo

# 安装到通用 ~/.agents/skills 或自定义目录
./scripts/install.sh --agents
./scripts/install.sh --target /path/to/skills --dry-run

# 卸载技能
./scripts/install.sh --uninstall
```

也可以使用 `Makefile` 快捷命令：`make list`、`make install`、`make link`、`make uninstall`、`make test`。

### 方式二：手动复制安装

安装全部技能到 Codex 目录：

```bash
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
cp -R skills/* "${CODEX_HOME:-$HOME/.codex}/skills/"
```

或仅安装单个技能：

```bash
mkdir -p "${CODEX_HOME:-$HOME/.codex}/skills"
cp -R skills/buy-side-equity-research-memo "${CODEX_HOME:-$HOME/.codex}/skills/"
```

如果新安装的 Skill 没有立即出现，请重启 Codex 或对应客户端。

### 可选：SEC EDGAR 数据辅助（`edgartools`）

分析美股公司时，建议安装 [`edgartools`](https://github.com/dgunning/edgartools) 来直接读取 SEC `10-K`、`10-Q`、`8-K` 及 XBRL 财报数据：

```bash
pip install edgartools
# 或
uv pip install edgartools

export EDGAR_IDENTITY="Your Name you@example.com"
```

> 提示：Python 导入包名为 `edgar` 而非 `edgartools`。请始终将 SEC 历史披露事实与前瞻一致预期、实时估值倍数及 TAM 假设分开列示。

## 常用提示词

```text
# 新闻转 Alpha 假设
Use $serenity-alpha 分析这条供应链/采购新闻，找出最有弹性且可能被市场误分类的小市值标的：<粘贴新闻>

# 贝叶斯内在增长估值
Use $bayesian-intrinsic-growth-valuation 分析 NVDA：给出 H0-H5 增长假设后验概率，并对比市场隐含增速与股价背离。

# GF-DMA 健康度评分
Use $gf-dma-health-index 结合最新季度指引、20/50/100/200DMA、ATR20 与过去 30 天预期修正，对 MU 进行评分。

# TAM 修正 PEG 估值
Use $tam-adj-peg 结合 Forward PE、EPS CAGR、TAM 跑道与商业质量，评估 AVGO 的估值吸引力和仓位类型。

# 朱格拉周期阶段判断
Use $juglar-cycle-stock-stage 判断 WDC 及其核心存储行业当前所处的朱格拉周期阶段、概率与迁移信号。

# 深度买方投研备忘录
Use $buy-side-equity-research-memo 为 MSFT 生成一份完整的买方投研备忘录，包含 SOTP/估值、Bull/Base/Bear 情景与 Serenity 交叉检验。
```

更多多技能串联实战流程（新闻挖掘、深度备忘录、周期拐点、财报后更新）见 [docs/workflows.md](docs/workflows.md)。

## 直接使用托管版

如果你觉得本地安装、配置 Codex skill 或维护环境不方便，也可以订阅 [@iamai_omni](https://x.com/iamai_omni/creator-subscriptions/subscribe)，然后访问 [app.k2ai.dev](https://app.k2ai.dev) 直接使用托管版。订阅版不需要你自己搭建，并且会附赠许多其他功能，适合想快速上手、持续使用 Serenity 体系的用户。也可以扫码直接打开订阅页：

<p align="left">
  <a href="https://x.com/iamai_omni/creator-subscriptions/subscribe">
    <img src="docs/assets/iamai-omni-subscribe-qr.png" alt="Subscribe to @iamai_omni QR code" width="200">
  </a>
</p>

## Mermaid 可视化规范

六个 Skill 在完整报告中均采用自适应 Mermaid 可视化（默认 2–4 张，短回答或数据不足时可减少）：

- 优先使用兼容性最稳的 `flowchart`、`pie`、`stateDiagram` 展示关系链、概率分布与状态迁移。
- `xychart-beta`、`quadrantChart`、`timeline` 仅作为渐进增强，旁边必须保留完整的 Markdown 表格作为回退。
- 图表只使用报告中已有且口径一致的数据，禁止为填图而虚构数值。
- 每张图紧邻其解释的章节，并在图后附一句简洁的投资结论。

## 仓库结构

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

## 校验与开发

提交 PR 前建议在本地运行全部自动化校验：

```bash
# 运行技能结构校验、脚本语法检查与隔离安装冒烟测试
make test

# 或直接运行校验脚本
python3 scripts/validate_skills.py
```

`scripts/validate_skills.py` 会自动检查：
- `kebab-case` 目录命名与必需文件（`SKILL.md`、`agents/openai.yaml`、`references/original-framework.md`）
- YAML frontmatter 格式、`name` 一致性、`description` 长度、必需标题与免责声明
- `agents/openai.yaml` 结构完整性与 `$<skill-name>` 调用标识
- `README.md` 与 `README.zh-CN.md` 的技能清单同步情况
- 所有本地相对 Markdown 链接与图片路径的有效性

## 参与贡献与治理

- [CONTRIBUTING.md](CONTRIBUTING.md) — 技能规范、质量标准与 PR 清单
- [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) — 社区行为准则
- [SECURITY.md](SECURITY.md) — 安全漏洞反馈与密钥安全规范
- [CHANGELOG.md](CHANGELOG.md) — 版本变更记录与历史里程碑

## 免责声明

Serenity Skills 生成的全部内容均为**结构化研究假设与分析参考，不构成个性化投资建议**或任何证券买卖邀约。做出任何投资决策前，请务必通过一手披露渠道与实时行情源核验关键数据。

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。Copyright (c) 2026 haskaomni.
