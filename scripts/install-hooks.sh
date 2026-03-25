#!/bin/bash
# 安装 git pre-commit hook，防止密码泄露
# 用法: bash scripts/install-hooks.sh

set -e

HOOK_FILE=".git/hooks/pre-commit"

cat > "$HOOK_FILE" << 'HOOKEOF'
#!/bin/bash
# 检查暂存文件中是否包含敏感信息

FORBIDDEN_PATTERNS=(
    'password\s*[:=]\s*["\x27][^${\s][^"'\'']*["\x27]'
    'MYSQL_PASS\s*[:=]\s*["\x27][^${\s]'
    'redis://:[^${\s]'
)

SKIP_FILES=(
    "scripts/setup.sh"
    "scripts/install-hooks.sh"
    ".env.example"
    ".gitignore"
)

found=0

for file in $(git diff --cached --name-only --diff-filter=ACM); do
    skip=false
    for sf in "${SKIP_FILES[@]}"; do
        if [ "$file" = "$sf" ]; then
            skip=true
            break
        fi
    done
    $skip && continue

    for pattern in "${FORBIDDEN_PATTERNS[@]}"; do
        if git diff --cached -- "$file" | grep -iEq "$pattern"; then
            echo "⛔ 发现疑似密码明文: $file"
            echo "   匹配规则: $pattern"
            echo ""
            found=1
        fi
    done
done

if [ $found -ne 0 ]; then
    echo "========================================="
    echo "  提交被拒绝：检测到敏感信息"
    echo "========================================="
    echo ""
    echo "请使用环境变量引用，例如:"
    echo '  password: ${MYSQL_PASSWORD}'
    echo ""
    echo "如确认安全，可跳过检查:"
    echo "  git commit --no-verify"
    exit 1
fi
HOOKEOF

chmod +x "$HOOK_FILE"
echo "✓ pre-commit hook 已安装"
