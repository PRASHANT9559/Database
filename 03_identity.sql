-- ============================================================================
-- 03_identity.sql
-- TABLE 15 identity_links — duplicate / cross-shard identity resolution.
-- ============================================================================

-- TABLE 15: identity_links (Duplicate / Cross-Shard Identity Resolution)

-- ============================================================================



CREATE TABLE IF NOT EXISTS identity_links (

    link_id       INTEGER PRIMARY KEY AUTOINCREMENT,

    canonical_uid INTEGER NOT NULL,

    duplicate_uid INTEGER NOT NULL,

    match_method  TEXT,              -- aadhaar | mobile | pan | fuzzy

    confidence    REAL,

    status        TEXT DEFAULT 'pending',  -- pending | confirmed | rejected

    reviewed_by   TEXT,

    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(canonical_uid) REFERENCES indian_user_master(user_uid),

    FOREIGN KEY(duplicate_uid) REFERENCES indian_user_master(user_uid),

    UNIQUE(canonical_uid, duplicate_uid),

    CHECK (canonical_uid <> duplicate_uid)

);



CREATE INDEX IF NOT EXISTS idx_identity_dup    ON identity_links(duplicate_uid);

CREATE INDEX IF NOT EXISTS idx_identity_status ON identity_links(status);



-- ============================================================================
