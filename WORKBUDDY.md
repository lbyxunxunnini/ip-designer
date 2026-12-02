# IP Designer 的 WorkBuddy 适配规则

## 分支与目录

| 内容 | 位置 |
| --- | --- |
| 通用版本基准 | 本仓库 `main` 的对应版本标签。首次适配基于 `v0.1.2` |
| 适配源码 | 本仓库 `workbuddy` 分支。本机用同级的 `../ip-designer-workbuddy/` 工作区维护 |
| 宿主运行规则 | [references/workbuddy-host.md](references/workbuddy-host.md)，随 ZIP 交付 |
| 本地归档 | IP Designer 主工作区的 `workbuddy/`。平台回执、截图和历史包通过本机 `.git/info/exclude` 忽略 |
| 交付 ZIP | 主工作区的 `workbuddy/dist/ip-designer-workbuddy-v<版本>.zip` |

## 同步主线与适配

1. 在 WorkBuddy 工作区核对当前分支、要同步的主线标签和未提交变更。同步设计访谈、方向确认、各模式交付、版本续做和运行脚本。WorkBuddy 版使用同一版本号，保留宿主规则和工作区目录分工。
2. `SKILL.md` 使用 WorkBuddy 的 YAML frontmatter。保留 `name: ip-designer`，填写中英文展示名、用途简介及使用示例，并核对 `version` 与仓库 `VERSION` 一致。中文展示名以平台提交时的校验为准。[WorkBuddy 技能格式](https://open.workbuddy.cn/docs/skill)
3. 入口用 `@references/workbuddy-host.md` 加载宿主规则。其余模式的资料和模板沿用按需读取，路径以实际技能安装目录解析。业务项目的设计产物、版本目录和索引按[宿主运行规则](references/workbuddy-host.md)保存。

## 打包与验证

ZIP 根目录包含 `SKILL.md`、完整的 `references/`、`templates/`，以及校验和导出需要的四个运行脚本。仓库规则、版本管理文件、发布检查脚本和归档资料留在包外。

适配提交后，从独立工作区根目录执行以下命令。标准布局下输出到主工作区的归档目录。

```bash
set -eu
test "$(git branch --show-current)" = workbuddy
version="$(git show HEAD:VERSION | tr -d '[:space:]')"
archive_dir="../ip-designer/workbuddy/dist"
mkdir -p "$archive_dir"
output="$archive_dir/ip-designer-workbuddy-v${version#v}.zip"
test ! -e "$output"
git archive --format=zip -o "$output" HEAD -- SKILL.md references/ templates/ \
  scripts/validate.sh scripts/delivery.py scripts/export.sh scripts/export_delivery.py
unzip -t "$output"
```

1. 核对 ZIP 成员、YAML 字段、版本号、相对链接及脚本依赖。同版本需要重出包时保留历史 ZIP，另存清晰命名的文件。
2. 解包到临时目录，从另一个业务项目目录调用包内脚本。至少验证一个精稿交付、一个生图受阻方案和一次版本登记或续做，查看实际生成的文件和索引。
3. 目标 WorkBuddy 的验收覆盖 ZIP 导入、技能调用、确认后生图或降级，以及项目目录读写。按当次授权处理平台提交，分别记录本地验证与宿主结果。
