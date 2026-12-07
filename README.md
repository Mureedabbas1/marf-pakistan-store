# MARF PAKISTAN — Storefront

Independent MARF Pakistan storefront built with static HTML/CSS/JavaScript and a Supabase-backed product catalogue and Cash-on-Delivery order flow.

## Current features
- Responsive black and champagne-gold storefront with editorial collection previews
- Live product catalogue, product details, stock-aware cart and checkout on `products.html`
- Cash-on-Delivery order submission through the Supabase `place_order` RPC
- Customer accounts and MARF loyalty points
- Admin page for managing products and orders (requires an authorized Supabase user)
- Shipping, returns, privacy, terms, contact and help pages
- Mobile navigation, reduced-motion support and cookie-consent controls

## Important setup and operating notes
- The homepage's editorial preview cards are not live inventory; customers are directed to the live catalogue before placing an order.
- The checkout uses the public Supabase publishable key in the browser. Access control must be enforced by Supabase RLS and the database RPC; never place a service-role key in client-side code.
- Apply the SQL migrations in `supabase/migrations/` to the configured Supabase project before relying on checkout, customer accounts or loyalty rewards.
- Create an authorized admin user and configure the admin allowlist in Supabase before using `admin.html`.
- Keep product prices, stock quantities, delivery settings and policies accurate in the database and storefront before accepting orders.
- COD orders are requests for delivery confirmation; no online card payment is collected by this storefront.

## Run locally
Open `index.html` through a local static server. The Supabase-backed catalogue, customer account and checkout features require internet access and a correctly configured Supabase project.

## GitHub Pages
Repository Settings → Pages → Deploy from a branch → `main` → `/ (root)` → Save.
