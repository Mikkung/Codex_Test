# TikTok Knowledge Affiliate Automation System

A production-ready MVP for Thai TikTok educational affiliate content operations. It helps creators and teams manage content ideas, Thai script drafts, product mapping, production tasks, post scheduling, and manual performance analytics.

## Stack

- Next.js 14 App Router
- TypeScript
- Tailwind CSS
- Supabase PostgreSQL + Supabase Auth
- Supabase Row Level Security-ready schema
- Zod form validation
- Recharts for analytics charts
- Optional OpenAI API route for AI-assisted Thai scripts

## Features

- Dashboard metrics: ideas, scripts, production videos, posted videos, views, clicks, orders, commission, funnel, top videos, category/pillar performance.
- Content ideas CRUD with search/filter, script draft creation, and default production task creation.
- Script editor with hook, voice over, on-screen text, caption, CTA, sources, versioning, and fact-check notes.
- Affiliate product library with platform/category/active filtering.
- Product mapping between content ideas and products with placement type and warning for unmapped ideas.
- Kanban production board with quick status updates.
- Posting calendar/list for scheduled and posted videos.
- Manual analytics entry and charts for views, clicks, orders, commission, and completion rate by content pillar.
- AI Script Generator modal with safe mock fallback when `OPENAI_API_KEY` is missing.

## Quick start

```bash
npm install
cp .env.example .env.local
npm run dev
```

Open <http://localhost:3000>.

> In this environment, package installation may be blocked by registry policy. In a normal development machine, `npm install` installs the listed dependencies.

## Environment variables

Create `.env.local` from `.env.example`:

```bash
NEXT_PUBLIC_SUPABASE_URL=your-supabase-project-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-supabase-anon-key
OPENAI_API_KEY=optional-server-side-openai-key
```

Never commit `.env.local` or real keys. The `.gitignore` excludes local env files.

## Supabase setup

1. Create a Supabase project.
2. Open **SQL Editor**.
3. Run `supabase/schema.sql`.
   - Creates tables, enum types, foreign keys, indexes, updated-at triggers, auth profile trigger, RLS, basic authenticated-user policies, and seed MVP data.
4. Optionally run `supabase/seed.sql` later to refresh sample records.
5. In Supabase Auth, create at least one user.
6. Sign in at `/login` with the Supabase Auth email/password.

## Database notes

- Tables: `profiles`, `content_ideas`, `scripts`, `products`, `content_product_mappings`, `video_production_tasks`, `posts`, `analytics`.
- RLS is enabled on all application tables.
- Default policies allow authenticated users to select/insert/update/delete for the MVP. Tighten these policies later for multi-team workspaces or stricter role permissions.
- The `profiles` row is created automatically when a Supabase Auth user is created.

## AI script generation

The modal posts to `/api/ai-script`.

- With `OPENAI_API_KEY`: it calls OpenAI Chat Completions and requests a Thai TikTok script.
- Without `OPENAI_API_KEY`: it returns a mock script and the clear message `AI generation requires OPENAI_API_KEY.`

Policy guardrails are included in the prompt and mock output:

- No medical, financial, safety, or legal claims as absolute facts.
- Fact-check warning for sensitive domains.
- Soft affiliate CTA only.
- No fake urgency, fake discounts, or unsupported claims.

## Project structure

```text
app/                  Next.js App Router pages, server actions, and API route
components/           Reusable UI and domain components
lib/                  Types, validators, Supabase REST helper, queries, formatting
supabase/schema.sql   Full schema + RLS + seed data
supabase/seed.sql     Seed data only
```

## Useful commands

```bash
npm run dev        # start local development server
npm run lint       # run Next lint
npm run typecheck  # run TypeScript checks
npm run build      # production build
```

## Extending the MVP

Good next steps:

- Add workspace/team IDs to every table and scope RLS by workspace membership.
- Add role-based RLS policies for admin/editor/viewer.
- Add edit forms for existing records on dedicated detail pages.
- Add import/export for analytics CSV from TikTok Shop or affiliate platforms.
- Store generated AI outputs as scripts directly from the modal.
- Add thumbnail uploads with Supabase Storage.
