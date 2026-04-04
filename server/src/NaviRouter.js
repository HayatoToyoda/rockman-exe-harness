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
class NaviRouter {
  /**
   * @param {string} toolName  - ツール名 (例: 'Bash', 'Write', 'Read')
   * @param {object} toolInput - ツール入力オブジェクト
   * @returns {string} ナビキー
   */
  route(toolName, toolInput) {
    // 優先度1: file_path に機密ファイルパターン
    const filePath = toolInput.file_path || toolInput.path || '';
    if (this._isSensitivePath(filePath)) {
      return 'shadowman';
    }

    // 優先度2: Write/Edit系ツール
    if (['Write', 'Edit', 'MultiEdit'].includes(toolName)) {
      return 'rockman';
    }

    // 優先度3: Bash コマンド内容で分岐
    if (toolName === 'Bash') {
      return this._routeBash(toolInput.command || '');
    }

    // 優先度3: Read(大ファイル)/Glob
    if (toolName === 'Read' || toolName === 'Glob') {
      return 'gutsman';
    }

    // 優先度3: Web系
    if (toolName === 'WebFetch' || toolName === 'WebSearch') {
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

    // テスト系: pytest/jest/test
    if (/pytest|jest|\btest\b/.test(cmd)) {
      return 'roll';
    }

    // ログ・検索系: grep/find/rg/ログ
    if (/\bgrep\b|\bfind\b|\brg\b|\.log/.test(cmd)) {
      return 'searchman';
    }

    // インフラ系: terraform/kubectl/docker/aws/gcloud
    if (/terraform|kubectl|docker|aws|gcloud/.test(cmd)) {
      return 'kernel';
    }

    // Git差分系: git diff/git log
    if (/git\s+(diff|log)/.test(cmd)) {
      return 'blues';
    }

    // 計測系: time/benchmark/profile
    if (/\btime\b|benchmark|profile/.test(cmd)) {
      return 'numberman';
    }

    return 'rockman';
  }
}

module.exports = { NaviRouter };
