-- ============================================================================
-- 20_map_geo.sql — Pincode lookup cache + migration trails
-- ============================================================================
-- `pincode_cache` stores responses from the opt-in India Post API. It never
-- replaces shard data; `source` records where each row came from.
-- ============================================================================

CREATE TABLE IF NOT EXISTS pincode_cache (
    pincode    TEXT PRIMARY KEY,
    district   TEXT,
    state      TEXT,
    country    TEXT DEFAULT 'India',
    latitude   REAL,
    longitude  REAL,
    source     TEXT DEFAULT 'postal_api',        -- postal_api | offline_dataset | manual
    cached_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME,
    CHECK (length(pincode) = 6)
);

CREATE INDEX IF NOT EXISTS idx_pincode_state ON pincode_cache(state);
CREATE INDEX IF NOT EXISTS idx_pincode_expiry ON pincode_cache(expires_at);

CREATE TABLE IF NOT EXISTS migration_trails (
    trail_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    user_uid     INTEGER NOT NULL,
    from_location TEXT,
    to_location  TEXT,
    from_circle  TEXT,
    to_circle    TEXT,
    from_pincode TEXT,
    to_pincode   TEXT,
    moved_at     DATETIME,
    detected_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    source       TEXT,
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_migration_user ON migration_trails(user_uid);
CREATE INDEX IF NOT EXISTS idx_migration_time ON migration_trails(moved_at);
