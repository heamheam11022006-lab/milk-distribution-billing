# Milk Distribution Pro — starter web app

A responsive React + Vite starter for online dairy wholesale delivery billing. It includes a demo preview and optional Supabase cloud database/auth integration.

## Run locally
1. Install Node.js 20+.
2. In this folder run `npm install`.
3. Run `npm run dev` and open the local URL printed by Vite.
4. Without Supabase credentials, the app opens in demo mode. Demo changes are held in browser memory and are NOT permanent.

## Connect the online database
1. Create a Supabase project.
2. In Supabase SQL Editor, run all of `schema.sql`.
3. Copy `.env.example` to `.env` and fill in your Project URL and anon/public key.
4. Run `npm run dev` again. Login is enabled.
5. In Supabase Authentication, create the owner account and up to four staff accounts. The current starter profile trigger assigns new accounts `billing_staff`; change the owner's `profiles.role` to `owner` in the Table Editor.
6. Deploy the app to a static host (for example Vercel or Netlify) and add the same environment variables in the host settings. Use HTTPS and never put the Supabase service-role key in frontend code.

## Important before live business use
- The current UI is a functional starter/demo, not a production-ready accounting system. Demo mode is not persistent.
- Apply strict role-based RLS policies before inviting staff. The included authenticated-team policy is a starter baseline and currently permits authenticated team members to access all rows; it is not sufficient for fine-grained production permissions.
- For production, implement atomic database functions (RPC) for bill creation, stock deduction, shop balance updates and payment posting. The starter UI currently submits these as separate operations, so do not use it for live financial records until this is hardened.
- Add individual shop price overrides using `shop_product_prices`; the schema is ready, while the UI editor is a next development step.
- Add invoice numbering/print layout, payment collection entry, stock purchase/returns, backup schedule and audit-log triggers before launch.
- Configure Supabase backups and test restore. Cloud database storage alone is not a backup strategy.

## Current modules
Dashboard, delivery billing, shops, products/categories, stock view, account summary, reports, user-management guidance, bilingual labels, A4/browser print foundation and responsive mobile layout.

## Install on Android Chrome (PWA)
1. Deploy the built app to an HTTPS address (Vercel or Netlify).
2. Open that website in Chrome on your Android phone.
3. Tap Chrome menu (⋮) → **Install app** or **Add to Home screen**.
4. Open the Milk Pro icon from your home screen. It opens in an app-like full-screen window.

The PWA manifest, app icons and service worker are included. The service worker caches the app shell for faster repeat opening and a basic offline fallback. **It does not make billing data available offline or replace the cloud database.** Connect Supabase and deploy with HTTPS before real use. Never use demo mode for actual financial records.
