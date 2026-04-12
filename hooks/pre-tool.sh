#!/bin/bash
# PreToolUse フック — ツール種別に応じてナビを切り替え
#
# stdin: Claude Code が渡す JSON
#   { "tool_name": "Bash", "tool_input": { "command": "pytest ..." }, ... }
#
# 切替ルール（仕様書 v0.1 準拠）:
#   優先1: .env / secret / credential を含むパス → シャドーマン
#   優先2: Write / Edit / MultiEdit              → ロックマン
#   優先3: Bash + pytest/jest/test               → ロール
#         Bash + grep/find/rg/ログ              → サーチマン
#         Bash + terraform/kubectl/docker/aws    → カーネル
#         Bash + git diff/log                   → ブルース
#         Bash + time/benchmark/profile         → ナンバーマン
#         Read (大ファイル想定)                  → ガッツマン
#         WebFetch / WebSearch                  → グライド
#   デフォルト: ロックマン

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/navi.sh"

# ── stdin から JSON を1回だけパースして全フィールド抽出 ───
TOOL_JSON=$(cat)

# stdin 経由で安全にパース（文字列補間なし）
eval "$(echo "$TOOL_JSON" | python3 -c "
import json, sys, shlex

d = json.load(sys.stdin)
inp = d.get('tool_input', {})

tool = d.get('tool_name', '')
file_path = inp.get('file_path', inp.get('path', ''))
command = inp.get('command', '')
limit = inp.get('limit', 0)

print(f'TOOL_NAME={shlex.quote(tool)}')
print(f'FILE_PATH={shlex.quote(file_path)}')
print(f'BASH_COMMAND={shlex.quote(command)}')
print(f'READ_LIMIT={shlex.quote(str(limit))}')
" 2>/dev/null)" || {
    TOOL_NAME=""
    FILE_PATH=""
    BASH_COMMAND=""
    READ_LIMIT="0"
}

# ── ナビ判定ロジック ────────────────────────────────────
determine_navi() {
    local tool="$1"
    local path="$2"
    local cmd="$3"
    local limit="$4"

    # 優先1: 機密ファイル
    if echo "$path $cmd" | grep -qiE '\.env($|[^a-z])|secret|credential'; then
        echo "shadowman"; return
    fi

    # 優先2: 書き込み系ツール
    if [[ "$tool" =~ ^(Write|Edit|MultiEdit)$ ]]; then
        echo "rockman"; return
    fi

    # 優先3: Bash ルール
    if [[ "$tool" == "Bash" ]]; then
        if echo "$cmd" | grep -qiE 'pytest|jest|\btest\b|\bspec\b'; then
            echo "roll"; return
        fi
        if echo "$cmd" | grep -qiE '\bgrep\b|\bfind\b|\brg\b|\.log\b|access\.log|error\.log'; then
            echo "searchman"; return
        fi
        if echo "$cmd" | grep -qiE 'terraform|kubectl|docker|aws |gcloud'; then
            echo "kernel"; return
        fi
        if echo "$cmd" | grep -qE 'git (diff|log)'; then
            echo "blues"; return
        fi
        if echo "$cmd" | grep -qiE '\btime\b|benchmark|profile'; then
            echo "numberman"; return
        fi
    fi

    # 優先3: Read（大ファイル想定: limit未指定 or limit>500）
    if [[ "$tool" == "Read" ]]; then
        if [[ "$limit" -eq 0 || "$limit" -gt 500 ]]; then
            echo "gutsman"; return
        fi
    fi

    # 優先3: Glob（多数ファイル走査）
    if [[ "$tool" == "Glob" ]]; then
        echo "gutsman"; return
    fi

    # 優先3: Web系
    if [[ "$tool" =~ ^(WebFetch|WebSearch)$ ]]; then
        echo "glide"; return
    fi

    # デフォルト
    echo "rockman"
}

# ── ナビ決定 → 表示 → 状態更新 ─────────────────────────
NEXT_NAVI=$(determine_navi "$TOOL_NAME" "$FILE_PATH" "$BASH_COMMAND" "$READ_LIMIT")

# 変化があれば表示
PREV_NAVI=$(current_navi)
if [[ "$NEXT_NAVI" != "$PREV_NAVI" ]]; then
    display_navi_switch "$NEXT_NAVI"
fi

# 状態ファイル更新（current_navi のみ変更。session_navi は維持）
SESSION=$(session_navi)
write_navi_state "$NEXT_NAVI" "$SESSION"

exit 0
