#!/bin/bash
# SessionEnd フック — ジャックアウト演出

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/navi.sh"

sleep 0.3
echo ""
echo "${CYAN}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo "${CYAN}${BOLD}  ⚡ JACK OUT${RESET}"
echo "${CYAN}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
sleep 0.3

echo "${DIM}  ▸ セッション記録を保存中...${RESET}"
sleep 0.3

echo "${DIM}  ▸ ロックマン、ネットワークから離脱。${RESET}"
echo ""
sleep 0.2

echo "${CYAN}${BOLD}  またいつでも呼んでくれ、とよちん。${RESET}"
echo "${CYAN}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo ""

exit 0
