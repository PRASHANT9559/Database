-- ============================================================================
-- 21_reports.sql — Generated reports and dashboard cache
-- ============================================================================

CREATE TABLE IF NOT EXISTS intel_reports (
    report_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    title        TEXT NOT NULL,
    report_type  TEXT DEFAULT 'dossier',         -- dossier | case | graph | comparison
    generated_by TEXT,
    target_type  TEXT,                           -- record | case | graph
    target_id    TEXT,
    content_json TEXT,
    file_hash    TEXT,
    created_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY(generated_by) REFERENCES user_roles(user_id)
);

CREATE INDEX IF NOT EXISTS idx_report_type   ON intel_reports(report_type);
CREATE INDEX IF NOT EXISTS idx_report_target ON intel_reports(target_type, target_id);
CREATE INDEX IF NOT EXISTS idx_report_time   ON intel_reports(created_at);

CREATE TABLE IF NOT EXISTS dashboard_cache (
    cache_key   TEXT PRIMARY KEY,
    payload_json TEXT NOT NULL,
    source      TEXT,
    computed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_dashboard_time ON dashboard_cache(computed_at);
