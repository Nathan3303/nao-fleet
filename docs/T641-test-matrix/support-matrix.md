# 支持级别与测试矩阵（P5 · pi-only）

- 状态：已定稿 · 更新：2026-12-10 · Owner：PM
- 适用范围：`nao-fleet` 作为机制包；**当前只验证 pi**，矩阵不覆盖其他宿主。
- 单一事实：能力位在 `.agents/hosts.yaml`；本文件的矩阵是**承诺层**，由 `tests/t4/cases/76-support-matrix.sh` 校验完整性。

## 一、三档定义

- **supported（已验证）**：有适配器、契约测试与真机冒烟；出现缺陷按 bug 修；README / INSTALL 双轨写明用法。
- **experimental（实验）**：有能力位或部分实现，但**未走通完整闭环**；可能不兼容、可能随时改；不承诺修复时限。
- **unsupported（不支持）**：无适配器、未接入、不承诺兼容；调用必须**显式拒绝**，不静默回落。

## 二、当前矩阵

| 能力 | pi | 证据用例 | 其他宿主 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| spawn | supported | 70,74 | unsupported | `ensure` 拉起；spawn 字符串逐字节等价 |
| readiness | supported | 71,69 | unsupported | 在线 / 忙闲 / 崩溃判定；strict 默认 |
| system_prompt | supported | 75 | unsupported | 角色卡经 `--append-system-prompt` 常驻注入 |
| structured_reply | supported | 72 | unsupported | pi-intercom 强语义；未送达 = 未交付 |
| mailbox | supported | 72 | unsupported | 文件邮箱基线；其他宿主未跑过真实往返 |
| resume | experimental | — | unsupported | 能力位 `native`，但未暴露 `ensure --resume` 命令 |
| skills | supported | 02,75 | unsupported | `pi.skills` 自动发现；协议入口随包注册 |
| logs | supported | 51,72 | unsupported | 会话记录根与邮箱按仓隔离 |
| role_models | supported | 74 | unsupported | 全局 `-m` / `roles.yaml` / `--role-model` 三层 |
| protocol | supported | 75 | unsupported | 协议入口 SKILL + 首条读卡降级 |

## 三、未支持宿主的拒绝方式

- `hosts.yaml` 无该宿主 ⇒ `host_caps` / `host_spawn_cmd` / `host_probe` **fail loud**，报「未知宿主」或「宿主适配缺失」。
- 禁止把未知宿主静默当 pi 拉起；禁止用 `NAO_READY_LENIENT` 掩盖缺失的适配器。
- 接入新宿主 = 按「新增宿主」立项：先 `experimental`，闭环跑通后再升 `supported`。

## 四、版本与弃用节奏

- 支持级别变更随 **MINOR** 声明，并同批更新本文件、README、INSTALL 与用例 76。
- 移除宿主：先标 `experimental` 一个 MINOR，再标 `unsupported`，再删适配器；至少跨两个 MINOR。
- 已发布的能力位不静默删除；删除前必须先在 `hosts.yaml` 注释与本文件写明替代路径。
- 补丁版本（PATCH）不改支持级别，只修缺陷。

## 五、怎么跑矩阵

```bash
bash tests/t4/run.sh --case 70 --case 71 --case 72 --case 74 --case 75
bash tests/t4/run.sh --case 76   # 矩阵完整性 + 未支持宿主拒绝 + pi 契约冒烟
```

`cases/76` 会校验：每行级别合法、证据用例存在且已登记、非 pi 宿主不得标 `supported`、pi 核心能力必须 `supported`。
