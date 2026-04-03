#!/bin/bash
# ナビ共通ライブラリ — 全フックから source して使う

RESET=$'\033[0m'
BOLD=$'\033[1m'
DIM=$'\033[2m'

# ── ナビ定義 ────────────────────────────────────────────
# 書式: NAVI_<KEY>="表示名|顔文字|ANSIカラーコード"
declare -A NAVI_DATA
NAVI_DATA[rockman]="ロックマン|(・ω・)ノ|$'\033[38;2;74;144;217m'"
NAVI_DATA[roll]="ロール|(◕‿◕)|$'\033[95m'"
NAVI_DATA[blues]="ブルース|(-_-)|$'\033[91m'"
NAVI_DATA[gutsman]="ガッツマン|(ง'̀-'́)ง|$'\033[33m'"
NAVI_DATA[forte]="フォルテ|(>_<)|$'\033[35m'"
NAVI_DATA[glide]="グライド|(^-^)/|$'\033[92m'"
NAVI_DATA[numberman]="ナンバーマン|(0_0)|$'\033[36m'"
NAVI_DATA[searchman]="サーチマン|(ò_ó)|$'\033[32m'"
NAVI_DATA[kernel]="カーネル|(•̀ω•́)|$'\033[31m'"
NAVI_DATA[shadowman]="シャドーマン|(¬_¬)|$'\033[90m'"

# インライン定義（bash 3.x 互換用フォールバック）
ROCKMAN_COLOR=$'\033[38;2;74;144;217m'
ROLL_COLOR=$'\033[95m'
BLUES_COLOR=$'\033[91m'
GUTSMAN_COLOR=$'\033[33m'
FORTE_COLOR=$'\033[35m'
GLIDE_COLOR=$'\033[92m'
NUMBERMAN_COLOR=$'\033[36m'
SEARCHMAN_COLOR=$'\033[32m'
KERNEL_COLOR=$'\033[31m'
SHADOWMAN_COLOR=$'\033[90m'

# ── ヘルパー関数 ─────────────────────────────────────────
navi_color() {
    local key="$1"
    case "$key" in
        rockman)   echo -n "$ROCKMAN_COLOR"  ;;
        roll)      echo -n "$ROLL_COLOR"     ;;
        blues)     echo -n "$BLUES_COLOR"    ;;
        gutsman)   echo -n "$GUTSMAN_COLOR"  ;;
        forte)     echo -n "$FORTE_COLOR"    ;;
        glide)     echo -n "$GLIDE_COLOR"    ;;
        numberman) echo -n "$NUMBERMAN_COLOR";;
        searchman) echo -n "$SEARCHMAN_COLOR";;
        kernel)    echo -n "$KERNEL_COLOR"   ;;
        shadowman) echo -n "$SHADOWMAN_COLOR";;
        *)         echo -n "$ROCKMAN_COLOR"  ;;
    esac
}

navi_label() {
    local key="$1"
    case "$key" in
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
    local key="$1"
    case "$key" in
        rockman)   echo -n "(・ω・)ノ"     ;;
        roll)      echo -n "(◕‿◕)"        ;;
        blues)     echo -n "(-_-)"        ;;
        gutsman)   echo -n "(ง'̀-'́)ง"  ;;
        forte)     echo -n "(>_<)"        ;;
        glide)     echo -n "(^-^)/"       ;;
        numberman) echo -n "(0_0)"        ;;
        searchman) echo -n "(ò_ó)"        ;;
        kernel)    echo -n "(•̀ω•́)"    ;;
        shadowman) echo -n "(¬_¬)"        ;;
        *)         echo -n "(^_^)"        ;;
    esac
}

# 現在ナビを取得（状態ファイルから）
current_navi() {
    local state_file
    state_file="$(git rev-parse --show-toplevel 2>/dev/null)/.claude/navi-state.json"
    if [[ -f "$state_file" ]]; then
        python3 -c "import json,sys; d=json.load(open('$state_file')); print(d.get('current_navi','rockman'))" 2>/dev/null || echo "rockman"
    else
        echo "rockman"
    fi
}

session_navi() {
    local state_file
    state_file="$(git rev-parse --show-toplevel 2>/dev/null)/.claude/navi-state.json"
    if [[ -f "$state_file" ]]; then
        python3 -c "import json,sys; d=json.load(open('$state_file')); print(d.get('session_navi','rockman'))" 2>/dev/null || echo "rockman"
    else
        echo "rockman"
    fi
}

# 状態ファイルに書き込む
write_navi_state() {
    local current="$1"
    local session="$2"
    local state_file
    state_file="$(git rev-parse --show-toplevel 2>/dev/null)/.claude/navi-state.json"
    python3 -c "
import json
data = {'current_navi': '$current', 'session_navi': '$session'}
with open('$state_file', 'w') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
" 2>/dev/null
}

# ナビ切替メッセージを表示
display_navi_switch() {
    local navi="$1"
    local prev_navi
    prev_navi=$(current_navi)

    [[ "$navi" == "$prev_navi" ]] && return 0  # 変化なし → サイレント

    local color
    color=$(navi_color "$navi")
    local label
    label=$(navi_label "$navi")
    local face
    face=$(navi_face "$navi")

    echo ""
    echo "${color}${BOLD}  ▶ ${label} ${face} 起動${RESET}"
    echo ""
}
