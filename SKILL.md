---
name: checklist-clipboard-skill
description: Use when a skill or workflow needs to show a Markdown checklist to the user and automatically copy the same checklist to the system clipboard for reuse in another tool or system.
---

# Checklist Clipboard Skill

## Overview
这个 Skill 解决一个高频交互问题：
当你需要向用户展示一张 Markdown 表格或问题清单时，不只是在对话里显示它，还要把同一份内容自动复制到系统剪贴板，方便用户投喂给其他系统继续整理答案。

核心原则：
- 一份内容，两种出口：对话展示 + 剪贴板复制
- 模板必须是 Markdown，方便跨系统复用
- 脚本失败必须显式报错，不能假装复制成功
- 若当前 Skill 依赖用户填写信息，优先把问题表做成模板文件，而不是把长表格硬塞在主文档里

## When to Use
在这些场景使用：
- 某个 Skill 需要用户填写信息表、问卷、结构化输入清单
- 需要把问题表同时展示给用户，并复制到剪贴板
- 用户明确说“把表格复制到剪贴板”“方便我投喂给别的系统”
- 你正在开发一个需要用户补材料的 Skill，希望补齐模板与脚本能力

不要用于：
- 没有结构化输入需求的普通问答
- 只需短句提醒、无须表格或模板的场景
- 当前环境不允许文件写入且用户也不需要可复用模板的场景

## Recommended Structure
在目标 Skill 目录中默认补齐：

```text
<skill-name>/
  SKILL.md
  README.md
  templates/
    input-checklist.md
  scripts/
    copy_input_checklist.sh
    show_and_copy_input_checklist.sh
```

## Core Workflow
### Step 1: 先准备 Markdown 模板
把要给用户填写的内容写成：
- `templates/input-checklist.md`

要求：
- 标题明确
- 有使用说明
- 用表格或分组标题组织内容
- 若信息缺失会影响结论，必须写明后果

### Step 2: 再准备复制脚本
创建：
- `scripts/copy_input_checklist.sh`

职责：
- 读取 `templates/input-checklist.md`
- 优先尝试 `pbcopy` / `wl-copy` / `xclip` / `xsel`
- 成功时输出复制成功和模板路径
- 失败时输出明确错误并返回非零状态

### Step 3: 再准备展示并复制脚本
创建：
- `scripts/show_and_copy_input_checklist.sh`

职责：
- 调用复制脚本
- 输出复制结果
- 输出模板路径
- 直接打印模板正文

### Step 4: 在主 Skill 里把它写成硬规则
在目标 Skill 的 SKILL.md 中明确：
- 展示问题表后，默认立即执行展示并复制脚本
- 成功时明确告诉用户“问题表已复制到剪贴板”
- 失败时明确告诉用户失败原因与模板路径

## Output Contract
默认输出给用户时至少包含：
1. 正在使用哪个 Skill，以及为什么
2. 问题表已展示
3. 是否已复制到剪贴板
4. 模板文件路径
5. 若复制失败，失败原因是什么

## Files in This Skill
### Template
- `templates/input-checklist.md`

### Scripts
- `scripts/copy_input_checklist.sh`
- `scripts/show_and_copy_input_checklist.sh`

### Reference
- `references/pattern.md`

## Quick Reference
### 典型用法
1. 复制本 Skill 的模板与脚本骨架到目标 Skill 目录
2. 把 `templates/input-checklist.md` 改成目标问题表
3. 在目标 Skill 的 SKILL.md / README.md 写入自动执行规则
4. 运行 `scripts/show_and_copy_input_checklist.sh` 验证

### 成功标志
- 用户在对话里看到了问题表
- 剪贴板里就是同一份 Markdown 内容
- 用户知道模板文件路径

## Common Mistakes
### 错误 1：只展示，不复制
修正：默认执行展示并复制脚本，不要只口头说明。

### 错误 2：复制失败却不报错
修正：必须明确告诉用户失败原因与模板路径。

### 错误 3：模板不是 Markdown
修正：统一用 `.md`，保持跨系统兼容。

### 错误 4：表格字段设计与分析步骤脱节
修正：问题表必须服务于后续分析，不要泛泛收集信息。

## Verification
完成前检查：
- 模板文件是否存在
- 复制脚本是否可执行
- 展示并复制脚本是否可执行
- 剪贴板是否真的拿到了模板内容
- 失败时是否有明确报错
