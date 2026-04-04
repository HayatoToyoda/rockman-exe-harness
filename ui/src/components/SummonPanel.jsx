import { useNaviStore, NAVI_CONFIG } from '../store/naviStore'

export default function SummonPanel() {
  const { switchNavi, addMessage, activeNavi } = useNaviStore()

  const handleSummon = (naviKey) => {
    if (naviKey === activeNavi) return
    switchNavi(naviKey)
    addMessage({
      role: 'system',
      content: `/summon ${naviKey}`,
    })
  }

  return (
    <div className="summon-panel">
      <div className="summon-panel__title">ナビ召喚</div>
      <div className="summon-panel__grid">
        {Object.entries(NAVI_CONFIG).map(([key, config]) => (
          <button
            key={key}
            className={`summon-btn ${activeNavi === key ? 'summon-btn--active' : ''}`}
            style={{ '--navi-color': config.color }}
            onClick={() => handleSummon(key)}
            title={`/summon ${key}`}
          >
            <span className="summon-btn__emoji">{config.emoji}</span>
            <span className="summon-btn__label">{config.label}</span>
          </button>
        ))}
      </div>
    </div>
  )
}
