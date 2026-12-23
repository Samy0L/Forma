-- Termenii de test, versiunea test-2, doar pentru forma-dev (text de test, deci nu e migrare).
-- Ce aduce: secțiunea „Conținut interzis și urmări”, cu suspendarea definitivă în loc de ștergere.
-- Adresa e fixată pe commit-ul ea40a55d911f505090ac34de580b226e915e50b0 (Etapa 7, pas 7.1), ca textul să nu se mai
-- schimbe sub aceeași versiune. Commit-ul e pe GitHub (ramura etapa-7).
-- Rulează în consola Supabase › SQL Editor.
--
-- Ce se schimbă în aplicație:
-- - linkurile spre Termeni (la creare cont, în Profil și „Deschide Termenii” din Comunitate) deschid test-2;
-- - conturile noi acceptă test-2;
-- - conturile existente NU trebuie să accepte din nou: acordul lor rămâne salvat pe test-1.
insert into public.legal_documents (kind, version, url)
values ('terms', 'test-2', 'https://github.com/Samy0L/Forma/blob/ea40a55d911f505090ac34de580b226e915e50b0/legal/test/termeni.md')
on conflict (kind, version) do nothing;

-- Verificare: trebuie să apară terms · test-2 cu adresa de mai sus.
select kind, version, url, published_at from public.current_legal_documents order by kind;

-- Ca să revii la test-1 (merge doar dacă nimeni n-a acceptat încă test-2; acordurile nu se pot
-- șterge, iar fiecare trimite la versiunea lui):
-- delete from public.legal_documents where kind = 'terms' and version = 'test-2';
