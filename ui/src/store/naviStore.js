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

/** ナビ設定を安全に取得する */
export function getNaviConfig(naviName) {
  return NAVI_CONFIG[naviName] ?? NAVI_CONFIG.rockman
}

let switchTimerId = null
let toolClearTimerId = null

export const useNaviStore = create((set, get) => ({
  activeNavi: 'rockman',
  messages: [],
  activeTool: null,
  wsConnected: false,
  isSwitching: false,

  switchNavi: (naviName) => {
    if (!NAVI_CONFIG[naviName]) return
    clearTimeout(switchTimerId)
    set({ isSwitching: true })
    switchTimerId = setTimeout(() => {
      set({ activeNavi: naviName, isSwitching: false })
    }, 500)
  },

  addMessage: (message) => {
    set((state) => ({
      messages: [
        ...state.messages,
        {
          id: `${Date.now()}-${Math.random().toString(36).slice(2)}`,
          timestamp: new Date().toISOString(),
          ...message,
        },
      ],
    }))
  },

  setActiveTool: (tool) => {
    clearTimeout(toolClearTimerId)
    set({ activeTool: tool })
    if (tool) {
      toolClearTimerId = setTimeout(() => {
        if (get().activeTool === tool) {
          set({ activeTool: null })
        }
      }, 3000)
    }
  },

  setWsConnected: (connected) => set({ wsConnected: connected }),
}))
