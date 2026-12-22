# Fleet outcome eval

端到端任务结果评测入口（T652）。每个场景目录包含：

- `run.sh`：在 `$EVAL_WORKDIR` 准备夹具并执行工作流；必须写非空 `$EVAL_EVIDENCE`。
- `verify.sh`：校验最终状态；退出非 0 即 FAIL。

运行：

```bash
bash tests/eval/run.sh
bash tests/eval/run.sh --scenario 01-task-brief-handoff
bash tests/eval/run.sh --report /tmp/eval-report.md
```

判据：`run.sh` 与 `verify.sh` 均成功，且证据文件非空；否则 FAIL。评测入口不改业务仓 HEAD。
