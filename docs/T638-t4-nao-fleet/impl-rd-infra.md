# T638 · T4 夹具同时清 NAO_FLEET / NAO_SKILLS（#381）

- 状态：已实现 · 更新：2026-12-10 · Owner：rd-infra
- 指针：Issue [#381](https://github.com/Nathan3303/nao-fleet/issues/381) · 分支 `fix/381-t4-nao-fleet`

## 现象

- 宿主按文档导出 `NAO_FLEET` 时：`--case 06` 7 红、`--case 63` 2 红；`env -u NAO_FLEET` 后全绿。
- 风险不止假红：夹具可能读到真仓数据而「绿」（假绿）。

## 根因

- `core.sh` 包根解析是 `NAO_FLEET` 优先、`NAO_SKILLS` 回退；夹具大多只清后者。

## 修改

- `tests/t4/lib.sh`：新增单点 `T4_NAO_UNSET_ARGS=(-u NAO_FLEET -u NAO_SKILLS)`；启动时 `unset NAO_FLEET`，让隐式子进程也 hermetic。
- `cases/01/03/04/05/06/08/63/64/65`：所有 `-u NAO_SKILLS` 改用该数组。
- `cases/06` 静态审计接受 `T4_NAO_UNSET_ARGS` 形态，并补正控②。
- 新增 `cases/73`：单点定义 / 无裸 `-u NAO_SKILLS` / 数组中和宿主值 / 正控读夹具 + 负控读真仓。
- 顺手修 `cases/65` A10e/f 的路径名假红（`check -v` 打印包根绝对路径，仓库目录名含 `nao-fleet`）。

## 门禁

- 带 `NAO_FLEET=$PWD`：`--case 06` PASS（NOTE=2 白名单）· `63` PASS · `65` PASS。
- 带 `NAO_FLEET`：`01/03/04/05/08/64` PASS；`73` PASS。
- 正常模式：`06/63/73` PASS。
- `check` rc=0（`roles=7 · files=105`）；`npm run test:agents` rc=0。
- 全量 `npm test` 归 QA。

## 遗留

- 无（Issue #381 的关闭条件 = 导岀 `NAO_FLEET` 时相关用例全绿）。
