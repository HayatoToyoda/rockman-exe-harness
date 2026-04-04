import { useNaviStore, NAVI_CONFIG } from '../store/naviStore'

export default function ToolIndicator() {
  const { activeTool } = useNaviStore()

  if (!activeTool) return null

  const naviConfig = NAVI_CONFIG[activeTool.navi] ?? NAVI_CONFIG.rockman

  return (
    <div
      className="tool-indicator"
      style={{ '--navi-color': naviConfig.color }}
    >
      <div className="tool-indicator__bar">
        <span className="tool-indicator__icon">&#9881;</span>
        <span className="tool-indicator__navi" style={{ color: naviConfig.color }}>
          {naviConfig.label}
        </span>
        <span className="tool-indicator__sep">&#9658;</span>
        <span className="tool-indicator__name">{activeTool.name}</span>
        <span className="tool-indicator__anim">...</span>
      </div>
    </div>
  )
}
