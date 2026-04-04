#!/bin/bash
# CLAUDE.md にハーネスセクションを追記 / 更新する
# 使い方: bash scripts/generate-claude-md.sh [navi_name]
#
# 設計方針（v0.2 ユーザーローカル設定との共存）:
#   - CLAUDE.md にユーザー独自の内容があっても上書きしない
#   - <!-- ROCKMAN-HARNESS-START --> ... <!-- ROCKMAN-HARNESS-END --> の
#     マーカーブロックを末尾に追記 or 差し替える
#   - マーカーブロック外のユーザー記述は一切触らない

PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

VALID_NAVIS="rockman roll blues gutsman forte glide numberman searchman kernel shadowman"
MARKER_START="<!-- ROCKMAN-HARNESS-START -->"
MARKER_END="<!-- ROCKMAN-HARNESS-END -->"

# ── ナビ名決定 ─────────────────────────────────────────
NAVI="$1"

if [[ -z "$NAVI" ]]; then
    STATE_FILE="$PROJECT_ROOT/.claude/navi-state.json"
    if [[ -f "$STATE_FILE" ]]; then
        NAVI=$(python3 -c "
import json
with open('$STATE_FILE') as f:
    d = json.load(f)
print(d.get('session_navi', 'rockman'))
" 2>/dev/null || echo "rockman")
    else
        NAVI="rockman"
    fi
fi

# バリデーション
if ! echo "$VALID_NAVIS" | grep -qw "$NAVI"; then
    echo "エラー: 不明なナビ '$NAVI'" >&2
    echo "使用可能: $VALID_NAVIS" >&2
    exit 1
fi

# ── ファイル存在確認 ───────────────────────────────────
COMMON_FILE="$PROJECT_ROOT/navis/common.md"
NAVI_FILE="$PROJECT_ROOT/navis/${NAVI}.md"

if [[ ! -f "$COMMON_FILE" ]]; then
    echo "エラー: $COMMON_FILE が見つかりません" >&2
    exit 1
fi
if [[ ! -f "$NAVI_FILE" ]]; then
    echo "エラー: $NAVI_FILE が見つかりません" >&2
    exit 1
fi

# ── ハーネスブロック生成 ──────────────────────────────
HARNESS_BLOCK=$(cat <<BLOCK
${MARKER_START}
<!-- 自動生成: scripts/generate-claude-md.sh | ナビ: ${NAVI} | $(date '+%Y-%m-%d %H:%M:%S') -->
<!-- このブロックは手動編集しないでください。変更は navis/ 以下のファイルで行ってください。-->

$(cat "$COMMON_FILE")

---

$(cat "$NAVI_FILE")
${MARKER_END}
BLOCK
)

# ── CLAUDE.md 更新 ─────────────────────────────────────
OUTPUT="$PROJECT_ROOT/CLAUDE.md"

if [[ ! -f "$OUTPUT" ]]; then
    # 新規作成
    echo "$HARNESS_BLOCK" > "$OUTPUT"
    echo "CLAUDE.md を新規作成しました (ナビ: $NAVI)"
    exit 0
fi

# 既存マーカーブロックがあるか確認
if grep -q "$MARKER_START" "$OUTPUT"; then
    # マーカー間を差し替え（python3 で安全に処理）
    python3 - <<PYEOF
import re, sys

with open('$OUTPUT', 'r') as f:
    content = f.read()

marker_start = '$MARKER_START'
marker_end   = '$MARKER_END'

# マーカーブロックを新しいブロックで置換
pattern = re.escape(marker_start) + r'.*?' + re.escape(marker_end)
new_block = '''$HARNESS_BLOCK'''

new_content = re.sub(pattern, new_block, content, flags=re.DOTALL)

with open('$OUTPUT', 'w') as f:
    f.write(new_content)
PYEOF
    echo "CLAUDE.md のハーネスブロックを更新しました (ナビ: $NAVI)"
else
    # マーカーなし → 末尾に追記
    {
        echo ""
        echo "$HARNESS_BLOCK"
    } >> "$OUTPUT"
    echo "CLAUDE.md の末尾にハーネスブロックを追記しました (ナビ: $NAVI)"
fi
