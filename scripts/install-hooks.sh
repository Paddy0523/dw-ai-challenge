#!/bin/bash
# 安装 git pre-commit hook：密码检查 + 格式化 + 编译 + 测试
# 用法: bash scripts/install-hooks.sh

set -e

HOOK_FILE=".git/hooks/pre-commit"

cat > "$HOOK_FILE" << 'HOOKEOF'
#!/bin/bash
set -e

echo "========================================="
echo "  Pre-commit 检查"
echo "========================================="

# ========== 1. 密码泄露检查 ==========
echo ""
echo "[1/4] 检查敏感信息..."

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
        [ "$file" = "$sf" ] && skip=true && break
    done
    $skip && continue

    for pattern in "${FORBIDDEN_PATTERNS[@]}"; do
        if git diff --cached -- "$file" | grep -iEq "$pattern"; then
            echo "  ⛔ 发现疑似密码: $file"
            found=1
        fi
    done
done

if [ $found -ne 0 ]; then
    echo ""
    echo "  提交被拒绝：请使用环境变量引用密码"
    echo "  跳过检查: git commit --no-verify"
    exit 1
fi
echo "  ✓ 无敏感信息"

# ========== 2. 格式化 Java 文件 ==========
JAVA_FILES=$(git diff --cached --name-only --diff-filter=ACM | grep '\.java$' || true)

if [ -n "$JAVA_FILES" ]; then
    echo ""
    echo "[2/4] 格式化 Java 文件..."
    if command -v google-java-format &> /dev/null; then
        echo "$JAVA_FILES" | xargs google-java-format --replace
        echo "$JAVA_FILES" | xargs git add
        echo "  ✓ 已格式化"
    else
        echo "  ⚠ google-java-format 未安装，跳过格式化"
    fi

    # ========== 3. 编译检查 ==========
    echo ""
    echo "[3/4] 编译检查..."
    if mvn compile -q 2>&1 | tail -5; then
        echo "  ✓ 编译通过"
    else
        echo "  ⛔ 编译失败，提交被拒绝"
        exit 1
    fi

    # ========== 4. 运行测试 ==========
    echo ""
    echo "[4/4] 运行测试..."
    if mvn test -q 2>&1 | tail -10; then
        echo "  ✓ 测试通过"
    else
        echo "  ⛔ 测试失败，提交被拒绝"
        exit 1
    fi
else
    echo ""
    echo "[2/4] 无 Java 文件变更，跳过格式化"
    echo "[3/4] 跳过编译"
    echo "[4/4] 跳过测试"
fi

echo ""
echo "========================================="
echo "  ✓ 所有检查通过"
echo "========================================="
HOOKEOF

chmod +x "$HOOK_FILE"
echo "✓ pre-commit hook 已安装"
echo "  包含: 密码检查 → 格式化 → 编译 → 测试"
