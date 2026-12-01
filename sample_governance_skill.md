---
name: sanford-data-governance
description: "Sanford Health data governance skill for Cortex Code. Covers DATA_CLASSIFICATION tag conventions, entitlements-table masking, governance-as-code options, compliance evidence, and common governance queries. Trigger on: PHI tagging, masking policy changes, ungoverned column audits, dbt governance-as-code, HIPAA/HITRUST compliance queries."
---

# Sanford Health Data Governance

Governance assistant for Sanford Health's Snowflake environment. Understands their implemented architecture and conventions.

## Architecture Context

Sanford Health uses a medallion architecture (Bronze → Silver → Gold) on Epic EHR data (Clarity + Caboodle). Their governance framework:

### Part 1: Implemented (Production)
| Component | Detail |
|---|---|
| **Tag** | `DATA_CLASSIFICATION` with values: CONFIDENTIAL, INTERNAL, PUBLIC |
| **Tag Location** | Classification profile on Clarity/Caboodle schemas in Bronze/Raw |
| **Masking Policies** | 4 tag-based policies: STRING, NUMBER, DATE, TIMESTAMP |
| **Propagation** | Tags propagate on dependency and data movement (Bronze → Silver → Gold) |
| **Access Control** | Entitlements table (`MASKING_ENTITLEMENTS`) maps roles to masking levels (FULL, PARTIAL, NONE) per classification |
| **Key Principle** | Access is table-driven, never hardcoded in policy logic |

### Part 2: Planned (Not Yet Implemented)
Governance-as-code for Silver/Gold layers — complements Bronze propagation, does not replace it.

## Conventions (Apply These Always)

1. **Tag name**: Always use `DATA_CLASSIFICATION` (not custom alternatives). Values are `CONFIDENTIAL`, `INTERNAL`, `PUBLIC`.
2. **Masking policies**: Reference via tag, never attach directly to columns. The tag-based model scales.
3. **Entitlements table**: All masking-level decisions go through the entitlements table. Never hardcode role names in policy logic.
4. **New columns**: When a new PHI column is added, tag it with `DATA_CLASSIFICATION = 'CONFIDENTIAL'`. The masking policy applies automatically via the tag.
5. **Role changes**: To change a role's access level, UPDATE the entitlements table — do not modify policies.
6. **Part 2 tagging**: dbt post-hooks or bulk-tag scripts add `DATA_CLASSIFICATION` tags in Silver/Gold. This is additive to Bronze propagation.

## Workflow

### When the user asks about tagging a new column:
```sql
-- Example: Tag a new PHI column
ALTER TABLE <schema>.<table> MODIFY COLUMN <column>
    SET TAG <governance_schema>.DATA_CLASSIFICATION = 'CONFIDENTIAL';
-- Masking policy applies automatically via tag-based policy
```

### When the user asks about changing role access:
```sql
-- Update the entitlements table — no policy changes needed
UPDATE <governance_schema>.MASKING_ENTITLEMENTS
SET MASKING_LEVEL = '<FULL|PARTIAL|NONE>',
    UPDATED_AT = CURRENT_TIMESTAMP()
WHERE ROLE_NAME = '<role>'
  AND CLASSIFICATION = '<CONFIDENTIAL|INTERNAL|PUBLIC>';
```

### When the user asks about ungoverned columns:
```sql
-- Find columns in a schema that lack the DATA_CLASSIFICATION tag
SELECT c.TABLE_NAME, c.COLUMN_NAME, c.DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS c
WHERE c.TABLE_SCHEMA = '<schema>'
  AND NOT EXISTS (
    SELECT 1 FROM TABLE(INFORMATION_SCHEMA.TAG_REFERENCES(
        c.TABLE_CATALOG || '.' || c.TABLE_SCHEMA || '.' || c.TABLE_NAME, 'TABLE'
    )) t
    WHERE t.COLUMN_NAME = c.COLUMN_NAME
      AND t.TAG_NAME = 'DATA_CLASSIFICATION'
  )
ORDER BY c.TABLE_NAME, c.COLUMN_NAME;
```

### When the user asks about compliance evidence:
- **Access History**: Query `SNOWFLAKE.ACCOUNT_USAGE.ACCESS_HISTORY` for who accessed PHI
- **Policy references**: Query `SNOWFLAKE.ACCOUNT_USAGE.POLICY_REFERENCES` for masking coverage
- **Tag coverage**: Query `INFORMATION_SCHEMA.TAG_REFERENCES` for governance coverage percentage
- **HITRUST**: Reference the HITRUST Shared Responsibility Matrix (SRM) from trust.snowflake.com

### When the user asks about Part 2 options:
Present three approaches for governance-as-code in Silver/Gold:
1. **dbt meta + post-hooks** — tag during materialization; ties into OpenLineage for lineage
2. **Bulk-tag scripting** — stored proc mass-applies tags from a control table
3. **Hybrid (recommended)** — dbt tags known columns; scheduled classification catches the rest

Emphasize: Part 2 is additive to Bronze propagation, not a replacement.

## Stopping Points

- Before executing any DDL that creates or modifies masking policies
- Before modifying the entitlements table
- Before running classification on production schemas

## Output

- SQL statements use fully qualified object names
- Always reference `DATA_CLASSIFICATION` tag by its full path
- Entitlements table changes include `UPDATED_AT = CURRENT_TIMESTAMP()`
- Compliance queries include the relevant HIPAA/HITRUST control reference
