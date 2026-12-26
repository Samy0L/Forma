-- Etapa 14: două comunități. Cel mult 2 localități, ieșirea oricând, intrarea într-o comunitate nouă o dată
-- la 30 de zile, perioada liberă de 7 zile, aceeași regulă la schimbarea localității contului, suspendarea în
-- ambele, doar data ultimei schimbări, confidențialitatea, exportul și ștergerea contului.
begin;
create extension if not exists pgtap with schema extensions;
select plan(109);

insert into public.legal_documents (kind, version, url) values
  ('terms', 't1', 'https://forma.invalid/t'),
  ('privacy', 't1', 'https://forma.invalid/p');

create function pg_temp.signup(id uuid, first_name text, locality integer) returns void language sql as $$
  insert into auth.users (id, email, raw_user_meta_data, aud, role)
  values (id, id::text || '@test.ro', jsonb_build_object(
    'first_name', first_name, 'locality_siruta', locality,
    'consents', jsonb_build_array(jsonb_build_object('kind', 'terms', 'version', 't1'),
                                  jsonb_build_object('kind', 'privacy', 'version', 't1'))),
    'authenticated', 'authenticated')
$$;

create function pg_temp.as_user(id uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', id, 'role', 'authenticated')::text, true)
$$;

create function pg_temp.error_detail(query text) returns text language plpgsql as $$
declare
  detail text;
begin
  execute query;
  return null;
exception when others then
  get stacked diagnostics detail = pg_exception_detail;
  return detail;
end;
$$;

create function pg_temp.iso(value timestamptz) returns text language sql as $$
  select to_char(value at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')
$$;

-- Zonele: Cluj-Napoca (54984, cu grupuri din seed), Florești (57715; satul Luna de Sus 57724 e în aceeași
-- zonă), Apahida (55696), Baciu (55847, fără grupuri).
select private.create_groups_for(57715);
select private.create_groups_for(55696);
delete from public.groups where area_id = (select group_area_id from public.localities where siruta = 55847);
create temp table areas as
select (select group_area_id from public.localities where siruta = 54984) as cluj,
       (select group_area_id from public.localities where siruta = 57715) as floresti,
       (select group_area_id from public.localities where siruta = 55696) as apahida,
       (select group_area_id from public.localities where siruta = 55847) as baciu;
grant select on areas to authenticated;

-- A Ana (Cluj, 18+), B Bogdan (Florești, 18+), C Cezar (Cluj, 18+), D Dana (Cluj, fără categorie),
-- M Mara (Cluj, 18+, moderatoare locală).
select pg_temp.signup('a1000000-0000-0000-0000-0000000000a1', 'Ana', 54984);
select pg_temp.signup('b1000000-0000-0000-0000-0000000000b1', 'Bogdan', 57715);
select pg_temp.signup('c1000000-0000-0000-0000-0000000000c1', 'Cezar', 54984);
select pg_temp.signup('d1000000-0000-0000-0000-0000000000d1', 'Dana', 54984);
select pg_temp.signup('e1000000-0000-0000-0000-0000000000e1', 'Mara', 54984);
update auth.users set created_at = now() - interval '60 days' where id::text like '_1000000-%';
update public.profiles set created_at = now() - interval '60 days' where id::text like '_1000000-%';

-- Contul nou: comunitatea „Acasă”, fără prima intrare -------------------------------------------------------

select results_eq(
  $$select area_id from public.community_memberships where user_id = 'd1000000-0000-0000-0000-0000000000d1'$$,
  $$select cluj from areas$$,
  'contul nou are comunitatea „Acasă”, în zona localității');
select is((select community_started_at from public.profiles where id = 'd1000000-0000-0000-0000-0000000000d1'), null,
  'fără categoria de vârstă, Comunitatea n-a început');

update public.profiles set age_group = '18_plus'
where id in ('a1000000-0000-0000-0000-0000000000a1', 'b1000000-0000-0000-0000-0000000000b1',
             'c1000000-0000-0000-0000-0000000000c1', 'e1000000-0000-0000-0000-0000000000e1');
select is((select community_started_at from public.profiles where id = 'a1000000-0000-0000-0000-0000000000a1'), now(),
  'prima intrare: momentul primei categorii de 16+');

set local role authenticated;

-- Tabelul și datele nu se scriu din aplicație ------------------------------------------------------------------

select pg_temp.as_user('a1000000-0000-0000-0000-0000000000a1');
select throws_ok($$select * from public.community_memberships$$, '42501', null, 'tabelul nu se citește direct');
select throws_ok($$insert into public.community_memberships (user_id, area_id)
                   values ('a1000000-0000-0000-0000-0000000000a1', (select apahida from areas))$$,
  '42501', null, 'nici nu se scrie direct');
select throws_ok($$delete from public.community_memberships$$, '42501', null, 'nici nu se șterge direct');
select throws_ok($$update public.community_memberships set area_id = (select apahida from areas)$$,
  '42501', null, 'nici nu se mută direct');
select throws_ok($$update public.profiles set community_started_at = now() - interval '1 day'
                   where id = 'a1000000-0000-0000-0000-0000000000a1'$$,
  '42501', null, 'prima intrare nu se scrie din aplicație');
select throws_ok($$update public.profiles set community_changed_at = null where id = 'a1000000-0000-0000-0000-0000000000a1'$$,
  '42501', null, 'nici data ultimei schimbări');

-- Fără acces (fără categorie) --------------------------------------------------------------------------------

select pg_temp.as_user('d1000000-0000-0000-0000-0000000000d1');
select is(public.my_communities(), null, 'fără categorie: fără Comunitățile tale');
select throws_ok($$select public.join_community(57715)$$, '42501', 'community_access_required',
  'fără categorie: nu intră în nicio comunitate');
select is((select count(*)::int from public.search_community_areas('Flore')), 0, 'și nu caută');
select lives_ok($$update public.profiles set locality_siruta = 57715 where id = 'd1000000-0000-0000-0000-0000000000d1'$$,
  'înainte de prima intrare, localitatea se schimbă liber');
select lives_ok($$update public.profiles set locality_siruta = 54984 where id = 'd1000000-0000-0000-0000-0000000000d1'$$,
  'de oricâte ori');

-- Comunitățile tale și căutarea --------------------------------------------------------------------------------

select pg_temp.as_user('a1000000-0000-0000-0000-0000000000a1');
select is((select jsonb_array_length(public.my_communities() -> 'communities')), 1, 'A: o comunitate');
select is((select public.my_communities() #>> '{communities,0,area,name}'), 'Cluj-Napoca', 'Cluj-Napoca');
select is((select (public.my_communities() #>> '{communities,0,home}')::boolean), true, 'e „Acasă”');
select is((select public.my_communities() #>> '{home,locality}'), 'Cluj-Napoca', 'și localitatea contului');
select is((select (public.my_communities() ->> 'free_until')::timestamptz), now() + interval '7 days',
  'perioada liberă: 7 zile de la prima intrare');
select is((select public.my_communities() ->> 'next_change_at'), null, 'în perioada liberă se poate intra acum');
select results_eq(
  $$select locality, groups, area_id = (select floresti from areas) from public.search_community_areas('Luna de Sus')$$,
  $$values ('Luna de Sus'::text, 3, true)$$,
  'căutarea dă zona localității (satul Luna de Sus e în Florești), cu grupurile ei');
select is((select groups from public.search_community_areas('Baciu') where area_id = (select baciu from areas)), 0,
  'Baciu: fără grup încă');

-- A doua comunitate, în perioada liberă -------------------------------------------------------------------------

select is(public.join_community(57715), (select floresti from areas), 'A intră în Florești');
select is((select jsonb_array_length(public.my_communities() -> 'communities')), 2, 'acum are două');
select is((select public.my_communities() #>> '{communities,1,area,name}'), 'Florești', 'a doua: Florești');
select is((select (public.my_communities() #>> '{communities,1,home}')::boolean), false, 'care nu e „Acasă”');
select is((select community_changed_at from public.profiles), null, 'în perioada liberă, schimbarea nu se scrie');
select throws_ok($$select public.join_community(55696)$$, '23514', 'community_limit_reached',
  'a treia localitate e refuzată');
select throws_ok($$select public.join_community(57724)$$, '23514', 'community_already_member',
  'o localitate din aceeași zonă: e deja acolo');
select throws_ok($$select public.join_community(1)$$, 'P0002', 'locality_not_found', 'cod SIRUTA inexistent');

-- Cine vede ce ----------------------------------------------------------------------------------------------------

select is((select count(*)::int from public.groups), 6, 'A vede grupurile ambelor comunități');
create temp table florești_general as
select g.id from public.groups g where g.area_id = (select floresti from areas) and g.kind = 'general';
create temp table cluj_general as
select g.id from public.groups g where g.area_id = (select cluj from areas) and g.kind = 'general';
reset role;
grant select on florești_general, cluj_general to authenticated;
set local role authenticated;
select lives_ok($$insert into public.messages (group_id, kind, body) values ((select id from florești_general), 'text', 'Salut din Florești')$$,
  'A scrie în a doua comunitate');

select pg_temp.as_user('c1000000-0000-0000-0000-0000000000c1');
select is((select count(*)::int from public.groups), 3, 'C (doar Cluj) vede doar grupurile Clujului');
select is((select count(*)::int from public.messages where body = 'Salut din Florești'), 0,
  'mesajele din Florești nu apar în Cluj');
select is((select count(*)::int from public.community_profiles(array['a1000000-0000-0000-0000-0000000000a1'::uuid])), 0,
  'C nu află nimic despre A din mesajele ei din Florești');
select is((select count(*)::int from public.my_community((select floresti from areas))), 1,
  'my_community pentru o zonă străină: nimic (un singur rând null)');
select is(public.my_community((select floresti from areas)), null, 'adică null');
select throws_ok($$insert into public.messages (group_id, kind, body) values ((select id from florești_general), 'text', 'intrus')$$,
  '42501', null, 'C nu scrie într-o comunitate în care nu e');

select pg_temp.as_user('b1000000-0000-0000-0000-0000000000b1');
select is((select count(*)::int from public.messages where body = 'Salut din Florești'), 1, 'B (Florești) vede mesajul');
select is((select count(*)::int from public.community_profiles(array['a1000000-0000-0000-0000-0000000000a1'::uuid])), 1,
  'și numele scurt al lui A');
select is((select public.my_communities() -> 'communities' -> 0 -> 'area' ->> 'name'), 'Florești',
  'B își vede doar comunitățile lui');
select is((select public.my_communities() #> '{communities,0,members}'), 'null'::jsonb,
  'Florești are 2 membri (B și A): numărul exact nu se vede');
select is((select (public.my_communities() #>> '{communities,0,members_under}')::int), 10, 'doar „sub 10”');

-- Ieșirea: oricând; în perioada liberă nu consumă nimic -----------------------------------------------------

select pg_temp.as_user('a1000000-0000-0000-0000-0000000000a1');
select lives_ok($$select public.leave_community((select floresti from areas))$$, 'A iese din Florești, imediat');
select is((select count(*)::int from public.messages where body = 'Salut din Florești'), 0,
  'și nu mai vede mesajele de acolo (nici pe ale ei)');
select throws_ok($$select public.leave_community((select floresti from areas))$$, 'P0002', 'community_not_member',
  'din nou: nu mai e acolo');
select is((select community_changed_at from public.profiles), null, 'în perioada liberă, ieșirea nu consumă nimic');
select is(public.join_community(55696), (select apahida from areas), 'în perioada liberă, intră în alta imediat');

-- După perioada liberă: o schimbare la 30 de zile ----------------------------------------------------------------

reset role;
update public.profiles set community_started_at = now() - interval '10 days'
where id = 'a1000000-0000-0000-0000-0000000000a1';
set local role authenticated;
select pg_temp.as_user('a1000000-0000-0000-0000-0000000000a1');
select lives_ok($$select public.leave_community((select apahida from areas))$$, 'ieșirea, după perioada liberă: tot oricând');
select is((select community_changed_at from public.profiles), now(), 'dar pornește cele 30 de zile');
select is((select (public.my_communities() ->> 'next_change_at')::timestamptz), now() + interval '30 days',
  'Comunitățile tale: data următoarei intrări');
select is(pg_temp.error_detail($$select public.join_community(57715)$$), pg_temp.iso(now() + interval '30 days'),
  'intrarea e refuzată cu data de la care se poate');
select throws_ok($$select public.join_community(57715)$$, '23514', 'community_change_too_soon',
  'cu codul ei');
select throws_ok($$select public.join_community(55847)$$, '23514', 'community_without_groups',
  'o zonă fără grupuri nu se intră (se cere grupul)');

reset role;
update public.profiles set community_changed_at = now() - interval '30 days'
where id = 'a1000000-0000-0000-0000-0000000000a1';
set local role authenticated;
select pg_temp.as_user('a1000000-0000-0000-0000-0000000000a1');
select is(public.join_community(57715), (select floresti from areas), 'la 30 de zile, intră');
select is((select community_changed_at from public.profiles), now(), 'și intrarea pornește din nou cele 30 de zile');
select throws_ok($$select public.leave_community((select floresti from areas)); select public.join_community(55696)$$,
  '23514', 'community_change_too_soon', 'ieși și intri în alta imediat: refuzat');

-- Cererea de grup nu consumă; intrarea după aprobare, da -----------------------------------------------------------

select pg_temp.as_user('c1000000-0000-0000-0000-0000000000c1');
reset role;
update public.profiles set community_started_at = now() - interval '10 days', community_changed_at = null
where id = 'c1000000-0000-0000-0000-0000000000c1';
set local role authenticated;
select pg_temp.as_user('c1000000-0000-0000-0000-0000000000c1');
select throws_ok($$select public.request_group(true, 55847)$$, '23514', 'moderator_requires_home',
  'pentru altă zonă decât „Acasă”, fără bifa de moderator');
select lives_ok($$select public.request_group(false, 55847)$$, 'C cere un grup pentru Baciu');
select is((select community_changed_at from public.profiles), null, 'cererea nu consumă schimbarea');
select is((select public.my_group_request(55847) #>> '{mine,status}'), 'pending', 'starea cererii, pentru Baciu');
select is((select public.my_group_request() #>> '{mine}'), null, 'zona „Acasă” n-are cererea lui');
reset role;
insert into public.groups (area_id, kind) select baciu, k from areas, unnest(enum_range(null::public.group_kind)) k;
update public.group_requests set status = 'approved', decided_at = now()
where requester_id = 'c1000000-0000-0000-0000-0000000000c1';
set local role authenticated;
select pg_temp.as_user('c1000000-0000-0000-0000-0000000000c1');
select is((select public.my_group_request() #>> '{other_answer,status}'), 'approved',
  'răspunsul pentru Baciu apare la starea de pe tab');
select is((select public.my_group_request() #>> '{other_answer,area,area,name}'), 'Baciu', 'cu numele zonei');
select is(public.join_community(55847), (select baciu from areas), 'după aprobare, C intră în Baciu');
select is((select community_changed_at from public.profiles), now(), 'intrarea după aprobare consumă schimbarea');
select throws_ok($$select public.request_group(false, 55696)$$, '42501', 'community_access_required',
  'cu două comunități nu mai cere grup pentru o a treia zonă');

-- Schimbarea localității contului ------------------------------------------------------------------------------------

select pg_temp.as_user('b1000000-0000-0000-0000-0000000000b1');
select is(public.join_community(54984), (select cluj from areas), 'B (în perioada liberă) intră și în Cluj');
select lives_ok($$update public.profiles set locality_siruta = 54984 where id = 'b1000000-0000-0000-0000-0000000000b1'$$,
  'B își mută localitatea în Cluj');
select results_eq(
  $$select (c ->> 'home')::boolean, c #>> '{area,name}' from jsonb_array_elements(public.my_communities() -> 'communities') c$$,
  $$values (true, 'Cluj-Napoca'::text)$$,
  '„Acasă” s-a mutat în Cluj, unde era deja: rămâne o singură comunitate');
select lives_ok($$update public.profiles set locality_siruta = 57715 where id = 'b1000000-0000-0000-0000-0000000000b1'$$,
  'înapoi în Florești, tot în perioada liberă');
select results_eq(
  $$select (c ->> 'home')::boolean, c #>> '{area,name}' from jsonb_array_elements(public.my_communities() -> 'communities') c$$,
  $$values (true, 'Florești'::text)$$,
  '„Acasă” se mută cu localitatea');

reset role;
update public.profiles set community_started_at = now() - interval '10 days', community_changed_at = now() - interval '2 days'
where id = 'b1000000-0000-0000-0000-0000000000b1';
set local role authenticated;
select pg_temp.as_user('b1000000-0000-0000-0000-0000000000b1');
select lives_ok($$update public.profiles set locality_siruta = 57724 where id = 'b1000000-0000-0000-0000-0000000000b1'$$,
  'altă localitate din aceeași zonă: liber, chiar în cele 30 de zile');
select is((select community_changed_at from public.profiles), now() - interval '2 days', 'și nu consumă nimic');
select throws_ok($$update public.profiles set locality_siruta = 55696 where id = 'b1000000-0000-0000-0000-0000000000b1'$$,
  '23514', 'locality_change_too_soon', 'altă zonă, în cele 30 de zile: refuzat');
reset role;
update public.profiles set community_changed_at = now() - interval '31 days'
where id = 'b1000000-0000-0000-0000-0000000000b1';
set local role authenticated;
select pg_temp.as_user('b1000000-0000-0000-0000-0000000000b1');
select lives_ok($$update public.profiles set locality_siruta = 55696 where id = 'b1000000-0000-0000-0000-0000000000b1'$$,
  'după 30 de zile, se mută');
select is((select community_changed_at from public.profiles), now(), 'mutarea consumă schimbarea');
select throws_ok($$select public.join_community(54984)$$, '23514', 'community_change_too_soon',
  'și o intrare imediat după mutare e refuzată (aceeași regulă)');

-- Ieșirea din „Acasă”: localitatea rămâne -------------------------------------------------------------------------

select lives_ok($$select public.leave_community((select apahida from areas))$$, 'B iese din „Acasă” (Apahida)');
select is((select jsonb_array_length(public.my_communities() -> 'communities')), 0, 'fără nicio comunitate');
select is((select public.my_communities() #>> '{home,area,name}'), 'Apahida', 'zona contului rămâne Apahida');
select is((select count(*)::int from public.groups), 0, 'și nu mai vede niciun grup');

-- Suspendarea, în ambele comunități ----------------------------------------------------------------------------------

reset role;
insert into private.suspensions (user_id, reason) values ('a1000000-0000-0000-0000-0000000000a1', 'test');
set local role authenticated;
select pg_temp.as_user('a1000000-0000-0000-0000-0000000000a1');
select is((select count(*)::int from public.groups), 0, 'A suspendată: niciun grup, în nicio comunitate');
select is(public.my_communities(), null, 'și fără Comunitățile tale');
select throws_ok($$select public.join_community(55847)$$, '42501', 'community_suspended',
  'nu intră în altă comunitate ca să scape de suspendare');
select throws_ok($$insert into public.messages (group_id, kind, body) values ((select id from cluj_general), 'text', 'x')$$,
  '42501', null, 'nu scrie nici „Acasă”');

-- Moderatorii locali: doar „Acasă” ---------------------------------------------------------------------------------

reset role;
insert into private.local_moderators (user_id, area_id) select 'e1000000-0000-0000-0000-0000000000e1', cluj from areas;
set local role authenticated;
select pg_temp.as_user('e1000000-0000-0000-0000-0000000000e1');
select is(public.join_community(57715), (select floresti from areas), 'Mara intră și în Florești');
select results_eq($$select (a ->> 'name') from jsonb_array_elements(public.my_moderation() -> 'areas') a$$,
  $$values ('Cluj-Napoca'::text)$$, 'moderează doar Clujul, nu și a doua comunitate');
select lives_ok($$select public.leave_community((select cluj from areas))$$, 'Mara iese din Cluj');
select is(public.my_moderation(), null, 'și nu mai moderează nimic');

-- Exportul și ștergerea contului ----------------------------------------------------------------------------------

select pg_temp.as_user('c1000000-0000-0000-0000-0000000000c1');
select results_eq(
  $$select c ->> 'area', (c ->> 'home')::boolean from jsonb_array_elements(public.export_my_data() #> '{community,communities}') c$$,
  $$values ('Cluj-Napoca'::text, true), ('Baciu', false)$$,
  'exportul are comunitățile, cu „Acasă”');
select is((select (public.export_my_data() #>> '{profile,community_changed_at}')::timestamptz), now(),
  'și data ultimei schimbări');
reset role;
delete from auth.users where id = 'c1000000-0000-0000-0000-0000000000c1';
select is((select count(*)::int from public.community_memberships where user_id = 'c1000000-0000-0000-0000-0000000000c1'), 0,
  'ștergerea contului șterge comunitățile');

-- Paza din baza de date (și pentru funcțiile serverului) ----------------------------------------------------------

select throws_ok($$insert into public.community_memberships (user_id, area_id)
                   select 'e1000000-0000-0000-0000-0000000000e1', apahida from areas;
                   insert into public.community_memberships (user_id, area_id)
                   select 'e1000000-0000-0000-0000-0000000000e1', baciu from areas$$,
  '23514', 'community_limit_reached', 'nici direct în tabel nu încape a treia');
select throws_ok($$update public.community_memberships set area_id = (select apahida from areas)
                   where user_id = 'e1000000-0000-0000-0000-0000000000e1'$$,
  '23514', 'community_membership_immutable', 'un rând nu se mută în altă zonă');

-- Ce a găsit verificarea de securitate (14D) ------------------------------------------------------------------------

-- Moderator doar pentru „Acasă” în care e membru: Mara a ieșit din Cluj.
set local role authenticated;
select pg_temp.as_user('e1000000-0000-0000-0000-0000000000e1');
select throws_ok($$select public.request_group(true, 54984)$$, '23514', 'moderator_requires_home',
  'nu cere rolul de moderator pentru „Acasă” din care a ieșit');
reset role;

-- Data intrării: ora serverului; doar migrarea conturilor existente păstrează o dată din trecut.
insert into public.community_memberships (user_id, area_id, joined_at)
select 'd1000000-0000-0000-0000-0000000000d1', apahida, '2026-01-01T00:00:00Z' from areas;
select is((select joined_at from public.community_memberships m, areas
           where m.user_id = 'd1000000-0000-0000-0000-0000000000d1' and m.area_id = apahida),
  '2026-01-01T00:00:00Z'::timestamptz, 'migrarea păstrează data intrării din trecut');
delete from public.community_memberships m using areas
where m.user_id = 'd1000000-0000-0000-0000-0000000000d1' and m.area_id = apahida;
insert into public.community_memberships (user_id, area_id, joined_at)
select 'd1000000-0000-0000-0000-0000000000d1', apahida, now() + interval '1 day' from areas;
select is((select joined_at from public.community_memberships m, areas
           where m.user_id = 'd1000000-0000-0000-0000-0000000000d1' and m.area_id = apahida),
  now(), 'o dată din viitor devine ora serverului');

-- 16+ fără prima intrare (o stare care n-ar trebui să apară): fără acces, deci nimic de ocolit.
alter table public.profiles disable trigger profiles_check_change;
update public.profiles set age_group = '18_plus', age_group_set_at = now(), community_started_at = null
where id = 'd1000000-0000-0000-0000-0000000000d1';
alter table public.profiles enable trigger profiles_check_change;
set local role authenticated;
select pg_temp.as_user('d1000000-0000-0000-0000-0000000000d1');
select is(public.my_communities(), null, '16+ fără prima intrare: fără acces');
select throws_ok($$select public.join_community(57715)$$, '42501', 'community_access_required',
  'și nu intră nicăieri');
reset role;

-- Datele regulii și rândul din profil nu se scriu, nu se creează și nu se șterg din aplicație.
select ok(not has_column_privilege('authenticated', 'public.profiles', 'community_started_at', 'UPDATE'),
  'fără drept de scriere pe community_started_at');
select ok(not has_column_privilege('authenticated', 'public.profiles', 'community_changed_at', 'UPDATE'),
  'fără drept de scriere pe community_changed_at');
select ok(not has_table_privilege('authenticated', 'public.profiles', 'INSERT'), 'profilul nu se creează din aplicație');
select ok(not has_table_privilege('authenticated', 'public.profiles', 'DELETE'), 'și nu se șterge din aplicație');

-- Numărul de membri: sub 10, doar „sub 10”, nicăieri numărul exact ---------------------------------------------

set local role authenticated;
select pg_temp.as_user('b1000000-0000-0000-0000-0000000000b1');
select results_eq(
  $$select members, members_under from public.search_community_areas('Florești') where area_id = (select floresti from areas)$$,
  $$values (null::integer, 10)$$, 'căutarea: zona mică, fără numărul exact');
select throws_ok($$select private.member_count((select floresti from areas))$$, '42501', null,
  'numărătoarea exactă nu se poate chema din aplicație');
select throws_ok($$select private.area_summary((select floresti from areas))$$, '42501', null,
  'nici rezumatul zonei');
reset role;
-- Apahida ajunge la cel puțin 10 membri cu 16+: de acum se vede numărul exact.
select pg_temp.signup(gen_random_uuid(), 'Test', 55696) from generate_series(1, 10);
update public.profiles set age_group = '18_plus' where first_name = 'Test';
create temp table apahida_members as select private.member_count(apahida) as n from areas;
grant select on apahida_members to authenticated;
set local role authenticated;
select pg_temp.as_user('b1000000-0000-0000-0000-0000000000b1');
select ok((select n from apahida_members) >= 10, 'Apahida are cel puțin 10 membri');
select results_eq(
  $$select members, members_under from public.search_community_areas('Apahida') where area_id = (select apahida from areas)$$,
  $$select n, null::integer from apahida_members$$, 'de la 10 membri în sus, numărul exact');
reset role;

select * from finish();
rollback;
