# AI PR Collaboration Workflow

这套流程把 GitHub PR 当作 Codex、ChatGPT 和你之间的中转台。

## 角色分工

- 你：提出任务、拍板是否合并、决定是否打回。
- Codex：从最新主分支创建任务分支，改代码，提交 PR，写 handoff。
- ChatGPT 或人工审查：看 PR diff，找误改、遗漏、风险和可改进点。
- GitHub：保存分支、提交、diff、讨论和回滚记录。

## 一次任务怎么跑

1. 确认当前仓库是 Git 仓库，并且已经配置 GitHub remote。
2. 从主分支开任务分支：

   ```powershell
   .\scripts\start-task.ps1 -TaskId 001 -Name "short-description"
   ```

3. 让 Codex 修改代码。
4. 修改 `docs/handoff/` 下本次任务的 handoff 文件。
5. 提交前先检查：

   ```powershell
   git status
   git diff --stat
   git diff
   ```

6. 只添加相关文件并提交：

   ```powershell
   .\scripts\finish-task.ps1 -TaskId 001 -Files @("path\to\file1", "path\to\file2") -Message "task-001: short description"
   ```

7. 在 GitHub 上创建 PR，或使用 GitHub CLI：

   ```powershell
   gh pr create --base main --fill
   ```

8. 把 PR 链接交给 ChatGPT 审查，或使用 `docs/review/CHATGPT_PR_REVIEW_PROMPT.md` 里的提示词。
9. 你根据审查结果选择：合并、打回继续改、关闭 PR。

## 准备清单

- Git 已安装并能运行 `git --version`。
- 有 GitHub 账号。
- 当前文件夹已经初始化为 Git 仓库，或者你已经 clone 了一个 GitHub 仓库。
- 仓库有 GitHub remote，例如：

  ```powershell
  git remote -v
  ```

- 可选但推荐：安装并登录 GitHub CLI。

  ```powershell
  gh auth login
  ```

## 当前仓库从零开始

如果这个文件夹就是你想试验的仓库，可以这样开始：

```powershell
git init
git branch -M main
git add .gitignore docs .github scripts
git commit -m "chore: add AI PR workflow"
```

然后在 GitHub 创建一个空仓库，把远程地址接上：

```powershell
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git push -u origin main
```

之后就可以按“一次任务怎么跑”试完整流程。

## 重要习惯

- 提交前一定先看 `git status`。
- 不要偷懒用 `git add .`，除非你已经明确看过所有变更。
- 优先用 `git add <具体文件>` 或 `git add -p`。
- handoff 要短，只写事实和下一步，不写长篇复盘。
- PR 里必须写测试结果；没有跑测试也要明说。

