# Clipurile exercițiilor

Clipurile se urcă în bucket-ul Supabase Storage `exercise-clips` (citire publică). Aplicația le descarcă la nevoie și le ține în cache. Un exercițiu fără clip (sau fără internet) arată silueta sau manechinul din aplicație.

Fișierul cu prompturi e acum în `d:\Proiecte personale\Prompturi animatii exercitii.md`, în afara repo-ului. Pasul 4 din el („pune-l în `assets/exercise_media/`”) nu mai e valabil: clipurile nu intră în aplicație, ci în bucket.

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

| Prompt | Fișierul de urcat | Observații |
|---|---|---|
| `barbell_back_squat` | — | nu e în catalog |
| `barbell_bench_press` | — | nu e în catalog |
| `barbell_bent_over_row` | `barbell_row.mp4` | |
| `barbell_romanian_deadlift` | `barbell_romanian_deadlift.mp4` | același nume |
| `barbell_overhead_press` | — | nu e în catalog |
| `barbell_hip_thrust` | — | nu e în catalog |
| `band_assisted_pull_up` | — | nu e în catalog |
| `ez_bar_curl` | `barbell_curl.mp4` | de verificat: catalogul are „Flexii biceps cu bara” (bara dreaptă) |
| `ez_bar_skull_crusher` | — | nu e în catalog |
| `db_bench_press` | `dumbbell_bench_press.mp4` | |
| `db_incline_press` | `incline_dumbbell_press.mp4` | |
| `db_shoulder_press` | `dumbbell_shoulder_press.mp4` | |
| `db_one_arm_row` | `one_arm_dumbbell_row.mp4` | |
| `db_goblet_squat` | `goblet_squat.mp4` | |
| `db_reverse_lunge` | — | nu se potrivește: `dumbbell_lunge` din aplicație e fandare în față |
| `db_lateral_raise` | `dumbbell_lateral_raise.mp4` | |
| `db_romanian_deadlift` | `dumbbell_romanian_deadlift.mp4` | |
| `cable_kneeling_pulldown` | — | nu se potrivește: `cable_lat_pulldown` din aplicație e șezând |
| `cable_triceps_pushdown` | `cable_triceps_pushdown.mp4` | același nume |
| `cable_face_pull` | `cable_face_pull.mp4` | același nume |
| `cable_seated_row_floor` | `seated_cable_row.mp4` | de verificat: în aplicație nu scrie unde stai (pe podea sau pe bancă) |
| `cable_biceps_curl` | `cable_curl.mp4` | |
| `cable_glute_kickback` | — | nu e în catalog |
| `cable_kneeling_crunch` | — | nu e în catalog |
| `back_extension_45` | — | nu e în catalog |
| `leg_extension_bench` | — | nu se potrivește: `leg_extension` din aplicație e la aparat |
| `leg_curl_bench_lying` | — | nu se potrivește: `leg_curl` din aplicație e la aparat |
| `plank` | `plank.mp4` | același nume |
| `dead_bug` | `dead_bug.mp4` | același nume |
| `ab_wheel_rollout_kneeling` | — | nu e în catalog |
| `kneeling_push_up` | `push_up.mp4` | ghidul din aplicație lasă genunchii pe sol |
| `machine_chest_press` | `machine_chest_press.mp4` | același nume |
| `machine_leg_press_45` | `leg_press.mp4` | |
| `machine_seated_cable_row` | `machine_row.mp4` | |
| `machine_lat_pulldown` | `machine_lat_pulldown.mp4` | același nume |

Exerciții din catalog fără prompt potrivit (20): `cable_chest_press`, `dumbbell_floor_press`, `cable_fly`, `machine_shoulder_press`, `prone_y_raise`, `chair_squat`, `dumbbell_lunge`, `bodyweight_lunge`, `cable_lat_pulldown`, `leg_extension`, `leg_curl`, `glute_bridge`, `calf_raise`, `dumbbell_kickback`, `dumbbell_curl`, `side_plank`, `cat_cow`, `hip_flexor_stretch`, `thoracic_rotation`, `hamstring_stretch`.

Exercițiile din prompturi care nu sunt în catalog intră doar cu o versiune nouă a aplicației (TODO).

## Clipul de probă

`tool/clips/dumbbell_shoulder_press.mp4` e făcut cu ffmpeg după specificațiile de mai sus: 720×1280, 8 s, H.264, 28 KB, fără sunet. Arată o figură simplă: ganterele urcă în 1 s, coboară în 2 s, apoi stau 1 s, de două ori. Nu e un clip real; servește doar la verificarea drumului (Storage, descărcare, cache, redare, indicații). Datele lui pentru forma-dev sunt în `tool/clips/forma_dev_test_clip.sql`.
