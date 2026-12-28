# 复现记录 · T731

- 关联缺陷：[#578](https://github.com/Nathan3303/nao-fleet/issues/578)（下游 nao-todo CRLF 任务索引仓）
- 环境：nao-fleet 0.65.0 · pi 1.12.0 · herdr（Linux / 下游仓 `.editorconfig` `[*] end_of_line = crlf`）

## 预期 vs 实际

- 预期：`.nao-fleet/task-idx.md` 为 CRLF 时，`tasks brief` / `ensure --task` / `workbench acceptance` 正常识别任务目录。
- 实际：`task-idx.md` 转 CRLF 后 `tasks brief T883` 报 `任务目录不存在: tasks/T883-cleanup-def167/`；`ensure --task T883 qa` 随之失败；`workbench acceptance T883` 报 `未核（任务目录不存在：T883）`。同一索引 LF 时全部正常。

## 最小复现步骤

```bash
# 在临时仓库复制本仓任务层（含 task-idx.md + 一个任务目录）后，把任务索引/归档转 CRLF：
sed -i 's/$/\r/' .nao-fleet/task-idx.md .nao-fleet/task-archive.md
# 期望：与 LF 时相同的目标/产物/门禁输出；修复前：目录字段尾带 \r → 判不存在
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" tasks brief <任务号>
bash "$NAO_SKILLS/.agents/scripts/nao-fleet.sh" workbench acceptance <任务号>
```

## 真实输出（修复前，下游反馈摘录）

```text
$ nao-fleet.sh tasks brief T883
[fleet] tasks brief：任务目录不存在: tasks/T883-cleanup-def167/
$ nao-fleet.sh ensure --task T883 qa
[fleet] tasks brief：任务目录不存在: tasks/T883-cleanup-def167/
任务上下文包生成失败: T883
宿主 pi 无法生成系统提示
$ nao-fleet.sh workbench acceptance T883
未核（任务目录不存在：T883）
```

## 前置条件 / 影响

- 任何 `.editorconfig` 强制 CRLF（或 Windows 编辑器/格式化工具）的下游仓；影响 `tasks brief`、`ensure --task`、`workbench acceptance`、`tasks status/ready/land` 等读取任务索引的入口。
