-- Termenii de test, versiunea test-2, doar pentru forma-dev (text de test, deci nu e migrare).
-- Ce aduce: secțiunea „Conținut interzis și urmări”, cu suspendarea permanentă în loc de ștergere.
-- Adresa e fixată pe tag-ul v0.6.0, ca textul să nu se mai schimbe sub aceeași versiune:
-- rulează fișierul DUPĂ ce tag-ul v0.6.0 e pe GitHub.
-- Rulează în consola Supabase › SQL Editor.
--
-- Ce se schimbă în aplicație:
-- - linkurile spre Termeni (la creare cont, în Profil și „Deschide Termenii” din Comunitate) deschid test-2;
-- - conturile noi acceptă test-2;
-- - conturile existente NU trebuie să accepte din nou: acordul lor rămâne salvat pe test-1.
insert into public.legal_documents (kind, version, url)
values ('terms', 'test-2', 'https://github.com/Samy0L/Forma/blob/v0.6.0/legal/test/termeni.md')
on conflict (kind, version) do nothing;

-- Verificare: trebuie să apară terms · test-2 cu adresa de mai sus.
select kind, version, url, published_at from public.current_legal_documents order by kind;

-- Ca să revii la test-1 (merge doar dacă nimeni n-a acceptat încă test-2; acordurile nu se pot
-- șterge, iar fiecare trimite la versiunea lui):
-- delete from public.legal_documents where kind = 'terms' and version = 'test-2';
