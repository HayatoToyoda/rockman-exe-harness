import './App.css'
import { useNaviStore } from './store/naviStore'
import { useWebSocket } from './hooks/useWebSocket'
import NaviPanel from './components/NaviPanel'
import ChatView from './components/ChatView'
import SummonPanel from './components/SummonPanel'
import ToolIndicator from './components/ToolIndicator'

export default function App() {
  // WebSocket接続を開始
  useWebSocket()

  const { wsConnected } = useNaviStore()

  return (
    <div className="app">
      <header className="app__header">
        <span className="app__title">Rockman.EXE Harness</span>
        <span
          className={`app__ws-badge ${
            wsConnected ? 'app__ws-badge--connected' : 'app__ws-badge--disconnected'
          }`}
        >
          {wsConnected ? 'WS: ONLINE' : 'WS: OFFLINE'}
        </span>
      </header>

      <aside className="app__sidebar">
        <NaviPanel />
        <SummonPanel />
      </aside>

      <main className="app__main">
        <ToolIndicator />
        <ChatView />
      </main>
    </div>
  )
}
