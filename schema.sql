-- Таблица долгов. Каждая запись принадлежит одному пользователю.
create table if not exists public.debts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  dir text not null check (dir in ('in','out')),
  currency text not null default 'KZT' check (currency in ('KZT','USD','EUR','RUB')),
  amount numeric not null check (amount > 0),
  paid numeric not null default 0,
  created date default current_date,
  due date,
  note text not null default '',
  payments jsonb not null default '[]'::jsonb,
  closed boolean not null default false,
  inserted_at timestamptz not null default now()
);
alter table public.debts enable row level security;
drop policy if exists "own rows select" on public.debts;
drop policy if exists "own rows insert" on public.debts;
drop policy if exists "own rows update" on public.debts;
drop policy if exists "own rows delete" on public.debts;
create policy "own rows select" on public.debts for select using (auth.uid() = user_id);
create policy "own rows insert" on public.debts for insert with check (auth.uid() = user_id);
create policy "own rows update" on public.debts for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own rows delete" on public.debts for delete using (auth.uid() = user_id);
