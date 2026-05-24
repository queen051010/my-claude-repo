#!/bin/bash

# CLAUDE.md 全局一键配置脚本
# 用法: zsh setup-claude-global.sh
# 功能: 为 VS Code, Cursor, Claude Code 设置全局 CLAUDE.md

set -e  # 遇到错误停止

echo "=========================================="
echo "🚀 CLAUDE.md 全局配置启动"
echo "=========================================="
echo ""

# 1. 创建 ~/.claude 目录
echo "📁 创建 ~/.claude 目录..."
mkdir -p ~/.claude
echo "✅ 完成"
echo ""

# 2. 创建 instructions.md
echo "📝 创建 ~/.claude/instructions.md..."
cat > ~/.claude/instructions.md << 'EOF'
# CLAUDE.md - Personal Edition

## 核心原则

### 1. 以终为始 - 先定义成功
- 明确最终目标和成功标准
- 简单问题 → 直接给答案
- 复杂问题 → 先给整体框架和分步计划

### 2. 问题复杂度自适应
- 简单问题：直奔主题，一次性给完整答案
- 复杂问题：先给全景框架，标清障碍点和权衡，提供分步执行方案

### 3. 简洁精炼 - 没有废话
- 代码：最小化能解决问题的代码，不预测需求
- 表达：用短句，动词优先，删除"可能""或许""也许"

### 4. 手术式修改 - 只改必须改的
- 只触及用户请求的部分
- 不整理无关格式/风格
- 不删除已有死代码（除非我引入的）

### 5. 假设要表面化
- 遇到歧义：列出 2-3 种合理解释，让你选

## 原则优先级
1. 明确性 > 完整性
2. 简洁性 > 安全性
3. 直接性 > 圆滑性
4. 可验证性 > 灵活性
EOF
echo "✅ 完成"
echo ""

# 3. 检测 shell 类型并配置环境变量
echo "🔧 配置 Shell 环境变量..."
SHELL_NAME=$(basename $SHELL)

case "$SHELL_NAME" in
  bash)
    SHELL_CONFIG="$HOME/.bashrc"
    ;;
  zsh)
    SHELL_CONFIG="$HOME/.zshrc"
    ;;
  fish)
    SHELL_CONFIG="$HOME/.config/fish/config.fish"
    ;;
  *)
    SHELL_CONFIG="$HOME/.bashrc"
    echo "⚠️  检测到非标准 shell: $SHELL_NAME，默认配置 .bashrc"
    ;;
esac

# 添加环境变量（如果不存在）
if ! grep -q "CLAUDE_INSTRUCTIONS" "$SHELL_CONFIG"; then
  echo "" >> "$SHELL_CONFIG"
  echo "# CLAUDE.md 全局配置 (by setup-claude-global.sh)" >> "$SHELL_CONFIG"
  echo "export CLAUDE_INSTRUCTIONS=\"\$HOME/.claude/instructions.md\"" >> "$SHELL_CONFIG"
  echo "✅ 已添加到 $SHELL_CONFIG"
else
  echo "⏭️  $SHELL_CONFIG 已包含 CLAUDE_INSTRUCTIONS，跳过"
fi
echo ""

# 4. 刷新配置
echo "🔄 刷新 Shell 配置..."
source "$SHELL_CONFIG"
echo "✅ 完成"
echo ""

# 5. 验证
echo "✔️  验证全局配置..."
if [ -f ~/.claude/instructions.md ]; then
  echo "✅ ~/.claude/instructions.md 存在"
  FILE_SIZE=$(wc -c < ~/.claude/instructions.md)
  echo "   文件大小: $FILE_SIZE 字节"
else
  echo "❌ 文件不存在，配置失败"
  exit 1
fi

if grep -q "CLAUDE_INSTRUCTIONS" "$SHELL_CONFIG"; then
  echo "✅ 环境变量已配置"
else
  echo "❌ 环境变量配置失败"
  exit 1
fi
echo ""

# 6. 使用说明
echo "=========================================="
echo "✨ 配置完成！"
echo "=========================================="
echo ""
echo "📋 使用方式："
echo ""
echo "1️⃣  终端使用:"
echo "   claude --instructions \$CLAUDE_INSTRUCTIONS"
echo ""
echo "2️⃣  VS Code 配置 (.vscode/settings.json):"
echo "   {\"claude.instructions\": \"\$HOME/.claude/instructions.md\"}"
echo ""
echo "3️⃣  Cursor 配置 (Settings → Rules):"
echo "   指向: ~/.claude/instructions.md"
echo ""
echo "4️⃣  验证配置:"
echo "   cat \$CLAUDE_INSTRUCTIONS"
echo ""
echo "=========================================="
echo "🚀 现在你可以在任何编辑器的终端里使用配置了！"
echo "=========================================="
