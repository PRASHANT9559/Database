-- ============================================================================
-- 10_governance.sql
-- TABLE 14 data_sources, TABLE 17 tags, TABLE 18 entity_tags, TABLE 22 consent_records, TABLE 23 schema_migrations, TABLE 24 sync_state.
-- ============================================================================

-- TABLE 14: data_sources (Source Registry — normalized data_sources column)

-- ============================================================================



CREATE TABLE IF NOT EXISTS data_sources (

    source_code  TEXT PRIMARY KEY,

    source_name  TEXT NOT NULL,

    source_type  TEXT,               -- telecom | gov | social | financial | manual

    trust_score  REAL DEFAULT 0.5,

    license_note TEXT,

    last_sync_at DATETIME

);



CREATE INDEX IF NOT EXISTS idx_datasource_type ON data_sources(source_type);



INSERT OR IGNORE INTO data_sources(source_code, source_name, source_type, trust_score) VALUES

    ('uidai',      'UIDAI / Aadhaar',        'gov',       0.99),

    ('pan',        'PAN / Income Tax',       'gov',       0.99),

    ('voter',      'Election Commission',    'gov',       0.95),

    ('epfo',       'EPFO / UAN',             'gov',       0.95),

    ('telecom',    'Telecom Operator Data',  'telecom',   0.80),

    ('truecaller', 'Truecaller',             'social',    0.60),

    ('manual',     'Manual Field Entry',     'manual',    0.70);



-- ============================================================================


-- TABLE 17: tags (Label taxonomy — watchlist se zyada flexible)

-- ============================================================================



CREATE TABLE IF NOT EXISTS tags (

    tag_id     INTEGER PRIMARY KEY AUTOINCREMENT,

    tag_code   TEXT NOT NULL UNIQUE,

    label      TEXT NOT NULL,

    color      TEXT DEFAULT '#42A5F5',

    category   TEXT DEFAULT 'custom',  -- risk | status | custom | source

    created_by TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP

);



INSERT OR IGNORE INTO tags(tag_code, label, color, category) VALUES

    ('suspect',   'Suspect',   '#FF1744', 'risk'),

    ('informant', 'Informant', '#00E676', 'status'),

    ('verified',  'Verified',  '#29B6F6', 'status'),

    ('priority',  'Priority',  '#FFB300', 'status'),

    ('custom',    'Custom',    '#42A5F5', 'custom');



-- ============================================================================


-- TABLE 18: entity_tags (Tags → person ya case)

-- ============================================================================



CREATE TABLE IF NOT EXISTS entity_tags (

    entity_tag_id INTEGER PRIMARY KEY AUTOINCREMENT,

    tag_id        INTEGER NOT NULL,

    user_uid      INTEGER,

    case_id       INTEGER,

    created_by    TEXT,

    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(tag_id)   REFERENCES tags(tag_id),

    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid),

    FOREIGN KEY(case_id)  REFERENCES cases(case_id),

    CHECK (user_uid IS NOT NULL OR case_id IS NOT NULL),

    UNIQUE(tag_id, user_uid, case_id)

);



CREATE INDEX IF NOT EXISTS idx_entity_tag_user ON entity_tags(user_uid);

CREATE INDEX IF NOT EXISTS idx_entity_tag_case ON entity_tags(case_id);



-- ============================================================================


-- TABLE 22: consent_records (DPDP Act / retention / deletion requests)

-- ============================================================================



CREATE TABLE IF NOT EXISTS consent_records (

    consent_id         INTEGER PRIMARY KEY AUTOINCREMENT,

    user_uid           INTEGER NOT NULL,

    lawful_basis       TEXT,

    consent_given      INTEGER DEFAULT 0,

    consent_at         DATETIME,

    withdrawn_at       DATETIME,

    retention_days     INTEGER,

    deletion_requested INTEGER DEFAULT 0,

    created_at         DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)

);



CREATE INDEX IF NOT EXISTS idx_consent_uid      ON consent_records(user_uid);

CREATE INDEX IF NOT EXISTS idx_consent_deletion ON consent_records(deletion_requested);



-- ============================================================================


-- TABLE 23: schema_migrations (Schema version per shard)

-- ============================================================================



CREATE TABLE IF NOT EXISTS schema_migrations (

    version     INTEGER PRIMARY KEY,

    description TEXT,

    checksum    TEXT,

    applied_at  DATETIME DEFAULT CURRENT_TIMESTAMP

);



INSERT OR IGNORE INTO schema_migrations(version, description, checksum) VALUES

    (1, 'Core master + FTS + audit tables', NULL),

    (2, 'relation_types + family_relationships', NULL),

    (3, 'Data quality, governance and workflow tables', NULL);



-- ============================================================================


-- TABLE 24: sync_state (24 shard sync health)

-- ============================================================================



CREATE TABLE IF NOT EXISTS sync_state (

    shard_id     INTEGER PRIMARY KEY,        -- 1..24

    shard_name   TEXT,

    last_sync_at DATETIME,

    pending_edits INTEGER DEFAULT 0,

    status       TEXT DEFAULT 'idle',        -- idle | syncing | error | offline

    last_error   TEXT,

    updated_at   DATETIME DEFAULT CURRENT_TIMESTAMP

);



INSERT OR IGNORE INTO sync_state(shard_id, shard_name, status)

WITH RECURSIVE shards(n) AS (

    SELECT 1

    UNION ALL SELECT n + 1 FROM shards WHERE n < 24

)

SELECT n, printf('part_%02d.db', n), 'idle' FROM shards;



CREATE INDEX IF NOT EXISTS idx_sync_status ON sync_state(status);



-- ============================================================================
