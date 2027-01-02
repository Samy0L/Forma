# TEST · nu pentru publicare

# Politica de confidențialitate Forma (versiune de test, `test-1`)

> Acest document e un **înlocuitor pentru teste**. Nu e un text juridic, nu a fost verificat de un jurist și **nu se publică**. Lista de mai jos rezumă deciziile de până acum; versiunea reală se scrie înainte de lansare (vezi TODO.md).

- Datele contului (prenume, nume opțional, email, telefon opțional, localitate) stau pe un server din UE (Supabase, Frankfurt).
- Tokenul de autentificare conține doar id-ul contului și rolul din aplicație.
- Pozele de progres nu ajung niciodată pe server.
- Calendarul: evenimentele au titlul neutru „Forma · Antrenament”; nimic din calendar nu pleacă de pe telefon.
- La ștergerea contului se șterg datele lui; mesajele raportate și aflate în moderare se păstrează cel mult 90 de zile, doar pentru moderare.

## Datele de sănătate {#sanatate}

Versiunea `test-2` a acordului (01.01.2027): cuprinde și datele de nutriție. Cine a acceptat `test-1` e întrebat din nou.

Accidentările, greutățile, istoricul antrenamentelor și datele de nutriție (înălțimea, greutatea, vârsta, sexul, cât te miști, scopul și jurnalul alimentar) ajung în cont doar cu acordul separat pentru datele de sănătate. Fără acord, rămân doar pe telefon. Acordul se poate retrage oricând din Profil; atunci copia din cont se șterge.

Datele de nutriție se pot șterge și separat, din Profil › Nutriție › „Șterge datele de nutriție”: de pe telefon și din cont. În cont rămâne doar momentul ștergerii, ca să dispară și de pe celelalte telefoane ale tale.

## Statistici anonime {#statistici}

Doar cu acord: statistici despre folosirea aplicației, găzduite în UE. Oprite implicit.

## Noutăți prin notificări {#noutati}

Doar cu acord: funcții noi și provocări din comunitate. Oprite implicit.

## Recunoașterea aparatelor {#recunoasterea-aparatelor}

Opțională, doar cu cont și doar cu acordul separat „Recunoaștere aparate în cloud”, cerut la prima scanare. Fără acord, alegi aparatul din listă; alegerea merge și fără internet.

- **Ce pleacă:** poza aparatului, micșorată pe telefon la cel mult 1024 px, ca JPEG fără EXIF (fără locație, dată sau modelul telefonului), și dacă scanezi la sală sau acasă. Nu pleacă numele, emailul sau locația ta. Serverul verifică încă o dată poza și refuză una cu metadate.
- **Unde:** la Google Vertex AI (Google Cloud), în regiunea UE, ca împuternicit. Poza trece prin serverul Forma din UE (Supabase, Frankfurt) doar cât durează recunoașterea.
- **Ce păstrăm:** poza nu se păstrează la noi: nu se salvează pe server, nu apare în jurnale sau în erori. Păstrăm doar numărul de scanări pe zi (azi și ieri), pentru limita de 30 de scanări pe zi; apare în „Exportă datele mele” și se șterge odată cu contul.
- **Cât păstrează Google:** de verificat la Google înainte de lansare (condițiile Vertex AI pentru păstrarea datelor și folosirea lor).
- **Fotografiază doar aparatul, fără oameni.**
- Acordul se retrage oricând din Profil › Acordurile tale; după retragere, scanarea trece imediat la alegerea din listă.
