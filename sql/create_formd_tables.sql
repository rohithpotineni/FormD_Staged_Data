-- =======================================================
--  SCHEMA:  formd_staging
--  PURPOSE: Hold all Form D tables + AI-ready master view
-- =======================================================

CREATE SCHEMA IF NOT EXISTS formd_staging;

-- -------------------------------------------------------
-- 1️⃣ Submission Table
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS formd_staging.formd_submission (
    submission_id        SERIAL PRIMARY KEY,
    accession_number     TEXT,
    cik                  TEXT,
    issuer_name          TEXT,
    filing_date          DATE,
    amendment_flag       TEXT,
    state_or_country     TEXT,
    year_of_incorporation TEXT,
    total_offering_amount NUMERIC,
    amount_sold          NUMERIC,
    total_remaining      NUMERIC
);

-- -------------------------------------------------------
-- 2️⃣ Issuers Table
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS formd_staging.formd_issuers (
    issuer_id            SERIAL PRIMARY KEY,
    submission_id        INTEGER REFERENCES formd_staging.formd_submission(submission_id),
    issuer_name          TEXT,
    entity_type          TEXT,
    entity_type_other    TEXT,
    jurisdiction          TEXT,
    phone_number         TEXT,
    address              TEXT,
    zip_code             TEXT,
    related_cik          TEXT
);

-- -------------------------------------------------------
-- 3️⃣ Offering Table
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS formd_staging.formd_offering (
    offering_id          SERIAL PRIMARY KEY,
    submission_id        INTEGER REFERENCES formd_staging.formd_submission(submission_id),
    total_offering_amount NUMERIC,
    amount_sold          NUMERIC,
    number_of_investors  INTEGER,
    first_sale_date      DATE,
    industry_group       TEXT,
    type_of_securities   TEXT,
    minimum_investment   NUMERIC,
    sales_commission     NUMERIC
);

-- -------------------------------------------------------
-- 4️⃣ Recipients Table
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS formd_staging.formd_recipients (
    recipient_id         SERIAL PRIMARY KEY,
    submission_id        INTEGER REFERENCES formd_staging.formd_submission(submission_id),
    recipient_name       TEXT,
    recipient_type       TEXT,
    city                 TEXT,
    state_or_country     TEXT,
    zip_code             TEXT,
    compensation_amount  NUMERIC
);

-- -------------------------------------------------------
-- 5️⃣ Related Persons Table
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS formd_staging.formd_relatedpersons (
    relatedperson_id     SERIAL PRIMARY KEY,
    submission_id        INTEGER REFERENCES formd_staging.formd_submission(submission_id),
    person_name          TEXT,
    relationship_type    TEXT,
    title                TEXT,
    city                 TEXT,
    state_or_country     TEXT,
    zip_code             TEXT
);

-- -------------------------------------------------------
-- 6️⃣ Signatures Table
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS formd_staging.formd_signatures (
    signature_id         SERIAL PRIMARY KEY,
    submission_id        INTEGER REFERENCES formd_staging.formd_submission(submission_id),
    signer_name          TEXT,
    signer_title         TEXT,
    signature_date       DATE
);

-- -------------------------------------------------------
-- 7️⃣ AI-Ready Combined Table
-- -------------------------------------------------------
CREATE TABLE IF NOT EXISTS formd_staging.formd_master_ai_ready AS
SELECT 
    s.accession_number,
    s.cik,
    s.issuer_name AS submission_issuer,
    s.filing_date,
    s.amendment_flag,
    i.issuer_name AS issuer_entity,
    i.jurisdiction,
    o.industry_group,
    o.total_offering_amount,
    o.amount_sold,
    o.number_of_investors,
    r.recipient_name,
    p.person_name,
    g.signer_name,
    g.signature_date
FROM formd_staging.formd_submission s
LEFT JOIN formd_staging.formd_issuers i ON s.submission_id = i.submission_id
LEFT JOIN formd_staging.formd_offering o ON s.submission_id = o.submission_id
LEFT JOIN formd_staging.formd_recipients r ON s.submission_id = r.submission_id
LEFT JOIN formd_staging.formd_relatedpersons p ON s.submission_id = p.submission_id
LEFT JOIN formd_staging.formd_signatures g ON s.submission_id = g.submission_id;

COMMENT ON SCHEMA formd_staging IS 'Staging schema for Form D submissions and related tables.';
