'use strict';

const { ProcessManager } = require('./src/ProcessManager');
const { HarnessSession } = require('./src/HarnessSession');
const { WsServer } = require('./src/wsServer');

async function main() {
  const port = parseInt(process.env.PORT || '3000', 10);
  const prompt = process.argv[2] || null;

  const wsServer = new WsServer(port);
  const processManager = new ProcessManager();

  await wsServer.start();

  const session = new HarnessSession(processManager, wsServer);

  // グレースフルシャットダウン
  const shutdown = async () => {
    console.log('\n[Harness] Shutting down...');
    session.stop();
    processManager.killAll();
    await wsServer.stop();
    process.exit(0);
  };

  process.on('SIGTERM', shutdown);
  process.on('SIGINT', shutdown);

  console.log('[Harness] Starting session...');
  session.start(prompt);
}

main().catch((err) => {
  console.error('[Harness] Fatal error:', err);
  process.exit(1);
});
