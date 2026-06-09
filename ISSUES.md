# RMF2 Broker Known Issues

## Issue #1: DataLogger Database Not Created by Init Script

**Status:** Open
**Discovered:** 2026-01-06
**Severity:** Medium

### Description

The DataLogger (rmf_logger) service requires a PostgreSQL database `rmf_data_logger` with schema `RMF_LOGGER`, but this is not created by the init script. The service fails silently and does not store historical records.

### Root Cause

The PostgreSQL init script at `Containers/Postgres/postgres.sql` only creates the `rmf_config` database:

```sql
CREATE DATABASE rmf_config;
```

It does NOT create:
- Database: `rmf_data_logger`
- Schema: `RMF_LOGGER`

Additionally, the `.env` file had incorrect default values:
```
HOST_LOGGER_DB=test-logger-database  # Should be: postgres
PORT_LOGGER_DB=5431                   # Should be: 5432
```

### Symptoms

When DataLogger attempts to store records:
1. `getaddrinfo EAI_AGAIN test-logger-database` - hostname resolution fails
2. After fixing hostname: `database "rmf_data_logger" does not exist`
3. After creating database: `invalid_schema_name` error code 3F000

### Manual Fix Applied (Temporary)

1. Updated `.env` file:
   ```
   HOST_LOGGER_DB=postgres
   PORT_LOGGER_DB=5432
   ```

2. Created database manually:
   ```sql
   CREATE DATABASE rmf_data_logger;
   ```

3. Created schema in `rmf_data_logger`:
   ```sql
   CREATE SCHEMA "RMF_LOGGER";
   ```

4. Updated container's internal `.env` via:
   ```bash
   docker exec -it rmf_broker-swagger-1 sh -c 'sed -i "s/test-logger-database/postgres/g; s/5431/5432/g" /home/app/.env'
   ```

5. Restarted rmf_logger container

### Recommended Permanent Fix

1. Update `Containers/Postgres/postgres.sql`:
   ```sql
   -- Existing
   CREATE DATABASE rmf_config;

   -- Add these:
   CREATE DATABASE rmf_data_logger;
   \c rmf_data_logger
   CREATE SCHEMA "RMF_LOGGER";
   ```

2. Update `.env` default values:
   ```
   HOST_LOGGER_DB=postgres
   PORT_LOGGER_DB=5432
   ```

### Files to Modify

- `/home/rosi/IHI_PHASE2_FINAL_DEMO/rmf2_broker/Containers/Postgres/postgres.sql`
- `/home/rosi/IHI_PHASE2_FINAL_DEMO/rmf2_broker/.env`

### Verification

After fix, verify DataLogger works by:
1. Sending test messages through `@RECEIVE@` exchange with registered type
2. Check `rmf_data_logger` database for records:
   ```sql
   SELECT COUNT(*) FROM "RMF_LOGGER"."AMQPTestMessage";
   ```

---

## Issue #2: rmf-logger Container Not Receiving Environment Variables

**Status:** Fixed
**Discovered:** 2026-02-07
**Related:** Issue #1

### Description

When testing database logging, the rmf-logger container was not connecting to `postgres-loggers` correctly. The container's internal `.env` file had hardcoded values that didn't match the actual service configuration.

### Root Cause

The rmf-logger container was built with an internal `.env` that had wrong `HOST_LOGGER_DB` and `PORT_LOGGER_DB` values. Environment variables from `compose.yaml` were not overriding the internal config.

### Fix Applied (compose.yaml)

1. Added explicit environment variables to the rmf-logger service:
   ```yaml
   environment:
     HOST_LOGGER_DB: ${HOST_LOGGER_DB}
     PORT_LOGGER_DB: ${PORT_LOGGER_DB}
     LOGGING_DATABASE: ${LOGGING_DATABASE}
   ```

2. Added startup command to patch the container's internal `.env`:
   ```yaml
   command: >
     sh -c "sed -i 's/HOST_LOGGER_DB=test-logger-database/HOST_LOGGER_DB=postgres-loggers/; s/PORT_LOGGER_DB=5431/PORT_LOGGER_DB=5433/' /home/node/source/Applications/.env && npm run start:logger -- container"
   ```

### Files Modified

- `compose.yaml` - added environment variables and startup command for rmf-logger service
- `.env` - updated `HOST_LOGGER_DB=postgres-loggers`, `PORT_LOGGER_DB=5433`
