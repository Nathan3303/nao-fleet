# user-view-check · 文档站用户视角校验

检查 `apps/document/content/**` 里有没有把**机制包内路径**裸写成用户仓路径（例如 `.agents/scripts/...`、`.agents/skills/pm-operations.md`）。文档站读者是下游用户，用户仓里没有这些文件；正确写法是带包内前缀 `$NAO_SKILLS/.agents/...`，用户能敲的入口是 `.pi/nao-fleet.sh`。

## 用法

在仓库根执行（无外部依赖，Node ≥ 18）：

```bash
# 默认扫描 apps/document/content
node apps/user-view-check/check.mjs

# 等价于独立包入口
npm --prefix apps/user-view-check run check

# 额外打印 init 夹具产出；也可只扫指定目录/文件
node apps/user-view-check/check.mjs --verbose
node apps/user-view-check/check.mjs apps/document/content/skills.md
```

退出码：

| rc | 含义 |
| :--- | :--- |
| `0` | 通过：未发现裸写机制路径 |
| `1` | 发现违例：逐条打印 `文件:行: 命中路径` |
| `2` | 参数 / 环境 / init 夹具失败（退出前已清理临时夹具） |

## 判定基准与白名单

1. **真实 `init` 夹具**：在临时目录里放最小用户仓夹具（夹具预置：`.pi/settings.json` 声明 `npm:nao-fleet` + 已物化入口 shim + `.git/`），执行 `node bin/nao-skill.js init`。夹具总路径 = 夹具预置项 + init 产出项；`--verbose` 分两节列出（预置项不算 init 产出）。init 实际产出的路径是「用户仓本来就有的路径」判定基准；机制 `.agents/` 不在其中。无论正常结束还是异常退出（rc=2），临时目录都会被清理，不残留 `/tmp`。
2. **显式白名单**（init 不生成、但确属用户仓手写路径；每次运行都会打印，不静默）：
   - `.agents/fleet.yaml` —— 旧联动仓清单（迁移兼容期；新路径 `.nao-fleet/collaborations.yaml`）；
   - `.agents/fleet-scope` —— 旧 scope 提示文件；
   - `.agents/prompts/<名>.md` —— 按需角色卡；
   - `.agents/skills/<自定义目录>/...` —— 项目自定义技能。扁平 `.agents/skills/<名>.md` 是机制包的按需读规程，**不豁免**；包内随包技能目录名（如 `nao-fleet/`）同样判违规。
3. 其余裸写 `.agents/...` 默认拒绝（fail-closed）；新增白名单需写明理由并同步更新本文件。

## 反例自证

把任一页的 `$NAO_SKILLS/.agents/...` 改回裸写（例如 `skills.md` 的 `$NAO_SKILLS/.agents/skills/pm-operations.md`），再运行本 app 应 rc=1 并点名 `文件:行` 与命中路径；改回去后复跑 rc=0。
