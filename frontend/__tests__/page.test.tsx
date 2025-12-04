import { render, screen, waitFor } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import Home from '../app/page'

// Mock fetch
global.fetch = jest.fn()

describe('Home Page', () => {
  beforeEach(() => {
    jest.clearAllMocks()
  })

  it('renders the header', () => {
    ;(fetch as jest.Mock).mockResolvedValueOnce({
      ok: true,
      json: async () => [],
    })

    render(<Home />)
    expect(screen.getByText('📝 Snippets')).toBeInTheDocument()
    expect(screen.getByText('AI-powered text summarization tool')).toBeInTheDocument()
  })

  it('displays empty state when no snippets', async () => {
    ;(fetch as jest.Mock).mockResolvedValueOnce({
      ok: true,
      json: async () => [],
    })

    render(<Home />)
    await waitFor(() => {
      expect(screen.getByText('No snippets yet')).toBeInTheDocument()
    })
  })

  it('displays snippets when available', async () => {
    const mockSnippets = [
      {
        id: 1,
        text: 'Test text',
        summary: 'Test summary',
      },
    ]

    ;(fetch as jest.Mock).mockResolvedValueOnce({
      ok: true,
      json: async () => mockSnippets,
    })

    render(<Home />)
    await waitFor(() => {
      expect(screen.getByText('Test text')).toBeInTheDocument()
      expect(screen.getByText(/Test summary/)).toBeInTheDocument()
    })
  })

  it('creates a new snippet on form submit', async () => {
    const user = userEvent.setup()

    ;(fetch as jest.Mock)
      .mockResolvedValueOnce({
        ok: true,
        json: async () => [],
      })
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          id: 1,
          text: 'New text',
          summary: 'New summary',
        }),
      })

    render(<Home />)

    const textarea = screen.getByPlaceholderText(/Enter or paste your text/)
    const submitButton = screen.getByText('Generate Summary')

    await user.type(textarea, 'New text')
    await user.click(submitButton)

    await waitFor(() => {
      expect(fetch).toHaveBeenCalledWith(
        expect.stringContaining('/snippets'),
        expect.objectContaining({
          method: 'POST',
          body: JSON.stringify({
            text: 'New text',
          }),
        })
      )
    })
  })
})

