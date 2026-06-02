#!/bin/bash
# sousuo skill 安装脚本
# 用法: bash install-sousuo.sh [目标目录]

set -e

SKILL_NAME="sousuo"
SKILL_DIR="${1:-$HOME/.hermes/skills/research}"
ARCHIVE="$(dirname "$0")/sousuo-skill.tar.gz"

echo "Installing $SKILL_NAME skill to $SKILL_DIR/..."

# 解压
tar -xzf "$ARCHIVE" -C "$SKILL_DIR/"

# 安装 ddgs 依赖（如果尚未安装）
if ! python3 -c "import ddgs" 2>/dev/null; then
    echo "Installing ddgs Python package..."
    # 尝试在 Hermes venv 中安装
    HERMES_VENV="$HOME/.hermes/hermes-agent/venv"
    if [ -f "$HERMES_VENV/bin/pip" ]; then
        "$HERMES_VENV/bin/pip" install ddgs -q
    else
        pip3 install ddgs --break-system-packages -q 2>/dev/null || pip install ddgs -q
    fi
fi

echo ""
echo "✅ $SKILL_NAME skill installed!"
echo ""
echo "安装后请确保 config.yaml 中配置了双后端："
echo "  web:"
echo "    backend: ddgs"
echo "    search_backend: ddgs"
echo "    extract_backend: tavily"
echo ""
echo "然后重启 gateway: hermes gateway restart"
