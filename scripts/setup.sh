#!/bin/bash
# 一键初始化项目环境配置
# 用法: bash scripts/setup.sh

set -e

ENV_FILE=".env"
MCP_CONFIG=".kiro/settings/mcp.json"

# 固定配置
MYSQL_HOST="10.69.24.31"
MYSQL_PORT="3306"
MYSQL_USER="root"
MYSQL_DB="dw_demo"
REDIS_HOST="10.69.24.31"
REDIS_PORT="6379"

echo "========================================="
echo "  项目环境初始化"
echo "========================================="
echo ""

if [ -f "$ENV_FILE" ]; then
    read -p ".env 已存在，是否覆盖？(y/N): " overwrite
    if [ "$overwrite" != "y" ] && [ "$overwrite" != "Y" ]; then
        echo "跳过。"
        exit 0
    fi
fi

read -sp "请输入统一密码: " PASSWORD
echo ""
read -sp "再次确认密码: " PASSWORD2
echo ""

if [ "$PASSWORD" != "$PASSWORD2" ]; then
    echo "两次密码不一致，退出。"
    exit 1
fi

# URL 编码密码（处理特殊字符）
PASS_ENCODED=$(python3 -c "import urllib.parse; print(urllib.parse.quote('$PASSWORD', safe=''))")
REDIS_URL="redis://:${PASS_ENCODED}@${REDIS_HOST}:${REDIS_PORT}"

echo ""
echo "正在生成配置..."

# 生成 .env
cat > "$ENV_FILE" << EOF
# 自动生成 - 请勿提交到 Git
# $(date '+%Y-%m-%d %H:%M:%S')

MYSQL_HOST=$MYSQL_HOST
MYSQL_PORT=$MYSQL_PORT
MYSQL_USER=$MYSQL_USER
MYSQL_PASSWORD=$PASSWORD
MYSQL_DB=$MYSQL_DB
REDIS_HOST=$REDIS_HOST
REDIS_PORT=$REDIS_PORT
REDIS_PASSWORD=$PASSWORD
REDIS_URL=$REDIS_URL
EOF

echo "✓ .env"

# 更新 mcp.json
if [ -f "$MCP_CONFIG" ]; then
    python3 << PYEOF
import json

with open("$MCP_CONFIG", "r") as f:
    config = json.load(f)

if "redis" in config.get("mcpServers", {}):
    args = config["mcpServers"]["redis"]["args"]
    for i, arg in enumerate(args):
        if "redis://" in arg or "\${REDIS_URL}" in arg:
            args[i] = "$REDIS_URL"

if "mysql" in config.get("mcpServers", {}):
    env = config["mcpServers"]["mysql"].get("env", {})
    env["MYSQL_HOST"] = "$MYSQL_HOST"
    env["MYSQL_PORT"] = "$MYSQL_PORT"
    env["MYSQL_USER"] = "$MYSQL_USER"
    env["MYSQL_PASS"] = "$PASSWORD"
    env["MYSQL_DB"] = "$MYSQL_DB"

with open("$MCP_CONFIG", "w") as f:
    json.dump(config, f, indent=2, ensure_ascii=False)

PYEOF
    echo "✓ mcp.json"
fi

# 安装 git pre-commit hook 防止密码泄露
bash scripts/install-hooks.sh

# 让 mcp.json 的本地修改不被 git 追踪
git update-index --assume-unchanged "$MCP_CONFIG" 2>/dev/null || true
echo "✓ mcp.json 本地修改已忽略追踪"

echo ""
echo "========================================="
echo "  初始化完成"
echo "========================================="
echo "  MySQL: $MYSQL_HOST:$MYSQL_PORT/$MYSQL_DB"
echo "  Redis: $REDIS_HOST:$REDIS_PORT"
echo ""
echo "启动: mvn spring-boot:run"
