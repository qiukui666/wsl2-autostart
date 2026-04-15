# WSL2-AutoStart

> 让 Windows WSL2 后台进程持续运行不回收，开机自启动的完整解决方案

[![Author](https://img.shields.io/badge/Author-qiukui-blue.svg)](https://github.com/qiukui666)
[![Platform](https://img.shields.io/badge/Platform-Windows%20WSL2-green.svg)](https://docs.microsoft.com/en-us/windows/wsl/)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 问题背景

WSL2（Windows Subsystem for Linux 2）的 Ubuntu 窗口关闭后，后台进程会被系统回收，无法像虚拟机那样持续运行。本方案实现：

- ✅ Windows 开机自动启动 WSL2 后台进程
- ✅ 无需打开 Ubuntu 窗口，进程在后台常驻
- ✅ 自定义脚本随系统自动执行
- ✅ 适用于需要 24 小时运行的 AI Agent 等服务场景

---

## 快速开始

### 1. 把脚本放进启动文件夹

按 `Win + R`，输入 `shell:startup`，回车。把以下两个文件粘贴进去：

- `keepalive.bat` — WSL 常驻进程
- `start_services.bat` — 你的服务启动脚本

### 2. 修改服务路径（可选）

用记事本打开 `start_services.bat`，把路径改成你自己的：

```bat
cd /home/你的用户名/你的项目
```

### 3. 重启 Windows 测试

---

## 文件说明

| 文件 | 作用 |
|------|------|
| `keepalive.bat` | 启动 WSL 常驻进程，防止被回收 |
| `keepalive.vbs` | 完全隐藏的后台进程（由 keepalive.bat 调用） |
| `start_services.bat` | 启动实际服务（含代理端口检测） |
| `rebuild_icon_cache.bat` | 修复 Windows 重启后桌面图标黑方块问题 |

---

## 详细原理

### 为什么 WSL2 后台进程会被回收？

WSL2 实际上是一个轻量级虚拟机。当 Ubuntu 窗口关闭后，WSL2 实例会被 Windows 暂停/回收，后台进程自然终止。这是 WSL2 的设计机制，不是 bug。

### 本方案如何解决？

1. **keepalive.vbs** — 用 VBS 启动一个 `while true; sleep 3600` 循环，这个循环会保持 WSL2 活跃，防止被回收
2. **start_services.bat** — 等代理就绪后，启动实际业务服务
3. **端口检测** — 用 PowerShell 检测 7897 端口，确保代理先启动后再启动业务

### 启动顺序

```
Windows 登录
    ↓
keepalive.bat → keepalive.vbs → WSL 常驻进程（防止被回收）
    ↓
start_services.bat → 检测代理端口 → 启动实际服务
    ↓
rebuild_icon_cache.bat（可选）→ 修复桌面图标
```

---

## 常见问题

**Q：cmd 窗口会一闪而过吗？**  
A：不会。keepalive.vbs 用 `Run ..., 0, False` 完全隐藏窗口。start_services.bat 也是隐藏执行。

**Q：等待代理那一步是什么原理？**  
A：用 PowerShell 的 `Test-NetConnection` 检查端口是否可连接，确保代理软件先启动后再启动业务服务。如果不需要代理检测，可以删掉那段或把 `start_services.bat` 里的 `7897` 改成你自己的端口。

**Q：能不能不用代理检测？**  
A：可以。把端口检测那段删掉，直接 `timeout /t 30` 等固定时间即可。

**Q：服务启动失败怎么办？**  
A：打开 CMD，运行 `wsl -d Ubuntu` 进入 WSL，手动执行 start_services.bat 里的命令看报什么错。

---

## 自定义修改

### 修改 WSL 发行版名称

默认是 `Ubuntu`，如果你安装的不是默认名称，修改 `keepalive.vbs` 和 `start_services.bat` 里的 `-d Ubuntu` 为你的发行版名称。

### 修改代理端口

把 `start_services.bat` 里的 `7897` 改成你实际使用的代理端口。

### 修改服务启动命令

把 `start_services.bat` 里的 `nohup ...` 命令改成你自己的启动方式。

---

## 适用场景

- 🖥️ WSL2 里跑 AI Agent（OpenClaw、Hermes 等）
- 🖥️ 需要 Windows 开机后后台持续运行 Linux 服务
- 🖥️ 开发环境需要 Linux 但不想开虚拟机
- 🖥️ 任何需要在 Windows 后台持续运行 WSL2 进程的场景

---

## License

MIT License - 可以随意使用、修改、分发

---

## 作者

**qiukui**  
GitHub: [https://github.com/qiukui666](https://github.com/qiukui666)  
如果你觉得有用，欢迎 ⭐ Star！

---

_为公益而生，让更多人受益于 WSL2_
