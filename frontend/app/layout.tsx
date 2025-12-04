import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: 'Snippets - AI Text Summarizer',
  description: 'Create and manage text snippets with AI-generated summaries',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  )
}

