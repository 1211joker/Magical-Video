# Magical Video 云端开发

适用于独立的 Codex Cloud 仓库副本。桌面继续使用原有的 run magic_video。无需复制本机 .env、账号库、平台 Cookie 或虚拟环境。

## 一次性配置

在 [Codex Cloud 环境设置](https://learn.chatgpt.com/docs/environments/cloud-environments) 中选择 1211joker/Magical-Video。使用包含本目录的分支，工作目录为仓库根目录。允许访问包管理器域名。

- 运行环境用 Python 3.12（含 venv、pip、SQLite FTS5）、Node.js 22.22.2（含 npm）、Bash、curl。版本提示文件放在本目录，避免影响本地仓库根目录的版本选择。缺少 FFmpeg 时安装脚本尝试通过 apt-get 安装，需要 root 或免交互 sudo。
- **Install script** 填入 `bash scripts/cloud/setup.sh`。脚本在 .cloud/venv 安装后端依赖，在 frontend 执行 npm ci 重建 node_modules。仅用于独立云端副本。发现本地 .venv 或 .env 时会退出。请勿在安装阶段启动服务。
- **Start skill** 可填写下方指令。保存、发布环境后，在新任务中验证。若使用旧版 Setup script，也可填写相同安装命令。
- **HTTP Previews** 只添加 5173。使用云端浏览器时访问 http://127.0.0.1:5173 。若使用外部预览，在当前任务将 SITE_ORIGIN 设为该任务的完整 HTTPS 来源（不含路径），重新启动脚本。只允许当前预览域名，不要禁用来源检查。

> 在仓库根目录用长运行终端执行 bash scripts/cloud/dev.sh，等待“前后端已就绪”，确认 http://127.0.0.1:5173/api/health 返回 status=ok，再打开 5173 首页。遇到端口占用请先检查已有服务。结束时向启动脚本发送 TERM 或按 Ctrl+C。修改 Python 文件后重启脚本。

## 验证与维护

运行 `bash scripts/cloud/check.sh` 执行后端单元测试和前端生产构建，无须真实 API 密钥。首次进入页面可注册临时测试账号。云端开发数据仅存于 .cloud/data，不保证跨任务保留。默认关闭本地语义模型，仍可使用全文检索。需要语义检索时，先在 .cloud/models 准备项目要求的模型，再设 STUDY_SEMANTIC=1。

需要真实 AI 请求时，按需在个人网络密钥中配置 DEEPSEEK_API_KEY（api.deepseek.com）、OPENAI_API_KEY（api.openai.com）或 OPENCODE_GO_API_KEY（opencode.ai）。只允许对应 HTTPS 目标。视频平台需要另行允许相关域名。不要把凭据写进仓库或安装脚本。

依赖变更后重新执行安装和检查，并重新发布环境。前端沿用 frontend/package-lock.json。云端 Python 锁文件面向 Linux x86_64，首版以本地已验证版本为约束。更新时在有 uv 的环境从仓库根目录执行以下命令，检查版本差异后与依赖清单一并提交。

```bash
uv pip compile backend/requirements.txt --python-version 3.12 --python-platform x86_64-unknown-linux-gnu --no-annotate --no-header -o scripts/cloud/requirements.lock
```
