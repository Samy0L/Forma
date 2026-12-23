# Măsurătoarea recunoașterii aparatelor (Etapa 7, pasul 7A)

Scriptul compară, pe aceleași poze reale și cu același prompt, trei modele pe Vertex AI, endpoint-ul multi-regiune **„eu”**:
- `claude-haiku-5-5`;
- `claude-sonnet-5-5`;
- `gemini-3.8-flash`.

Aplicația nu se schimbă la pasul ăsta.

Pentru fiecare poză, fiecare model răspunde cu un JSON:
- **`confident`:** un tip, din cele 21 ale aplicației;
- **`unsure`:** 2–3 variante, ca „Confirmă” din aplicație;
- **`none`:** niciun aparat din listă.

Scriptul verifică fiecare răspuns. Raportul arată:
- pe fiecare tip, cât de des e sigur și corect, nesigur (și dacă varianta bună era printre variante), „nimic” sau greșit;
- precizia fiecărui tip spus „sigur” și confuziile cele mai dese;
- costul mediu pe poză și timpul de răspuns (medie, mediană, p90).

**Ce pleacă spre Google:** doar poza, micșorată la 1024 px pe latura lungă, ca JPEG fără EXIF (fără GPS, dată sau modelul telefonului). Lângă ea pleacă și textul „sală” sau „acasă”, dacă îl pui în CSV. Numele fișierelor rămân la tine.

**Unde se scriu rezultatele:** raportul (`raport-….md`) și rezultatele pe fiecare poză (`rezultate-….jsonl`) se scriu lângă poze, în afara repo-ului.

## Reguli pe care scriptul le impune

- **Regiunea:** doar „eu”. Orice altă valoare, inclusiv din `CLOUD_ML_REGION` sau `GOOGLE_CLOUD_LOCATION`, oprește scriptul.
- **Autentificarea:** doar prin gcloud (Application Default Credentials). Scriptul se oprește:
  - dacă e setată una din variabilele `GOOGLE_APPLICATION_CREDENTIALS`, `GOOGLE_API_KEY`, `GEMINI_API_KEY`, `ANTHROPIC_API_KEY` sau `ANTHROPIC_AUTH_TOKEN`;
  - dacă credențialele vin dintr-un fișier de chei al unui cont de serviciu.
- **Folderele:** cel cu poze și cel pentru rezultate trebuie să fie în afara repo-ului.
- **Confirmarea:** înainte de apeluri, scriptul arată numărul lor și o estimare de cost, apoi cere confirmare. `--yes` sare peste întrebare.

## Pașii pentru tine

### 1. Contul și proiectul Google Cloud
1. Intră în [console.cloud.google.com](https://console.cloud.google.com) cu contul tău Google.
2. **Facturarea:** Billing › Create account, cu cardul tău. Vertex AI nu merge fără ea.
3. **Proiectul:** în selectorul de proiecte de sus, New project.
   - Numele: de exemplu `forma-vision-eval`. Notează ID-ul proiectului, pentru că îl dai scriptului la `--project`.
   - Leagă proiectul de contul de facturare.
4. **Unde se procesează datele:** un proiect Google Cloud nu are o locație proprie. Procesarea rămâne în UE pentru că scriptul folosește doar endpoint-ul „eu”, iar Google ține procesarea acelui endpoint în statele membre UE. Dacă ai o organizație Google Cloud, poți restrânge și resursele la UE: politica *Resource Location Restriction*, `in:eu-locations`. Pentru un cont personal nu e nevoie.

### 2. Vertex AI și modelele
1. **API-ul:** APIs & Services › Library › **Vertex AI API** › Enable. Sau, după pasul 4: `gcloud services enable aiplatform.googleapis.com`.
2. **Claude Haiku 5.5:** Vertex AI › **Model Garden**, caută „Claude Haiku 5.5” și apasă **Enable**. Accepți condițiile Anthropic; formularul poate cere câteva detalii despre folosire.
3. **Claude Sonnet 5.5:** la fel.
4. **Gemini 3.8 Flash:** nu trebuie activat separat.
5. **Cota:** dacă la probă (pasul 6) apare o eroare de cotă (`429`, „quota”) pentru un model Claude, mergi la IAM & Admin › Quotas. Filtrează după „anthropic” și regiunea „eu”, apoi cere o creștere mică. Scriptul trimite pozele una câte una, deci cota implicită ar trebui să ajungă.

### 3. Alerta de buget
1. Billing › **Budgets & alerts** › Create budget.
2. Ce alegi:
   - **Scope:** doar proiectul `forma-vision-eval`.
   - **Suma:** de exemplu 10 (în moneda contului).
   - **Pragurile:** 50%, 90% și 100% din cheltuiala reală, cu email către administratorii facturării (adică tu).
3. **Atenție:** alerta doar anunță, nu oprește cheltuiala. O rulare cu 200 de poze la toate cele trei modele costă în jur de **3 USD** (estimare: Sonnet ~2, Gemini ~0,8, Haiku ~0,1).

### 4. gcloud și autentificarea
1. Instalează **Google Cloud CLI** (installerul pentru Windows de pe cloud.google.com/sdk).
2. Într-un terminal nou:
   ```
   gcloud auth login
   gcloud config set project forma-vision-eval
   gcloud auth application-default login
   gcloud auth application-default set-quota-project forma-vision-eval
   ```
3. Nu crea chei de cont de serviciu și nu descărca fișiere JSON cu chei: scriptul le refuză.
4. Când termini măsurătoarea, poți retrage accesul local cu `gcloud auth application-default revoke`.

### 5. Pozele și etichetele
1. Fă un folder **în afara repo-ului**, de exemplu `D:\poze-aparate`.
2. Pune pozele în el, ca JPEG, PNG sau WebP. Pozele HEIC de pe iPhone se convertesc întâi în JPEG.
3. Lângă poze pune `etichete.csv` (UTF-8):
   ```
   fisier,tip,profil
   banca_romana_1.jpg,romanChair,acasa
   scripete_perete_2.jpg,wallCable,acasa
   sala_04.jpg,latPulldownMachine,sala
   camera_goala.jpg,nimic,
   ```
   - **`tip`:** unul din: `chestPressMachine`, `shoulderPressMachine`, `latPulldownMachine`, `seatedRowMachine`, `cableStation`, `legPressMachine`, `legExtensionMachine`, `legCurlMachine`, `adjustableBench`, `flatBench`, `dumbbells`, `adjustableDumbbells`, `barbell`, `ezBar`, `powerRack`, `wallCable`, `romanChair`, `benchLegAttachment`, `abWheel`, `resistanceBands`, `exerciseBike`. Sau `nimic`, pentru o poză fără aparat din listă.
   - **`profil`** (opțional): `sala`, `acasa` sau gol.
4. Câte poze și ce fel:
   - 100–200 de poze, cel puțin 5–10 pentru fiecare tip;
   - mai multe pentru echipamentul de acasă, care variază mult: bancă romană, scripete de perete (și unul improvizat), atașament pentru picioare;
   - câteva poze `nimic`;
   - fă-le ca un începător: telefonul în mână, unghiuri și lumini diferite;
   - fără fețe, dacă se poate.

### 6. Rularea
Într-un mediu Python **în afara repo-ului**:
```
python -m venv %USERPROFILE%\forma-vision-venv
%USERPROFILE%\forma-vision-venv\Scripts\activate
pip install -r tool\vision_eval\requirements.txt
```
Din rădăcina repo-ului:
```
python tool\vision_eval\run_eval.py D:\poze-aparate --dry-run
python tool\vision_eval\run_eval.py D:\poze-aparate --project forma-vision-eval --limit 3
python tool\vision_eval\run_eval.py D:\poze-aparate --project forma-vision-eval
```
- **`--dry-run`** verifică pozele și etichetele fără niciun apel.
- **`--limit 3`** e o probă pe 3 poze, care arată dacă modelele sunt activate și dacă merge autentificarea.
- **Rularea completă** durează câteva minute; Ctrl+C o oprește și scrie un raport cu ce s-a făcut.

Alte opțiuni:
- `--models haiku,gemini`: doar o parte din modele;
- `--effort medium`: mai multă gândire, la toate modelele (implicit `low`);
- `--out D:\rezultate`: alt dosar pentru rezultate, tot în afara repo-ului.

La final, trimite-mi `raport-….md`. Are numele fișierelor, dar nu și pozele.

## Prețurile

Sunt în `pricing.py`, în USD pe 1M tokeni, pentru multi-regiunea UE:
- **Claude:** din pagina „Partner Models Pricing” a Vertex AI;
- **Gemini 3.8 Flash:** preluat dintr-o sursă terță. Verifică-l pe [pagina de prețuri Vertex AI](https://cloud.google.com/vertex-ai/generative-ai/pricing) înainte de rulare.

Costul din raport vine din tokenii raportați de fiecare răspuns, cu gândirea plătită ca ieșire.

## Testele

Testele folosesc un client fals: niciun apel, nicio cheie. Au nevoie doar de Pillow.
```
python -m unittest discover -s tool/vision_eval/tests
```
