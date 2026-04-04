import { create } from 'zustand'

export const NAVI_CONFIG = {
  rockman: {
    color: '#4A90D9',
    emoji: '(・ω・)ノ',
    label: 'ロックマン',
  },
  roll: {
    color: '#E8559A',
    emoji: '(≧◡≦)',
    label: 'ロール',
  },
  blues: {
    color: '#CC1100',
    emoji: '(-_-)',
    label: 'ブルース',
  },
  gutsman: {
    color: '#D4872C',
    emoji: "(ง'̀-'́)ง",
    label: 'ガッツマン',
  },
  forte: {
    color: '#550099',
    emoji: '(¬ω¬)',
    label: 'フォルテ',
  },
  glide: {
    color: '#00AACC',
    emoji: '(^-^)/',
    label: 'グライド',
  },
  numberman: {
    color: '#CC8800',
    emoji: '(°▽°)',
    label: 'ナンバーマン',
  },
  searchman: {
    color: '#2D7D2D',
    emoji: '(ó_ò)',
    label: 'サーチマン',
  },
  kernel: {
    color: '#AA2222',
    emoji: '(•̀ω•́)',
    label: 'カーネル',
  },
  shadowman: {
    color: '#444466',
    emoji: '(ー_ー)',
    label: 'シャドーマン',
  },
}

export const useNaviStore = create((set, get) => ({
  // 現在のアクティブナビ
  activeNavi: 'rockman',

  // 会話メッセージ一覧
  messages: [],

  // アクティブツール（ToolIndicator用）
  activeTool: null,

  // WebSocket 接続状態
  wsConnected: false,

  // ナビ切替アニメーション中フラグ
  isSwitching: false,

  // ナビを切り替える
  switchNavi: (naviName) => {
    if (!NAVI_CONFIG[naviName]) return
    set({ isSwitching: true })
    setTimeout(() => {
      set({ activeNavi: naviName, isSwitching: false })
    }, 500)
  },

  // メッセージを追加する
  addMessage: (message) => {
    set((state) => ({
      messages: [
        ...state.messages,
        {
          id: Date.now() + Math.random(),
          timestamp: new Date().toISOString(),
          ...message,
        },
      ],
    }))
  },

  // ツール使用を設定する
  setActiveTool: (tool) => {
    set({ activeTool: tool })
    if (tool) {
      // 3秒後にクリア
      setTimeout(() => {
        if (get().activeTool === tool) {
          set({ activeTool: null })
        }
      }, 3000)
    }
  },

  setWsConnected: (connected) => set({ wsConnected: connected }),
}))
