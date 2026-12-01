-- ============================================================
-- Sanford Health Data Governance Demo — Cleanup Script
-- Run this AFTER the demo to remove all demo objects.
-- ============================================================

-- Drop the entire demo database (cascades all schemas, tables, views, tags, policies)
DROP DATABASE IF EXISTS SANFORD_GOVERNANCE_DEMO;

SELECT 'Cleanup complete — SANFORD_GOVERNANCE_DEMO database dropped' AS STATUS;
