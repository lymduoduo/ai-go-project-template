# ai-go-project-template

一个适合 Go 项目的 **AI + OpenSpec + Claude + Codex** 模板。

目标：

- Claude 负责 spec / design / review
- Codex 负责 implement / tests
- OpenSpec 负责沉淀每个 feature 的完整工程记录

## 目录说明

- `.ai/agents/`：AI 角色 prompt
- `.ai/context/`：项目级上下文
- `openspec/project/`：项目级架构说明
- `openspec/specs/`：每个需求一个 spec 目录
- `scripts/`：AI workflow 脚本
- `Makefile.ai`：统一入口

## 快速开始

```bash
make -f Makefile.ai ai-init
```

然后补充：

- `.ai/context/system-overview.md`
- `.ai/context/system-map.md`
- `.ai/context/module-boundaries.md`
- `.ai/context/coding-standards.md`
- `.ai/context/testing-strategy.md`
- `openspec/project/architecture.md`

接着开始你的第一个 feature：

```bash
make -f Makefile.ai ai-spec REQ="实现 session lifecycle 管理" NAME=session-lifecycle
make -f Makefile.ai ai-design NAME=session-lifecycle
```

## 推荐分工

- Claude：requirements / design / tasks / review / validation
- Codex：code changes / tests / implementation report
- 你：最终验收 / git commit
