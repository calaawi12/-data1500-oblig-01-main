-- Oppgave 5.1: Alle sykler
SELECT * FROM sykler;

-- Oppgave 5.2: Kunder sortert alfabetisk på etternavn
SELECT etternavn, fornavn, mobilnummer 
FROM kunder 
ORDER BY etternavn ASC;

-- Oppgave 5.3: Sykler tatt i bruk etter 1. april 2023
SELECT * FROM sykler 
WHERE registrert_dato > '2023-04-01';

-- Oppgave 5.4: Antall kunder
SELECT COUNT(*) AS antall_kunder FROM kunder;

-- Oppgave 5.5: Alle kunder med antall utleier (inkludert 0)
SELECT k.fornavn, k.etternavn, COUNT(u.utleie_id) AS antall_utleier
FROM kunder k
LEFT JOIN utleier u ON k.kunde_id = u.kunde_id
GROUP BY k.kunde_id, k.fornavn, k.etternavn
ORDER BY antall_utleier DESC;

-- Oppgave 5.6: Kunder som aldri har leid sykkel
SELECT k.fornavn, k.etternavn
FROM kunder k
LEFT JOIN utleier u ON k.kunde_id = u.kunde_id
WHERE u.utleie_id IS NULL;

-- Oppgave 5.7: Sykler som aldri har vært utleid
SELECT s.sykkel_id, s.registrert_dato
FROM sykler s
LEFT JOIN utleier u ON s.sykkel_id = u.sykkel_id
WHERE u.utleie_id IS NULL;

-- Oppgave 5.8: Sykler ikke levert tilbake etter ett døgn
SELECT 
    s.sykkel_id,
    k.fornavn,
    k.etternavn,
    k.mobilnummer,
    u.utlevert
FROM utleier u
JOIN sykler s ON u.sykkel_id = s.sykkel_id
JOIN kunder k ON u.kunde_id = k.kunde_id
WHERE u.innlevert IS NULL 
AND u.utlevert < CURRENT_TIMESTAMP - INTERVAL '1 day';