# Besvarelse - Refleksjon og Analyse

**Student:** [Ditt navn]

**Studentnummer:** [Ditt studentnummer]

**Dato:** [Innleveringsdato]

---

## Del 1: Datamodellering

### Oppgave 1.1: Entiteter og attributter

Kunder
stasjoner
lås
sykler
utleir

**Identifiserte entiteter:**
Kunder:

- kunde_id PK
- fornavn
- etternavn
- mobilnummer
- epost
- registrert_dato

Stajoner:

- stasjon_id PK
- navn
- adresse
- by

Lås:

- lås_id PK
- stasjon_id FK

Sykler:

- sykkel_id PK
- registrert_dato (når sykkelen ble lagt til systemet)
- stasjon_id (hvilken stasjon sykkelen er parkert på, NULL hvis
  utleid)

- lås_id (hvilken lås sykkelen er låst med, NULL hvis utleid)

Utlier:

- utleie_id (unik identifikator)
- kunde_id (hvem som leide)
- sykkel_id (hvilken sykkel)
- utlevert (tidspunkt sykkelen ble låst opp)
- innlevert (tidspunkt sykkelen ble levert tilbake, NULL hvis fortsatt utleid)
- beløp (beløpet som ble belastet, NULL til sykkelen er levert)

Jeg har valgt disse fem entitetene fordi de representerer de sentrale "tingene" systemet må holde styr på. Vi har ikke laget en egen entitet for priser fordi oppgaveteksten eksplisitt sier at det holder å registrere leiebeløpet direkte på utleien. stasjon_id og lås_id er lagret direkte på sykler fordi vi til enhver tid trenger å vite hvor en sykkel befinner seg — NULL-verdier brukes for å indikere at sykkelen er utleid.

[Skriv ditt svar her - list opp alle entitetene du har identifisert]

**Attributter for hver entitet:**

[Skriv ditt svar her - list opp attributtene for hver entitet]

---

### Oppgave 1.2: Datatyper og `CHECK`-constraints

**Valgte datatyper og begrunnelser:**

[Skriv ditt svar her - forklar hvilke datatyper du har valgt for hver attributt og hvorfor]. **Valgte datatyper og begrunnelser:**

SERIAL brukes for alle ID-kolonner fordi databasen genererer dem automatisk.
VARCHAR brukes for tekstverdier med en fornuftig makslengde.
TIMESTAMP brukes for dato og klokkeslett.
DECIMAL(10,2) brukes for beløp fordi penger krever eksakt desimalpresisjon.
INT brukes for fremmednøkler som refererer til andre tabellers ID-kolonner.

kunder:

- kunde_id SERIAL — auto-generert unik identifikator
- fornavn VARCHAR(50) — navn trenger ikke mer enn 50 tegn
- etternavn VARCHAR(50) — samme som fornavn
- mobilnummer VARCHAR(20) — tekst fordi det kan inneholde + og er ikke et tall vi regner med
- epost VARCHAR(100) — tekst, maks 100 tegn er mer enn nok for en epostadresse
- registrert_dato TIMESTAMP — dato og klokkeslett for registrering

stasjoner:

- stasjon_id SERIAL — auto-generert unik identifikator
- navn VARCHAR(100) — stasjonsnavn
- adresse VARCHAR(200) — gateadresse
- by VARCHAR(100) — bynavn

lås:

- lås_id SERIAL — auto-generert unik identifikator
- stasjon_id INT — fremmednøkkel til stasjoner

sykler:

- sykkel_id SERIAL — auto-generert unik identifikator
- registrert_dato TIMESTAMP — når sykkelen ble lagt til systemet
- stasjon_id INT — fremmednøkkel til stasjoner, NULL hvis utleid
- lås_id INT — fremmednøkkel til lås, NULL hvis utleid

utleier:

- utleie_id SERIAL — auto-generert unik identifikator
- kunde_id INT — fremmednøkkel til kunder
- sykkel_id INT — fremmednøkkel til sykler
- utlevert TIMESTAMP — tidspunkt sykkelen ble låst opp
- innlevert TIMESTAMP — tidspunkt sykkelen ble levert, NULL hvis fortsatt utleid
- beløp DECIMAL(10,2) — pengebeløp krever eksakt desimalpresisjon

**`CHECK`-constraints:**

[Skriv ditt svar her - list opp alle CHECK-constraints du har lagt til og forklar hvorfor de er nødvendige]
**`CHECK`-constraints:**

- CHECK (mobilnummer ~ '^\+[0-9]{7,15}$')
  Sikrer at mobilnummer starter med + etterfulgt av 7-15 sifre (internasjonalt format).

- CHECK (epost ~ '^[^@]+@[^@]+\.[^@]+$')
  Sikrer at epost inneholder @ og et domene med punktum.

- CHECK (innlevert > utlevert)
  Sikrer at innleveringstidspunktet alltid er etter utleveringstidspunktet.

- CHECK (beløp >= 0)
  Sikrer at beløpet aldri kan være negativt.

kunder:

- CHECK (mobilnummer ~ '^\+[0-9]{7,15}$')
  Mobilnummer må starte med + etterfulgt av 7-15 sifre (internasjonalt format).
  Dette forhindrer at ugyldige numre blir registrert.

- CHECK (epost ~ '^[^@]+@[^@]+\.[^@]+$')
  Epost må inneholde @ og et domene med punktum.
  Dette er en enkel validering som fanger åpenbare feil.

utleier:

- CHECK (innlevert > utlevert)
  Innleveringstidspunktet må være etter utleveringstidspunktet.
  Det gir ingen mening å levere en sykkel før du har hentet den.

- CHECK (beløp >= 0)
  Beløpet kan ikke være negativt.
  En utleie kan ikke koste minus penger.

**ER-diagram:**

[Legg inn mermaid-kode eller eventuelt en bildefil fra `mermaid.live` her]

```mermaid
erDiagram
    kunder {
        SERIAL kunde_id PK
        VARCHAR fornavn
        VARCHAR etternavn
        VARCHAR mobilnummer
        VARCHAR epost
        TIMESTAMP registrert_dato
    }

    stasjoner {
        SERIAL stasjon_id PK
        VARCHAR navn
        VARCHAR adresse
        VARCHAR by
    }

    las {
        SERIAL las_id PK
        INT stasjon_id FK
    }

    sykler {
        SERIAL sykkel_id PK
        TIMESTAMP registrert_dato
        INT stasjon_id FK
        INT las_id FK
    }

    utleier {
        SERIAL utleie_id PK
        INT kunde_id FK
        INT sykkel_id FK
        TIMESTAMP utlevert
        TIMESTAMP innlevert
        DECIMAL belop
    }

    stasjoner ||--o{ las : "har mange låser"
    stasjoner ||--o{ sykler : "parkert på"
    las ||--o| sykler : "låser"
    kunder ||--o{ utleier : "leier"
    sykler ||--o{ utleier : "utleid i"

    Merk: Mermaid støtter ikke norske tegn (å, æ, ø) i entitetsnavn,
derfor er "lås" skrevet som "las" og "beløp" som "belop" i diagramkoden.
```

---

### Oppgave 1.3: Primærnøkler

**Valgte primærnøkler og begrunnelser:**

[Skriv ditt svar her - forklar hvilke primærnøkler du har valgt for hver entitet og hvorfor]

**Naturlige vs. surrogatnøkler:**

[Skriv ditt svar her - diskuter om du har brukt naturlige eller surrogatnøkler og hvorfor]
**Valgte primærnøkler og begrunnelser:**

- kunder → kunde_id (SERIAL)
- stasjoner → stasjon_id (SERIAL)
- lås → lås_id (SERIAL)
- sykler → sykkel_id (SERIAL)
- utleier → utleie_id (SERIAL)

Alle primærnøkler er surrogatnøkler av typen SERIAL.
Databasen genererer dem automatisk og de endrer seg aldri.

**Naturlige vs. surrogatnøkler:**

Naturlige nøkler som mobilnummer eller epost kunne teknisk identifisert
en kunde unikt, men disse kan endres over tid. Hvis mobilnummer brukes
som primærnøkkel og kunden bytter nummer, må alle fremmednøkler som
refererer til denne kunden oppdateres overalt i databasen. Surrogatnøkler
unngår dette problemet fullstendig.

**Oppdatert ER-diagram:**

[Legg inn mermaid-kode eller eventuelt en bildefil fra `mermaid.live` her]

---

### Oppgave 1.4: Forhold og fremmednøkler

**Identifiserte forhold og kardinalitet:**

- stasjoner → lås : en-til-mange (én stasjon har mange låser)
- stasjoner → sykler : en-til-mange (én stasjon har mange sykler parkert)
- lås → sykler : en-til-en (én sykkel er låst med én lås om gangen)
- kunder → utleier : en-til-mange (én kunde kan ha mange utleier)
- sykler → utleier : en-til-mange (én sykkel kan ha mange utleier over tid)

Det finnes ingen mange-til-mange forhold i denne modellen,
derfor er ingen koblingstabell nødvendig.

**Fremmednøkler:**

- lås.stasjon_id → stasjoner.stasjon_id
- sykler.stasjon_id → stasjoner.stasjon_id
- sykler.lås_id → lås.lås_id
- utleier.kunde_id → kunder.kunde_id
- utleier.sykkel_id → sykler.sykkel_id

Fremmednøkler sikrer referanseintegritet, det vil si at databasen
ikke tillater at en sykkel refererer til en stasjon som ikke eksisterer.

**Oppdatert ER-diagram:**

[Legg inn mermaid-kode eller eventuelt en bildefil fra `mermaid.live` her]

---

### Oppgave 1.5: Normalisering

**Vurdering av 1. normalform (1NF):**

Modellen tilfredsstiller 1NF. Alle attributter inneholder atomære verdier,
det vil si ingen lister eller sammensatte verdier. Hver tabell har en
unik primærnøkkel og ingen kolonner inneholder gjentakende grupper.

**Vurdering av 2. normalform (2NF):**

Modellen tilfredsstiller 2NF. Alle tabeller bruker enkle surrogatnøkler
(SERIAL), derfor er partielle avhengigheter umulige. Alle ikke-nøkkel
attributter er fullt avhengige av hele primærnøkkelen.

**Vurdering av 3. normalform (3NF):**

Modellen tilfredsstiller 3NF. Det finnes ingen transitive avhengigheter,
det vil si at ingen ikke-nøkkel attributt er avhengig av en annen
ikke-nøkkel attributt. For eksempel er beløp i utleier direkte avhengig
av utleie_id, ikke av kunde_id eller sykkel_id.

**Eventuelle justeringer:**
Ingen justeringer var nødvendige. Modellen tilfredsstiller 3NF
slik den ble designet fra starten.

---

## Del 2: Database-implementering

### Oppgave 2.1: SQL-skript for database-initialisering

**Plassering av SQL-skript:**

[Bekreft at du har lagt SQL-skriptet i `init-scripts/01-init-database.sql`]

**Antall testdata:**

- Kunder: [antall]
- Sykler: [antall]
- Sykkelstasjoner: [antall]
- Låser: [antall]
- Utleier: [antall]

---

### Oppgave 2.2: Kjøre initialiseringsskriptet

**Dokumentasjon av vellykket kjøring:**
docker-compose up -d ble kjørt uten feil. Alle tabeller ble opprettet
og populert med testdata via init-scripts/01-init-database.sql.

**Spørring mot systemkatalogen:**

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

**Resultat:**

## table_name

kunder
las
stasjoner
sykler
utleier
(5 rows)

- Kunder: 5
- Sykler: 100
- Sykkelstasjoner: 5
- Låser: 100
- Utleier: 50

---

## Del 3: Tilgangskontroll

### Oppgave 3.1: Roller og brukere

**SQL for å opprette rolle:**

CREATE ROLE admin_rolle WITH LOGIN PASSWORD 'admin123' SUPERUSER;
CREATE ROLE kunde;

**SQL for å opprette bruker:**

CREATE USER kunde_1 WITH PASSWORD 'kunde123';
GRANT kunde TO kunde_1;

**SQL for å tildele rettigheter:**

GRANT SELECT ON stasjoner TO kunde;
GRANT SELECT ON sykler TO kunde;
GRANT SELECT ON kunder TO kunde;
GRANT SELECT ON utleier TO kunde;
GRANT SELECT ON las TO kunde;

**Resultat etter kjøring:**

Role name | Attributes | Member of
-------------+---------------+-----------
admin_rolle | Superuser | {}
kunde | Cannot login | {}
kunde_1 | | {kunde}

### Oppgave 3.2: Begrenset visning for kunder

**SQL for VIEW:**

````sql
CREATE OR REPLACE VIEW mine_utleier AS
SELECT
    u.utleie_id,
    u.sykkel_id,
    u.utlevert,
    u.innlevert,
    u.belop
FROM utleier u
JOIN kunder k ON u.kunde_id = k.kunde_id
WHERE k.kunde_id = current_user::INT;

GRANT SELECT ON mine_utleier TO kunde;

**Ulempe med VIEW vs. POLICIES:**
En VIEW filtrerer data basert på en fast betingelse, men den kan ikke
dynamisk tilpasse seg hvem som er innlogget uten ekstra logikk.
Row Level Security (POLICY) i PostgreSQL er mer fleksibel fordi den
automatisk filtrerer rader basert på den innloggede brukeren for alle
spørringer mot tabellen, uten at brukeren kan omgå det.
Med en VIEW kan en bruker med direkte tilgang til tabellen fortsatt
lese alle rader, mens en POLICY håndheves alltid på tabellnivå.

---

###  Del 4: Analyse og Refleksjon

### Oppgave 4.1: Lagringskapasitet

**Totalt antall utleier per år:**

Høysesong (mai-september):    5 måneder × 20000 = 100 000 utleier
Mellomsesong (mars, april, oktober, november): 4 måneder × 5000 = 20 000 utleier
Lavsesong (desember-februar): 3 måneder × 500   =  1 500 utleier

Totalt: 121 500 utleier per år

**Estimat for lagringskapasitet:**

Hver rad i utleier-tabellen inneholder:
- utleie_id:   4 bytes (INT)
- kunde_id:    4 bytes (INT)
- sykkel_id:   4 bytes (INT)
- utlevert:    8 bytes (TIMESTAMP)
- innlevert:   8 bytes (TIMESTAMP)
- belop:       8 bytes (DECIMAL)
Total per rad: ~36 bytes

121 500 utleier × 36 bytes = ~4 374 000 bytes ≈ 4.4 MB

I tillegg kommer overhead fra PostgreSQL (indekser, metadata): ~3x
Totalt estimat for utleier-tabellen: ~13 MB

De andre tabellene (kunder, sykler, stasjoner, las) er små og statiske.
Totalt for hele databasen første år: anslagsvis 15-20 MB.

---

### Oppgave 4.2: Flat fil vs. relasjonsdatabase

**Problem 1: Redundans**
I utleier.csv gjentas kundedata (navn, mobilnummer) og sykkeldata
på hver rad. Hvis en kunde har 10 utleier, lagres navnet 10 ganger.

**Problem 2: Inkonsistens**
Hvis kundens navn er stavet forskjellig på to rader (f.eks. "Hansen"
og "Hanssen"), vet ikke systemet at det er samme person. I en
relasjonsdatabase refereres kunden kun med kunde_id, så dette
problemet oppstår ikke.

**Problem 3: Oppdateringsanomalier**
Hvis en kunde bytter mobilnummer må alle rader for den kunden
oppdateres manuelt. Glemmes én rad, er dataene inkonsistente.

**Fordeler med en indeks:**
Uten indeks må databasen lese hver eneste rad for å finne utleier
for en gitt sykkel (lineært søk). Med en indeks på sykkel_id bygges
en datastruktur (B+-tre) som lar databasen hoppe direkte til riktige
rader uten å lese hele tabellen.

**Case 1: Indeks passer i RAM**
Hele indeksen lastes inn i minnet. Søk skjer ekstremt raskt fordi
man traverserer B+-treet uten diskaksess.

**Case 2: Indeks passer ikke i RAM**
Deler av indeksen må leses fra disk. Flettesortering kan brukes
for å sortere og søke i store datasett som ikke får plass i minnet.

**Datastrukturer i DBMS:**
B+-tre er standard for de fleste indekser fordi det støtter både
eksakte søk og intervallsøk effektivt. Hash-indekser er raskere
for eksakte søk men støtter ikke intervallsøk.---

### Oppgave 4.3: Datastrukturer for logging

**Foreslått datastruktur:**
LSM-tree (Log-Structured Merge-tree) er best egnet for logging.

**Skrive-operasjoner:**
LSM-tree er optimalisert for append-only skriving. Alle hendelser
skrives sekvensielt til en logg i minnet (memtable) og flushes
til disk når den er full. Dette er mye raskere enn å oppdatere
en B+-tre-indeks for hver hendelse.

**Lese-operasjoner:**
Logger leses sjeldent og som regel i bulk (f.eks. ved revisjon).
LSM-tree er mindre optimal for lesing enn B+-tre, men dette er
akseptabelt siden skriving er den dominerende operasjonen i logging.


### Oppgave 4.4: Validering i flerlags-systemer

**Konklusjon:**
Validering bør gjøres i alle lag, men med forskjellig formål.

**Validering i nettleseren:**
Gir rask tilbakemelding til brukeren uten å belaste serveren.
Ulempe: kan enkelt omgås av en angriper som sender forespørsler
direkte til serveren.

**Validering i applikasjonslaget:**
Hovedvalideringen skjer her. Java-koden kan gi detaljerte
feilmeldinger og håndtere forretningslogikk. Ulempe: hvis
databasen brukes av flere applikasjoner kan regler bli
inkonsistente mellom dem.

**Validering i databasen:**
CHECK constraints og NOT NULL sikrer dataintegritet uansett
hvilken applikasjon som skriver til databasen. Dette er siste
forsvarslinje og bør alltid være på plass.


### Oppgave 4.5: Refleksjon over læringsutbytte

**Hva har du lært så langt i emnet:**
Jeg har lært forskjellen mellom filbaserte databaser og
relasjonsdatabaser, hvordan relasjonsmodellen fungerer med
tabeller, tupler og nøkler, og hvordan SQL brukes til å
opprette og spørre i databaser.

**Hvordan har denne oppgaven bidratt til å oppnå læringsmålene:**
Oppgaven har gitt praktisk erfaring med hele prosessen fra
datamodellering til implementering. Jeg har lært å designe
et ER-diagram, skrive CREATE TABLE med constraints, sette
opp Docker, og tenke på normalisering og dataintegritet.

**Hva var mest utfordrende:**
Det mest utfordrende var å forstå hvordan NULL brukes bevisst
i modellen for å representere tilstand (utleid vs. parkert),
og å få Docker til å kjøre initialiseringsskriptet korrekt.

**Hva har du lært om databasedesign:**
At gode designvalg tidlig (surrogatnøkler, normalisering,
constraints) sparer mye arbeid senere og sikrer dataintegritet
automatisk.

## Del 5: SQL-spørringer og Automatisk Testing

**Plassering av SQL-spørringer:**

Alle SQL-spørringer er lagret i test-scripts/queries.sql.

**Eventuelle feil og rettelser:**

Alle 8 spørringer kjørte uten feil.
Oppgave 5.6 returnerte 0 rader fordi alle kunder fikk utleier
i testdataene.
Oppgave 5.8 returnerte 0 rader fordi alle utleier i testdataene
har innleveringstidspunkt satt.

## Del 6: Bonusoppgaver (Valgfri)

### Oppgave 6.1: Trigger for lagerbeholdning

**SQL for trigger:**

```sql
[Skriv din SQL-kode for trigger her, hvis du har løst denne oppgaven]
````

**Forklaring:**

[Skriv ditt svar her - forklar hvordan triggeren fungerer]

**Testing:**

[Skriv ditt svar her - vis hvordan du har testet at triggeren fungerer som forventet]

---

### Oppgave 6.2: Presentasjon

**Lenke til presentasjon:**

[Legg inn lenke til video eller presentasjonsfiler her, hvis du har løst denne oppgaven]

**Hovedpunkter i presentasjonen:**

[Skriv ditt svar her - oppsummer de viktigste punktene du dekket i presentasjonen]

---

**Slutt på besvarelse**
