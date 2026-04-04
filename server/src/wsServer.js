'use strict';

const { WebSocketServer } = require('ws');

const DEFAULT_PORT = 3000;

/**
 * WsServer: WebSocket サーバーを管理する
 *
 * UI（React）からの接続を受け付け、全クライアントにイベントをブロードキャストする。
 */
class WsServer {
  /**
   * @param {number} [port=3000]
   */
  constructor(port = DEFAULT_PORT) {
    this._port = port;
    /** @type {WebSocketServer | null} */
    this._wss = null;
  }

  /**
   * WebSocket サーバーを起動する
   * @returns {Promise<void>}
   */
  start() {
    return new Promise((resolve) => {
      this._wss = new WebSocketServer({ port: this._port });

      this._wss.on('listening', () => {
        console.log(`[WsServer] Listening on ws://localhost:${this._port}`);
        resolve();
      });

      this._wss.on('connection', (ws) => {
        console.log('[WsServer] Client connected');
        ws.on('close', () => {
          console.log('[WsServer] Client disconnected');
        });
        ws.on('error', (err) => {
          console.error('[WsServer] Client error:', err.message);
        });
      });

      this._wss.on('error', (err) => {
        console.error('[WsServer] Server error:', err.message);
      });
    });
  }

  /**
   * 全クライアントにイベントをブロードキャストする
   * @param {object} event
   */
  broadcast(event) {
    if (!this._wss) return;

    const data = JSON.stringify(event);
    for (const client of this._wss.clients) {
      if (client.readyState === client.OPEN) {
        client.send(data);
      }
    }
  }

  /**
   * WebSocket サーバーを停止する
   * @returns {Promise<void>}
   */
  stop() {
    return new Promise((resolve, reject) => {
      if (!this._wss) {
        resolve();
        return;
      }
      this._wss.close((err) => {
        if (err) reject(err);
        else resolve();
      });
    });
  }
}

module.exports = { WsServer };
