#!/bin/bash
# SessionStart フック — ジャックイン演出 + デフォルトナビ初期化

RESET=$'\033[0m'
BOLD=$'\033[1m'
CYAN=$'\033[96m'
DIM=$'\033[2m'

# プロジェクトルート取得
PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

# ── ナビ初期化 ──────────────────────────────────────────
STATE_FILE="$PROJECT_ROOT/.claude/navi-state.json"
if [[ ! -f "$STATE_FILE" ]]; then
    python3 -c "
import json
data = {'current_navi': 'rockman', 'session_navi': 'rockman'}
with open('$STATE_FILE', 'w') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
" 2>/dev/null
fi

# ── アスキーアート ─────────────────────────────────────
print_banner() {
    echo ""
    if command -v figlet &>/dev/null; then
        figlet -f slant "RockMan.EXE" 2>/dev/null || true
    else
        echo "${CYAN}${BOLD}"
        cat <<'BANNER'
  ____            _    __  __              ____  _  _______
 |  _ \ ___   ___| | _|  \/  | __ _ _ __ | ___|| |/ /| ____|
 | |_) / _ \ / __| |/ / |\/| |/ _` | '_ \|  _| | ' / |  _|
 |  _ < (_) | (__|   <| |  | | (_| | | | | |___| . \ | |___
 |_| \_\___/ \___|_|\_\_|  |_|\__,_|_| |_|_____|_|\_\|_____|
BANNER
        echo "${RESET}"
    fi
}

# ── 演出メイン ──────────────────────────────────────────
print_banner

echo "${CYAN}${BOLD}  ⚡ Plug-in! Rockman.EXE! Transmission!${RESET}"
sleep 0.3

echo ""
echo "${DIM}  ▸ ネットワークに接続中...${RESET}"
sleep 0.3

echo "${DIM}  ▸ ロックマン、ジャック・イン!${RESET}"
sleep 0.2

echo ""
echo "${CYAN}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo "${CYAN}${BOLD}  準備完了。行こう、とよちん！${RESET}"
echo "${CYAN}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo ""

exit 0
