-- ============================================================================
-- 16_graph_analytics.sql — Snapshots, communities, edge history, predictions
-- ============================================================================
-- Probabilities and community labels here are only stored when a real engine
-- produced them. Empty tables are valid; the UI must not invent results.
-- ============================================================================

CREATE TABLE IF NOT EXISTS graph_snapshots (
    snapshot_id INTEGER PRIMARY KEY AUTOINCREMENT,
    seed_uid    INTEGER NOT NULL,
    max_hops    INTEGER DEFAULT 2,
    node_count  INTEGER DEFAULT 0,
    edge_count  INTEGER DEFAULT 0,
    algorithm   TEXT DEFAULT 'bfs',              -- bfs | connected_components | ego
    source      TEXT DEFAULT 'sqlite_shards',
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(seed_uid) REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_snapshot_seed ON graph_snapshots(seed_uid);
CREATE INDEX IF NOT EXISTS idx_snapshot_time ON graph_snapshots(created_at);

CREATE TABLE IF NOT EXISTS community_memberships (
    membership_id INTEGER PRIMARY KEY AUTOINCREMENT,
    snapshot_id   INTEGER,
    community_id  TEXT NOT NULL,
    user_uid      INTEGER NOT NULL,
    algorithm     TEXT,                          -- honest name, e.g. connected_components
    role          TEXT DEFAULT 'member',         -- member | bridge | isolated
    confidence    REAL,
    source        TEXT,
    recorded_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(snapshot_id) REFERENCES graph_snapshots(snapshot_id),
    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_community_snapshot ON community_memberships(snapshot_id);
CREATE INDEX IF NOT EXISTS idx_community_group    ON community_memberships(community_id);
CREATE INDEX IF NOT EXISTS idx_community_user     ON community_memberships(user_uid);

CREATE TABLE IF NOT EXISTS graph_edge_history (
    edge_history_id INTEGER PRIMARY KEY AUTOINCREMENT,
    from_uid        INTEGER NOT NULL,
    to_uid          INTEGER NOT NULL,
    link_type       TEXT,                        -- SHARED_PHONE | SAME_FATHER | SAME_ADDRESS ...
    relation_code   TEXT,
    valid_from      TEXT,
    valid_to        TEXT,
    status          TEXT DEFAULT 'active',       -- active | ended | disputed | historical
    source          TEXT,
    recorded_at     DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(from_uid) REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(to_uid)   REFERENCES indian_user_master(user_uid)
);

CREATE INDEX IF NOT EXISTS idx_edge_from   ON graph_edge_history(from_uid);
CREATE INDEX IF NOT EXISTS idx_edge_to     ON graph_edge_history(to_uid);
CREATE INDEX IF NOT EXISTS idx_edge_status ON graph_edge_history(status);

CREATE TABLE IF NOT EXISTS predicted_links (
    prediction_id INTEGER PRIMARY KEY AUTOINCREMENT,
    source_uid    INTEGER NOT NULL,
    target_uid    INTEGER NOT NULL,
    probability   REAL NOT NULL,
    evidence_json TEXT,
    status        TEXT DEFAULT 'pending',        -- pending | confirmed | rejected
    reviewed_by   TEXT,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(source_uid) REFERENCES indian_user_master(user_uid),
    FOREIGN KEY(target_uid) REFERENCES indian_user_master(user_uid),
    CHECK (probability >= 0 AND probability <= 1)
);

CREATE INDEX IF NOT EXISTS idx_prediction_source ON predicted_links(source_uid);
CREATE INDEX IF NOT EXISTS idx_prediction_status ON predicted_links(status);
