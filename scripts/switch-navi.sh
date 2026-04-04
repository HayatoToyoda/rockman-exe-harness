#!/bin/bash
# ナビを切り替える
# 使い方: bash scripts/switch-navi.sh <navi_name>
#
# - navi-state.json の session_navi + current_navi を更新
# - CLAUDE.md を再生成
# - 切替演出を表示

PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

RESET=$'\033[0m'
BOLD=$'\033[1m'

VALID_NAVIS="rockman roll blues gutsman forte glide numberman searchman kernel shadowman"

# ── 引数チェック ───────────────────────────────────────
NAVI="$1"
if [[ -z "$NAVI" ]]; then
    echo "使い方: bash scripts/switch-navi.sh <navi_name>" >&2
    echo "使用可能なナビ: $VALID_NAVIS" >&2
    exit 1
fi

# エイリアス対応（日本語名 → キー名）
case "$NAVI" in
    ロックマン|rockman)   NAVI="rockman"   ;;
    ロール|roll)          NAVI="roll"      ;;
    ブルース|blues)       NAVI="blues"     ;;
    ガッツマン|gutsman)   NAVI="gutsman"   ;;
    フォルテ|forte)       NAVI="forte"     ;;
    グライド|glide)       NAVI="glide"     ;;
    ナンバーマン|numberman) NAVI="numberman" ;;
    サーチマン|searchman) NAVI="searchman" ;;
    カーネル|kernel)      NAVI="kernel"    ;;
    シャドーマン|shadowman) NAVI="shadowman" ;;
    *)
        echo "エラー: 不明なナビ '$NAVI'" >&2
        echo "使用可能: $VALID_NAVIS" >&2
        exit 1
        ;;
esac

# ── カラー設定 ─────────────────────────────────────────
navi_color() {
    case "$1" in
        rockman)   echo -n $'\033[38;2;74;144;217m'  ;;
        roll)      echo -n $'\033[38;2;232;85;154m'  ;;
        blues)     echo -n $'\033[38;2;204;17;0m'    ;;
        gutsman)   echo -n $'\033[38;2;212;135;44m'  ;;
        forte)     echo -n $'\033[38;2;85;0;153m'    ;;
        glide)     echo -n $'\033[38;2;0;170;204m'   ;;
        numberman) echo -n $'\033[38;2;204;136;0m'   ;;
        searchman) echo -n $'\033[38;2;45;125;45m'   ;;
        kernel)    echo -n $'\033[38;2;170;34;34m'   ;;
        shadowman) echo -n $'\033[38;2;68;68;102m'   ;;
        *)         echo -n $'\033[38;2;74;144;217m'  ;;
    esac
}

navi_label() {
    case "$1" in
        rockman)   echo -n "ロックマン"   ;;
        roll)      echo -n "ロール"       ;;
        blues)     echo -n "ブルース"     ;;
        gutsman)   echo -n "ガッツマン"   ;;
        forte)     echo -n "フォルテ"     ;;
        glide)     echo -n "グライド"     ;;
        numberman) echo -n "ナンバーマン" ;;
        searchman) echo -n "サーチマン"   ;;
        kernel)    echo -n "カーネル"     ;;
        shadowman) echo -n "シャドーマン" ;;
        *)         echo -n "ロックマン"   ;;
    esac
}

navi_face() {
    case "$1" in
        rockman)   echo -n "(・ω・)ノ"    ;;
        roll)      echo -n "(≧◡≦)"       ;;
        blues)     echo -n "(-_-)"       ;;
        gutsman)   echo -n "(ง'̀-'́)ง" ;;
        forte)     echo -n "(¬ω¬)"       ;;
        glide)     echo -n "(^-^)/"      ;;
        numberman) echo -n "(°▽°)"       ;;
        searchman) echo -n "(ó_ò)"       ;;
        kernel)    echo -n "(•̀ω•́)"   ;;
        shadowman) echo -n "(ー_ー)"      ;;
        *)         echo -n "(・ω・)ノ"    ;;
    esac
}

COLOR=$(navi_color "$NAVI")
LABEL=$(navi_label "$NAVI")
FACE=$(navi_face "$NAVI")

# ── 状態ファイル更新 ───────────────────────────────────
STATE_FILE="$PROJECT_ROOT/.claude/navi-state.json"
python3 -c "
import json
data = {'current_navi': '$NAVI', 'session_navi': '$NAVI'}
with open('$STATE_FILE', 'w') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
print('状態ファイルを更新しました')
"

# ── CLAUDE.md 再生成 ───────────────────────────────────
bash "$PROJECT_ROOT/scripts/generate-claude-md.sh" "$NAVI"

# ── 召喚演出 ──────────────────────────────────────────
echo ""
echo "${COLOR}${BOLD}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo "${COLOR}${BOLD}  ⚡ ${LABEL} ${FACE} 召喚！${RESET}"
echo "${COLOR}${BOLD}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo ""

exit 0
