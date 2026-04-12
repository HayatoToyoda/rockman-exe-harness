#!/bin/bash
# ナビを切り替える
# 使い方: bash scripts/switch-navi.sh <navi_name>
#
# - navi-state.json の session_navi + current_navi を更新
# - CLAUDE.md を再生成
# - 切替演出を表示

PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
source "$PROJECT_ROOT/hooks/lib/navi.sh"

# ── 引数チェック ───────────────────────────────────────
NAVI="$1"
if [[ -z "$NAVI" ]]; then
    echo "使い方: bash scripts/switch-navi.sh <navi_name>" >&2
    echo "使用可能なナビ: $VALID_NAVIS" >&2
    exit 1
fi

# エイリアス解決（日本語名 → キー名）
RESOLVED=$(resolve_navi_alias "$NAVI")
if [[ -z "$RESOLVED" ]]; then
    echo "エラー: 不明なナビ '$NAVI'" >&2
    echo "使用可能: $VALID_NAVIS" >&2
    exit 1
fi
NAVI="$RESOLVED"

COLOR=$(navi_color "$NAVI")
LABEL=$(navi_label "$NAVI")
FACE=$(navi_face "$NAVI")

# ── 状態ファイル更新 ───────────────────────────────────
write_navi_state "$NAVI" "$NAVI"

# ── CLAUDE.md 再生成 ───────────────────────────────────
bash "$PROJECT_ROOT/scripts/generate-claude-md.sh" "$NAVI"

# ── 召喚演出 ──────────────────────────────────────────
echo ""
echo "${COLOR}${BOLD}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo "${COLOR}${BOLD}  ⚡ ${LABEL} ${FACE} 召喚！${RESET}"
echo "${COLOR}${BOLD}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo ""

exit 0
