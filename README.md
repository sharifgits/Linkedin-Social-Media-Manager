# SocialAI Manager (LinkedIn)

LinkedIn account manager. **Ek Railway deploy** e shob: dashboard + REST API + **MCP server for Claude** + scheduler. **Instant post** + **scheduled post**, LinkedIn real API diye wired. Post lekha theke **auto design card image** toiri hoye image soho LinkedIn e post hoy — **10 ta ready template**, protibar 1ta beche nao (ba auto-rotate). Kono paid API lage na.

Netlify lage na — dashboard backend thekei serve hoy, tai OAuth redirect same origin e perfect kaj kore.

## Architecture

```
Browser (dashboard)  ─┐
                      ├──>  Railway (ekta process)
Claude (MCP/SSE)     ─┘        ├─ Dashboard      /            (static)
                              ├─ REST API       /api/*
                              ├─ OAuth          /oauth/*
                              ├─ MCP over SSE   /mcp/sse
                              ├─ Health         /health
                              └─ Scheduler      node-cron (proti minute)
                                      │
                                      └──> Supabase (Postgres): accounts, scheduled_posts
```

---

## Deploy (GitHub → Railway)

### 1. Supabase
1. supabase.com e free project banao
2. SQL Editor e `supabase-schema.sql` paste kore Run (eta tables + `post-cards` storage bucket duitoi banabe)
3. Settings → API theke nao: `Project URL` + `service_role` key

> Design card: post lekha theke ekta PNG card auto toiri hoy, `post-cards` bucket e (public) upload hoy, tarpor LinkedIn e image post hoy. Bucket public na hole LinkedIn image fetch korte parbe na.

### 2. LinkedIn app
1. linkedin.com/developers e app banao
2. Products add koro: **Sign In with LinkedIn using OpenID Connect** + **Share on LinkedIn**
3. Redirect URL dao: `https://YOUR-RAILWAY-URL/oauth/linkedin/callback`
4. Client ID + Secret copy koro

### 3. GitHub e push
Ei folder ta (backend) ekta repo te push koro:
```bash
git init
git add .
git commit -m "social mcp manager"
git branch -M main
git remote add origin https://github.com/YOUR/REPO.git
git push -u origin main
```

### 4. Railway
1. railway.app → New Project → **Deploy from GitHub repo** → ei repo select koro
2. Settings → Networking → **Generate Domain** (ei ta tomar PUBLIC_BACKEND_URL)
3. Variables e boshao (`.env.example` dekho):
   - `SUPABASE_URL`, `SUPABASE_SERVICE_KEY`
   - `LINKEDIN_CLIENT_ID`, `LINKEDIN_CLIENT_SECRET`
   - `PUBLIC_BACKEND_URL` = generate kora domain (no trailing slash)
4. Deploy hole:
   - Dashboard: `https://YOUR-RAILWAY-URL/`
   - Health: `https://YOUR-RAILWAY-URL/health` → `{"ok":true}`

### 5. LinkedIn connect
Dashboard khule **+ LinkedIn** chap dao → consent → account add hoye jabe.

### 6. Claude MCP link
Claude → Settings → Connectors → Add custom connector → URL:
```
https://YOUR-RAILWAY-URL/mcp/sse
```
Tarpor bolo: *"list my accounts"*, *"post 'hello world' to my linkedin"*, *"schedule a post for tomorrow 10am"*.

---

## MCP tools
| Tool | Kaj |
|------|-----|
| `list_accounts` | Connected account list |
| `post_now` | Instant post |
| `schedule_post` | Future time e schedule |
| `list_scheduled` | scheduled/published/failed list |
| `cancel_scheduled` | Schedule cancel |

## Local run
```bash
cp .env.example .env   # values bhoro
npm install
npm start              # http://localhost:8080
```

> LinkedIn `w_member_social` scope full posting er jonno approval lagte pare. Prothome nijer account diye test koro.
