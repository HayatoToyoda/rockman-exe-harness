import { useEffect, useRef, useState } from 'react'
import { useNaviStore } from '../store/naviStore'
import ChatBubble from './ChatBubble'

export default function ChatView() {
  const { messages, addMessage, activeNavi } = useNaviStore()
  const [inputText, setInputText] = useState('')
  const bottomRef = useRef(null)

  // 新しいメッセージが来たら自動スクロール
  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [messages])

  const handleSubmit = (e) => {
    e.preventDefault()
    const text = inputText.trim()
    if (!text) return

    addMessage({
      role: 'user',
      content: text,
    })
    setInputText('')
  }

  return (
    <div className="chat-view">
      <div className="chat-view__messages">
        {messages.length === 0 ? (
          <div className="chat-view__empty">
            <p>ナビと会話を始めよう！</p>
          </div>
        ) : (
          messages.map((msg) => (
            <ChatBubble key={msg.id} message={msg} />
          ))
        )}
        <div ref={bottomRef} />
      </div>

      <form className="chat-view__form" onSubmit={handleSubmit}>
        <input
          className="chat-view__input"
          type="text"
          value={inputText}
          onChange={(e) => setInputText(e.target.value)}
          placeholder="メッセージを入力... (/summon [navi] でナビ召喚)"
        />
        <button className="chat-view__send" type="submit">
          送信
        </button>
      </form>
    </div>
  )
}
