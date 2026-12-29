# 上下游同步

- 先检查工作区、暂存区和远端分支。有未提交改动时保留现场，在独立工作区操作。
- `main` 只从 `upstream/main` 快进同步，包括 logo 和 helper。先确认本地和 `origin/main` 都可快进，再更新本地 `main`，执行 `git push origin main:main`，核对三者提交一致。遇到分叉时停下排查，禁止强推。
- 同步 main 后单独评估是否引入 `san-flavored`。默认只报告建议，不自动合并或发布。以下游锁定提交为起点审查 `downstream/main`，仅按需移植补丁到 San。
- 引入 helper 前按共同祖先检查 San 的独有修改，保留仍适用的定制和测试，特别是 San 内核版本号识别。详细流程见 `san-flavored` 的 `docs/UPSTREAM-SYNC.md`。
- 每次检查都单列上游 kernel 和 helper 的发布版本，与设备实际版本对比。要求走全流程时，按设备包管理方式升级 helper，保留本机配置。将内核更新合入 San，更新来源锁、版本和发布说明，通过本地检查再推送。等待对应提交的 GitHub CI 和发布成功，校验产物，用本机 helper 安装 San 内核并核实回退与待启动状态。重启后检查运行版本和确认状态。

- 完整维护任务（含定时检查、发布和实机回退）可调用 [y700-upstream-sync Skill](.agents/skills/y700-upstream-sync/SKILL.md)。
