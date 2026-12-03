# 开工确认卡 · T618（check 补「声明缺失 / 未物化」探针）

| 字段 | 内容 |
| :--- | :--- |
| 任务号 | T618 · Issue [#333](https://github.com/Nathan3303/nao-fleet/issues/333) · 分支 `fix/333-pin-probe` |
| 目标（一句话） | 让 `check` 能发现「机制包声明丢了」和「声明在但包没物化」两种静默降级，并给出可复制恢复命令；同时把「声明不进 Git」的代价写进文档 |
| 角色链 | `pm` → `rd-infra` → `qa`（跳过 `arch-designer`：无选型，纯探针与文案；跳过 `uiux-designer`：无界面）<br>1. **`pm`**：定三态判据与「不误报非舰队仓」的谓词、验收<br>2. **`rd-infra`**：在 `check.sh` 增两条 warn-only 探针 + 用例三态 + 变异自证<br>3. **`qa`**：独立复现三态与非舰队仓零输出，核对 rc 不变 |
| AC 指针 | Issue [#333](https://github.com/Nathan3303/nao-fleet/issues/333) 正文 AC1–AC5 |
| 门禁 | `check` rc=0 · `--case 65`（或新 case）三态 PASS · 变异必红 · 文档两处更新 |
| 红线 | 不改「声明不入库」决策 · 不自动写/重建声明 · 不改 `.pi/npm` 物化 · 探针 warn-only 不改 rc · 非舰队仓必须零输出 |
| 待澄清 / 待拍 | **已拍（用户 2026-12-02）**：同意补探针 + 文档 · **待拍**：无 |
| 设计类 | 不适用（CLI 探针与文案） |
| 发布节奏 | 随下个 MINOR（与 T617 同批或紧随） |
| 用户确认结论 | **2026-12-02 用户原话「可以」**（回应「check 对声明缺失报 OK」与文档补充两项） |

## 变更记录

- 无

## 开工确认（PM 2026-12-02 填）

- **交付物 1 · 两条 warn-only 探针**：① 声明缺失（谓词：有入口 `.pi/nao-fleet.sh` ∨ `.pi/.gitignore` 含机制块 ∨ `.pi/npm` 下有 nao-fleet）⇒ 一条 warn + `pi install --local npm:nao-fleet@<版本>`；② 声明在但未物化或版本不符 ⇒ 一条 warn + `pi update --extensions`。
- **交付物 2 · 用例**：扩展 `cases/65` 或新增 `cases/67`，覆盖三态 + 非舰队仓零输出 + 变异（把谓词改成「任何仓都报」或「任何仓都不报」⇒ 必红）。
- **交付物 3 · 文档**：`README` 与 `docs/INSTALL.md` 写明「声明不进 Git ⇒ 删了/换机/新 clone 要重装；缺它时技能与扩展不加载，入口仍可跑」。
- **不做**：自动重建声明 · 改物化机制 · 改「不入库」决策。
- **验收方式**：QA 复现三态 + 零输出 + rc 不变 + 变异翻红。
