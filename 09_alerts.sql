-- ============================================================================
-- 09_alerts.sql
-- TABLE 3 watchlist, TABLE 21 alerts — tripwire / geofence / anomaly events.
-- ============================================================================

-- TABLE 3: watchlist (Tripwire / Silent Alert)

-- ============================================================================



CREATE TABLE IF NOT EXISTS watchlist (

    watchlist_id INTEGER PRIMARY KEY AUTOINCREMENT,

    identifier TEXT NOT NULL UNIQUE,           -- mobile, name, pan, aadhaar, etc.

    identifier_type TEXT NOT NULL,             -- mobile, name, pan, aadhaar, address

    tag TEXT,                                  -- "Suspect Alpha", "Watchlist", etc.

    added_by TEXT,

    added_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    active INTEGER DEFAULT 1

);



CREATE INDEX IF NOT EXISTS idx_watchlist_identifier ON watchlist(identifier);

CREATE INDEX IF NOT EXISTS idx_watchlist_type ON watchlist(identifier_type);



-- ============================================================================


-- TABLE 21: alerts (Tripwire / Geofence / Anomaly events)

-- ============================================================================



CREATE TABLE IF NOT EXISTS alerts (

    alert_id      INTEGER PRIMARY KEY AUTOINCREMENT,

    watchlist_id  INTEGER,

    user_uid      INTEGER,

    identifier    TEXT,

    alert_type    TEXT NOT NULL,  -- watchlist_hit | geofence | proximity | anomaly

    severity      TEXT DEFAULT 'medium',  -- low | medium | high | critical

    message       TEXT,

    is_read       INTEGER DEFAULT 0,

    action_taken  TEXT,

    triggered_at  DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY(watchlist_id) REFERENCES watchlist(watchlist_id),

    FOREIGN KEY(user_uid)     REFERENCES indian_user_master(user_uid)

);



CREATE INDEX IF NOT EXISTS idx_alert_watch    ON alerts(watchlist_id);

CREATE INDEX IF NOT EXISTS idx_alert_uid      ON alerts(user_uid);

CREATE INDEX IF NOT EXISTS idx_alert_unread   ON alerts(is_read);

CREATE INDEX IF NOT EXISTS idx_alert_severity ON alerts(severity);



-- ============================================================================
