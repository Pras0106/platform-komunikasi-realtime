# Platform Komunikasi Real-Time & Kolaborasi Tim

Monorepo terintegrasi (mirip gabungan **Slack + Linear + Notion**) yang menggabungkan ketahanan koneksi **Erlang/OTP (BEAM) & Elixir Phoenix**, manajemen proyek/tiket & billing **Ruby on Rails**, UI kolaboratif **TypeScript + React + Tailwind CSS**, dan **PostgreSQL 16**.

## Demonstrasi


https://github.com/user-attachments/assets/6c08208c-584f-4e5b-a082-4f58153f90d1



---

## Arsitektur Ekosistem

```text
+-----------------------------------+
|   TypeScript Workspace UI (:5173) |
|   React + Vite + Tailwind CSS     |
+--------+-----------------+--------+
         |                 |
         | WS (/socket)    | REST (/api/v1/*)
         v                 v
+-----------------+   +-------------------+
| Elixir/Phoenix  |<--+ Ruby on Rails 7.1 |
| BEAM/OTP (:4000)|   | API & Billing     |
| - Channels      |   | (:3000)           |
| - Presence      |   +---------+---------+
| - RateLimiter   |             |
| - DocumentServer|             |
+--------+--------+             |
         |                      |
         v                      v
+-----------------------------------------+
|       PostgreSQL 16 (:5432)             |
|  - collab_phoenix_dev (Ecto)            |
|  - collab_rails_dev   (ActiveRecord)    |
+-----------------------------------------+
```

### Struktur Monorepo
- `docker-compose.yml` — PostgreSQL 16 + skrip init `docker/postgres/init-databases.sql` (membuat 2 database terpisah).
- `realtime-chat-phoenix/` — Elixir 1.16+ / Phoenix 1.7+ (`:4000`) dengan OTP `Supervisor` tree, `RateLimiter` GenServer, `DocumentServer` (`DynamicSupervisor` + `GenServer`), `Phoenix.Presence`, WebSocket Channels (`room:*`, `workspace:*`, `doc:*`), dan webhook internal `POST /api/internal/events`.
- `pm-billing-rails/` — Ruby 3.3+ / Rails 7.1+ API (`:3000`) dengan Shared HS256 JWT Auth (`SHARED_AUTH_SECRET`), CRUD Projects & Kanban Tasks, Subscription & Invoices (`FREE` | `PRO` | `ENTERPRISE`), serta webhook otomatis ke Phoenix saat status tiket berpindah.
- `workspace-ui-ts/` — TypeScript 5+ / React / Vite (`:5173`) dengan Demo User Switcher, Real-Time Chat + Typing Indicator + Online Presence, Kanban Board (*drag-and-drop*), Billing & Subscription, dan Rich-Text Collaborative Editor.

---

## Prasyarat Sistem
- **Docker & Docker Compose** (untuk PostgreSQL 16)
- **Elixir 1.16+** & **Erlang/OTP 26+**
- **Ruby 3.3+** & **Bundler**
- **Node.js 20+** & **npm**

---

## Panduan Menjalankan (Runbook)

### 1. Siapkan Environment & Jalankan PostgreSQL 16
```bash
cp .env.example .env
docker compose up -d postgres
```
Pastikan status container `healthy`:
```bash
docker compose ps
```

### 2. Jalankan Elixir / Phoenix Real-Time Engine (`:4000`)
```bash
cd realtime-chat-phoenix
mix deps.get
mix ecto.migrate
mix run priv/repo/seeds.exs
mix phx.server
```

### 3. Jalankan Ruby on Rails API (`:3000`)
Buka terminal baru:
```bash
cd pm-billing-rails
bundle install
bundle exec rails db:migrate
bundle exec rails db:seed
bundle exec rails server -p 3000
```

### 4. Jalankan TypeScript Workspace UI (`:5173`)
Buka terminal baru:
```bash
cd workspace-ui-ts
npm install
npm run dev
```

Buka browser ke **`http://localhost:5173`**.

---

## Akun Demo (Seed Data)
- **Workspace:** `Acme Dev` (`PRO`)
- **Owner:** `budi@acme.dev` / `password123`
- **Member:** `sari@acme.dev` / `password123`

Anda juga dapat menggunakan tombol **Demo User Switcher** di halaman login maupun di bagian bawah sidebar untuk berpindah user secara instan.

---

## Menjalankan Pengujian (Tests)

### Elixir / Phoenix (`ExUnit`)
```bash
cd realtime-chat-phoenix
mix test
```

### Ruby on Rails (`Minitest`)
```bash
cd pm-billing-rails
bundle exec rails test
```

### TypeScript UI (`tsc` & Vite Build)
```bash
cd workspace-ui-ts
npm run build
```
