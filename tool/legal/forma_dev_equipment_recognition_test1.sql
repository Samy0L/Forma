-- Textul acordului „Recunoaștere aparate în cloud”, versiunea test-1, doar pentru forma-dev (text de test,
-- deci nu e migrare). E secțiunea „Recunoașterea aparatelor” din Politica de confidențialitate de test.
-- Adresa e fixată pe commit-ul 6e29336accc3830b6c5f19710cd747daa8267bf2 (Etapa 7, pas 7G), ca textul să nu se
-- mai schimbe sub aceeași versiune. Commit-ul e pe GitHub (ramura etapa-7, apoi main).
-- Rulează în consola Supabase › SQL Editor, după migrările Etapei 7.
--
-- Ce se schimbă în aplicație:
-- - la prima scanare, foaia de acord poate salva răspunsul (fără documentul ăsta, salvarea e refuzată
--   și scanarea rămâne pe alegerea din listă);
-- - „Detalii în Politica de confidențialitate” din foaie deschide secțiunea de mai sus.
-- Funcția recognize-equipment nu e publicată încă: și cu acordul dat, scanarea ajunge la alegerea din listă.
--
-- Atenție la o versiune nouă (test-2 sau cea reală): la acest acord, un „da” e valabil doar pentru
-- versiunea la care s-a dat. Toți cei care au acceptat test-1 vor fi întrebați din nou, iar până
-- atunci recunoașterea e oprită pentru ei.
insert into public.legal_documents (kind, version, url)
values ('equipment_recognition', 'test-1',
  'https://github.com/Samy0L/Forma/blob/6e29336accc3830b6c5f19710cd747daa8267bf2/legal/test/confidentialitate.md#recunoasterea-aparatelor')
on conflict (kind, version) do nothing;

-- Verificare: trebuie să apară equipment_recognition · test-1 cu adresa de mai sus.
select kind, version, url, published_at from public.current_legal_documents order by kind;

-- Ca să-l scoți (merge doar dacă nimeni n-a răspuns încă la acord; acordurile nu se pot șterge, iar
-- fiecare trimite la versiunea lui):
-- delete from public.legal_documents where kind = 'equipment_recognition' and version = 'test-1';
