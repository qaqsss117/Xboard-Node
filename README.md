# xboard-node

[Xboard](https://github.com/qaqsss117/Xboard) 的 Node 后端。支持 `sing-box` / `xray-core` 双内核。

> **免责声明**：本项目仅用于教育与学习目的。

## 功能特性

- 协议：V2Ray 系列、Trojan、Shadowsocks、Hysteria2、TUIC、AnyTLS
- 同步：WebSocket 推送 + REST 轮询双通道
- 用户控制：限速、设备数限制、存活 IP 追踪、热更新
- 部署模式：节点模式、机器模式、独立模式
- 多实例：单个进程可绑定多个面板 / 节点

## 安装

### Docker

```bash
docker run -d --restart=always --network=host \
  -e apiHost=https://panel.com -e apiKey=TOKEN -e nodeID=1 \
  ghcr.io/qaqsss117/xboard-node:latest
```

### Docker Compose

```bash
git clone -b compose --depth 1 https://github.com/qaqsss117/xboard-node.git
cd xboard-node
vim config/config.yml   # 设置 panel.url / token / node_id
docker compose up -d
```

### 安装脚本（Linux systemd）

```bash
# 节点模式
curl -fsSL https://raw.githubusercontent.com/qaqsss117/Xboard-Node/dev/install.sh | \
  sudo bash -s -- --mode node --panel https://panel.example.com --token TOKEN --node-id 1

# 机器模式
curl -fsSL https://raw.githubusercontent.com/qaqsss117/Xboard-Node/dev/install.sh | \
  sudo bash -s -- --mode machine --panel https://panel.example.com --token TOKEN --machine-id 1

## xbctl

安装完成后运行 `xbctl` 查看帮助。常用命令：

```bash
xbctl list                          # 列出所有实例
xbctl status                        # 运行状态
xbctl bind add-node --panel URL --token TOKEN --node-id 1
xbctl bind add-machine --panel URL --token TOKEN --machine-id 1
xbctl bind remove-node --panel URL --node-id 1
xbctl service restart
```

## 配置

旧版单面板配置完全兼容。追加绑定后会自动迁移为 `instances` 格式。参见 `config.yml.example`。

## 扩展

- 自定义路由：[docs-custom-routes.md](docs-custom-routes.md)
- 自定义出站：[docs-custom-outbounds.md](docs-custom-outbounds.md)
- DNS 服务商（ACME DNS-01）：[docs-dns-providers.md](docs-dns-providers.md)

## 许可证

MPL-2.0。
