-- Doar pentru serverul local (supabase db reset); nu ajunge în cloud.
-- Documente de probă, ca să se poată crea conturi local. În cloud, versiunile reale ale
-- Termenilor și Politicii se adaugă din consolă, după ce sunt scrise.
insert into public.legal_documents (kind, version, url, published_at) values
  ('terms', '0-local', 'https://forma.invalid/termeni', now() - interval '1 day'),
  ('privacy', '0-local', 'https://forma.invalid/confidentialitate', now() - interval '1 day'),
  ('health_data', '0-local', 'https://forma.invalid/confidentialitate#sanatate', now() - interval '1 day'),
  ('analytics', '0-local', 'https://forma.invalid/confidentialitate#statistici', now() - interval '1 day'),
  ('marketing', '0-local', 'https://forma.invalid/confidentialitate#promotii', now() - interval '1 day');
