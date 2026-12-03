-- ============================================================================
-- 15_social_digital.sql — Social accounts, digital footprint, breaches
-- ============================================================================
-- Complements `aliases` (04) and the social columns in indian_user_master.
-- ============================================================================

CREATE TABLE IF NOT EXISTS social_accounts (
    account_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid      INTEGER,
    platform      TEXT NOT NULL,                 -- instagram | twitter_x | telegram | facebook | linkedin | github
    handle        TEXT NOT NULL,
    profile_url   TEXT,
    display_name  TEXT,
    followers     INTEGER DEFAULT 0,
    verified      INTEGER DEFAULT 0,
    first_seen    DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_seen     DATETIME,
    data_source   TEXT,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    UNIQUE(platform, handle)
);

CREATE INDEX IF NOT EXISTS idx_social_user   ON social_accounts(user_uid);
CREATE INDEX IF NOT EXISTS idx_social_handle ON social_accounts(handle);
CREATE INDEX IF NOT EXISTS idx_social_platform ON social_accounts(platform);

CREATE TABLE IF NOT EXISTS social_posts (
    post_id       INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id    INTEGER NOT NULL,
    posted_at     DATETIME,
    text_content  TEXT,
    post_url      TEXT,
    location_text TEXT,
    engagement    INTEGER DEFAULT 0,
    source        TEXT,
    captured_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(account_id) REFERENCES social_accounts(account_id)
);

CREATE INDEX IF NOT EXISTS idx_post_account ON social_posts(account_id);
CREATE INDEX IF NOT EXISTS idx_post_time    ON social_posts(posted_at);

CREATE TABLE IF NOT EXISTS email_breaches (
    breach_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    email          TEXT NOT NULL,
    breach_name    TEXT NOT NULL,
    breach_year    INTEGER,
    exposed_fields TEXT,                         -- JSON array of exposed field names
    source         TEXT,
    discovered_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(email, breach_name)
);

CREATE INDEX IF NOT EXISTS idx_breach_email ON email_breaches(email);
CREATE INDEX IF NOT EXISTS idx_breach_year  ON email_breaches(breach_year);

CREATE TABLE IF NOT EXISTS device_fingerprints (
    fingerprint_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid       INTEGER,
    device_id_hash TEXT NOT NULL,                -- hashed, never a raw unique ID
    platform       TEXT,
    os_version     TEXT,
    app_version    TEXT,
    ip_address     TEXT,
    first_seen     DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_seen      DATETIME,
    data_source    TEXT,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),
    UNIQUE(device_id_hash, user_uid)
);

CREATE INDEX IF NOT EXISTS idx_fingerprint_user ON device_fingerprints(user_uid);
CREATE INDEX IF NOT EXISTS idx_fingerprint_hash ON device_fingerprints(device_id_hash);

CREATE TABLE IF NOT EXISTS darkweb_mentions (
    mention_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    identifier     TEXT NOT NULL,                -- email, mobile, name, handle
    identifier_type TEXT,
    source_dump    TEXT,
    found_at       DATETIME,
    context_text   TEXT,
    severity       TEXT DEFAULT 'medium',
    source         TEXT,
    created_at     DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_darkweb_identifier ON darkweb_mentions(identifier);
CREATE INDEX IF NOT EXISTS idx_darkweb_severity   ON darkweb_mentions(severity);

CREATE TABLE IF NOT EXISTS username_links (
    link_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    handle     TEXT NOT NULL,
    platform_a TEXT NOT NULL,
    platform_b TEXT NOT NULL,
    user_uid   INTEGER,
    confidence REAL,
    evidence   TEXT,
    source     TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_username_handle ON username_links(handle);
CREATE INDEX IF NOT EXISTS idx_username_user   ON username_links(user_uid);
