# PRD · PM 角色卡 workflow 指针同步六类

- 任务：**T706**（Issue [#527](https://github.com/Nathan3303/nao-fleet/issues/527)）· 分支 `feat/527-pm-card-workflows` · 类型：chore
- 状态：已定稿 · 更新：2026-12-26 · Owner：PM
- 来源：T704 遗留观察（PM 卡指针仍列旧三类 workflow）+ 用户 2026-12-26「顺手做了」

## TL;DR

- **做什么**：把 `.agents/prompts/product-manager.md` 的 workflow 指针从旧三类同步为六类（docs/chore/refactor 已由 T704 加入），bump version 54→55 + updated，广播 card product-manager v55。
- **给谁**：PM 会话（常驻注入卡）。
- **成功标准**：指针列全 6 类；version=55；check rc=0；广播留痕 1 条。
- **不做什么**：不改其它角色卡/机制内容。

## 一、问题证据

- T704 在 workflows.yaml 新增 docs/chore/refactor 三个预设（共 6 类），但 `.agents/prompts/product-manager.md:18` 仍写「feat/fix/iteration 或自定义类型」，PM 常驻卡过时。

## 二、目标指标

- PM 卡 workflow 指针覆盖 6/6 类；frontmatter version 55 / updated 2026-12-26；广播 1 条。

## 三、范围 / 非范围

- **范围内**：该行指针文案 + frontmatter version/updated + 广播。
- **非范围**：不改其它角色卡、workflows.yaml、台账结构 —— 理由：仅遗留观察同步。

## 四、用户场景

- PM 会话启动读到更新卡：选型时能看到 docs/chore/refactor 六类；用户无感。

## 五、业务规则

- 按 `.agents/README.md` 版本纪律：bump version + updated + intercom 广播 `card product-manager v55` 与摘要；`check` 校验卡片与 roles.yaml 一致。

## 六、NFRs

- 不动其它内容；check rc=0；可回滚（revert 单条）。

## 七、AC

验证接缝候选：`bash .agents/scripts/nao-fleet.sh check` + diff 核对（待 QA 确认）。

### 主路径

- **AC1**：Given `.agents/prompts/product-manager.md:18`，When 查看，Then 指针列出 feat / fix / iteration / docs / chore / refactor 六类（+ 自定义类型）。

### 异常

- **AC2**：Given frontmatter，When 查看，Then version=55、updated=2026-12-26（按版本纪律 bump）。

### 边界

- **AC3**：Given 广播，When 查看 intercom 记录，Then 有 1 条 `card product-manager v55` + 变更摘要留痕。

### 负向闭环

- **AC4**：Given 改动 diff，When 核对，Then 仅该行 + frontmatter version/updated 两处改动，未改其它内容（diff 可证）。

### 设计一致性

- **AC5**：Given 改动后仓库，When `bash .agents/scripts/nao-fleet.sh check` 与 `npm run check:agents`，Then rc=0（roles=7 · files=128）。

## 八、上线闭环

- **发布节奏**：PATCH → 随下一版本。
- **回滚**：`git revert <sha>` 单条。
- **台账 / 索引**：归档行随本 PR（T692 新规）。

## 九、变更治理

- **谁定**：PM；卡片改动按角色卡版本纪律（bump + updated + 广播）。
- **ADR**：不需要 —— 文案同步。
