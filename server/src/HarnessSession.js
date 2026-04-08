'use strict';

const { NaviRouter } = require('./NaviRouter');
const { NAVIS } = require('./navis');

const PROCESS_ID = 'rockman';

/**
 * HarnessSession: 1セッション分のライフサイクルを管理する
 *
 * ProcessManager でプロセスを起動し、stream-json のイベントを
 * 解析して WebSocket サーバー経由で UI に通知する。
 */
class HarnessSession {
  /**
   * @param {import('./ProcessManager').ProcessManager} processManager
   * @param {import('./wsServer').WsServer} wsServer
   */
  constructor(processManager, wsServer) {
    this._pm = processManager;
    this._ws = wsServer;
    this._router = new NaviRouter();
    this._currentNavi = 'rockman';
    this._proc = null;
    this._lineBuffer = '';
  }

  /**
   * セッション開始: claude CLI を起動してイベント監視を開始する
   * @param {string} prompt - 最初のプロンプト（省略時は stdin から対話）
   */
  start(prompt) {
    const args = ['--output-format', 'stream-json', '--verbose'];
    if (prompt) {
      args.push('--print', prompt);
    }

    this._proc = this._pm.spawn(PROCESS_ID, args);

    this._ws.broadcast({ type: 'session_start', navi: this._currentNavi });

    this._proc.stdout.on('data', (chunk) => {
      this._lineBuffer += chunk.toString();
      this._flushLines();
    });

    this._proc.stderr.on('data', (chunk) => {
      // stderr はデバッグ情報としてエラーイベントで通知
      this._ws.broadcast({ type: 'error', message: chunk.toString().trim() });
    });

    this._proc.on('exit', () => {
      this._ws.broadcast({ type: 'session_end' });
      this._proc = null;
      this._lineBuffer = '';
    });
  }

  /**
   * セッション停止
   */
  stop() {
    try {
      this._pm.kill(PROCESS_ID);
    } catch {
      // プロセスが既に終了している場合は無視
    }
    this._ws.broadcast({ type: 'session_end' });
    this._proc = null;
    this._lineBuffer = '';
  }

  /**
   * バッファに溜まったデータを行単位で処理する
   * @private
   */
  _flushLines() {
    const lines = this._lineBuffer.split('\n');
    // 最後の要素は改行で終わっていない可能性があるので残す
    this._lineBuffer = lines.pop();

    for (const line of lines) {
      const trimmed = line.trim();
      if (!trimmed) continue;
      this._handleLine(trimmed);
    }
  }

  /**
   * stream-json の1行を解析してイベントを発行する
   * @private
   */
  _handleLine(line) {
    let event;
    try {
      event = JSON.parse(line);
    } catch {
      // JSON パース失敗は無視（デバッグログ等）
      return;
    }

    switch (event.type) {
      case 'assistant':
        this._handleAssistantEvent(event);
        break;
      case 'tool_use':
        this._handleToolUseEvent(event);
        break;
      case 'tool_result':
        this._handleToolResultEvent(event);
        break;
      default:
        // 未知のイベントは無視
        break;
    }
  }

  /**
   * assistant メッセージイベント処理
   * @private
   */
  _handleAssistantEvent(event) {
    const content = event.message?.content;
    if (!Array.isArray(content)) return;

    for (const block of content) {
      if (block.type === 'text') {
        this._ws.broadcast({
          type: 'message',
          role: 'assistant',
          content: block.text,
          navi: this._currentNavi,
        });
      } else if (block.type === 'tool_use') {
        this._dispatchToolUse(block.name, block.input);
      }
    }
  }

  /**
   * tool_use イベント処理（stream-json の独立イベントの場合）
   * @private
   */
  _handleToolUseEvent(event) {
    this._dispatchToolUse(event.tool, event.input || {});
  }

  /**
   * tool_result イベント処理
   * @private
   */
  _handleToolResultEvent(event) {
    this._ws.broadcast({
      type: 'tool_result',
      tool: event.tool,
      output: event.output,
      navi: this._currentNavi,
    });
  }

  /**
   * ナビルーティングを行い、切替があれば通知してから tool_use イベントを送る
   * @private
   */
  _dispatchToolUse(toolName, toolInput) {
    const nextNavi = this._router.route(toolName, toolInput);

    if (nextNavi !== this._currentNavi) {
      this._currentNavi = nextNavi;
      const naviData = NAVIS[nextNavi];
      if (naviData) {
        this._ws.broadcast({
          type: 'navi_switch',
          navi: nextNavi,
          label: naviData.label,
          face: naviData.face,
          color: naviData.color,
        });
      }
    }

    this._ws.broadcast({
      type: 'tool_use',
      tool: toolName,
      input: toolInput,
      navi: this._currentNavi,
    });
  }
}

module.exports = { HarnessSession };
