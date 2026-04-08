#!/bin/bash
# SessionStart フック — ジャックイン演出 + デフォルトナビ初期化

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/navi.sh"

# ── ナビ初期化 ──────────────────────────────────────────
STATE_FILE="$(get_state_file)"
if [[ ! -f "$STATE_FILE" ]]; then
    write_navi_state "rockman" "rockman"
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
