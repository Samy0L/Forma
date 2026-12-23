-- Doar pentru serverul local (supabase db reset); nu ajunge în cloud.
-- Documentele legale de TEST (legal/test/, marcate „TEST · nu pentru publicare”), ca să se poată
-- crea conturi. În cloud, versiunile reale ale Termenilor și Politicii se adaugă din consolă,
-- după ce sunt scrise; versiunile de test se pot folosi doar pe proiectul de dezvoltare.
insert into public.legal_documents (kind, version, url, published_at) values
  ('terms', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/termeni.md', now() - interval '1 day'),
  ('privacy', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md', now() - interval '1 day'),
  ('health_data', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md#sanatate', now() - interval '1 day'),
  ('analytics', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md#statistici', now() - interval '1 day'),
  ('marketing', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md#noutati', now() - interval '1 day'),
  -- Etapa 7: acordul „Recunoaștere aparate în cloud” (secțiunea din Politica de test).
  ('equipment_recognition', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-7/legal/test/confidentialitate.md#recunoasterea-aparatelor', now() - interval '1 day');

-- Grupurile de test (pasul 10): Cluj-Napoca, ca să se poată încerca Comunitatea pe serverul local.
-- Direct în tabelă, fără rând în jurnalul de administrare (în cloud: private.create_groups_for).
insert into public.groups (area_id, kind)
select l.group_area_id, k from public.localities l, unnest(enum_range(null::public.group_kind)) as k
where l.siruta = 54984;
