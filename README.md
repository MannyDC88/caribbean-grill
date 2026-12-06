# Caribbean Grill & Taps — table ordering prototype

An interactive table-ordering prototype for a demo restaurant, **Caribbean Grill & Taps**. Guests browse a photo menu projected onto the table (or on any screen), build an order, and send it straight to their server. Servers see incoming orders and "call my server" requests on their phone.

> Caribbean Grill & Taps is a made-up restaurant. The menu and prices are sample content.

## What works today

- Table menu: 34 dishes and drinks in 7 sections, photos, badges (signature, spicy, vegetarian, new, smoked) and filters
- Order ticket with quantities, kitchen notes, tax and total
- "Call my server" button
- Server view (`#server`): incoming orders and calls, with Send to kitchen → Mark served
- Dark design on purpose: dark colors look best through a projector

Right now orders pass between browser tabs on the same device. The next step moves them to Supabase so they reach the server's own phone.

## Roadmap

1. **Live orders across devices** — Supabase table + Realtime; staff sign-in for the server view
2. **Phone alerts** — sound, vibration and a banner while the server view is open; later, Web Push (iPhone needs the page added to the home screen)
3. **Projected table** — short-throw projector + IR or depth-camera touch sensing
4. **Voice / AI ordering** — answer questions like "what's vegetarian?"
5. **POS integration** — Toast / Square

## Run it

It's a static page with no build step. Open `index.html` in a browser, or deploy the repo to Vercel as-is.

## Project layout

```
index.html          table menu + server view
img/                menu photos (640×480 or smaller)
supabase/schema.sql database tables and permissions (step 1)
PHOTO-CREDITS.md    where the photos come from
```

Built by Manny Del Castillo (MDC Solutions).
