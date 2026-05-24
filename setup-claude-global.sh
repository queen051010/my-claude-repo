#!/bin/bash

# CLAUDE.md 全局一键配置脚本
# 用法: bash setup-claude-global.sh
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
# CLAUDE.md

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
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
