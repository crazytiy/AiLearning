# Cursor 客户端网络连接问题排查指南

## 问题描述

Cursor 客户端无法连接到网络，可能导致无法使用 AI 功能、无法同步设置等问题。

## 常见原因及解决方案

### 1. 代理设置问题

#### 问题表现
- 客户端一直显示"连接中"
- AI 功能无响应
- 提示网络错误

#### 解决方案

**方案 A: 检查系统代理设置**

Linux 系统：
```bash
# 检查当前代理设置
echo $http_proxy
echo $https_proxy

# 如果使用代理，确保代理服务器可访问
curl -x http://your-proxy:port https://api.cursor.sh

# 临时取消代理（测试用）
unset http_proxy
unset https_proxy
```

**方案 B: 在 Cursor 中配置代理**

1. 打开 Cursor 设置（File > Preferences > Settings）
2. 搜索 "proxy"
3. 配置 HTTP Proxy 设置：
   - 如果在公司网络，输入公司代理地址
   - 如果使用 VPN，确保 VPN 已连接
   - 如果不使用代理，将设置留空

**方案 C: 使用 SSH 隧道（适用于特殊网络环境）**

```bash
# 创建 SSH 隧道
ssh -D 1080 -f -C -q -N user@your-server

# 在 Cursor 中设置 SOCKS 代理
# 代理地址: socks5://127.0.0.1:1080
```

### 2. 防火墙/安全软件拦截

#### 问题表现
- 首次启动 Cursor 时无法连接
- 系统防火墙提示拦截

#### 解决方案

**Linux 系统 (iptables/firewalld):**

```bash
# 检查防火墙状态
sudo firewall-cmd --state
# 或
sudo ufw status

# 允许 Cursor 出站连接
sudo ufw allow out from any to any app Cursor
# 或者临时关闭防火墙测试
sudo ufw disable

# 检查 SELinux 状态（如果适用）
sestatus
```

### 3. DNS 解析问题

#### 问题表现
- 网络正常但 Cursor 无法连接
- 浏览器可以访问但 Cursor 不行

#### 解决方案

```bash
# 测试 DNS 解析
nslookup api.cursor.sh
nslookup cursor.sh

# 如果解析失败，更换 DNS 服务器
# 编辑 /etc/resolv.conf
sudo nano /etc/resolv.conf

# 添加以下 DNS 服务器
nameserver 8.8.8.8
nameserver 8.8.4.4
# 或使用国内 DNS
nameserver 114.114.114.114
nameserver 223.5.5.5

# 清除 DNS 缓存
sudo systemd-resolve --flush-caches
# 或
sudo resolvectl flush-caches
```

### 4. SSL/TLS 证书问题

#### 问题表现
- 提示证书错误
- HTTPS 连接失败

#### 解决方案

```bash
# 更新系统 CA 证书
sudo apt-get update
sudo apt-get install ca-certificates

# 或者在 Fedora/RHEL 系统
sudo yum update ca-certificates

# 检查系统时间是否正确（证书验证依赖于正确的系统时间）
date
# 如果时间不正确，同步时间
sudo ntpdate pool.ntp.org
# 或
sudo timedatectl set-ntp true
```

### 5. 网络连接测试

#### 检查基本连通性

```bash
# 测试到 Cursor 服务器的连接
ping cursor.sh
ping api.cursor.sh

# 测试 HTTPS 连接
curl -v https://api.cursor.sh
curl -v https://cursor.sh

# 检查端口连接
telnet api.cursor.sh 443
# 或使用 nc
nc -zv api.cursor.sh 443
```

### 6. Cursor 配置文件重置

#### 当其他方法都失败时

```bash
# 备份并重置 Cursor 配置
cd ~/.config/Cursor  # Linux
# 或 ~/Library/Application Support/Cursor  # macOS

# 备份当前配置
cp -r User User.backup

# 删除可能损坏的配置
rm -rf User/globalStorage
rm -rf User/workspaceStorage

# 重启 Cursor
```

### 7. 使用 Cursor 的离线模式（如果支持）

如果您的网络环境特殊，可以考虑：
- 使用本地 AI 模型（如果 Cursor 支持）
- 配置企业版本的本地服务器
- 联系 Cursor 技术支持获取企业网络方案

### 8. 检查系统日志

```bash
# 查看 Cursor 的日志文件
# 通常在 Help > Toggle Developer Tools > Console 中查看

# 或者查看系统日志
journalctl -xe | grep -i cursor

# 查看网络连接日志
ss -tunap | grep cursor
netstat -tunap | grep cursor
```

## 诊断命令速查表

```bash
# 一键诊断脚本
#!/bin/bash
echo "=== Cursor 网络诊断 ==="
echo ""
echo "1. 检查网络连接..."
ping -c 3 cursor.sh

echo ""
echo "2. 检查 DNS 解析..."
nslookup api.cursor.sh

echo ""
echo "3. 检查代理设置..."
echo "HTTP_PROXY: $http_proxy"
echo "HTTPS_PROXY: $https_proxy"

echo ""
echo "4. 测试 HTTPS 连接..."
curl -I https://api.cursor.sh

echo ""
echo "5. 检查防火墙状态..."
sudo ufw status

echo ""
echo "6. 检查系统时间..."
date

echo ""
echo "诊断完成！"
```

## 进阶解决方案

### 使用 Wireshark 或 tcpdump 抓包分析

```bash
# 使用 tcpdump 捕获 Cursor 的网络流量
sudo tcpdump -i any -w cursor-traffic.pcap host api.cursor.sh

# 分析捕获的数据包
sudo tcpdump -r cursor-traffic.pcap -n
```

### 检查是否被 GFW 影响（中国大陆用户）

如果在中国大陆使用，Cursor 的某些服务可能受到网络限制：

1. 使用可靠的 VPN 或代理服务
2. 配置全局代理或应用代理
3. 考虑使用国内的 AI 编程助手替代方案

## 联系技术支持

如果以上方法都无法解决问题，请：

1. 收集以下信息：
   - Cursor 版本号
   - 操作系统版本
   - 错误信息截图
   - 网络诊断结果

2. 联系 Cursor 官方支持：
   - 官方网站：https://cursor.sh
   - GitHub Issues：https://github.com/getcursor/cursor
   - Discord 社区：查看官网获取邀请链接

## 预防措施

1. 定期更新 Cursor 到最新版本
2. 保持系统网络配置稳定
3. 使用稳定的网络连接
4. 如在企业环境，提前配置好代理和防火墙规则

---

**最后更新时间：** 2025-10-16

**适用版本：** Cursor 所有版本

**系统支持：** Linux, macOS, Windows
