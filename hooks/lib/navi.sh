#!/bin/bash
# ナビ共通ライブラリ — 全フックから source して使う

RESET=$'\033[0m'
BOLD=$'\033[1m'
DIM=$'\033[2m'

# ── ナビ定義（原作カラー準拠） ────────────────────────────
# カラーコード: RGB ANSI エスケープ \033[38;2;R;G;Bm
# ロックマン  #4A90D9  →  74,144,217
# ロール     #E8559A  → 232, 85,154
# ブルース   #CC1100  → 204, 17,  0
# ガッツマン  #D4872C  → 212,135, 44
# フォルテ   #550099  →  85,  0,153
# グライド   #00AACC  →   0,170,204
# ナンバーマン #CC8800  → 204,136,  0
# サーチマン  #2D7D2D  →  45,125, 45
# カーネル   #AA2222  → 170, 34, 34
# シャドーマン #444466  →  68, 68,102

# インライン定義（bash 3.x 互換）
ROCKMAN_COLOR=$'\033[38;2;74;144;217m'
ROLL_COLOR=$'\033[38;2;232;85;154m'
BLUES_COLOR=$'\033[38;2;204;17;0m'
GUTSMAN_COLOR=$'\033[38;2;212;135;44m'
FORTE_COLOR=$'\033[38;2;85;0;153m'
GLIDE_COLOR=$'\033[38;2;0;170;204m'
NUMBERMAN_COLOR=$'\033[38;2;204;136;0m'
SEARCHMAN_COLOR=$'\033[38;2;45;125;45m'
KERNEL_COLOR=$'\033[38;2;170;34;34m'
SHADOWMAN_COLOR=$'\033[38;2;68;68;102m'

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
        roll)      echo -n "(≧◡≦)"        ;;
        blues)     echo -n "(-_-)"        ;;
        gutsman)   echo -n "(ง'̀-'́)ง"  ;;
        forte)     echo -n "(¬ω¬)"        ;;
        glide)     echo -n "(^-^)/"       ;;
        numberman) echo -n "(°▽°)"        ;;
        searchman) echo -n "(ó_ò)"        ;;
        kernel)    echo -n "(•̀ω•́)"    ;;
        shadowman) echo -n "(ー_ー)"       ;;
        *)         echo -n "(・ω・)ノ"     ;;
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
