-- ============================================================================
-- 04_social_media.sql
-- TABLE 16 aliases — name variants and transliterations used by social/digital footprint matching.
-- ============================================================================

-- TABLE 16: aliases (Naam ke variant / transliteration)

-- ============================================================================



CREATE TABLE IF NOT EXISTS aliases (

    alias_id   INTEGER PRIMARY KEY AUTOINCREMENT,

    user_uid   INTEGER NOT NULL,

    alias_name TEXT NOT NULL,

    alias_type TEXT DEFAULT 'nickname',  -- nickname | transliteration | spelling | maiden | old_name

    script     TEXT,                     -- Devanagari | Latin | other

    confidence REAL,

    source_code TEXT,                    -- data_sources.source_code

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(user_uid)    REFERENCES indian_user_master(user_uid),

    FOREIGN KEY(source_code) REFERENCES data_sources(source_code),

    UNIQUE(user_uid, alias_name)

);



CREATE INDEX IF NOT EXISTS idx_alias_name ON aliases(alias_name);

CREATE INDEX IF NOT EXISTS idx_alias_uid  ON aliases(user_uid);



-- ============================================================================

-- Social / digital footprint view over the flattened master columns.
CREATE VIEW IF NOT EXISTS social_media_profile AS
SELECT
    user_uid,
    full_name,
    instagram_id,
    facebook_url,
    twitter_x_handle,
    linkedin_url,
    telegram_username,
    telegram_user_id,
    device_model,
    device_os,
    last_known_ip,
    data_sources,
    updated_at
FROM indian_user_master;
