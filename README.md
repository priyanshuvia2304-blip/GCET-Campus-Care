# GCET CampusCare — College Grievance & Complaint Management System

A responsive web portal for **Galgotias College of Engineering & Technology (GCET)** built with HTML5, Tailwind CSS, Vanilla JavaScript, and a REST API backend supporting **Cloudflare Workers + D1** (for 24/7 cloud hosting) as well as a zero-dependency **Windows PowerShell local server** (`server.ps1`).

## Features
- **Student Portal**: Lodge grievances with auto-generated `GCET-2026-XXXX` ticket IDs, client-side photo compression, search/filter/sort tracking, status history timeline, and withdrawal of pending tickets.
- **Admin Dashboard**: KPI summary cards, category distribution analytics, department/category/status filtering, inline status updates, official resolution remarks, CSV export, and print/PDF report export (demo Admin PIN: `GCET2026`).
- **Flexible Persistence**: Automatically connects to `/api/complaints` (Cloudflare D1 in production or local JSON file DB via `server.ps1`), with seamless `localStorage` fallback when opened offline.

## Project Structure
- `public/index.html` — Frontend single-page application
- `src/worker.js` — Cloudflare Worker API + static asset handler
- `migrations/0001_init.sql` — Cloudflare D1 SQLite schema
- `wrangler.jsonc` — Cloudflare Workers & D1 configuration
- `package.json` — Scripts and Wrangler devDependency
- `server.ps1` & `start-server.bat` — Local Windows server (port `8080`)

## Deploy to Cloudflare Workers + D1
1. Create a D1 database named `gcet-campuscare-db` in the Cloudflare Dashboard.
2. Import this GitHub repository under **Workers & Pages → Create → Import a repository** (`npx wrangler deploy`).
3. Ensure the `DB` D1 binding is attached to `gcet-campuscare-db` in **Settings → Bindings**.
4. Add your custom domain (e.g., `gcetcampuscare.cv`) under **Settings → Domains & Routes → Add → Custom Domain**.

## Run Locally on Windows
Double-click `start-server.bat` (or run `server.ps1`) and open `http://127.0.0.1:8080`.
