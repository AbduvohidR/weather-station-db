# Weather Station Monitoring System — Database Design

Course: Database Fundamentals & Systems
Student: RUSTAMOV ABDUVOHID (202453080063)
School of Computer and Software, NUIST

## Contents

| File | Description |
|---|---|
| `weather_station.sql` | Complete schema, test data, analysis queries, EXPLAIN tests and the data generator |
| `er_diagram.png` | ER diagram of the three core tables |
| `README.md` | This description |

## Database schema

**stations** — monitoring stations
`station_id` (PK), `station_name`, `location`, `latitude`, `longitude`, `install_date`, `status`

**readings** — measurements sent by the sensors
`reading_id` (PK), `station_id` (FK), `record_time`, `temperature`, `humidity`, `rainfall`, `wind_speed`, `pressure`

**alerts** — events raised when a threshold is crossed
`alert_id` (PK), `station_id` (FK), `reading_id` (FK), `alert_type`, `threshold_value`, `measured_value`, `message`, `created_at`, `confirmed`

## Indexes

- `idx_station_time (station_id, record_time)` — main access path for time-range queries
- `idx_station_time_temp_hum (station_id, record_time, temperature, humidity)` — covering index for charts
- `idx_alerts_confirmed (confirmed, created_at)` — alert dashboard, removes filesort
- `idx_reading_id (reading_id)` — JOIN from alerts to readings

## How to run

```bash
mysql -u root -p < weather_station.sql
```

Or open `weather_station.sql` in MySQL Workbench and press Execute.

The script creates the `weather_monitoring` database, the three tables, test data,
five analysis queries and four EXPLAIN tests. To load a larger dataset for the
performance test:

```sql
CALL generate_readings(3, 7);    -- 6,048 rows
```

## Design notes

- InnoDB with `utf8mb4`, foreign keys with `ON DELETE CASCADE`.
- `CHECK` constraints on `status` and `alert_type`.
- `readings` is the fact table; `stations` and `alerts` are dimension tables.
- The schema is normalized: station information is stored once and referenced by `station_id`.
