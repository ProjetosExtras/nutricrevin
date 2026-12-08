-- Ajusta a tabela "etiquetas" para registrar cada geração de etiquetas.
-- Rode no Supabase: SQL Editor > New query > colar e executar.

alter table public.etiquetas
  add column if not exists nome text,
  add column if not exists marca text,
  add column if not exists lote text,
  add column if not exists data_manipulacao date,
  add column if not exists data_validade date,
  add column if not exists armazenamento text,
  add column if not exists quantidade_produto numeric,
  add column if not exists unidade text,
  add column if not exists qtd_etiquetas integer not null default 0,
  add column if not exists created_at timestamptz not null default now();

create index if not exists etiquetas_created_at_idx on public.etiquetas (created_at);

-- Permissões (RLS) para usuários logados lerem e gravarem etiquetas
alter table public.etiquetas enable row level security;

do $$
begin
  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'etiquetas' and policyname = 'etiquetas_select_auth') then
    create policy etiquetas_select_auth on public.etiquetas for select to authenticated using (true);
  end if;
  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'etiquetas' and policyname = 'etiquetas_insert_auth') then
    create policy etiquetas_insert_auth on public.etiquetas for insert to authenticated with check (true);
  end if;
end $$;

-- Recarrega o cache de schema da API
notify pgrst, 'reload schema';
