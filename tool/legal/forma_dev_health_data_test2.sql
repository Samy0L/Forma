-- Textul acordului „Datele de sănătate în cont”, versiunea test-2, doar pentru forma-dev (text de test, deci
-- nu e migrare). E secțiunea „Datele de sănătate” din Politica de confidențialitate de test, care numește acum
-- și datele de nutriție.
-- Adresa e fixată pe commit-ul ca122521f7cfe4eb4da6c1ff9dd0b63f54064d47 (Nutriție, pas 8), ca textul să nu se mai
-- schimbe sub aceeași versiune. Commit-ul e pe GitHub (ramura nutritie).
--
-- Ordinea:
--   1. Instalezi pe telefoanele de probă aplicația cu nutriția (APK-ul de pe ramura nutritie). Aplicația de dinainte
--      (v0.15.0) ar cere acordul pentru test-2 cu textul vechi, care nu numește nutriția.
--   2. Rulezi fișierul acesta în consola Supabase › SQL Editor.
--   3. Abia după, cu aprobare separată, se aplică migrarea 20270101100000_nutrition. Invers, un „da” dat pentru
--      test-1 ar acoperi și nutriția.
--
-- Ce se schimbă, pentru toate conturile care au spus „da” la test-1:
-- - datele de sănătate nu se mai sincronizează până răspund din nou (banner pe Azi; Profil › Acordurile tale);
-- - copia din cont și datele de pe telefon rămân; la „Nu accept”, copia din cont se șterge;
-- - un „nu” vechi rămâne „nu” și nu se cere din nou.
-- Între pasul 2 și 3, un „da” nou sincronizează planul și antrenamentele; nutriția rămâne pe telefon.
insert into public.legal_documents (kind, version, url)
values ('health_data', 'test-2',
  'https://github.com/Samy0L/Forma/blob/ca122521f7cfe4eb4da6c1ff9dd0b63f54064d47/legal/test/confidentialitate.md#sanatate')
on conflict (kind, version) do nothing;

-- Verificare: trebuie să apară health_data · test-2 cu adresa de mai sus.
select kind, version, url, published_at from public.current_legal_documents order by kind;

-- Ca să revii la test-1 (merge doar dacă nimeni n-a răspuns încă la test-2; acordurile nu se pot șterge, iar
-- fiecare trimite la versiunea lui):
-- delete from public.legal_documents where kind = 'health_data' and version = 'test-2';
