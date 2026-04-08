'use strict';

/**
 * NaviRouter: ツール種別に応じてナビを決定する
 *
 * ルール優先度:
 * 1. file_path に .env/secret/credential → shadowman
 * 2. tool: Write/Edit/MultiEdit         → rockman
 * 3. tool: Bash + コマンド内容で分岐    → roll/searchman/kernel/blues/numberman
 * 3. tool: Read(大ファイル)/Glob        → gutsman
 * 3. tool: WebFetch/WebSearch           → glide
 * default: rockman
 */

/** Bash コマンドのルーティングルール */
const BASH_ROUTES = [
  { navi: 'roll',      pattern: /pytest|jest|\btest\b/ },
  { navi: 'searchman', pattern: /\bgrep\b|\bfind\b|\brg\b|\.log/ },
  { navi: 'kernel',    pattern: /terraform|kubectl|docker|aws|gcloud/ },
  { navi: 'blues',     pattern: /git\s+(diff|log)/ },
  { navi: 'numberman', pattern: /\btime\b|benchmark|profile/ },
];

const WRITE_TOOLS = new Set(['Write', 'Edit', 'MultiEdit']);
const WEB_TOOLS = new Set(['WebFetch', 'WebSearch']);
const FILE_SCAN_TOOLS = new Set(['Read', 'Glob']);

class NaviRouter {
  /**
   * @param {string} toolName  - ツール名 (例: 'Bash', 'Write', 'Read')
   * @param {object} toolInput - ツール入力オブジェクト
   * @returns {string} ナビキー
   */
  route(toolName, toolInput) {
    const filePath = toolInput.file_path || toolInput.path || '';

    // 優先度1: file_path に機密ファイルパターン
    if (this._isSensitivePath(filePath)) {
      return 'shadowman';
    }

    // 優先度2: Write/Edit系ツール
    if (WRITE_TOOLS.has(toolName)) {
      return 'rockman';
    }

    // 優先度3: Bash コマンド内容で分岐
    if (toolName === 'Bash') {
      return this._routeBash(toolInput.command || '');
    }

    // 優先度3: Read(大ファイル)/Glob
    if (FILE_SCAN_TOOLS.has(toolName)) {
      return 'gutsman';
    }

    // 優先度3: Web系
    if (WEB_TOOLS.has(toolName)) {
      return 'glide';
    }

    return 'rockman';
  }

  /**
   * 機密ファイルパスかどうか判定
   * @private
   */
  _isSensitivePath(filePath) {
    if (!filePath) return false;
    const lower = filePath.toLowerCase();
    return (
      lower.includes('.env') ||
      lower.includes('secret') ||
      lower.includes('credential')
    );
  }

  /**
   * Bash コマンド内容からナビを決定
   * @private
   */
  _routeBash(command) {
    const cmd = command.toLowerCase();
    for (const { navi, pattern } of BASH_ROUTES) {
      if (pattern.test(cmd)) return navi;
    }
    return 'rockman';
  }
}

module.exports = { NaviRouter };
