-- AFDAL BOUTIQUE — Supabase schema. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;
create type public.app_role as enum ('owner','cashier','seller');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '',
 role public.app_role not null default 'seller',
 created_at timestamptz not null default now()
);
create table public.products (
 id uuid primary key,
 name text not null,
 category text not null default 'Divers',
 sku text not null default '',
 qty integer not null default 0 check(qty >= 0),
 purchase_price bigint not null default 0 check(purchase_price >= 0),
 sale_price bigint not null default 0 check(sale_price >= 0),
 updated_at timestamptz not null default now()
);
create table public.sales (
 id uuid primary key,
 product_id uuid references public.products(id),
 product_name text not null,
 quantity integer not null check(quantity > 0),
 unit_price bigint not null check(unit_price >= 0),
 unit_cost bigint not null check(unit_cost >= 0),
 customer_name text,
 sold_at timestamptz not null,
 created_by uuid not null references auth.users(id),
 created_at timestamptz not null default now()
);
create table public.expenses (
 id uuid primary key default gen_random_uuid(),
 description text not null,
 amount bigint not null check(amount > 0),
 spent_at timestamptz not null default now(),
 created_by uuid not null default auth.uid() references auth.users(id)
);
create table public.sync_events (
 id uuid primary key,
 event_type text not null,
 created_at timestamptz not null default now()
);
create or replace function public.current_role() returns public.app_role language sql stable security definer set search_path=public as $$ select role from public.profiles where id=auth.uid() $$;
create or replace function public.record_sale_offline(p_event_id uuid,p_payload jsonb) returns void language plpgsql security definer set search_path=public as $$
declare p public.products%rowtype; q integer;
begin
 if auth.uid() is null then raise exception 'Authentification requise'; end if;
 if public.current_role() not in ('owner','cashier','seller') then raise exception 'Accès refusé'; end if;
 if exists(select 1 from public.sync_events where id=p_event_id) then return; end if;
 q := (p_payload->>'quantity')::integer;
 select * into p from public.products where id=(p_payload->>'product_id')::uuid for update;
 if not found then raise exception 'Produit introuvable'; end if;
 if q<=0 or p.qty<q then raise exception 'Stock insuffisant'; end if;
 insert into public.sales(id,product_id,product_name,quantity,unit_price,unit_cost,customer_name,sold_at,created_by)
 values(p_event_id,p.id,p.name,q,p.sale_price,p.purchase_price,nullif(p_payload->>'customer_name',''),(p_payload->>'sold_at')::timestamptz,auth.uid());
 update public.products set qty=qty-q,updated_at=now() where id=p.id;
 insert into public.sync_events(id,event_type) values(p_event_id,'sale');
end; $$;
revoke all on function public.record_sale_offline(uuid,jsonb) from public;
grant execute on function public.record_sale_offline(uuid,jsonb) to authenticated;
alter table public.profiles enable row level security;
alter table public.products enable row level security;
alter table public.sales enable row level security;
alter table public.expenses enable row level security;
alter table public.sync_events enable row level security;
create policy "profile self or owner read" on public.profiles for select to authenticated using(id=auth.uid() or public.current_role()='owner');
create policy "owner manage profiles" on public.profiles for all to authenticated using(public.current_role()='owner') with check(public.current_role()='owner');
create policy "staff read products" on public.products for select to authenticated using(public.current_role() in ('owner','cashier','seller'));
create policy "owner and cashier manage products" on public.products for all to authenticated using(public.current_role() in ('owner','cashier')) with check(public.current_role() in ('owner','cashier'));
create policy "staff read sales" on public.sales for select to authenticated using(public.current_role() in ('owner','cashier','seller'));
create policy "owner only read expenses" on public.expenses for select to authenticated using(public.current_role()='owner');
create policy "owner only manage expenses" on public.expenses for insert to authenticated with check(public.current_role()='owner' and created_by=auth.uid());
create policy "owner read sync events" on public.sync_events for select to authenticated using(public.current_role()='owner');
-- IMPORTANT: Create the first auth user in Supabase Auth, then insert their owner profile manually:
-- insert into public.profiles(id,full_name,role) values ('AUTH-USER-UUID','Propriétaire','owner');
