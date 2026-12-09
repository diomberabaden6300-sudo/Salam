# Afdal Boutique — starter application

PWA React + TypeScript, IndexedDB offline cache/outbox, Supabase Auth/Postgres/RLS.

## 1. Prerequisites
- Node.js 20+
- A Supabase project

## 2. Install
```bash
npm install
cp .env.example .env
```
Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` in `.env`.

## 3. Database
Run `supabase/schema.sql` in Supabase SQL Editor. Create the first user in Authentication > Users, then copy its UUID and run the owner-profile insert shown at the end of the SQL file. Create staff users in Supabase Auth and set their `profiles.role` to `cashier` or `seller` using the owner/admin SQL console.

## 4. Run
```bash
npm run dev
```
Build with `npm run build`.

## Important deployment/security notes
- Never put a Supabase `service_role` key in the browser. Use only the anon/publishable key.
- Disable public sign-ups in Supabase Auth after creating staff accounts, or restrict account creation to the owner through a trusted server-side function.
- The current offline queue stores product updates and sales locally. The sale RPC uses a stable event UUID to make replay idempotent and locks/checks stock on the server.
- This is a starter MVP, not yet a production-ready accounting system. Before live use, add server-side staff invitation/role management, full offline identity/session handling, conflict resolution for stock receipts, cash sessions, payment methods, customer/supplier ledgers, invoice numbering, audit logs, backups, and automated tests.
- Financial data is owner-only via RLS. Do not rely on hiding UI elements for security.
- PWA install requires HTTPS in production. Add branded 192px/512px icons before publishing.
