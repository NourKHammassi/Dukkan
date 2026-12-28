# Dukkan — Deployment Guide

## Architecture

```
Vercel (free)          Railway
┌──────────┐    ┌─────────────────────┐
│  React   │───▶│  Dukkan.API (.NET)  │
│  client  │    │                     │
└──────────┘    │  PostgreSQL plugin  │
                └─────────────────────┘
```

---

## 1. Railway Setup (API + DB)

### a) Create project
1. https://railway.app → New Project → Deploy from GitHub repo
2. Add **PostgreSQL** plugin (click + → Database → PostgreSQL)

### b) Set environment variables
In the API service → Variables tab, add:

| Variable | Value |
|---|---|
| `ConnectionStrings__DefaultConnection` | `${{Postgres.DATABASE_URL}}` ← Railway auto-fills this |
| `Jwt__Secret` | Generate a 64-char random string |
| `Jwt__Issuer` | `dukkan-api` |
| `Jwt__Audience` | `dukkan-client` |
| `AllowedOrigins` | Your Vercel URL (e.g. `https://dukkan.vercel.app`) |
| `Cloudinary__CloudName` | Your cloud name |
| `Cloudinary__ApiKey` | Your API key |
| `Cloudinary__ApiSecret` | **Rotated** secret |
| `Stripe__SecretKey` | `sk_test_...` |
| `Stripe__PublishableKey` | `pk_test_...` |
| `Stripe__WebhookSecret` | From Stripe dashboard |
| `Stripe__FrontendUrl` | Your Vercel URL |
| `ASPNETCORE_ENVIRONMENT` | `Production` |

> **Note on ConnectionStrings:** Railway's Postgres plugin provides `DATABASE_URL` in the format
> `postgresql://user:pass@host:port/db`. ASP.NET Core expects Npgsql format. Use the reference variable
> `${{Postgres.DATABASE_URL}}` and Railway will inject it. If your code uses `GetConnectionString("DefaultConnection")`,
> set `ConnectionStrings__DefaultConnection` to: `Host=${{PGHOST}};Database=${{PGDATABASE}};Username=${{PGUSER}};Password=${{PGPASSWORD}};Port=${{PGPORT}}`

### c) Deploy
Railway auto-deploys on push to `main`. The `railway.toml` tells it to use the Dockerfile.

---

## 2. Vercel Setup (Frontend)

1. https://vercel.com → Import Git Repository → select Dukkan repo
2. Set **Root Directory** to `client`
3. Framework Preset: **Vite**
4. Environment variable:

| Variable | Value |
|---|---|
| `VITE_API_URL` | Your Railway API URL (e.g. `https://dukkan-api-production.up.railway.app/api`) |

5. Deploy

---

## 3. Local Dev with Docker

```bash
# Start API + Postgres
docker compose up --build

# In another terminal, start the React dev server
cd client
npm install
npm run dev
```

API: http://localhost:5000
Front: http://localhost:5173
Swagger: http://localhost:5000/swagger (only in Development mode)

---

## 4. EF Migrations on Railway

Railway runs the container, so migrations need to run on startup or via a one-off command.

**Option A — Auto-migrate on startup** (recommended for portfolio projects):
Add this to `Program.cs` before `app.Run()`:

```csharp
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    db.Database.Migrate();
}
```

**Option B — Manual via Railway CLI:**
```bash
railway run dotnet ef database update --project src/Dukkan.Infrastructure --startup-project src/Dukkan.API
```