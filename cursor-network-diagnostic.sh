#!/bin/bash

# Cursor 网络连接诊断脚本
# 用途：快速诊断 Cursor 客户端的网络连接问题
# 使用方法：chmod +x cursor-network-diagnostic.sh && ./cursor-network-diagnostic.sh

echo "========================================"
echo "  Cursor 客户端网络连接诊断工具"
echo "========================================"
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查函数
check_success() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ 正常${NC}"
        return 0
    else
        echo -e "${RED}✗ 异常${NC}"
        return 1
    fi
}

# 1. 检查基本网络连接
echo "1. 检查基本网络连接..."
ping -c 3 -W 2 8.8.8.8 > /dev/null 2>&1
check_success
echo ""

# 2. 检查 DNS 解析
echo "2. 检查 DNS 解析 (cursor.sh)..."
host cursor.sh > /dev/null 2>&1
if check_success; then
    echo "   解析结果："
    host cursor.sh | head -n 1
fi
echo ""

echo "3. 检查 DNS 解析 (api.cursor.sh)..."
host api.cursor.sh > /dev/null 2>&1
if check_success; then
    echo "   解析结果："
    host api.cursor.sh | head -n 1
fi
echo ""

# 4. 检查代理设置
echo "4. 检查系统代理设置..."
if [ -n "$http_proxy" ] || [ -n "$https_proxy" ] || [ -n "$HTTP_PROXY" ] || [ -n "$HTTPS_PROXY" ]; then
    echo -e "${YELLOW}⚠ 检测到代理设置：${NC}"
    [ -n "$http_proxy" ] && echo "   http_proxy: $http_proxy"
    [ -n "$https_proxy" ] && echo "   https_proxy: $https_proxy"
    [ -n "$HTTP_PROXY" ] && echo "   HTTP_PROXY: $HTTP_PROXY"
    [ -n "$HTTPS_PROXY" ] && echo "   HTTPS_PROXY: $HTTPS_PROXY"
else
    echo -e "${GREEN}✓ 未设置代理${NC}"
fi
echo ""

# 5. 检查到 Cursor 服务器的连接
echo "5. 测试到 Cursor 服务器的 HTTPS 连接..."
curl -s -o /dev/null -w "HTTP状态码: %{http_code}\n连接时间: %{time_connect}s\n总时间: %{time_total}s\n" \
     --connect-timeout 10 --max-time 30 https://cursor.sh 2>/dev/null
check_success
echo ""

echo "6. 测试到 API 服务器的连接..."
curl -s -o /dev/null -w "HTTP状态码: %{http_code}\n连接时间: %{time_connect}s\n总时间: %{time_total}s\n" \
     --connect-timeout 10 --max-time 30 https://api.cursor.sh 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ API 连接正常${NC}"
else
    echo -e "${RED}✗ API 连接失败 - 这是主要问题！${NC}"
fi
echo ""

# 7. 检查端口连接
echo "7. 检查 443 端口连接..."
timeout 5 bash -c "cat < /dev/null > /dev/tcp/cursor.sh/443" 2>/dev/null
check_success
echo ""

# 8. 检查防火墙状态
echo "8. 检查防火墙状态..."
if command -v ufw > /dev/null 2>&1; then
    echo "   UFW 状态："
    sudo ufw status | head -n 5
elif command -v firewall-cmd > /dev/null 2>&1; then
    echo "   Firewalld 状态："
    sudo firewall-cmd --state
else
    echo "   未检测到常见防火墙管理工具"
fi
echo ""

# 9. 检查系统时间
echo "9. 检查系统时间（SSL证书验证需要）..."
current_time=$(date +%s)
ntp_time=$(curl -sI https://www.google.com | grep -i "^date:" | sed 's/^Date: //i' | xargs -I {} date -d "{}" +%s 2>/dev/null)
if [ -n "$ntp_time" ]; then
    time_diff=$((current_time - ntp_time))
    time_diff=${time_diff#-}  # 取绝对值
    if [ $time_diff -lt 300 ]; then
        echo -e "${GREEN}✓ 系统时间正确${NC}"
        echo "   当前时间: $(date)"
    else
        echo -e "${RED}✗ 系统时间可能不准确（相差 ${time_diff} 秒）${NC}"
        echo "   当前时间: $(date)"
        echo -e "${YELLOW}   建议运行: sudo ntpdate pool.ntp.org${NC}"
    fi
else
    echo "   当前时间: $(date)"
    echo "   无法验证时间准确性"
fi
echo ""

# 10. 检查 SSL 证书
echo "10. 检查 SSL 证书..."
openssl s_client -connect cursor.sh:443 -servername cursor.sh < /dev/null 2>/dev/null | \
    openssl x509 -noout -dates 2>/dev/null
check_success
echo ""

# 11. 检查 Cursor 进程
echo "11. 检查 Cursor 进程..."
if pgrep -f cursor > /dev/null; then
    echo -e "${GREEN}✓ Cursor 进程正在运行${NC}"
    echo "   进程信息："
    ps aux | grep -i cursor | grep -v grep | head -n 3
else
    echo -e "${YELLOW}⚠ 未检测到 Cursor 进程${NC}"
fi
echo ""

# 12. 检查 Cursor 配置目录
echo "12. 检查 Cursor 配置目录..."
cursor_config_dirs=(
    "$HOME/.config/Cursor"
    "$HOME/Library/Application Support/Cursor"
    "$HOME/.cursor"
)

config_found=false
for dir in "${cursor_config_dirs[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✓ 找到配置目录: $dir${NC}"
        echo "   目录大小: $(du -sh "$dir" 2>/dev/null | cut -f1)"
        config_found=true
        break
    fi
done

if [ "$config_found" = false ]; then
    echo -e "${YELLOW}⚠ 未找到 Cursor 配置目录${NC}"
fi
echo ""

# 13. 生成诊断摘要
echo "========================================"
echo "  诊断摘要与建议"
echo "========================================"
echo ""

# 检查是否在中国大陆
is_china=$(curl -s http://ip-api.com/json/ | grep -i '"country":"China"')
if [ -n "$is_china" ]; then
    echo -e "${YELLOW}注意：检测到您可能在中国大陆网络环境${NC}"
    echo "建议："
    echo "  1. 使用 VPN 或代理服务"
    echo "  2. 在 Cursor 设置中配置代理"
    echo "  3. 检查代理服务器是否正常工作"
    echo ""
fi

# 提供建议
echo "常见解决方案："
echo "  1. 如果 DNS 解析失败："
echo "     sudo nano /etc/resolv.conf"
echo "     添加: nameserver 8.8.8.8"
echo ""
echo "  2. 如果使用代理："
echo "     在 Cursor 中设置代理: File > Preferences > Settings > Proxy"
echo ""
echo "  3. 如果防火墙拦截："
echo "     sudo ufw allow out to any port 443"
echo ""
echo "  4. 如果时间不准确："
echo "     sudo ntpdate pool.ntp.org"
echo ""
echo "  5. 重置 Cursor 配置（谨慎操作）："
echo "     备份后删除配置目录中的 User/globalStorage"
echo ""

echo "详细文档请查看: docs/faq/cursor-network-issues.md"
echo ""
echo "========================================"
echo "  诊断完成！"
echo "========================================"
