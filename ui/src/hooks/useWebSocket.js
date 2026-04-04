import { useEffect, useRef, useCallback } from 'react'
import { useNaviStore } from '../store/naviStore'

const WS_URL = 'ws://localhost:3000'
const RECONNECT_INTERVAL = 3000

export function useWebSocket() {
  const wsRef = useRef(null)
  const reconnectTimerRef = useRef(null)
  const { switchNavi, addMessage, setActiveTool, setWsConnected } = useNaviStore()

  const connect = useCallback(() => {
    // 既に接続済みならスキップ
    if (wsRef.current?.readyState === WebSocket.OPEN) return

    try {
      const ws = new WebSocket(WS_URL)
      wsRef.current = ws

      ws.onopen = () => {
        setWsConnected(true)
        if (reconnectTimerRef.current) {
          clearTimeout(reconnectTimerRef.current)
          reconnectTimerRef.current = null
        }
      }

      ws.onmessage = (event) => {
        let data
        try {
          data = JSON.parse(event.data)
        } catch {
          return
        }

        switch (data.type) {
          case 'navi_switch':
            if (data.navi) {
              switchNavi(data.navi)
              addMessage({
                role: 'system',
                content: `[ナビ切替: ${data.navi}]`,
                navi: data.navi,
              })
            }
            break

          case 'message':
            addMessage({
              role: data.role ?? 'navi',
              content: data.content ?? '',
              navi: data.navi,
            })
            break

          case 'tool_use':
            setActiveTool({
              name: data.tool_name ?? data.name ?? 'unknown',
              input: data.input,
              navi: data.navi,
            })
            addMessage({
              role: 'tool',
              content: data.tool_name ?? data.name ?? 'unknown',
              input: data.input,
              navi: data.navi,
            })
            break

          default:
            break
        }
      }

      ws.onerror = () => {
        // エラー時はクローズを待ってから再接続
      }

      ws.onclose = () => {
        setWsConnected(false)
        wsRef.current = null
        // 自動再接続
        reconnectTimerRef.current = setTimeout(connect, RECONNECT_INTERVAL)
      }
    } catch {
      // WebSocket 未対応環境への対策
      setWsConnected(false)
    }
  }, [switchNavi, addMessage, setActiveTool, setWsConnected])

  useEffect(() => {
    connect()
    return () => {
      if (reconnectTimerRef.current) {
        clearTimeout(reconnectTimerRef.current)
      }
      if (wsRef.current) {
        wsRef.current.onclose = null
        wsRef.current.close()
      }
    }
  }, [connect])
}
