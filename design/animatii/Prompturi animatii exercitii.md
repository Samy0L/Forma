# Prompturi pentru animațiile exercițiilor (Gemini)

Un prompt pentru fiecare exercițiu, în stilul playerului din aplicație: manechin neutru, scenă întunecată cu spot de lumină, mușchii lucrați care strălucesc holografic, buclă continuă. Prompturile sunt în engleză, pentru că generatoarele video le înțeleg mai bine. Textele explicative sunt în română.

## Cum lucrezi

1. **Personajul de referință (o singură dată).** În Gemini, generează o imagine cu promptul din secțiunea „Personajul”. Păstreaz-o: e modelul după care verifici că toate clipurile arată la fel.
2. **Pentru fiecare exercițiu ai două variante:**
   - **Rapid:** copiezi doar promptul „Video” și generezi clipul direct.
   - **Mai consecvent (recomandat):** generezi întâi „Imaginea de start” (poți atașa și imaginea personajului ca referință), apoi pornești videoclipul din acea imagine și lipești promptul „Video”. Așa manechinul și echipamentul arată la fel în toate clipurile.
3. **Verifică fiecare clip înainte să-l păstrezi:** tehnica e corectă, mâinile și picioarele stau pe echipament, nu apar membre în plus, ultimul cadru se leagă de primul. Dacă ceva e greșit, regenerează. Generatoarele video greșesc des la mișcările complexe.
4. **Salvează clipul cu numele din „Fișier”** (de ex. `barbell_back_squat.mp4`) și pune-l în proiect, în `assets/exercise_media/`.
5. **Ordinea:** exercițiile sunt puse în ordinea în care apar cel mai des în planuri. Dacă ai o limită zilnică de generări, începe de sus.

**De știut:**
- Fiecare clip are 8 secunde și conține 2 repetări la tempo-ul din aplicație (de regulă 1 s efort, 2 s revenire). Indicațiile din player (tempo, săgeți, „3 × 10”) le desenează aplicația peste clip, de aceea promptul cere explicit „fără text”.
- Gemini poate adăuga un watermark vizibil pe videoclipuri. Din Setări › Media Watermark poți verifica dacă îl poți opri pe planul tău. Marcajul invizibil SynthID rămâne mereu.
- Clipurile sunt generate de AI, deci intră și ele la verificarea antrenorului din TODO, împreună cu ghidurile.
- Exercițiile pe o singură parte (ramat cu o mână, fesieri la scripete) se generează pentru partea dreaptă. Aplicația poate oglindi clipul pentru partea stângă.

## Personajul (imagine de referință)

```
Clean 3D render for a fitness app: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, standing relaxed in a neutral pose, arms at the sides, full body visible from the front. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. No text, no logos. Aspect ratio 9:16.
```

Variantă din profil (opțional, pentru exercițiile filmate din lateral):

```
Clean 3D render for a fitness app: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, standing relaxed, seen exactly from the side, full body visible. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. No text, no logos. Aspect ratio 9:16.
```

## Rack, bară și bancă

### 1. Genuflexiuni cu bara (în rack)

Fișier: `barbell_back_squat.mp4` · Mușchi: quadriceps, glutes; secundar: hamstrings, core · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing upright inside the rack with the barbell resting on the upper back (not on the neck), hands gripping the bar just outside the shoulders, feet shoulder-width apart. Equipment: a black steel half rack with J-hooks and safety arms set just below squat depth, a straight barbell with plates. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, slightly angled toward the front, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a black steel half rack with J-hooks and safety arms set just below squat depth, a straight barbell with plates. Camera: fixed, side view, slightly angled toward the front, full body and equipment fully in frame, centered. Start position: the mannequin is standing upright inside the rack with the barbell resting on the upper back (not on the neck), hands gripping the bar just outside the shoulders, feet shoulder-width apart. Action: the mannequin squats down by pushing the hips back and bending the knees until the thighs are about parallel to the floor, then stands back up. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: chest up, neutral spine, knees tracking over the toes, heels flat on the floor. The working muscles, mainly the quadriceps, glutes, and more dimly the hamstrings, core, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 2. Împins la piept cu bara

Fișier: `barbell_bench_press.mp4` · Mușchi: chest; secundar: front shoulders, triceps · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown lying on the flat bench, eyes under the bar, feet flat on the floor, shoulder blades squeezed together, hands slightly wider than shoulder-width, arms extended holding the bar over the chest. Equipment: a flat bench placed inside a black half rack, safety arms set just below chest height, a straight barbell with plates. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a flat bench placed inside a black half rack, safety arms set just below chest height, a straight barbell with plates. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is lying on the flat bench, eyes under the bar, feet flat on the floor, shoulder blades squeezed together, hands slightly wider than shoulder-width, arms extended holding the bar over the chest. Action: the mannequin lowers the bar to the middle of the chest, then presses it back up until the arms are straight. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: wrists straight, elbows about 45 degrees from the body, hips stay on the bench. The working muscles, mainly the chest, and more dimly the front shoulders, triceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 3. Ramat cu bara din aplecare

Fișier: `barbell_bent_over_row.mp4` · Mușchi: upper back, lats; secundar: biceps, rear shoulders · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing with knees slightly bent, torso hinged forward about 45 degrees with a flat back, holding the barbell at arm's length below the shoulders. Equipment: a straight barbell with plates. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a straight barbell with plates. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing with knees slightly bent, torso hinged forward about 45 degrees with a flat back, holding the barbell at arm's length below the shoulders. Action: the mannequin pulls the barbell to the lower ribs while squeezing the shoulder blades together, then lowers it back to straight arms. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: flat back the whole time, torso angle does not change, no jerking. The working muscles, mainly the upper back, lats, and more dimly the biceps, rear shoulders, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 4. Îndreptări românești cu bara

Fișier: `barbell_romanian_deadlift.mp4` · Mușchi: hamstrings, glutes; secundar: lower back · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing tall holding the barbell at the thighs with straight arms, feet hip-width apart, knees slightly bent. Equipment: a straight barbell with plates. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a straight barbell with plates. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing tall holding the barbell at the thighs with straight arms, feet hip-width apart, knees slightly bent. Action: the mannequin hinges at the hips, pushing them back while the bar slides close along the thighs to just below the knees, then drives the hips forward to stand tall again. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: flat back, knees stay softly bent and almost still, bar stays close to the legs. The working muscles, mainly the hamstrings, glutes, and more dimly the lower back, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 5. Împins militar cu bara, în picioare

Fișier: `barbell_overhead_press.mp4` · Mușchi: shoulders; secundar: triceps, upper chest · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing tall with the barbell resting on the front of the shoulders, hands just outside shoulder-width, elbows slightly in front of the bar. Equipment: a straight barbell with light plates. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: three-quarter front view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a straight barbell with light plates. Camera: fixed, three-quarter front view, full body and equipment fully in frame, centered. Start position: the mannequin is standing tall with the barbell resting on the front of the shoulders, hands just outside shoulder-width, elbows slightly in front of the bar. Action: the mannequin presses the bar straight overhead until the arms are fully extended, moving the head slightly back to let the bar pass, then lowers it back to the shoulders. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: glutes and core tight, no leaning back, bar travels in a straight vertical line. The working muscles, mainly the shoulders, and more dimly the triceps, upper chest, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 6. Hip thrust cu bara pe bancă

Fișier: `barbell_hip_thrust.mp4` · Mușchi: glutes; secundar: hamstrings · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown sitting on the floor with the upper back against the long side of the bench, barbell with pad resting across the hips, knees bent, feet flat. Equipment: a flat bench, a straight barbell with plates and a foam pad around the bar. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a flat bench, a straight barbell with plates and a foam pad around the bar. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is sitting on the floor with the upper back against the long side of the bench, barbell with pad resting across the hips, knees bent, feet flat. Action: the mannequin drives the hips up until the body forms a straight line from shoulders to knees, squeezes the glutes at the top, then lowers the hips. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: chin tucked, ribs down, shins vertical at the top, no arching of the lower back. The working muscles, mainly the glutes, and more dimly the hamstrings, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 7. Tracțiuni asistate cu bandă elastică

Fișier: `band_assisted_pull_up.mp4` · Mușchi: lats, upper back; secundar: biceps · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown hanging from the pull-up bar with an overhand grip slightly wider than the shoulders, arms straight, one knee resting in the resistance band. Equipment: the pull-up bar on top of a black half rack, a thick resistance band looped over the bar and under one knee. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: front view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: the pull-up bar on top of a black half rack, a thick resistance band looped over the bar and under one knee. Camera: fixed, front view, full body and equipment fully in frame, centered. Start position: the mannequin is hanging from the pull-up bar with an overhand grip slightly wider than the shoulders, arms straight, one knee resting in the resistance band. Action: the mannequin pulls the body up until the chin is above the bar, then lowers slowly back to straight arms. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: shoulders pulled down away from the ears, no swinging. The working muscles, mainly the lats, upper back, and more dimly the biceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 8. Flexii biceps cu bara EZ

Fișier: `ez_bar_curl.mp4` · Mușchi: biceps; secundar: forearms · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing tall holding the EZ bar with an underhand grip at arm's length, elbows close to the sides. Equipment: an EZ curl bar with small plates. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: three-quarter side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: an EZ curl bar with small plates. Camera: fixed, three-quarter side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing tall holding the EZ bar with an underhand grip at arm's length, elbows close to the sides. Action: the mannequin curls the bar up toward the shoulders by bending only the elbows, then lowers it back down. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: elbows stay fixed at the sides, no swinging of the torso. The working muscles, mainly the biceps, and more dimly the forearms, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 9. Extensii triceps culcat cu bara EZ

Fișier: `ez_bar_skull_crusher.mp4` · Mușchi: triceps · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown lying on the flat bench holding the EZ bar above the chest with straight arms. Equipment: a flat bench and an EZ curl bar with small plates. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a flat bench and an EZ curl bar with small plates. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is lying on the flat bench holding the EZ bar above the chest with straight arms. Action: the mannequin bends only the elbows to lower the bar toward the forehead, then extends the arms back up. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: upper arms stay still and slightly tilted back, slow and controlled near the head. The working muscles, mainly the triceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

## Gantere și bancă

### 10. Împins cu gantere pe bancă plată

Fișier: `db_bench_press.mp4` · Mușchi: chest; secundar: front shoulders, triceps · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown lying on the flat bench holding two dumbbells above the chest with straight arms, feet flat on the floor. Equipment: a flat bench and a pair of dumbbells. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a flat bench and a pair of dumbbells. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is lying on the flat bench holding two dumbbells above the chest with straight arms, feet flat on the floor. Action: the mannequin lowers the dumbbells to the sides of the chest, then presses them back up. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: elbows about 45 degrees from the body, wrists straight, dumbbells do not clash at the top. The working muscles, mainly the chest, and more dimly the front shoulders, triceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 11. Împins cu gantere pe bancă înclinată

Fișier: `db_incline_press.mp4` · Mușchi: upper chest; secundar: front shoulders, triceps · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown lying on the incline bench holding two dumbbells above the upper chest with straight arms. Equipment: an adjustable bench set to about 30 degrees and a pair of dumbbells. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: an adjustable bench set to about 30 degrees and a pair of dumbbells. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is lying on the incline bench holding two dumbbells above the upper chest with straight arms. Action: the mannequin lowers the dumbbells to the sides of the upper chest, then presses them back up. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: back and hips stay on the bench, controlled path. The working muscles, mainly the upper chest, and more dimly the front shoulders, triceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 12. Împins umeri cu gantere, în picioare

Fișier: `db_shoulder_press.mp4` · Mușchi: shoulders; secundar: triceps, upper back · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing tall holding two dumbbells at ear height, elbows directly under the wrists. Equipment: a pair of dumbbells. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: front view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a pair of dumbbells. Camera: fixed, front view, full body and equipment fully in frame, centered. Start position: the mannequin is standing tall holding two dumbbells at ear height, elbows directly under the wrists. Action: the mannequin presses the dumbbells overhead until the arms are almost vertical, then lowers them back to ear height with elbows at 90 degrees. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: core tight, no arching of the lower back, elbows under the wrists. The working muscles, mainly the shoulders, and more dimly the triceps, upper back, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 13. Ramat cu o mână cu gantera, sprijinit pe bancă

Fișier: `db_one_arm_row.mp4` · Mușchi: lats, upper back; secundar: biceps, rear shoulder · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown one knee and the same-side hand resting on the flat bench, back flat and parallel to the floor, the other hand holding a dumbbell at arm's length. Equipment: a flat bench and one dumbbell. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a flat bench and one dumbbell. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is one knee and the same-side hand resting on the flat bench, back flat and parallel to the floor, the other hand holding a dumbbell at arm's length. Action: the mannequin pulls the dumbbell toward the hip, elbow close to the body, then lowers it back to a straight arm. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: flat back, no twisting of the torso. The working muscles, mainly the lats, upper back, and more dimly the biceps, rear shoulder, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 14. Genuflexiuni goblet cu gantera

Fișier: `db_goblet_squat.mp4` · Mușchi: quadriceps, glutes; secundar: core · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing with feet slightly wider than shoulder-width, holding one dumbbell vertically against the chest with both hands. Equipment: one dumbbell held vertically. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: three-quarter front view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: one dumbbell held vertically. Camera: fixed, three-quarter front view, full body and equipment fully in frame, centered. Start position: the mannequin is standing with feet slightly wider than shoulder-width, holding one dumbbell vertically against the chest with both hands. Action: the mannequin squats down until the thighs are about parallel to the floor, elbows between the knees, then stands back up. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: chest up, heels flat, knees pushed out over the toes. The working muscles, mainly the quadriceps, glutes, and more dimly the core, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 15. Fandări înapoi cu gantere

Fișier: `db_reverse_lunge.mp4` · Mușchi: quadriceps, glutes; secundar: hamstrings, core · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing tall holding a dumbbell in each hand at the sides. Equipment: a pair of dumbbells. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a pair of dumbbells. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing tall holding a dumbbell in each hand at the sides. Action: the mannequin steps back with one leg and lowers until both knees are bent about 90 degrees, then pushes back up to standing; the second repetition uses the other leg. Perform exactly 2 slow, controlled repetitions (one per leg): 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: torso upright, front knee over the ankle, back knee stops just above the floor. The working muscles, mainly the quadriceps, glutes, and more dimly the hamstrings, core, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 16. Ridicări laterale cu gantere

Fișier: `db_lateral_raise.mp4` · Mușchi: side shoulders; secundar: upper back · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing tall holding light dumbbells at the sides, elbows slightly bent. Equipment: a pair of light dumbbells. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: front view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a pair of light dumbbells. Camera: fixed, front view, full body and equipment fully in frame, centered. Start position: the mannequin is standing tall holding light dumbbells at the sides, elbows slightly bent. Action: the mannequin raises the arms out to the sides up to shoulder height, then lowers them slowly. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: no swinging, shoulders stay down, slight bend in the elbows. The working muscles, mainly the side shoulders, and more dimly the upper back, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 17. Îndreptări românești cu gantere

Fișier: `db_romanian_deadlift.mp4` · Mușchi: hamstrings, glutes; secundar: lower back · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing tall holding a dumbbell in front of each thigh. Equipment: a pair of dumbbells. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a pair of dumbbells. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing tall holding a dumbbell in front of each thigh. Action: the mannequin hinges at the hips, sliding the dumbbells down the front of the legs to just below the knees, then stands tall again. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: flat back, knees softly bent, weights stay close to the legs. The working muscles, mainly the hamstrings, glutes, and more dimly the lower back, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

## Scripete de perete (cablu sus și jos)

### 18. Tras de sus la scripete, din genunchi

Fișier: `cable_kneeling_pulldown.mp4` · Mușchi: lats; secundar: biceps, upper back · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown kneeling upright facing the wall pulley, holding one handle in each hand above the head, arms straight. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin, two single handles. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: three-quarter front view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin, two single handles. Camera: fixed, three-quarter front view, full body and equipment fully in frame, centered. Start position: the mannequin is kneeling upright facing the wall pulley, holding one handle in each hand above the head, arms straight. Action: the mannequin pulls the handles down toward the upper chest, driving the elbows down and back, then returns slowly to straight arms. Perform exactly 2 slow, controlled repetitions: 1 second down, 2 seconds up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: torso upright and still, shoulders pulled down away from the ears. The working muscles, mainly the lats, and more dimly the biceps, upper back, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 19. Extensii triceps la scripete cu frânghie

Fișier: `cable_triceps_pushdown.mp4` · Mușchi: triceps · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing facing the wall pulley, holding the rope at chest height with elbows bent and tucked at the sides. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin and a triceps rope. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin and a triceps rope. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing facing the wall pulley, holding the rope at chest height with elbows bent and tucked at the sides. Action: the mannequin extends the elbows to push the rope down until the arms are straight, spreading the rope ends at the bottom, then returns slowly. Perform exactly 2 slow, controlled repetitions: 1 second down, 2 seconds up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: elbows stay fixed at the sides, torso slightly leaning forward and still. The working muscles, mainly the triceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 20. Face pull cu frânghie

Fișier: `cable_face_pull.mp4` · Mușchi: rear shoulders, upper back · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing a step back from the wall pulley, holding the rope with both hands, arms extended toward the pulley at face height. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin and a triceps rope. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: three-quarter side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin and a triceps rope. Camera: fixed, three-quarter side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing a step back from the wall pulley, holding the rope with both hands, arms extended toward the pulley at face height. Action: the mannequin pulls the rope toward the face, separating the hands and pulling the elbows high and back, then returns slowly. Perform exactly 2 slow, controlled repetitions: 1 second pull, 2 seconds return. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: elbows at shoulder height, no leaning back. The working muscles, mainly the rear shoulders, upper back, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 21. Ramat la scripete cu cablul de jos, șezând pe podea

Fișier: `cable_seated_row_floor.mp4` · Mușchi: upper back, lats; secundar: biceps, rear shoulders · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown sitting on the floor facing the low pulley, feet braced against the wall, knees slightly bent, torso upright, arms extended holding the handle. Equipment: a wall-mounted low cable pulley with a weight-plate loading pin and a single handle held with both hands. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a wall-mounted low cable pulley with a weight-plate loading pin and a single handle held with both hands. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is sitting on the floor facing the low pulley, feet braced against the wall, knees slightly bent, torso upright, arms extended holding the handle. Action: the mannequin pulls the handle to the lower ribs, squeezing the shoulder blades, then extends the arms slowly. Perform exactly 2 slow, controlled repetitions: 1 second pull, 2 seconds return. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: torso stays upright, no rocking back and forth. The working muscles, mainly the upper back, lats, and more dimly the biceps, rear shoulders, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 22. Flexii biceps la scripete, cablul de jos

Fișier: `cable_biceps_curl.mp4` · Mușchi: biceps; secundar: forearms · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing facing the low pulley holding the handles with an underhand grip, arms straight, elbows at the sides. Equipment: a wall-mounted low cable pulley with a weight-plate loading pin and two single handles. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a wall-mounted low cable pulley with a weight-plate loading pin and two single handles. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing facing the low pulley holding the handles with an underhand grip, arms straight, elbows at the sides. Action: the mannequin curls the handles up toward the shoulders, then lowers them slowly. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: elbows fixed at the sides, torso still. The working muscles, mainly the biceps, and more dimly the forearms, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 23. Extensii fesieri la scripete, cu manșetă

Fișier: `cable_glute_kickback.mp4` · Mușchi: glutes; secundar: hamstrings · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown standing facing the wall, hands lightly on the wall, ankle strap on one ankle attached to the low cable, torso slightly leaning forward. Equipment: a wall-mounted low cable pulley with a weight-plate loading pin and an ankle strap. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a wall-mounted low cable pulley with a weight-plate loading pin and an ankle strap. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is standing facing the wall, hands lightly on the wall, ankle strap on one ankle attached to the low cable, torso slightly leaning forward. Action: the mannequin kicks the strapped leg straight back by squeezing the glute, then returns it slowly. Perform exactly 2 slow, controlled repetitions: 1 second back, 2 seconds return. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: no arching of the lower back, standing leg slightly bent, hips square. The working muscles, mainly the glutes, and more dimly the hamstrings, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

### 24. Abdomene la scripete, din genunchi, cu frânghie

Fișier: `cable_kneeling_crunch.mp4` · Mușchi: abs; secundar: obliques · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown kneeling facing the wall pulley, holding the rope ends beside the head. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin and a triceps rope. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a wall-mounted high cable pulley with a weight-plate loading pin and a triceps rope. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is kneeling facing the wall pulley, holding the rope ends beside the head. Action: the mannequin curls the torso down, bringing the elbows toward the thighs by contracting the abs, then returns slowly. Perform exactly 2 slow, controlled repetitions: 1 second down, 2 seconds up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: hips stay still, the movement comes from rounding the spine, not from the arms. The working muscles, mainly the abs, and more dimly the obliques, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

## Banca romană și atașamentul pentru picioare

### 25. Hiperextensii la banca romană 45°

Fișier: `back_extension_45.mp4` · Mușchi: lower back, glutes; secundar: hamstrings · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown on the 45-degree roman chair, hips on the pad, ankles under the rollers, body in a straight line, arms crossed over the chest. Equipment: a 45-degree roman chair (hyperextension bench) with hip pads and ankle rollers. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a 45-degree roman chair (hyperextension bench) with hip pads and ankle rollers. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is on the 45-degree roman chair, hips on the pad, ankles under the rollers, body in a straight line, arms crossed over the chest. Action: the mannequin hinges at the hips to lower the torso, then raises it back until the body is in a straight line again. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: neutral neck, no over-arching at the top. The working muscles, mainly the lower back, glutes, and more dimly the hamstrings, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 26. Extensii pentru cvadricepși, la bancă

Fișier: `leg_extension_bench.mp4` · Mușchi: quadriceps · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown sitting on the end of the bench, holding the sides, ankles hooked under the lower foam rollers of the leg attachment, knees bent at 90 degrees. Equipment: a weight bench with a plate-loaded leg extension attachment. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a weight bench with a plate-loaded leg extension attachment. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is sitting on the end of the bench, holding the sides, ankles hooked under the lower foam rollers of the leg attachment, knees bent at 90 degrees. Action: the mannequin extends the knees until the legs are straight, squeezes the thighs, then lowers slowly. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: back stays still, no kicking or swinging. The working muscles, mainly the quadriceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 27. Flexii pentru femurali, culcat, la bancă

Fișier: `leg_curl_bench_lying.mp4` · Mușchi: hamstrings; secundar: calves · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown lying face down on the bench, knees just past the end, heels hooked under the upper foam rollers of the leg attachment, legs straight. Equipment: a weight bench with a plate-loaded leg curl attachment. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a weight bench with a plate-loaded leg curl attachment. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is lying face down on the bench, knees just past the end, heels hooked under the upper foam rollers of the leg attachment, legs straight. Action: the mannequin bends the knees to curl the rollers toward the glutes, then lowers slowly. Perform exactly 2 slow, controlled repetitions: 1 second up, 2 seconds down. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: hips stay pressed into the bench. The working muscles, mainly the hamstrings, and more dimly the calves, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

## Greutatea corpului și abdomen

### 28. Plank

Fișier: `plank.mp4` · Mușchi: abs; secundar: shoulders, glutes · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown holding a forearm plank on the mat: elbows under the shoulders, body in a straight line from head to heels. Equipment: a simple exercise mat. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a simple exercise mat. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is holding a forearm plank on the mat: elbows under the shoulders, body in a straight line from head to heels. Action: the mannequin holds the plank completely still for the whole clip, with only calm, subtle breathing. Perform a steady 8-second hold (no repetitions). The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: hips level, not sagging or piked, neck neutral. The working muscles, mainly the abs, and more dimly the shoulders, glutes, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 29. Dead bug

Fișier: `dead_bug.mp4` · Mușchi: abs · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown lying on the back on the mat, arms pointing to the ceiling, hips and knees bent at 90 degrees. Equipment: a simple exercise mat. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: three-quarter side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a simple exercise mat. Camera: fixed, three-quarter side view, full body and equipment fully in frame, centered. Start position: the mannequin is lying on the back on the mat, arms pointing to the ceiling, hips and knees bent at 90 degrees. Action: the mannequin slowly extends one arm overhead and the opposite leg toward the floor, returns, then repeats with the other side. Perform exactly 2 slow repetitions (one per side): 2 seconds out, 1 second back. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: lower back stays pressed into the mat, slow and controlled. The working muscles, mainly the abs, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 30. Roata pentru abdomen, din genunchi

Fișier: `ab_wheel_rollout_kneeling.mp4` · Mușchi: abs; secundar: lats, shoulders · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown kneeling on the mat holding the ab wheel on the floor under the shoulders. Equipment: an ab wheel and an exercise mat. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: an ab wheel and an exercise mat. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is kneeling on the mat holding the ab wheel on the floor under the shoulders. Action: the mannequin rolls the wheel forward, extending the body as far as possible while keeping a flat back, then pulls back to the start using the abs. Perform exactly 2 slow, controlled repetitions: 2 seconds out, 1 second back. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: no sagging of the lower back, short range for beginners. The working muscles, mainly the abs, and more dimly the lats, shoulders, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 31. Flotări cu genunchii sprijiniți

Fișier: `kneeling_push_up.mp4` · Mușchi: chest; secundar: triceps, front shoulders · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown in a push-up position on the knees, hands slightly wider than the shoulders, body straight from head to knees. Equipment: an exercise mat. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: an exercise mat. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is in a push-up position on the knees, hands slightly wider than the shoulders, body straight from head to knees. Action: the mannequin lowers the chest toward the floor, then pushes back up. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: body stays straight, elbows about 45 degrees from the body. The working muscles, mainly the chest, and more dimly the triceps, front shoulders, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

## Aparate de sală (din designul aplicației)

### 32. Presă piept la aparat

Fișier: `machine_chest_press.mp4` · Mușchi: chest; secundar: front shoulders, triceps · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown sitting on the chest press machine, back against the pad, handles at chest height. Equipment: a seated chest press machine with a weight stack. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a seated chest press machine with a weight stack. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is sitting on the chest press machine, back against the pad, handles at chest height. Action: the mannequin pushes the handles forward until the arms are almost straight, without locking the elbows, then returns slowly. Perform exactly 2 slow, controlled repetitions: 1 second out, 2 seconds back. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: back stays against the pad, shoulders down. The working muscles, mainly the chest, and more dimly the front shoulders, triceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 33. Presă picioare la 45°

Fișier: `machine_leg_press_45.mp4` · Mușchi: quadriceps, glutes; secundar: hamstrings · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown sitting in the leg press, back against the pad, feet shoulder-width on the platform, legs extended without locked knees. Equipment: a 45-degree plate-loaded leg press machine. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a 45-degree plate-loaded leg press machine. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is sitting in the leg press, back against the pad, feet shoulder-width on the platform, legs extended without locked knees. Action: the mannequin lowers the platform by bending the knees to about 90 degrees, then pushes it back up. Perform exactly 2 slow, controlled repetitions: 2 seconds down, 1 second up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: lower back stays on the pad, knees never fully locked. The working muscles, mainly the quadriceps, glutes, and more dimly the hamstrings, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 34. Ramat la scripete, șezând (aparat)

Fișier: `machine_seated_cable_row.mp4` · Mușchi: upper back, lats; secundar: biceps · Format: 16:9

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown sitting on the row machine, feet on the platform, knees slightly bent, arms extended holding the handle. Equipment: a seated cable row machine with a weight stack and a close-grip handle. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: side view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 16:9.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a seated cable row machine with a weight stack and a close-grip handle. Camera: fixed, side view, full body and equipment fully in frame, centered. Start position: the mannequin is sitting on the row machine, feet on the platform, knees slightly bent, arms extended holding the handle. Action: the mannequin pulls the handle to the lower ribs, squeezing the shoulder blades, then extends the arms slowly. Perform exactly 2 slow, controlled repetitions: 1 second pull, 2 seconds return. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: torso upright and still. The working muscles, mainly the upper back, lats, and more dimly the biceps, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 16:9.
```

### 35. Tras la piept la aparat (helcometru)

Fișier: `machine_lat_pulldown.mp4` · Mușchi: lats; secundar: biceps, upper back · Format: 9:16

**Imaginea de start** (opțional)

```
Clean 3D render for a fitness app. A smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes, shown sitting at the lat pulldown machine, thighs under the pads, holding the wide bar overhead with straight arms. Equipment: a lat pulldown machine with a weight stack and a wide bar. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Camera: three-quarter front view, full body and equipment fully in frame, centered. Correct, safe exercise form. No text, no logos, no other people. Aspect ratio 9:16.
```

**Video**

```
Seamless looping 8-second 3D animation for a fitness app. Character: a smooth, matte light-grey 3D mannequin with gender-neutral athletic proportions, a simple oval head with no facial features, realistic but subtle muscle definition, wearing lime-green shorts (#D6F84A) and plain dark training shoes. Setting: a dark charcoal studio stage (#0B0C0E) with a soft spotlight from above, a faint circular floor reflection under the figure, nothing else in the background. Equipment: a lat pulldown machine with a weight stack and a wide bar. Camera: fixed, three-quarter front view, full body and equipment fully in frame, centered. Start position: the mannequin is sitting at the lat pulldown machine, thighs under the pads, holding the wide bar overhead with straight arms. Action: the mannequin pulls the bar down to the upper chest, driving the elbows down, then returns slowly. Perform exactly 2 slow, controlled repetitions: 1 second down, 2 seconds up. The last frame matches the first frame so the clip loops perfectly. Correct, safe technique: slight lean back, no swinging. The working muscles, mainly the lats, and more dimly the biceps, upper back, glow softly with an iridescent blue-violet-pink holographic light (#7FD6FF to #B9A4FF to #FF9EC6) that pulses brighter at the hardest point of each repetition; all other muscles stay matte grey. No text, no captions, no numbers, no arrows, no logos, no music or voice, no other people, no camera shake, no cuts, no extra limbs, hands and feet anatomically correct and firmly on the equipment. Aspect ratio 9:16.
```

## Mesaj pentru Claude Code (când ai primele clipuri)

```
Am generat animații pentru exerciții, în assets/exercise_media/, cu numele din design/animatii/Prompturi animatii exercitii.md.
1. Potrivește numele fișierelor cu ID-urile din ExerciseCatalog. Spune-mi ce exerciții din catalog nu au încă prompt și scrie-le prompturile în același fișier, cu același șablon (personaj, scenă, strălucirea mușchilor, „fără text”), ca să le generez și pe ele. Adaugă în catalog exercițiile din fișier care lipsesc (de ex. hiperextensii la banca romană, extensii și flexii la atașamentul de picioare, exercițiile la scripetele de perete) și echipamentul lor: rack cu bară de tracțiuni, scripete de perete sus/jos, bancă romană 45°, atașament pentru picioare, roată pentru abdomen, benzi elastice.
2. Adaugă o implementare ExerciseAnimation care redă clipul în buclă, fără sunet (video_player), cu fallback la silueta actuală când un exercițiu nu are clip. Pentru exercițiile pe o singură parte, oglindește clipul la nevoie.
3. Cue-urile din ExerciseMedia trebuie să se potrivească cu clipul: durata unei repetări vine din tempo, iar o buclă de 8 s conține 2 repetări. Propune-mi cum sincronizezi indicațiile cu video-ul înainte de implementare.
4. Respectă Reduce Motion: cu animațiile reduse, clipul stă oprit pe primul cadru.
Arată-mi planul înainte de cod.
```
