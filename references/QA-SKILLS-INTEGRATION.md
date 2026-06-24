# qa-skills 接入说明（方案 B）

## 新人 / 日常同步：一条命令

```bash
./setup-qa-skills.sh
```

自动完成：

1. `git submodule update --init --recursive`（拉取 `qa-skills`）
2. 按 `.qa/qa-skills.lock` 检出固定版本
3. 注册 `.cursor/skills/` 下 8 个技能 symlink
4. 校验 `test-bdd-prd/SKILL.md` 可读

然后 **重开 Cursor**（打开本仓库根目录）。

---

## 维护者升级 qa-skills 版本

```bash
./setup-qa-skills.sh --bump
git add .qa/qa-skills.lock qa-skills
git commit -m "chore: bump qa-skills"
git push
```

团队其他人 `git pull` 后同样只跑：

```bash
./setup-qa-skills.sh
```

---

## 目录与用法（摘要）

### 默认路由

当用户没有明确指定 skill 时：

- 说到 `BDD` / `Gherkin` / `feature` / `.feature` / `bdd文件` / `BDD用例` 等 BDD 相关词语，默认使用 `qa-skills` 的三步链路：`test-bdd-prd` → `test-bdd-case` → `test-bdd-bdd`
- 说到 `生成测试用例` / `完整测试用例` / `测试计划` / `测试报告` / `根据需求生成测试` / `分析这个 PRD` 等完整测试设计相关词语，默认使用本仓库 `qa-doc-generator`
- 用户明确指定 skill、产物格式或输出目录时，以用户显式指定为准

| 路径 | 作用 |
|------|------|
| `qa-skills/` | submodule（勿直接改，走 GitLab MR） |
| `.qa/qa-skills.lock` | 团队锁定的 commit |
| `.qa/env.sh` | `BDD_WORK_ROOT=bdd-docs` |
| `requirements/` | PRD 输入 |
| `bdd-docs/` | BDD 产出根目录；实际按 `bdd-docs/<版本号>/<需求包或任务目录>/` 归档（01/02/BDD） |
| `test-docs/` | qa-doc-generator 产出 |

**BDD 全流程示例：**

```
按 test-bdd-prd → test-bdd-case → test-bdd-bdd：
- PRD：requirements/...
- 工作目录：bdd-docs/<版本号>/<需求包或任务目录>/...
每步等我确认。
```

遗留 `.cursor/skills/qa_bdd_generation/` 勿用于新任务。
