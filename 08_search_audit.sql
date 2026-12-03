-- ============================================================================
-- 08_search_audit.sql
-- TABLE 7 audit_log, TABLE 8 search_history, TABLE 9 saved_searches, TABLE 10 activity_log.
-- ============================================================================

-- TABLE 7: audit_log (Version History / Change Tracking)

-- ============================================================================



CREATE TABLE IF NOT EXISTS audit_log (

    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,

    user_uid INTEGER NOT NULL,

    field_name TEXT NOT NULL,

    old_value TEXT,

    new_value TEXT,

    changed_by TEXT,

    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    change_reason TEXT,

    FOREIGN KEY(user_uid) REFERENCES indian_user_master(user_uid)

);



CREATE INDEX IF NOT EXISTS idx_audit_uid ON audit_log(user_uid);

CREATE INDEX IF NOT EXISTS idx_audit_changed_at ON audit_log(changed_at);



-- ============================================================================


-- TABLE 8: search_history (User Search Tracking)

-- ============================================================================



CREATE TABLE IF NOT EXISTS search_history (

    search_id INTEGER PRIMARY KEY AUTOINCREMENT,

    user_id TEXT NOT NULL,                     -- Agent who searched

    query_text TEXT NOT NULL,

    query_type TEXT,                           -- normal, batch, reverse, fuzzy, cross-field

    results_count INTEGER DEFAULT 0,

    search_time_ms INTEGER DEFAULT 0,

    searched_at DATETIME DEFAULT CURRENT_TIMESTAMP

);



CREATE INDEX IF NOT EXISTS idx_search_user ON search_history(user_id);

CREATE INDEX IF NOT EXISTS idx_search_searched_at ON search_history(searched_at);



-- ============================================================================


-- TABLE 9: saved_searches (Bookmarked / Saved Search Queries)

-- ============================================================================



CREATE TABLE IF NOT EXISTS saved_searches (

    saved_id INTEGER PRIMARY KEY AUTOINCREMENT,

    user_id TEXT NOT NULL,

    search_name TEXT NOT NULL,

    query_text TEXT NOT NULL,

    filters TEXT,                              -- JSON filters

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP

);



CREATE INDEX IF NOT EXISTS idx_saved_user ON saved_searches(user_id);



-- ============================================================================


-- TABLE 10: activity_log (Agent Activity / Accountability)

-- ============================================================================



CREATE TABLE IF NOT EXISTS activity_log (

    activity_id INTEGER PRIMARY KEY AUTOINCREMENT,

    agent_id TEXT NOT NULL,

    action TEXT NOT NULL,                      -- searched, pinned, edited, viewed, exported

    target_type TEXT,                          -- record, graph, case, dossier

    target_id TEXT,

    details TEXT,

    ip_address TEXT,

    device_id TEXT,

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP

);



CREATE INDEX IF NOT EXISTS idx_activity_agent ON activity_log(agent_id);

CREATE INDEX IF NOT EXISTS idx_activity_created ON activity_log(created_at);

-- Bookmarks / Favorites (feature #6) -----------------------------------------

CREATE TABLE IF NOT EXISTS bookmarks (
    bookmark_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     TEXT NOT NULL,
    target_type TEXT NOT NULL,                  -- record | case | graph | search
    target_id   TEXT NOT NULL,
    label       TEXT,
    notes       TEXT,
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, target_type, target_id)
);

CREATE INDEX IF NOT EXISTS idx_bookmark_user   ON bookmarks(user_id);
CREATE INDEX IF NOT EXISTS idx_bookmark_target ON bookmarks(target_type, target_id);

-- ============================================================================
