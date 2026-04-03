#!/bin/bash
# SessionEnd フック — ジャックアウト演出

RESET=$'\033[0m'
BOLD=$'\033[1m'
CYAN=$'\033[96m'
DIM=$'\033[2m'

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
