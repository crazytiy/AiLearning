# Cursor客户端网络连接问题排查指南

## 问题描述
Cursor客户端无法连接网络，这可能导致无法登录、无法使用AI功能、无法同步设置等问题。

## 常见原因

### 1. 代理设置问题
Cursor可能需要正确的代理配置才能连接网络。

### 2. 防火墙/杀毒软件拦截
某些防火墙或杀毒软件可能会阻止Cursor的网络连接。

### 3. DNS解析问题
DNS服务器可能无法正确解析Cursor的服务器地址。

### 4. 网络环境限制
公司或学校网络可能有特定的限制。

### 5. Cursor服务器问题
Cursor的服务器可能暂时不可用。

## 解决方案

### 方案1：检查并配置代理设置

1. **打开Cursor设置**
   - Windows/Linux: `文件` → `首选项` → `设置`
   - macOS: `Cursor` → `首选项` → `设置`

2. **搜索代理设置**
   - 在设置搜索框中输入 "proxy"
   - 检查以下设置：
     - `http.proxy`: HTTP代理地址
     - `http.proxyStrictSSL`: 是否严格SSL验证
     - `http.proxySupport`: 代理支持模式

3. **配置代理**（如果使用代理）
   ```json
   {
     "http.proxy": "http://your-proxy-server:port",
     "http.proxyStrictSSL": false,
     "http.proxySupport": "on"
   }
   ```

4. **如果不使用代理**
   ```json
   {
     "http.proxy": "",
     "http.proxySupport": "off"
   }
   ```

### 方案2：检查防火墙和杀毒软件

1. **Windows防火墙**
   - 打开Windows安全中心
   - 进入防火墙和网络保护
   - 允许应用通过防火墙
   - 找到Cursor并确保已允许

2. **杀毒软件**
   - 检查杀毒软件的拦截日志
   - 将Cursor添加到白名单
   - 临时禁用杀毒软件测试（测试后记得重新启用）

### 方案3：修改DNS设置

1. **使用公共DNS**
   - Google DNS: 8.8.8.8, 8.8.4.4
   - Cloudflare DNS: 1.1.1.1, 1.0.0.1
   - 阿里DNS: 223.5.5.5, 223.6.6.6

2. **Windows修改DNS**
   ```cmd
   netsh interface ip set dns "以太网" static 8.8.8.8
   netsh interface ip add dns "以太网" 8.8.4.4 index=2
   ```

3. **刷新DNS缓存**
   ```cmd
   ipconfig /flushdns
   ```

### 方案4：使用环境变量配置代理

1. **设置系统环境变量**
   ```bash
   # Windows (CMD)
   set HTTP_PROXY=http://proxy-server:port
   set HTTPS_PROXY=http://proxy-server:port
   
   # Windows (PowerShell)
   $env:HTTP_PROXY="http://proxy-server:port"
   $env:HTTPS_PROXY="http://proxy-server:port"
   
   # Linux/macOS
   export HTTP_PROXY=http://proxy-server:port
   export HTTPS_PROXY=http://proxy-server:port
   ```

2. **不使用代理的地址**
   ```bash
   # 设置不使用代理的地址
   export NO_PROXY="localhost,127.0.0.1"
   ```

### 方案5：检查Cursor日志

1. **查看开发者工具**
   - 按 `Ctrl+Shift+I` (Windows/Linux) 或 `Cmd+Option+I` (macOS)
   - 查看Console标签页中的错误信息
   - 查看Network标签页中失败的请求

2. **查看日志文件**
   - Windows: `%APPDATA%\Cursor\logs`
   - macOS: `~/Library/Application Support/Cursor/logs`
   - Linux: `~/.config/Cursor/logs`

### 方案6：重置Cursor设置

1. **备份重要配置**
   - 导出设置和扩展列表

2. **重置设置**
   - 关闭Cursor
   - 删除或重命名配置文件夹
     - Windows: `%APPDATA%\Cursor`
     - macOS: `~/Library/Application Support/Cursor`
     - Linux: `~/.config/Cursor`
   - 重新启动Cursor

### 方案7：使用命令行参数启动

```bash
# 禁用GPU加速
cursor --disable-gpu

# 使用代理启动
cursor --proxy-server="http://proxy:port"

# 忽略证书错误（仅用于测试）
cursor --ignore-certificate-errors

# 详细日志模式
cursor --log-level=debug
```

### 方案8：检查网络连接

1. **测试基本网络连接**
   ```cmd
   ping www.baidu.com
   ping 8.8.8.8
   ```

2. **测试Cursor服务器连接**
   ```cmd
   nslookup api.cursor.com
   curl -I https://api.cursor.com
   ```

3. **检查端口是否开放**
   ```cmd
   telnet api.cursor.com 443
   ```

## 其他建议

1. **更新Cursor到最新版本**
   - 下载最新版本可能解决已知的网络问题

2. **检查系统时间**
   - 确保系统时间准确，SSL证书验证需要正确的时间

3. **使用VPN**
   - 如果在特定地区无法访问，可以尝试使用VPN

4. **联系IT部门**
   - 如果在公司网络，可能需要IT部门协助配置

5. **查看Cursor状态页面**
   - 访问Cursor的官方状态页面查看服务是否正常

## 故障排查清单

- [ ] 检查网络连接是否正常
- [ ] 检查代理设置是否正确
- [ ] 检查防火墙是否阻止Cursor
- [ ] 检查DNS解析是否正常
- [ ] 查看Cursor日志中的错误信息
- [ ] 尝试使用不同的网络环境
- [ ] 更新Cursor到最新版本
- [ ] 检查系统时间是否准确

## 常见错误信息及解决方法

### "Unable to connect to Cursor servers"
- 检查网络连接
- 检查代理设置
- 尝试更换DNS

### "Certificate verification failed"
- 检查系统时间
- 尝试设置 `http.proxyStrictSSL: false`
- 检查企业防火墙是否进行SSL拦截

### "Proxy authentication required"
- 配置正确的代理用户名和密码
- 检查代理服务器设置

### "Connection timeout"
- 检查防火墙设置
- 尝试增加超时时间
- 检查网络延迟

## 需要更多帮助？

如果以上方法都无法解决问题，建议：
1. 收集详细的错误日志
2. 记录您的网络环境信息
3. 访问Cursor官方论坛或GitHub Issues寻求帮助
4. 联系Cursor技术支持

记住在提交问题时提供：
- Cursor版本号
- 操作系统版本
- 错误消息截图
- 网络环境描述（是否使用代理、VPN等）
- 已尝试的解决方法