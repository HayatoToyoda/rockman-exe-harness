import { getNaviConfig } from '../store/naviStore'

export default function ChatBubble({ message }) {
  const { role, content, navi, input } = message

  if (role === 'user') {
    return (
      <div className="bubble bubble--user">
        <div className="bubble__content bubble__content--user">{content}</div>
        <div className="bubble__label bubble__label--user">あなた</div>
      </div>
    )
  }

  if (role === 'system') {
    return (
      <div className="bubble bubble--system">
        <span>{content}</span>
      </div>
    )
  }

  // tool / navi / assistant — すべてナビ情報を使う
  const naviConfig = getNaviConfig(navi)

  if (role === 'tool') {
    return (
      <div className="bubble bubble--tool" style={{ '--navi-color': naviConfig.color }}>
        <div className="bubble__navi-head">
          <span className="bubble__emoji">{naviConfig.emoji}</span>
          <span className="bubble__navi-name" style={{ color: naviConfig.color }}>
            {naviConfig.label}
          </span>
        </div>
        <div className="bubble__content bubble__content--tool">
          <span className="tool-badge">TOOL</span>
          <code>{content}</code>
          {input && (
            <pre className="tool-input">{JSON.stringify(input, null, 2)}</pre>
          )}
        </div>
      </div>
    )
  }

  // navi / assistant
  return (
    <div className="bubble bubble--navi" style={{ '--navi-color': naviConfig.color }}>
      <div className="bubble__navi-head">
        <span className="bubble__emoji">{naviConfig.emoji}</span>
        <span className="bubble__navi-name" style={{ color: naviConfig.color }}>
          {naviConfig.label}
        </span>
      </div>
      <div className="bubble__content bubble__content--navi">{content}</div>
    </div>
  )
}
