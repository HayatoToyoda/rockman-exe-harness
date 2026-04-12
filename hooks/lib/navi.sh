#!/bin/bash
# ナビ共通ライブラリ — 全フック・スクリプトから source して使う

# ── ANSI エスケープ ──────────────────────────────────────
RESET=$'\033[0m'
BOLD=$'\033[1m'
DIM=$'\033[2m'
CYAN=$'\033[96m'

# ── 有効ナビ一覧（単一ソース） ──────────────────────────
VALID_NAVIS="rockman roll blues gutsman forte glide numberman searchman kernel shadowman"

# ── ナビ定義（原作カラー準拠） ────────────────────────────
# カラーコード: RGB ANSI エスケープ \033[38;2;R;G;Bm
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

# プロジェクトルートを取得
project_root() {
    git rev-parse --show-toplevel 2>/dev/null || pwd
}

# 状態ファイルパスを返す（重複排除）
get_state_file() {
    echo "$(project_root)/.claude/navi-state.json"
}

# ナビキーのバリデーション
is_valid_navi() {
    echo "$VALID_NAVIS" | grep -qw "$1"
}

# 日本語名 → キー名のエイリアス解決
resolve_navi_alias() {
    case "$1" in
        ロックマン|rockman)     echo "rockman"   ;;
        ロール|roll)            echo "roll"      ;;
        ブルース|blues)         echo "blues"     ;;
        ガッツマン|gutsman)     echo "gutsman"   ;;
        フォルテ|forte)         echo "forte"     ;;
        グライド|glide)         echo "glide"     ;;
        ナンバーマン|numberman) echo "numberman" ;;
        サーチマン|searchman)   echo "searchman" ;;
        カーネル|kernel)        echo "kernel"    ;;
        シャドーマン|shadowman) echo "shadowman" ;;
        *)                      echo ""          ;;
    esac
}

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

# 状態ファイルから指定キーを取得（内部用）
_read_navi_state() {
    local key="$1"
    local state_file
    state_file="$(get_state_file)"
    if [[ -f "$state_file" ]]; then
        python3 -c "
import json, sys
with open(sys.argv[1]) as f:
    d = json.load(f)
print(d.get(sys.argv[2], 'rockman'))
" "$state_file" "$key" 2>/dev/null || echo "rockman"
    else
        echo "rockman"
    fi
}

current_navi() {
    _read_navi_state "current_navi"
}

session_navi() {
    _read_navi_state "session_navi"
}

# 状態ファイルに書き込む（sys.argv 経由で安全に値を渡す）
write_navi_state() {
    local current="$1"
    local session="$2"
    local state_file
    state_file="$(get_state_file)"
    python3 -c "
import json, sys
data = {'current_navi': sys.argv[1], 'session_navi': sys.argv[2]}
with open(sys.argv[3], 'w') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
" "$current" "$session" "$state_file" 2>/dev/null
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
