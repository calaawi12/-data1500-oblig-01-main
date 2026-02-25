-- Opprett tabeller for bysykkelsystemet

CREATE TABLE IF NOT EXISTS stasjoner (
    stasjon_id SERIAL PRIMARY KEY,
    navn VARCHAR(100) NOT NULL,
    adresse VARCHAR(200) NOT NULL,
    by VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS las (
    las_id SERIAL PRIMARY KEY,
    stasjon_id INT NOT NULL REFERENCES stasjoner(stasjon_id)
);

CREATE TABLE IF NOT EXISTS sykler (
    sykkel_id SERIAL PRIMARY KEY,
    registrert_dato TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    stasjon_id INT REFERENCES stasjoner(stasjon_id),
    las_id INT REFERENCES las(las_id)
);

CREATE TABLE IF NOT EXISTS kunder (
    kunde_id SERIAL PRIMARY KEY,
    fornavn VARCHAR(50) NOT NULL,
    etternavn VARCHAR(50) NOT NULL,
    mobilnummer VARCHAR(20) NOT NULL UNIQUE 
        CHECK (mobilnummer ~ '^\+[0-9]{7,15}$'),
    epost VARCHAR(100) NOT NULL UNIQUE 
        CHECK (epost ~ '^[^@]+@[^@]+\.[^@]+$'),
    registrert_dato TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS utleier (
    utleie_id SERIAL PRIMARY KEY,
    kunde_id INT NOT NULL REFERENCES kunder(kunde_id),
    sykkel_id INT NOT NULL REFERENCES sykler(sykkel_id),
    utlevert TIMESTAMP NOT NULL,
    innlevert TIMESTAMP,
    belop DECIMAL(10,2) CHECK (belop >= 0),
    CHECK (innlevert > utlevert)
);
-- Sett inn testdata

-- Stasjoner (5)
INSERT INTO stasjoner (navn, adresse, by) VALUES
    ('Jernbanetorget', 'Jernbanetorget 1', 'Oslo'),
    ('Majorstuen', 'Majorstuen 2', 'Oslo'),
    ('Grønland', 'Grønlandsleiret 5', 'Oslo'),
    ('Frogner', 'Frognerveien 10', 'Oslo'),
    ('Nationaltheatret', 'Nationaltheatret 1', 'Oslo');

-- Låser (100, 20 per stasjon)
INSERT INTO las (stasjon_id)
SELECT s.stasjon_id
FROM stasjoner s
CROSS JOIN generate_series(1, 20);

-- Kunder (5)
INSERT INTO kunder (fornavn, etternavn, mobilnummer, epost) VALUES
    ('Ole', 'Hansen', '+4791234567', 'ole.hansen@gmail.com'),
    ('Kari', 'Olsen', '+4798765432', 'kari.olsen@gmail.com'),
    ('Per', 'Larsen', '+4792345678', 'per.larsen@gmail.com'),
    ('Anne', 'Berg', '+4793456789', 'anne.berg@gmail.com'),
    ('Lars', 'Dahl', '+4794567890', 'lars.dahl@gmail.com');

-- Sykler (100), fordelt på stasjoner og låser
INSERT INTO sykler (registrert_dato, stasjon_id, las_id)
SELECT 
    CURRENT_TIMESTAMP,
    las.stasjon_id,
    las.las_id
FROM las
LIMIT 100;
-- Utleier (50)
INSERT INTO utleier (kunde_id, sykkel_id, utlevert, innlevert, belop)
SELECT
    (random() * 4 + 1)::INT,
    (random() * 99 + 1)::INT,
    CURRENT_TIMESTAMP - (random() * INTERVAL '30 days') - INTERVAL '2 days',
    CURRENT_TIMESTAMP - (random() * INTERVAL '1 days'),
    (random() * 100)::DECIMAL(10,2)
FROM generate_series(1, 50);
-- Tilgangskontroll

-- Opprett roller
CREATE ROLE admin_rolle WITH LOGIN PASSWORD 'admin123' SUPERUSER;
CREATE ROLE kunde;

-- Opprett bruker med kunde-rollen
CREATE USER kunde_1 WITH PASSWORD 'kunde123';
GRANT kunde TO kunde_1;

-- Gi kunde-rollen lesetilgang til relevante tabeller
GRANT SELECT ON stasjoner TO kunde;
GRANT SELECT ON sykler TO kunde;
GRANT SELECT ON kunder TO kunde;
GRANT SELECT ON utleier TO kunde;
GRANT SELECT ON las TO kunde;

-- VIEW for kunder, viser kun egne utleier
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