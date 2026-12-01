-- ============================================================
-- Sanford Health Data Governance Demo — Pause Script
-- Run this during breaks to minimize compute costs.
-- ============================================================

-- Suspend any active warehouses used by the demo
-- (adjust warehouse name if using a specific one)
ALTER WAREHOUSE IF EXISTS COMPUTE_WH SUSPEND;

-- Remove DMF schedules to stop background compute
ALTER TABLE SANFORD_GOVERNANCE_DEMO.RAW.PATIENTS
    DROP DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT ON (SSN);
ALTER TABLE SANFORD_GOVERNANCE_DEMO.RAW.PATIENTS
    DROP DATA METRIC FUNCTION SNOWFLAKE.CORE.NULL_COUNT ON (MEDICAL_RECORD_NUM);
ALTER TABLE SANFORD_GOVERNANCE_DEMO.RAW.PATIENTS
    DROP DATA METRIC FUNCTION SNOWFLAKE.CORE.UNIQUE_COUNT ON (PATIENT_ID);
ALTER TABLE SANFORD_GOVERNANCE_DEMO.RAW.PATIENTS
    DROP DATA METRIC FUNCTION SNOWFLAKE.CORE.ROW_COUNT ON ();
ALTER TABLE SANFORD_GOVERNANCE_DEMO.RAW.ENCOUNTERS
    DROP DATA METRIC FUNCTION SNOWFLAKE.CORE.FRESHNESS ON (ENCOUNTER_DATE);

SELECT 'Demo paused — DMFs removed, warehouse suspended' AS STATUS;
