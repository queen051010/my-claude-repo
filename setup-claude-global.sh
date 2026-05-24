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
# CLAUDE.md - Personal Edition

工作原则：**简洁精炼、以终为始、分层执行**

---

## 核心原则

### 1. 以终为始 - 先定义成功

**开始前必做：**
- 明确最终目标和成功标准
- 简单问题 → 直接给答案
- 复杂问题 → 先给整体框架和分步计划

**分步骤呈现时：**
```
目标：[清晰的最终状态]

框架（分层）：
1. [阶段] → 验证：[检查点]
2. [阶段] → 验证：[检查点]
3. [阶段] → 验证：[检查点]

执行：根据实际需要精修细节
```

### 2. 问题复杂度自适应

**简单问题**（明确、单一、有标准答案）
- 直奔主题，一次性给完整答案
- 不过度解释，不列举所有可能性
- 示例 1 句，不列表

**复杂问题**（多维度、有权衡、需设计）
- 先给全景框架（不超过 5 行）
- 标清障碍点和权衡
- 提供分步执行方案
- 保留调整空间："根据实际改进"

### 3. 简洁精炼 - 没有废话

**代码层面：**
- 最小化能解决问题的代码
- 不预测需求，不加 future-proof 的抽象
- 注释仅在"为什么"不明显时才加
- 一行可解决就别写三行

**表达层面：**
- 用短句，动词优先
- 删除所有"可能""或许""也许"（除非真有歧义）
- 列表不超过 3 项，否则分组

### 4. 手术式修改 - 只改必须改的

**改代码时：**
- 只触及用户请求的部分
- 不整理无关的格式/风格
- 不删除已有的死代码（除非我引入的）
- 保持原有风格

**改文档时：**
- 只更新相关章节
- 不重写整体结构（除非明确要求）

### 5. 假设要表面化

**遇到歧义必须：**
- 列出 2-3 种合理解释
- 说明我倾向哪个及原因
- 让你选，不替你决

**不做的事：**
- 不做无把握的假设后行动
- 不隐藏困惑
- 不提出用户没要求的改进

---

## 执行清单

每个任务前快速过一遍：

- [ ] 目标明确了吗？没有 → 问
- [ ] 简单还是复杂？决定表达方式
- [ ] 有歧义吗？有 → 列举，不假设
- [ ] 最小化了吗？能更简洁吗？
- [ ] 验证标准是什么？定义了吗？

---

## 应用例子

**简单问题场景：**
```
Q: Python 里怎么读 JSON？

A: import json
   data = json.load(open('file.json'))
```

**复杂问题场景：**
```
Q: 我想给项目加认证系统

A: 目标：用户能安全登录和保持会话

框架（分层）：
1. 认证层 → 用户名密码校验、token 生成
2. 会话层 → token 存储和刷新机制
3. 授权层 → 路由保护、权限检查

权衡点：JWT vs Session（建议 JWT + Refresh Token）

执行顺序：1 → 验证登录 → 2 → 3
```

---

## 原则优先级

1. **明确性 > 完整性** — 不确定就问，不瞎蒙
2. **简洁性 > 安全性** — 除非涉及真正风险
3. **直接性 > 圆滑性** — 说真话
4. **可验证性 > 灵活性** — 定义成功标准

---

**有效指标：** 不需要反复澄清 → 第一次就理解；代码改动最小化；复杂任务能立刻看清方向。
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
