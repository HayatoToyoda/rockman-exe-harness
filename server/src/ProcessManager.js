'use strict';

const { spawn } = require('child_process');

/**
 * ProcessManager: Claude CLI プロセスのライフサイクルを管理する
 *
 * フェーズ1: processes は1つ（ロックマン）
 * フェーズ2: processes は複数（並列実行）
 *
 * 各プロセスは id で識別され、spawn/kill/send の操作が可能。
 */
class ProcessManager {
  constructor() {
    /** @type {Map<string, import('child_process').ChildProcess>} */
    this._processes = new Map();
  }

  /**
   * プロセスを起動する
   * @param {string} id     - プロセス識別子
   * @param {string[]} args - claude CLI に渡す引数
   * @returns {import('child_process').ChildProcess}
   */
  spawn(id, args) {
    if (this._processes.has(id)) {
      throw new Error(`Process '${id}' is already running`);
    }

    const proc = spawn('claude', args, {
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    this._processes.set(id, proc);

    proc.on('exit', (code, signal) => {
      this._processes.delete(id);
    });

    return proc;
  }

  /**
   * プロセスを停止する
   * @param {string} id
   * @throws {Error} プロセスが見つからない場合
   */
  kill(id) {
    const proc = this._processes.get(id);
    if (!proc) {
      throw new Error(`Process '${id}' not found`);
    }
    proc.kill('SIGTERM');
    this._processes.delete(id);
  }

  /**
   * プロセスの stdin にメッセージを送る
   * @param {string} id
   * @param {string} message
   */
  send(id, message) {
    const proc = this._processes.get(id);
    if (!proc) {
      throw new Error(`Process '${id}' not found`);
    }
    proc.stdin.write(message + '\n');
  }

  /**
   * プロセスを取得する
   * @param {string} id
   * @returns {import('child_process').ChildProcess | undefined}
   */
  getProcess(id) {
    return this._processes.get(id);
  }

  /**
   * 全プロセス一覧を返す
   * @returns {string[]} プロセスIDの配列
   */
  listProcesses() {
    return Array.from(this._processes.keys());
  }

  /**
   * 全プロセスを停止する（シャットダウン時）
   */
  killAll() {
    for (const id of this._processes.keys()) {
      this.kill(id);
    }
  }
}

module.exports = { ProcessManager };
