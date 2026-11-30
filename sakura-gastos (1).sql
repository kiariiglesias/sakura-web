-- =========================================================
-- SAKURA · Gastos + "¿Cómo nos conociste?"
-- Supabase › SQL Editor › New query › pegá TODO › Run
-- Se puede correr más de una vez sin problema.
-- =========================================================

-- 1) De dónde vino cada clienta
alter table turnos     add column if not exists origen text;
alter table alquileres add column if not exists origen text;
alter table ventas     add column if not exists origen text;

-- 2) Gastos del negocio
create table if not exists gastos (
  id        bigserial primary key,
  creado    timestamptz not null default now(),
  fecha     date not null default current_date,
  categoria text not null check (categoria in ('Publicidad', 'Compra de vestidos', 'Alquiler del local', 'Tintorería y arreglos', 'Otros')),
  monto     numeric not null default 0,
  nota      text
);
alter table gastos enable row level security;
drop policy if exists "admin gastos" on gastos;
create policy "admin gastos" on gastos for all using (es_admin()) with check (es_admin());
grant select, insert, update, delete on gastos to authenticated;
grant usage, select on all sequences in schema public to authenticated;

-- 3) Gastos en dólares (se guarda cuánto fue en US$ y a qué cotización se pasó a pesos)
alter table gastos add column if not exists moneda     text not null default 'ARS';
alter table gastos add column if not exists monto_usd  numeric;
alter table gastos add column if not exists cotizacion numeric;
alter table gastos add column if not exists tipo_dolar text;
