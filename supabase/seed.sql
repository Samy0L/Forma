-- Doar pentru serverul local (supabase db reset); nu ajunge în cloud.
-- Documentele legale de TEST (legal/test/, marcate „TEST · nu pentru publicare”), ca să se poată
-- crea conturi. În cloud, versiunile reale ale Termenilor și Politicii se adaugă din consolă,
-- după ce sunt scrise; versiunile de test se pot folosi doar pe proiectul de dezvoltare.
insert into public.legal_documents (kind, version, url, published_at) values
  ('terms', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/termeni.md', now() - interval '1 day'),
  ('privacy', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md', now() - interval '1 day'),
  ('health_data', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md#sanatate', now() - interval '1 day'),
  ('analytics', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md#statistici', now() - interval '1 day'),
  ('marketing', 'test-1', 'https://github.com/Samy0L/Forma/blob/etapa-5/legal/test/confidentialitate.md#noutati', now() - interval '1 day');
