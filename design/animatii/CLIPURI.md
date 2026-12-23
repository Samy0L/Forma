# Clipurile exercițiilor

Clipurile se urcă în bucket-ul Supabase Storage `exercise-clips` (citire publică). Aplicația le descarcă la nevoie și le ține în cache. Un exercițiu fără clip (sau fără internet) arată silueta sau manechinul din aplicație.

Fișierul cu prompturi e în `design/animatii/Prompturi animatii exercitii.md`: un prompt pentru fiecare exercițiu din aplicație (54), cu numele fișierului egal cu id-ul exercițiului.

## Specificații

| | |
|---|---|
| Format | MP4, video H.264 (`yuv420p`), fără pistă audio |
| Durată | 8 s, 2 repetări la tempo-ul din aplicație (de regulă 1 s efort, 2 s revenire) |
| Buclă | ultimul cadru se leagă de primul, fără tăietură vizibilă |
| Fundal | #0B0C0E (culoarea scenei din player) |
| Rezoluție | 720p: 720×1280 (9:16) sau 1280×720 (16:9) |
| Mărime | cel mult 2 MB (bucket-ul refuză mai mult) |
| Altele | fără watermark vizibil, fără text, fără sunet |
| Nume | id-ul exercițiului din aplicație, scris cu `_` (`dumbbell_shoulder_press.mp4`) |

Scena playerului e aproape pătrată (350×380). Un clip 16:9 apare mic (350×197), deci 9:16 e de preferat oriunde mișcarea încape în cadru.

Verificare rapidă înainte de urcare:

```
ffprobe -v error -show_entries stream=codec_name,codec_type,width,height -show_entries format=duration,size -of compact clip.mp4
```

Trebuie să arate un singur stream `video`, `h264`, durata 8 și mărimea sub 2 097 152 de octeți.

## Cum ajunge un clip în aplicație

1. Urci fișierul în bucket-ul `exercise-clips` din consola Supabase (Storage).
2. Datele clipului intră printr-o migrare, ca orice corectură de catalog (se vede în git și se aplică pe server cu aprobarea ta):

```sql
insert into public.exercise_catalog (exercise_id, note,
  clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
values ('dumbbell_shoulder_press', 'clipul 1, verificat',
  1, 8000, 2, 1000, 2000, 'up',
  '[{"text": "exhaleOnPush", "start_ms": 0, "end_ms": 1000},
    {"text": "controlDown", "start_ms": 1000, "end_ms": 3000}]')
on conflict (exercise_id) do update set
  clip_revision = excluded.clip_revision, clip_loop_ms = excluded.clip_loop_ms, clip_reps = excluded.clip_reps,
  clip_up_ms = excluded.clip_up_ms, clip_down_ms = excluded.clip_down_ms,
  clip_first_phase = excluded.clip_first_phase, clip_cues = excluded.clip_cues, note = excluded.note;
```

- `clip_revision`: crește cu 1 la fiecare fișier nou cu același nume, ca telefoanele să nu păstreze clipul vechi.
- `clip_first_phase`: `up` dacă repetarea începe cu efortul (împins, ramat), `down` dacă începe cu coborârea (genuflexiuni, îndreptări). În prompturi: „2 seconds down, 1 second up” = `down`.
- Repetările se consideră egal distanțate (8 s, 2 repetări = câte 4 s); mișcarea (sus + jos) trebuie să încapă în această parte.
- `clip_cues`: cel mult 8 indicații, cu cheile din `CueText` (de exemplu `exhaleOnPush`, `controlDown`, `backStraight`, `kneesOverToes`). Intervalele sunt în milisecunde, în bucla de 8 s, și nu se suprapun: toate apar în același loc, în stânga sus. Un interval cu `start_ms` > `end_ms` trece peste capătul buclei.
- Dacă datele nu sunt valide, telefonul le ignoră și arată media din aplicație (fără clip).

## Corespondența cu fișierul de prompturi

De la pasul 14E, corespondența e 1:1: fiecare exercițiu din aplicație are un prompt, iar numele din „Fișier” e numele de urcat. Lista de mai jos e în ordinea din fișierul de prompturi.

| # | Exercițiu | Fișierul de urcat | Format | Observații |
|---|---|---|---|---|
| 1 | Genuflexiuni cu bara (în rack) | `barbell_back_squat.mp4` | 9:16 |  |
| 2 | Împins la piept cu bara | `barbell_bench_press.mp4` | 16:9 |  |
| 3 | Ramat cu bara din aplecare | `barbell_row.mp4` | 16:9 |  |
| 4 | Îndreptări românești cu bara | `barbell_romanian_deadlift.mp4` | 9:16 |  |
| 5 | Împins militar cu bara, în picioare | `barbell_overhead_press.mp4` | 9:16 |  |
| 6 | Hip thrust cu bara pe bancă | `barbell_hip_thrust.mp4` | 16:9 |  |
| 7 | Tracțiuni asistate cu bandă elastică | `band_assisted_pull_up.mp4` | 9:16 |  |
| 8 | Flexii biceps cu bara EZ | `barbell_curl.mp4` | 9:16 | promptul e cu bara EZ, ca echipamentul exercițiului din aplicație |
| 9 | Extensii triceps culcat cu bara EZ | `ez_bar_skull_crusher.mp4` | 16:9 |  |
| 10 | Împins cu gantere pe bancă plată | `dumbbell_bench_press.mp4` | 16:9 |  |
| 11 | Împins cu gantere pe bancă înclinată | `incline_dumbbell_press.mp4` | 16:9 |  |
| 12 | Împins umeri cu gantere, în picioare | `dumbbell_shoulder_press.mp4` | 9:16 |  |
| 13 | Ramat cu o mână cu gantera, sprijinit pe bancă | `one_arm_dumbbell_row.mp4` | 16:9 |  |
| 14 | Genuflexiuni goblet cu gantera | `goblet_squat.mp4` | 9:16 |  |
| 15 | Fandări în față cu gantere | `dumbbell_lunge.mp4` | 9:16 | corectat la pasul 14E: fandare în față, ca în aplicație (promptul vechi era fandarea înapoi) |
| 16 | Ridicări laterale cu gantere | `dumbbell_lateral_raise.mp4` | 9:16 |  |
| 17 | Îndreptări românești cu gantere | `dumbbell_romanian_deadlift.mp4` | 9:16 |  |
| 18 | Tras de sus la scripete, din genunchi | `cable_kneeling_pulldown.mp4` | 9:16 | exercițiu nou (14E); `cable_lat_pulldown` e varianta șezând |
| 19 | Extensii triceps la scripete cu frânghie | `cable_triceps_pushdown.mp4` | 9:16 |  |
| 20 | Face pull cu frânghie | `cable_face_pull.mp4` | 9:16 |  |
| 21 | Ramat la scripete cu cablul de jos, șezând pe podea | `seated_cable_row.mp4` | 16:9 | promptul e pe podea, la scripetele de perete; în sală merge și pe banca aparatului |
| 22 | Flexii biceps la scripete, cablul de jos | `cable_curl.mp4` | 9:16 |  |
| 23 | Extensii fesieri la scripete, cu manșetă | `cable_glute_kickback.mp4` | 9:16 |  |
| 24 | Abdomene la scripete, din genunchi, cu frânghie | `cable_kneeling_crunch.mp4` | 16:9 |  |
| 25 | Hiperextensii la banca romană 45° | `back_extension_45.mp4` | 16:9 |  |
| 26 | Extensii pentru cvadricepși, la bancă | `leg_extension_bench.mp4` | 16:9 | exercițiu nou (14E); `leg_extension` e varianta la aparat |
| 27 | Flexii pentru femurali, culcat, la bancă | `leg_curl_bench_lying.mp4` | 16:9 | exercițiu nou (14E); `leg_curl` e varianta la aparat |
| 28 | Plank | `plank.mp4` | 16:9 | menținere, fără repetări |
| 29 | Dead bug | `dead_bug.mp4` | 16:9 |  |
| 30 | Roata pentru abdomen, din genunchi | `ab_wheel_rollout_kneeling.mp4` | 16:9 |  |
| 31 | Flotări cu genunchii sprijiniți | `push_up.mp4` | 16:9 | genunchii pe sol, ca în ghidul din aplicație |
| 32 | Presă piept la aparat | `machine_chest_press.mp4` | 16:9 |  |
| 33 | Presă picioare la 45° | `leg_press.mp4` | 16:9 |  |
| 34 | Ramat la scripete, șezând (aparat) | `machine_row.mp4` | 16:9 |  |
| 35 | Tras la piept la aparat (helcometru) | `machine_lat_pulldown.mp4` | 9:16 |  |
| 36 | Împins la piept la scripete, în picioare | `cable_chest_press.mp4` | 9:16 |  |
| 37 | Fluturări la scripete | `cable_fly.mp4` | 9:16 |  |
| 38 | Împins umeri la aparat | `machine_shoulder_press.mp4` | 9:16 |  |
| 39 | Tras la piept la scripete, șezând | `cable_lat_pulldown.mp4` | 9:16 |  |
| 40 | Extensii picioare la aparat | `leg_extension.mp4` | 16:9 |  |
| 41 | Flexii picioare la aparat | `leg_curl.mp4` | 16:9 |  |
| 42 | Împins cu gantere de pe sol | `dumbbell_floor_press.mp4` | 16:9 |  |
| 43 | Extensii triceps din aplecare, cu gantera | `dumbbell_kickback.mp4` | 16:9 |  |
| 44 | Flexii biceps cu gantere | `dumbbell_curl.mp4` | 9:16 |  |
| 45 | Genuflexiuni pe scaun | `chair_squat.mp4` | 9:16 |  |
| 46 | Fandări fără greutăți | `bodyweight_lunge.mp4` | 9:16 |  |
| 47 | Pod pentru fesieri | `glute_bridge.mp4` | 16:9 |  |
| 48 | Ridicări pe vârfuri | `calf_raise.mp4` | 9:16 |  |
| 49 | Ridicări în Y, pe burtă | `prone_y_raise.mp4` | 16:9 |  |
| 50 | Plank lateral | `side_plank.mp4` | 16:9 | menținere pe partea dreaptă |
| 51 | Pisică–cămilă | `cat_cow.mp4` | 16:9 |  |
| 52 | Întindere flexori șold | `hip_flexor_stretch.mp4` | 16:9 | întindere pe partea dreaptă, fără repetări |
| 53 | Rotații toracice | `thoracic_rotation.mp4` | 16:9 |  |
| 54 | Întindere coapsă spate | `hamstring_stretch.mp4` | 16:9 | întindere pe partea dreaptă, fără repetări |

Exercițiile pe o singură parte se generează pentru partea dreaptă; aplicația arată același clip pentru ambele părți (oglindirea e în TODO).

## Clipul de probă

`tool/clips/dumbbell_shoulder_press.mp4` e făcut cu ffmpeg după specificațiile de mai sus: 720×1280, 8 s, H.264, 28 KB, fără sunet. Arată o figură simplă: ganterele urcă în 1 s, coboară în 2 s, apoi stau 1 s, de două ori. Nu e un clip real; servește doar la verificarea drumului (Storage, descărcare, cache, redare, indicații). Datele lui pentru forma-dev sunt în `tool/clips/forma_dev_test_clip.sql`.
