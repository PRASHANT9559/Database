# Database schema — split by domain

`database/database_schema.sql` is a **generated file**. The source of truth is
the numbered SQL files in this folder. The crypto tables in `05_finance.sql`
have a Dart UI at `lib/screens/crypto_screen.dart` (Financial Intelligence hub).

Regenerate after editing any part:

```bash
python3 scripts/build_schema.py
python3 scripts/verify_core.py
```

## Files (load in this exact order)

### Core (original 28 tables)

| # | File | Domain / contents |
|---|------|-------------------|
| 00 | `00_pragmas.sql` | WAL, page size, foreign keys — must run first |
| 01 | `01_personal_master.sql` | `indian_user_master` + indexes + FTS5 + sync triggers. Personal, telecom, address, government IDs, social/digital and financial columns are flattened here; extra fields live in `zstd_payload` |
| 02 | `02_relationship.sql` | `relation_types` (+ 27 seed rows + reciprocal mappings), `family_relationships`, `relation_validity` |
| 03 | `03_identity.sql` | `identity_links` — duplicate / cross-shard identity resolution |
| 04 | `04_social_media.sql` | `aliases` + `social_media_profile` view |
| 05 | `05_finance.sql` | Crypto layer: `crypto_wallets`, `crypto_transactions`, `crypto_exchange_accounts`, `crypto_alerts` + `finance_profile` / `crypto_profile` views. Fiat finance columns stay flattened in the master table + `zstd_payload` |
| 06 | `06_team_security.sql` | `user_roles`, `device_sessions`, `export_audit` |
| 07 | `07_cases.sql` | `local_edits`, `cases`, `case_nodes`, `case_links`, `attachments`, `case_assignments`, `notes` |
| 08 | `08_search_audit.sql` | `audit_log`, `search_history`, `saved_searches`, `activity_log`, `bookmarks` |
| 09 | `09_alerts.sql` | `watchlist`, `alerts` |
| 10 | `10_governance.sql` | `data_sources`, `tags`, `entity_tags`, `consent_records`, `schema_migrations`, `sync_state` |
| 11 | `11_views.sql` | `master_profile_360` view |

### Domain extensions (added for the missing feature modules)

| # | File | Tables |
|---|------|--------|
| 12 | `12_vehicles.sql` | `vehicles`, `vehicle_ownership_history` |
| 13 | `13_financial_intelligence.sql` | `bank_accounts`, `upi_accounts`, `upi_transactions`, `gst_profiles`, `benami_assets` |
| 14 | `14_communications.sql` | `cdr_records`, `sim_events`, `imei_devices`, `tower_cells` |
| 15 | `15_social_digital.sql` | `social_accounts`, `social_posts`, `email_breaches`, `device_fingerprints`, `darkweb_mentions`, `username_links` |
| 16 | `16_graph_analytics.sql` | `graph_snapshots`, `community_memberships`, `graph_edge_history`, `predicted_links` |
| 17 | `17_field_ops.sql` | `geofences`, `geofence_hits`, `gps_pins`, `proximity_events`, `field_reports` |
| 18 | `18_team_tasks.sql` | `case_tasks`, `p2p_sync_state` |
| 19 | `19_security_vault.sql` | `tamper_events`, `vault_timers`, `qr_share_audit`, `biometric_keys` |
| 20 | `20_map_geo.sql` | `pincode_cache`, `migration_trails` |
| 21 | `21_reports.sql` | `intel_reports`, `dashboard_cache` |

Total: **70 user tables** + FTS5 shadow tables + `sqlite_sequence` = **75 SQLite objects**.

## Why the order matters

- `user_roles` (06) must exist before `case_assignments` (07), `case_tasks`
  (18) and the security tables (19).
- `cases` (07) must exist before CDR, GPS pins, field reports and case tasks.
- `relation_types` seeds and reciprocal `UPDATE`s live together in 02.
- `data_sources` is seeded in 10; `aliases` (04) references it, which is safe
  because foreign keys are only checked on `INSERT`, not on `CREATE TABLE`.
- FTS triggers in 01 reference only `indian_user_master`.
- `indian_user_master.vehicle_rc_numbers` is intentionally kept for FTS/Rust
  compatibility; `vehicles` (12) is the normalised supplement, not a replacement.

## Truth rule

Every extension table can be empty. The app must never synthesise a vehicle,
transaction, CDR event, breach hit or prediction score just to fill a screen.

## Verification

```bash
python3 scripts/build_schema.py
python3 scripts/verify_core.py
```

`verify_core.py` confirms 34+ SQLite objects, all domain extension tables,
FTS5 + all 3 sync triggers, seed counts, shard routing and Rust/JNI parity.
