-- ============================================================================
-- 01_personal_master.sql
-- TABLE 1 + indexes + FTS5 + sync triggers. Personal, telecom, address, government IDs, social/digital and financial columns are flattened here; the rest lives in zstd_payload.
-- ============================================================================

-- TABLE 1: indian_user_master (Hybrid Design — 50+ columns flattened)

-- ============================================================================

-- Fixed columns for fast exact search + indexed lookups

-- zstd_payload BLOB holds remaining flexible JSON (personal, social, financial, etc.)

-- ============================================================================



CREATE TABLE IF NOT EXISTS indian_user_master (

    -- 1. Unique Internal ID

    user_uid INTEGER PRIMARY KEY AUTOINCREMENT,



    -- 2. Personal & Family Details

    full_name TEXT,

    father_name TEXT,

    mother_name TEXT,

    spouse_name TEXT,

    dob TEXT,                    -- YYYY-MM-DD

    gender TEXT,                 -- M / F / O

    blood_group TEXT,

    marital_status TEXT,



    -- 3. Telecom & Contact Info

    primary_mobile TEXT,         -- 10-digit mobile (TEXT to preserve leading zeros)

    alt_mobile TEXT,             -- Secondary mobile

    whatsapp_number TEXT,

    truecaller_name TEXT,        -- Truecaller par kya naam dikhta hai

    telecom_operator TEXT,       -- Jio, Airtel, Vi, BSNL

    telecom_circle TEXT,         -- UP East, Delhi, etc.

    primary_email TEXT,

    alt_email TEXT,



    -- 4. Address & Geo-Location

    house_building TEXT,

    street_locality TEXT,

    landmark TEXT,

    village_city TEXT,

    tehsil_block TEXT,

    district TEXT,

    state TEXT,

    pincode TEXT,                -- TEXT to preserve leading zeros

    latitude REAL,

    longitude REAL,



    -- 5. Indian Government & Official IDs

    aadhaar_id TEXT,             -- Placeholder / Masked / Encrypted ID

    pan_number TEXT,             -- 10-char alphanumeric (e.g., ABCDE1234F)

    voter_epic_no TEXT,          -- Voter ID number

    driving_license_no TEXT,     -- DL number

    passport_no TEXT,

    ration_card_no TEXT,

    uan_epfo_no TEXT,            -- Job karne walon ka PF UAN number

    abha_health_id TEXT,         -- Ayushman Bharat Health Account



    -- 6. Social Media & Digital Footprint

    instagram_id TEXT,

    facebook_url TEXT,

    twitter_x_handle TEXT,

    linkedin_url TEXT,

    telegram_username TEXT,

    telegram_user_id TEXT,

    device_model TEXT,           -- e.g., OnePlus Nord CE 3 Lite

    device_os TEXT,              -- Android / iOS / Windows

    last_known_ip TEXT,



    -- 7. Financial, UPI & Utility Identifiers

    upi_handles TEXT,            -- Comma-separated (e.g., number@ybl, name@okaxis)

    bank_name TEXT,

    ifsc_code TEXT,

    gstin_number TEXT,           -- Agar koi business/shop hai

    income_bracket TEXT,



    -- 8. Education, Profession & Physical Assets

    qualification TEXT,          -- e.g., M.Sc, ITI, B.Tech

    occupation_role TEXT,

    company_organization TEXT,

    vehicle_rc_numbers TEXT,     -- Bike/Car registration (e.g., UP42XXXXXX)

    electricity_consumer_no TEXT,

    lpg_consumer_id TEXT,



    -- 9. Metadata & Tracking

    data_sources TEXT,           -- Kis dataset se merge hua (e.g., Telecom, Truecaller, EPFO)

    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,



    -- 10. ZSTD Compressed JSON Payload (Flexible / Infinite Fields)

    -- Saara remaining personal, social media, vehicle, UPI data yahan store hoga

    zstd_payload BLOB

);



-- ============================================================================

-- INDEXES for Fast Exact Search

-- ============================================================================



CREATE INDEX IF NOT EXISTS idx_master_primary_mobile ON indian_user_master(primary_mobile);

CREATE INDEX IF NOT EXISTS idx_master_alt_mobile ON indian_user_master(alt_mobile);

CREATE INDEX IF NOT EXISTS idx_master_pan ON indian_user_master(pan_number);

CREATE INDEX IF NOT EXISTS idx_master_aadhaar ON indian_user_master(aadhaar_id);

CREATE INDEX IF NOT EXISTS idx_master_pincode ON indian_user_master(pincode);

CREATE INDEX IF NOT EXISTS idx_master_voter ON indian_user_master(voter_epic_no);

CREATE INDEX IF NOT EXISTS idx_master_driving ON indian_user_master(driving_license_no);

CREATE INDEX IF NOT EXISTS idx_master_state ON indian_user_master(state);

CREATE INDEX IF NOT EXISTS idx_master_city ON indian_user_master(village_city);

CREATE INDEX IF NOT EXISTS idx_master_operator ON indian_user_master(telecom_operator);

CREATE INDEX IF NOT EXISTS idx_master_updated_at ON indian_user_master(updated_at);



-- ============================================================================

-- FTS5 Virtual Table — Trigram Search (Naam, Email, Insta ID, Vehicle No, etc.)

-- ============================================================================



CREATE VIRTUAL TABLE IF NOT EXISTS records_fts USING fts5(

    search_text,

    tokenize = 'trigram',

    content = ''

);



-- ============================================================================

-- Triggers to keep FTS5 in sync with indian_user_master

-- ============================================================================



CREATE TRIGGER IF NOT EXISTS ai_master AFTER INSERT ON indian_user_master BEGIN

    INSERT INTO records_fts(rowid, search_text) VALUES (

        new.user_uid,

        COALESCE(new.full_name, '') || ' ' ||

        COALESCE(new.father_name, '') || ' ' ||

        COALESCE(new.mother_name, '') || ' ' ||

        COALESCE(new.primary_mobile, '') || ' ' ||

        COALESCE(new.alt_mobile, '') || ' ' ||

        COALESCE(new.primary_email, '') || ' ' ||

        COALESCE(new.alt_email, '') || ' ' ||

        COALESCE(new.pan_number, '') || ' ' ||

        COALESCE(new.aadhaar_id, '') || ' ' ||

        COALESCE(new.instagram_id, '') || ' ' ||

        COALESCE(new.facebook_url, '') || ' ' ||

        COALESCE(new.twitter_x_handle, '') || ' ' ||

        COALESCE(new.linkedin_url, '') || ' ' ||

        COALESCE(new.telegram_username, '') || ' ' ||

        COALESCE(new.voter_epic_no, '') || ' ' ||

        COALESCE(new.driving_license_no, '') || ' ' ||

        COALESCE(new.vehicle_rc_numbers, '') || ' ' ||

        COALESCE(new.upi_handles, '') || ' ' ||

        COALESCE(new.device_model, '') || ' ' ||

        COALESCE(new.last_known_ip, '')

    );

END;



CREATE TRIGGER IF NOT EXISTS ad_master AFTER DELETE ON indian_user_master BEGIN

    INSERT INTO records_fts(records_fts, rowid, search_text) VALUES (

        'delete',

        old.user_uid,

        COALESCE(old.full_name, '') || ' ' ||

        COALESCE(old.father_name, '') || ' ' ||

        COALESCE(old.mother_name, '') || ' ' ||

        COALESCE(old.primary_mobile, '') || ' ' ||

        COALESCE(old.alt_mobile, '') || ' ' ||

        COALESCE(old.primary_email, '') || ' ' ||

        COALESCE(old.alt_email, '') || ' ' ||

        COALESCE(old.pan_number, '') || ' ' ||

        COALESCE(old.aadhaar_id, '') || ' ' ||

        COALESCE(old.instagram_id, '') || ' ' ||

        COALESCE(old.facebook_url, '') || ' ' ||

        COALESCE(old.twitter_x_handle, '') || ' ' ||

        COALESCE(old.linkedin_url, '') || ' ' ||

        COALESCE(old.telegram_username, '') || ' ' ||

        COALESCE(old.voter_epic_no, '') || ' ' ||

        COALESCE(old.driving_license_no, '') || ' ' ||

        COALESCE(old.vehicle_rc_numbers, '') || ' ' ||

        COALESCE(old.upi_handles, '') || ' ' ||

        COALESCE(old.device_model, '') || ' ' ||

        COALESCE(old.last_known_ip, '')

    );

END;



CREATE TRIGGER IF NOT EXISTS au_master AFTER UPDATE ON indian_user_master BEGIN

    INSERT INTO records_fts(records_fts, rowid, search_text) VALUES (

        'delete',

        old.user_uid,

        COALESCE(old.full_name, '') || ' ' ||

        COALESCE(old.father_name, '') || ' ' ||

        COALESCE(old.mother_name, '') || ' ' ||

        COALESCE(old.primary_mobile, '') || ' ' ||

        COALESCE(old.alt_mobile, '') || ' ' ||

        COALESCE(old.primary_email, '') || ' ' ||

        COALESCE(old.alt_email, '') || ' ' ||

        COALESCE(old.pan_number, '') || ' ' ||

        COALESCE(old.aadhaar_id, '') || ' ' ||

        COALESCE(old.instagram_id, '') || ' ' ||

        COALESCE(old.facebook_url, '') || ' ' ||

        COALESCE(old.twitter_x_handle, '') || ' ' ||

        COALESCE(old.linkedin_url, '') || ' ' ||

        COALESCE(old.telegram_username, '') || ' ' ||

        COALESCE(old.voter_epic_no, '') || ' ' ||

        COALESCE(old.driving_license_no, '') || ' ' ||

        COALESCE(old.vehicle_rc_numbers, '') || ' ' ||

        COALESCE(old.upi_handles, '') || ' ' ||

        COALESCE(old.device_model, '') || ' ' ||

        COALESCE(old.last_known_ip, '')

    );

    INSERT INTO records_fts(rowid, search_text) VALUES (

        new.user_uid,

        COALESCE(new.full_name, '') || ' ' ||

        COALESCE(new.father_name, '') || ' ' ||

        COALESCE(new.mother_name, '') || ' ' ||

        COALESCE(new.primary_mobile, '') || ' ' ||

        COALESCE(new.alt_mobile, '') || ' ' ||

        COALESCE(new.primary_email, '') || ' ' ||

        COALESCE(new.alt_email, '') || ' ' ||

        COALESCE(new.pan_number, '') || ' ' ||

        COALESCE(new.aadhaar_id, '') || ' ' ||

        COALESCE(new.instagram_id, '') || ' ' ||

        COALESCE(new.facebook_url, '') || ' ' ||

        COALESCE(new.twitter_x_handle, '') || ' ' ||

        COALESCE(new.linkedin_url, '') || ' ' ||

        COALESCE(new.telegram_username, '') || ' ' ||

        COALESCE(new.voter_epic_no, '') || ' ' ||

        COALESCE(new.driving_license_no, '') || ' ' ||

        COALESCE(new.vehicle_rc_numbers, '') || ' ' ||

        COALESCE(new.upi_handles, '') || ' ' ||

        COALESCE(new.device_model, '') || ' ' ||

        COALESCE(new.last_known_ip, '')

    );

END;



-- ============================================================================
