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

# ── stdin から JSON 読み込み ────────────────────────────
TOOL_JSON=$(cat)

# python3 で必要フィールドを抽出
read -r TOOL_NAME FILE_PATH BASH_COMMAND <<< "$(python3 - <<PYEOF
import json, sys
try:
    d = json.loads('''$TOOL_JSON''')
except Exception:
    # ヒアドキュメントのエスケープ問題対策: stdin から再度読む
    import subprocess, os
    d = {}

inp = d.get('tool_input', {})
tool = d.get('tool_name', '')
file_path = inp.get('file_path', inp.get('path', ''))
command   = inp.get('command', '')
print(tool, '|||', file_path, '|||', command)
PYEOF
)"

# パース失敗時の安全策
if [[ -z "$TOOL_NAME" ]]; then
    TOOL_NAME=$(echo "$TOOL_JSON" | python3 -c "
import json,sys
d=json.load(sys.stdin)
inp = d.get('tool_input',{})
print(d.get('tool_name',''), '|||', inp.get('file_path', inp.get('path','')), '|||', inp.get('command',''))
" 2>/dev/null || echo "|||||||")
    IFS='|||' read -r TOOL_NAME FILE_PATH BASH_COMMAND <<< "$TOOL_NAME"
fi

TOOL_NAME=$(echo "$TOOL_NAME" | xargs)
FILE_PATH=$(echo "$FILE_PATH" | xargs)
BASH_COMMAND=$(echo "$BASH_COMMAND" | xargs)

# ── ナビ判定ロジック ────────────────────────────────────
determine_navi() {
    local tool="$1"
    local path="$2"
    local cmd="$3"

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
        local limit
        limit=$(echo "$TOOL_JSON" | python3 -c "
import json,sys
d=json.load(sys.stdin)
print(d.get('tool_input',{}).get('limit', 0))
" 2>/dev/null || echo "0")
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
NEXT_NAVI=$(determine_navi "$TOOL_NAME" "$FILE_PATH" "$BASH_COMMAND")

# 変化があれば表示
PREV_NAVI=$(current_navi)
if [[ "$NEXT_NAVI" != "$PREV_NAVI" ]]; then
    display_navi_switch "$NEXT_NAVI"
fi

# 状態ファイル更新（current_navi のみ変更。session_navi は維持）
SESSION=$(session_navi)
write_navi_state "$NEXT_NAVI" "$SESSION"

exit 0
