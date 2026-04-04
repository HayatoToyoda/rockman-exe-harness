import { useNaviStore, NAVI_CONFIG } from '../store/naviStore'

export default function NaviPanel() {
  const { activeNavi, isSwitching } = useNaviStore()
  const config = NAVI_CONFIG[activeNavi] ?? NAVI_CONFIG.rockman

  return (
    <div
      className={`navi-panel ${isSwitching ? 'navi-panel--switching' : ''}`}
      style={{ '--navi-color': config.color }}
    >
      {/* ドット絵プレースホルダー */}
      <div className="navi-sprite">
        <div className="navi-sprite__placeholder">
          <span className="navi-sprite__emoji">{config.emoji}</span>
        </div>
      </div>

      <div className="navi-info">
        <span className="navi-info__name" style={{ color: config.color }}>
          {config.label}
        </span>
        <span className="navi-info__id">{activeNavi}</span>
      </div>
    </div>
  )
}
