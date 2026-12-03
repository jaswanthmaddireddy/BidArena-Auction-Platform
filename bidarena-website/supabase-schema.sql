-- BidArena starter schema for Supabase/PostgreSQL.
-- Review and harden policies before public launch. Production bid finalization
-- should be performed atomically in a trusted database function or server.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Auction Player',
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.sports (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  slug text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  sport_id uuid references public.sports(id) on delete set null,
  name text not null,
  role text,
  country text,
  current_team text,
  image_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.historical_auctions (
  id uuid primary key default gen_random_uuid(),
  player_id uuid references public.players(id) on delete cascade,
  event_name text not null,
  season integer,
  transaction_type text not null default 'auction',
  sold_price numeric(18,2) not null check (sold_price >= 0),
  currency char(3) not null default 'INR',
  buyer text,
  source_url text not null,
  verified_at timestamptz,
  verification_status text not null default 'needs_review',
  created_at timestamptz not null default now()
);

create table if not exists public.items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete set null,
  name text not null,
  category text,
  description text,
  image_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.auctions (
  id uuid primary key default gen_random_uuid(),
  host_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  description text,
  auction_type text not null check (auction_type in ('sports','items','custom')),
  sport_id uuid references public.sports(id) on delete set null,
  status text not null default 'draft' check (status in ('draft','lobby','live','completed','cancelled')),
  visibility text not null default 'private' check (visibility in ('private','public')),
  invite_code text unique,
  currency char(3) not null default 'INR',
  team_budget numeric(18,2) not null default 10000000 check (team_budget >= 0),
  bid_increment numeric(18,2) not null default 100000 check (bid_increment > 0),
  lot_timer_seconds integer not null default 20 check (lot_timer_seconds between 5 and 600),
  current_lot_index integer not null default 0 check (current_lot_index >= 0),
  settings jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.auction_entries (
  id uuid primary key default gen_random_uuid(),
  auction_id uuid not null references public.auctions(id) on delete cascade,
  player_id uuid references public.players(id) on delete set null,
  item_id uuid references public.items(id) on delete set null,
  custom_name text,
  custom_description text,
  image_url text,
  base_price numeric(18,2) not null default 0 check (base_price >= 0),
  reserve_price numeric(18,2) check (reserve_price is null or reserve_price >= 0),
  display_order integer not null default 0,
  status text not null default 'pending' check (status in ('pending','active','sold','unsold','withdrawn')),
  winning_bid_id uuid,
  created_at timestamptz not null default now(),
  check (player_id is not null or item_id is not null or custom_name is not null)
);

create table if not exists public.auction_participants (
  id uuid primary key default gen_random_uuid(),
  auction_id uuid not null references public.auctions(id) on delete cascade,
  user_id uuid references auth.users(id) on delete cascade,
  team_name text not null,
  role text not null default 'bidder' check (role in ('host','bidder','spectator')),
  budget numeric(18,2) not null check (budget >= 0),
  spent numeric(18,2) not null default 0 check (spent >= 0 and spent <= budget),
  joined_at timestamptz not null default now(),
  unique (auction_id, user_id),
  unique (auction_id, team_name)
);

create table if not exists public.bids (
  id uuid primary key default gen_random_uuid(),
  auction_id uuid not null references public.auctions(id) on delete cascade,
  entry_id uuid not null references public.auction_entries(id) on delete cascade,
  participant_id uuid not null references public.auction_participants(id) on delete cascade,
  amount numeric(18,2) not null check (amount > 0),
  accepted boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.auction_results (
  id uuid primary key default gen_random_uuid(),
  auction_id uuid not null references public.auctions(id) on delete cascade,
  entry_id uuid not null references public.auction_entries(id) on delete cascade,
  winner_participant_id uuid references public.auction_participants(id) on delete set null,
  final_price numeric(18,2) not null default 0 check (final_price >= 0),
  outcome text not null check (outcome in ('sold','unsold','withdrawn')),
  finalized_at timestamptz not null default now(),
  unique (auction_id, entry_id)
);

create index if not exists auctions_host_idx on public.auctions(host_id, created_at desc);
create index if not exists auction_entries_order_idx on public.auction_entries(auction_id, display_order);
create index if not exists bids_auction_created_idx on public.bids(auction_id, created_at desc);
create index if not exists bids_entry_created_idx on public.bids(entry_id, created_at desc);
create index if not exists participants_auction_idx on public.auction_participants(auction_id);

alter table public.profiles enable row level security;
alter table public.sports enable row level security;
alter table public.players enable row level security;
alter table public.historical_auctions enable row level security;
alter table public.items enable row level security;
alter table public.auctions enable row level security;
alter table public.auction_entries enable row level security;
alter table public.auction_participants enable row level security;
alter table public.bids enable row level security;
alter table public.auction_results enable row level security;

-- Public read access for reference catalog; restrict writes to trusted admins in production.
create policy "sports readable by everyone" on public.sports for select using (true);
create policy "players readable by everyone" on public.players for select using (true);
create policy "historical records readable by everyone" on public.historical_auctions for select using (true);

create policy "users read own profile" on public.profiles for select to authenticated using (id = auth.uid());
create policy "users insert own profile" on public.profiles for insert to authenticated with check (id = auth.uid());
create policy "users update own profile" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

create policy "users read own items" on public.items for select to authenticated using (owner_id = auth.uid());
create policy "users create own items" on public.items for insert to authenticated with check (owner_id = auth.uid());
create policy "users update own items" on public.items for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "users delete own items" on public.items for delete to authenticated using (owner_id = auth.uid());

create policy "public auctions or host can read" on public.auctions for select to authenticated using (visibility = 'public' or host_id = auth.uid() or exists (select 1 from public.auction_participants p where p.auction_id = id and p.user_id = auth.uid()));
create policy "users create own auctions" on public.auctions for insert to authenticated with check (host_id = auth.uid());
create policy "host updates own auctions" on public.auctions for update to authenticated using (host_id = auth.uid()) with check (host_id = auth.uid());
create policy "host deletes own auctions" on public.auctions for delete to authenticated using (host_id = auth.uid());

create policy "auction entries readable by room members" on public.auction_entries for select to authenticated using (exists (select 1 from public.auctions a where a.id = auction_id and (a.visibility = 'public' or a.host_id = auth.uid() or exists (select 1 from public.auction_participants p where p.auction_id = a.id and p.user_id = auth.uid()))));
create policy "host manages auction entries" on public.auction_entries for all to authenticated using (exists (select 1 from public.auctions a where a.id = auction_id and a.host_id = auth.uid())) with check (exists (select 1 from public.auctions a where a.id = auction_id and a.host_id = auth.uid()));

create policy "participants readable by room members" on public.auction_participants for select to authenticated using (user_id = auth.uid() or exists (select 1 from public.auctions a where a.id = auction_id and (a.host_id = auth.uid() or a.visibility = 'public')) or exists (select 1 from public.auction_participants p where p.auction_id = auction_id and p.user_id = auth.uid()));
create policy "users join as themselves" on public.auction_participants for insert to authenticated with check (user_id = auth.uid());
create policy "participants update own row" on public.auction_participants for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "room members read bids" on public.bids for select to authenticated using (exists (select 1 from public.auction_participants p where p.id = participant_id and p.user_id = auth.uid()) or exists (select 1 from public.auctions a where a.id = auction_id and (a.host_id = auth.uid() or a.visibility = 'public')) or exists (select 1 from public.auction_participants p where p.auction_id = auction_id and p.user_id = auth.uid()));
-- Intentionally no client INSERT/UPDATE policy for bids. Add a trusted RPC/Edge Function
-- that locks the active auction/entry, checks membership/budget/increment, and inserts atomically.

create policy "room members read results" on public.auction_results for select to authenticated using (exists (select 1 from public.auctions a where a.id = auction_id and (a.host_id = auth.uid() or a.visibility = 'public')) or exists (select 1 from public.auction_participants p where p.auction_id = auction_id and p.user_id = auth.uid()));
-- Results should be written by a trusted finalization function, not directly by clients.

-- Add tables to Supabase Realtime publication in the dashboard if realtime subscriptions are desired.
-- Do not use a service_role key in browser code. Test RLS with separate non-admin accounts.
