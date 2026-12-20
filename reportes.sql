-- Ejecutar una vez en Supabase: SQL Editor > New query > Run
create table if not exists public.reportes(
  id bigint generated always as identity primary key,
  zona text not null check (char_length(zona) <= 60),
  tipo text not null check (tipo in ('mosq','inund','fiebre','resp','diar','polvo')),
  creado timestamptz not null default now()
);
alter table public.reportes enable row level security;
-- Cualquiera puede ENVIAR un reporte, pero nadie puede leer la tabla directamente.
create policy "insertar anonimo" on public.reportes for insert to anon with check (true);
grant insert on public.reportes to anon;
-- Solo se publica un resumen de los últimos 7 días y solo zonas con 3 o más reportes del mismo tipo.
create or replace view public.reportes_resumen as
  select zona, tipo, count(*)::int as n
  from public.reportes
  where creado > now() - interval '7 days'
  group by zona, tipo
  having count(*) >= 3;
grant select on public.reportes_resumen to anon;
