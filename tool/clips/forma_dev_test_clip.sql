-- Clipul de probă, doar pentru forma-dev (nu e conținut real, deci nu e migrare).
-- Înainte: urcă tool/clips/dumbbell_shoulder_press.mp4 în bucket-ul exercise-clips (Storage).
-- Rulează în consola Supabase › SQL Editor. Aplicația îl vede la a doua pornire după rulare
-- (prima pornire descarcă datele, a doua le aplică).
insert into public.exercise_catalog (exercise_id, note,
  clip_revision, clip_loop_ms, clip_reps, clip_up_ms, clip_down_ms, clip_first_phase, clip_cues)
values ('dumbbell_shoulder_press', 'clipul de probă (tool/clips), doar pe forma-dev',
  1, 8000, 2, 1000, 2000, 'up',
  '[{"text": "exhaleOnPush", "start_ms": 0, "end_ms": 1000},
    {"text": "controlDown", "start_ms": 1000, "end_ms": 3000},
    {"text": "exhaleOnPush", "start_ms": 4000, "end_ms": 5000},
    {"text": "controlDown", "start_ms": 5000, "end_ms": 7000}]')
on conflict (exercise_id) do update set
  clip_revision = excluded.clip_revision, clip_loop_ms = excluded.clip_loop_ms, clip_reps = excluded.clip_reps,
  clip_up_ms = excluded.clip_up_ms, clip_down_ms = excluded.clip_down_ms,
  clip_first_phase = excluded.clip_first_phase, clip_cues = excluded.clip_cues, note = excluded.note;

-- Ca să scoți clipul de probă (împinsul de umeri revine la manechin):
-- delete from public.exercise_catalog where exercise_id = 'dumbbell_shoulder_press';
