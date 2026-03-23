# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Initial setup (install deps, generate Prisma client, run migrations)
npm run setup

# Development server (Turbopack)
npm run dev

# Build for production
npm run build

# Run all tests
npm test

# Run a single test file
npx vitest run src/lib/transform/__tests__/jsx-transformer.test.ts

# Lint
npm run lint

# Reset database
npm run db:reset

# Regenerate Prisma client after schema changes
npx prisma generate

# Run a new migration
npx prisma migrate dev
```

## Environment

- `.env` requires `ANTHROPIC_API_KEY` (optional — falls back to mock provider if absent)
- Database: SQLite at `prisma/dev.db` (auto-created on first migration)

## Architecture

UIGen is an AI-powered React component builder. Users describe components in a chat, Claude generates code using tool calls that mutate a **virtual file system** (in-memory only), and a live preview renders the result in an iframe.

### Request Flow

1. User prompt → `ChatInterface` → `POST /api/chat`
2. `/api/chat` streams a `streamText` response from Claude with two tools:
   - `str_replace_editor` (`src/lib/tools/str-replace.ts`) — creates/replaces file content
   - `file_manager` (`src/lib/tools/file-manager.ts`) — renames/deletes files
3. Tool results update `VirtualFileSystem` via `FileSystemContext`
4. `PreviewFrame` detects file changes → Babel-transpiles JSX (`src/lib/transform/jsx-transformer.ts`) → builds an import map (React/etc from CDN) → renders in a sandboxed iframe
5. On stream completion, if user is authenticated, the project (messages + file snapshot) is saved to SQLite via Prisma

### Key Modules

| Module | Path | Role |
|--------|------|------|
| Chat API route | `src/app/api/chat/route.ts` | AI streaming endpoint; owns tool definitions and project persistence |
| Virtual file system | `src/lib/file-system.ts` | In-memory file tree — no writes to disk |
| File system context | `src/lib/contexts/file-system-context.tsx` | React context wrapping VirtualFileSystem; drives re-renders |
| Chat context | `src/lib/contexts/chat-context.tsx` | Wraps Vercel AI SDK `useChat` hook |
| AI provider | `src/lib/provider.ts` | Returns real Anthropic model or mock depending on `ANTHROPIC_API_KEY` |
| System prompt | `src/lib/prompts/generation.tsx` | Instructs Claude how to generate/edit React components |
| JSX transformer | `src/lib/transform/jsx-transformer.ts` | Babel standalone transpilation for browser execution |
| Preview frame | `src/components/preview/PreviewFrame.tsx` | iframe renderer with import map for CDN dependencies |
| Auth | `src/lib/auth.ts` | JWT sessions (jose), 7-day expiry, stored in cookies |
| Server actions | `src/actions/` | signUp, signIn, signOut, getUser, create/get projects |
| Main layout | `src/app/main-content.tsx` | Resizable panel layout (chat | editor/preview) |

### Database Schema

Two models in `prisma/schema.prisma`:
- `User` — email + bcrypt-hashed password
- `Project` — belongs to User, stores name, serialized messages, and file system snapshot

### Tech Stack

- **Next.js 15** (App Router) + **React 19** + **TypeScript 5**
- **Vercel AI SDK** (`ai`, `@ai-sdk/anthropic`) for streaming
- **Prisma** + SQLite for persistence
- **Monaco Editor** for code editing
- **Babel Standalone** for in-browser JSX transpilation
- **Tailwind CSS v4** + **Radix UI** primitives + **shadcn/ui** components
- **Vitest** + **Testing Library** + **jsdom** for tests
