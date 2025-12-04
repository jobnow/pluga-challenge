'use client'

import { useState, useEffect } from 'react'

interface Snippet {
  id: number
  text: string
  summary: string
}

const API_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000'

export default function Home() {
  const [text, setText] = useState('')
  const [snippets, setSnippets] = useState<Snippet[]>([])
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [loadingSnippets, setLoadingSnippets] = useState(true)

  useEffect(() => {
    fetchSnippets()
  }, [])

  const fetchSnippets = async () => {
    try {
      setLoadingSnippets(true)
      const response = await fetch(`${API_URL}/snippets`)
      if (!response.ok) {
        throw new Error('Failed to fetch snippets')
      }
      const data = await response.json()
      setSnippets(data)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'An error occurred')
    } finally {
      setLoadingSnippets(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!text.trim()) {
      setError('Please enter some text')
      return
    }

    setLoading(true)
    setError(null)

    try {
      const response = await fetch(`${API_URL}/snippets`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          text: text.trim(),
        }),
      })

      if (!response.ok) {
        const errorData = await response.json()
        throw new Error(errorData.error || 'Failed to create snippet')
      }

      const newSnippet = await response.json()
      setSnippets([newSnippet, ...snippets])
      setText('')
    } catch (err) {
      setError(err instanceof Error ? err.message : 'An error occurred')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="container">
      <div className="header">
        <h1>📝 Snippets</h1>
        <p>AI-powered text summarization tool</p>
      </div>

      <div className="card">
        <h2 style={{ marginBottom: '1.5rem', color: '#333' }}>
          Create New Snippet
        </h2>
        {error && <div className="error">{error}</div>}
        <form onSubmit={handleSubmit}>
          <div className="form-group">
            <label htmlFor="text">Paste your text here:</label>
            <textarea
              id="text"
              value={text}
              onChange={(e) => setText(e.target.value)}
              placeholder="Enter or paste your text content here..."
              disabled={loading}
            />
          </div>
          <button
            type="submit"
            className="button"
            disabled={loading || !text.trim()}
          >
            {loading ? 'Generating Summary...' : 'Generate Summary'}
          </button>
        </form>
      </div>

      <div className="card">
        <h2 style={{ marginBottom: '1.5rem', color: '#333' }}>
          Your Snippets
        </h2>
        {loadingSnippets ? (
          <div className="loading">Loading snippets...</div>
        ) : snippets.length === 0 ? (
          <div className="empty-state">
            <h3>No snippets yet</h3>
            <p>Create your first snippet above to get started!</p>
          </div>
        ) : (
          <div className="snippets-list">
            {snippets.map((snippet) => (
              <div key={snippet.id} className="snippet-item">
                <h3>Snippet #{snippet.id}</h3>
                <div className="snippet-text">{snippet.text}</div>
                <div className="snippet-summary">
                  <strong>Summary:</strong> {snippet.summary}
                </div>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  )
}

