# BidArena — All-in-One Auction Platform

An original, responsive auction-game website starter inspired by common auction-game workflows. It is not a copy of PlayAuctionGame.

## Run it now

1. Extract the ZIP file.
2. Open `index.html` in Chrome, Edge, or Firefox. No build tools are needed for the local demo.
3. Try the Overview, Sports Player Library, Items Auction, Custom Auction Studio, My Auctions, and Results & History pages.
4. Create auctions, add/edit lots, place simulated bids, sell/skip lots, duplicate or delete auctions, and export results as CSV.

The demo persists data to `localStorage` in the current browser. This makes it easy to explore and learn from, but it is **not** shared across browsers or devices.

## What's included

- Responsive desktop/mobile layout and original BidArena branding.
- Expanded starter player library with 100+ names across cricket, football, basketball, kabaddi, tennis, badminton, Formula 1, hockey, volleyball, and other sports. This is a curated starter catalogue, not literally every active or historical player.
- Official IPL auction source links for several historical sold prices.
- Clear separation of historical prices from game base prices and current bids.
- Item lots and user-created custom lots.
- Create/edit/duplicate/delete auction workflows.
- Local simulated bidding, budgets, sold/unsold lots, result history and CSV export.
- SQL schema starter for Supabase (`supabase-schema.sql`).

## Important limitations

This download is a **functional local demo and database starter**, not a fully deployed production multiplayer service. Real cross-device multiplayer and accounts require a Supabase project, credentials, authentication configuration, database policies, and secure server-side bid handling. The SQL file is a starter schema and must be tested and hardened before public use. The browser demo's bids are simulated and must not be used for real-money transactions.

## Online backend setup (next development step)

1. Create a project at https://supabase.com.
2. Open the Supabase SQL Editor and run `supabase-schema.sql`.
3. Enable an authentication method (email/password or magic link) and set the redirect URLs.
4. Connect the frontend using the Supabase project URL and anon/publishable key. Never place a service-role key in browser code.
5. Implement and test authenticated CRUD, realtime subscriptions, and transactional bid acceptance through a server-side function or database function. Do not trust a client-provided bid amount, timer, winner, or budget.
6. Deploy the frontend (for example, with Vercel) and test with at least two independent accounts/devices.

## Historical price data

The seed player data is intentionally small. The following example records are linked to official IPL auction pages:

- Rishabh Pant — IPL 2025 auction, ₹27 crore: https://www.iplt20.com/auction/2025/sold
- Shreyas Iyer — IPL 2025 auction, ₹26.75 crore: https://www.iplt20.com/auction/2025/sold
- Cameron Green — IPL 2026 auction, ₹25.2 crore: https://www.iplt20.com/auction/2026/sold
- Matheesha Pathirana — IPL 2026 auction, ₹18 crore: https://www.iplt20.com/auction/2026/sold

Prices can be updated or corrected by official sources. Historical auction prices are not available for every sport; the app labels those as unavailable instead of inventing a price. User-entered historical prices are unverified unless checked against a trustworthy source.

## Project files

- `index.html` — complete local demo UI and interactions.
- `supabase-schema.sql` — initial relational schema and basic row-level security policies.
- `data/player-library.json` — starter player records with historical source links.
