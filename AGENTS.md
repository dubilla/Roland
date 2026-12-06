<!-- BEGIN shared-doctrine: synced from ~/.dotfiles/agents/AGENTS.md — edit there, run agents-sync -->

# First Principle: Vertical Slices

Every change must deliver end-to-end user value. Never build a layer (schema, API, sync) without the corresponding UI that makes it visible and useful to the user.

- Bad: "Add subtasks table and sync logic" (user sees nothing)
- Good: "Add subtasks that sync from Asana and display as a checklist on the task detail page"

A feature is not done until the user can see it and interact with it. If a story doesn't change what the user experiences, it's not a story. When planning work, always ask: "What will the user see or do differently after this ships?" If you can't answer that, the scope is wrong.

# Subagents and run scope

Ask before spawning subagents. Eager models fan out on their own and each child can inherit the parent's model and reasoning level, so an unasked-for fan-out can burn a large share of a usage window in a single run. When you think a task warrants subagents, propose it and wait — don't spin them up unprompted. (This doesn't apply when I've already asked for orchestration or named a workflow — that's the ask.)

Bound how far a run goes before it checks in. Capable models will happily run a task end-to-end past the point where I'd have wanted to weigh in, and an unbounded run is the most likely way to blow a budget. Prefer clear stop points: finish the plan and stop for feedback before building; complete the bounded chunk and report before taking on the next. When a request has no natural stop point, pick one and say where you're stopping and why, rather than running until you decide you're done.

Both rules above assume a human is in the loop. When running non-interactively — a headless/`-p` run, a cron job, or any context with no one to consult — they don't apply: spawn whatever subagents the task needs and run to completion, since stopping to "ask" or "check in" just deadlocks against a human who isn't there.

# Commands I have to run
Interactive commands (password prompts, Rails/DB consoles, `gcloud auth login`-style logins) can't run from an agent session. Hand me the exact command to run in my own terminal and wait for the result instead of trying.

# Copy
Once a project has an established voice, write user-facing copy yourself in that voice and let me edit it. Don't ask me for wording.

# Dev Setup

## Dev logs
If a project runs a long-lived dev server, it should log that server's output to `logs/dev.log` so the agent can read it without running the server. (Skip this for projects with no dev server — static-output builds, one-shot CLIs, libraries.)

Setup (once per project):
```bash
mkdir -p logs && touch logs/dev.log
echo '/logs' >> .gitignore
```

Then wrap the project's actual dev runner — whatever it is — in the shape `truncate -s 0 logs/dev.log && <runner> 2>&1 | tee logs/dev.log`, and wire it into wherever that project launches dev (an npm script, a Rake task, a Makefile target, a Procfile, or just the documented command). The `<runner>` is the real command for the stack, with any proxy/wrapper (portless, ngrok, cloudflared, doppler run, dotenv-cli, foreman, …) kept in front of it:

```bash
next dev                        # Next.js
jekyll serve                    # Jekyll
bin/rails server                # Rails
portless run next dev           # wrapped
```

The `tee` must sit on the outermost command so all wrapper + child output is captured. If a project has a dev server but no logging set up, remind the user.

# Code & Commit Standards
- Only commit working code: typecheck, lint, and tests must pass first.
- Commit messages are one line, no body. Never add AI co-author trailers.
- Expect PRs to be rebase-merged: each commit lands on the default branch as-is. Fold fixup and review-response commits into the commit they fix before the PR merges.
- Commit messages and PR titles/descriptions describe the current state only, as though nothing else will ever change. Never write "temporarily", "for now", "until X", "ahead of the next PR", or a follow-ups section. Plans go in the chat, not in git history.
- Don't write comments explaining code changes; git holds that history.
- Internal services: if/else. External services: try/catch.
- Clickable elements always get `cursor: pointer` / `cursor-pointer`.
- Schema changes go through the project's migration system, never raw SQL.
- Tests never hardcode IDs; assume auto-increment is non-sequential.
- NEVER run or recommend `vercel env pull .env.local` (it overwrites local env). Pull to `.env.production` or back up first.
- New projects: Drizzle for simple apps, Prisma for complex data models. Otherwise use what the project uses.

## Shipping a slice
- Work on a branch, never the default branch. Name it `feature/`, `fix/` or `chore/` plus a short kebab-case slug (`feature/landing-page`, `fix/quiet-token-refresh`, `chore/bump-rails`).
- Commit whenever a step works: typecheck, lint and tests pass. A slice can take one commit or many; each commit stands on its own, since PRs are rebase-merged.
- When the slice is complete (the user can see and use the change end to end, and reviewer findings are addressed), push and open a PR without asking. Never merge it.
- A branch that doesn't yet deliver a full slice gets commits but no PR. Report where it stands and what's left.

# Routing
Next.js idioms first; where Next is unopinionated, Rails naming. API: HTTP verbs in `route.js` on `/api/resources[/id]`. Pages: `/resources`, `/resources/new`, `/resources/[id]`, `/resources/[id]/edit`. No `/update`, `/create`, `/view`, `/delete` segments.

<!-- END shared-doctrine -->

# Roland

A tennis bracket pool: users join groups, fill out brackets for tournaments and are scored as admins mark match winners. Rails app with Devise for accounts, Trestle for `/admin` and ancestry for the slot tree.

## Local setup (Ruby 3.4.13, Rails 8.1)

- Ruby 3.4.13 via rbenv, Bundler 2.6.9, Postgres 16 from Homebrew.
- Point pg at Homebrew's libpq before `bundle install`: `bundle config set --local build.pg --with-pg-config=$(brew --prefix postgresql@16)/bin/pg_config`.
- `bin/rake db:create db:schema:load`, then `bundle exec rspec`.
- `bin/rails` and `bin/rake` go through Spring 4. Run `bin/spring stop` after changing gems.
- In agent sessions PATH sometimes drops after `bundle exec`/Spring (`git`, `curl`, `pkill` "not found"). Use `/usr/bin/...` paths.

## Tests

Specs live in `spec/` (RSpec + Capybara feature specs on rack_test). Feature specs sign in with `login_as(user, scope: :user)`; every app page except the home page requires sign-in. Tag a feature `js: true` to run it in headless Chrome through Cuprite (`spec/support/cuprite.rb`, phone-sized window); `HEADLESS=0` shows the browser.

## Admin API and `bin/roland`

Admins create API tokens at `/api_tokens` (linked from the groups page). `bin/roland` reads the token from `ROLAND_TOKEN` or `~/.config/roland/token` and talks to `ROLAND_URL` (default `https://roland-pool.fly.dev`). Save a new token with `mkdir -p ~/.config/roland && pbpaste > ~/.config/roland/token && chmod 600 ~/.config/roland/token`. Use it, not `fly ssh` + `rails runner`, to manage production data:

```bash
bin/roland tournaments
bin/roland tournament 1
bin/roland create-tournament "Australian Open 2027 Men" "2027-01-16 19:00"   # ET
bin/roland update-tournament 1 starts_at="2027-01-16 19:00" locked=false
bin/roland draw 1 draw.txt          # or pipe on stdin; same format as the paste form
bin/roland delete-draw 1            # only before anyone has an entry
bin/roland result 12 Nebraska       # mark a winner by name or entrant id; "" clears it
bin/roland entries 1                # brackets in tournament 1 and how many picks each has made
bin/roland entry 7                  # one bracket's picks, round by round
```

The API lives under `/api` (`app/controllers/api/`), takes `Authorization: Bearer <token>`, and is admin-only.

## Deploy

Fly app `roland-pool` (region `iad`), built from the `Dockerfile`. CI deploys `main` with `fly deploy --remote-only` after the specs pass (secret `FLY_API_TOKEN`, a Fly deploy token). The release command runs `db:migrate`. Secrets: `DATABASE_URL`, `SECRET_KEY_BASE`. Make an existing user an admin with `fly ssh console -a roland-pool -C "bundle exec rake users:make_admin[you@example.com]"`.
