-- =====================================================================
-- Weather Station Monitoring System — Complete Database
-- Database Fundamentals & Systems Course Report
-- Student: RUSTAMOV ABDUVOHID (202453080063)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS weather_monitoring;
USE weather_monitoring;

-- =====================================================================
-- 1. SCHEMA DEFINITION (3 core tables + indexes + constraints)
-- =====================================================================

DROP TABLE IF EXISTS alerts;
DROP TABLE IF EXISTS readings;
DROP TABLE IF EXISTS stations;

-- Table: stations
CREATE TABLE stations (
    station_id     INT PRIMARY KEY AUTO_INCREMENT,
    station_name   VARCHAR(100) NOT NULL,
    location       VARCHAR(150),
    latitude       DECIMAL(9,6),
    longitude      DECIMAL(9,6),
    install_date   DATE,
    status         VARCHAR(20) DEFAULT 'online',
    CONSTRAINT chk_status CHECK (status IN ('online', 'offline', 'maintenance'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table: readings
CREATE TABLE readings (
    reading_id     INT PRIMARY KEY AUTO_INCREMENT,
    station_id     INT NOT NULL,
    record_time    DATETIME NOT NULL,
    temperature    DECIMAL(5,2),
    humidity       DECIMAL(5,2),
    rainfall       DECIMAL(6,2),
    wind_speed     DECIMAL(5,2),
    pressure       DECIMAL(7,2),
    FOREIGN KEY (station_id) REFERENCES stations(station_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table: alerts
CREATE TABLE alerts (
    alert_id        INT PRIMARY KEY AUTO_INCREMENT,
    station_id      INT NOT NULL,
    reading_id      INT NOT NULL,
    alert_type      VARCHAR(50) NOT NULL,
    threshold_value DECIMAL(7,2),
    measured_value  DECIMAL(7,2),
    message         VARCHAR(255),
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    confirmed       BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (station_id) REFERENCES stations(station_id) ON DELETE CASCADE,
    FOREIGN KEY (reading_id) REFERENCES readings(reading_id) ON DELETE CASCADE,
    CONSTRAINT chk_alert_type CHECK (alert_type IN ('high_temp', 'low_temp', 'heavy_rain', 'high_wind', 'low_pressure'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================================
-- 2. INDEXES
-- =====================================================================

-- Composite index for the most frequent query:
--   SELECT ... FROM readings WHERE station_id = ? AND record_time BETWEEN ? AND ?
CREATE INDEX idx_station_time ON readings(station_id, record_time);

-- Index for JOIN from alerts to readings
CREATE INDEX idx_reading_id ON alerts(reading_id);

-- Index for the alerts dashboard:
--   WHERE confirmed = FALSE ORDER BY created_at DESC
-- The leading column must be "confirmed", otherwise the index cannot be used.
CREATE INDEX idx_alerts_confirmed ON alerts(confirmed, created_at);

-- Secondary covering index for hourly temperature/humidity charts.
-- Leading column must be station_id (the chart always filters one station).
CREATE INDEX idx_station_time_temp_hum ON readings(station_id, record_time, temperature, humidity);

-- =====================================================================
-- 3. TEST DATA (10 stations + sample readings)
-- =====================================================================

INSERT INTO stations (station_id, station_name, location, latitude, longitude, install_date, status) VALUES
(1, 'Nanjing Downtown',     'Nanjing, Jiangsu',  32.060300, 118.796900, '2024-01-15', 'online'),
(2, 'Pukou Campus',         'Nanjing, Pukou',    32.110000, 118.620000, '2024-02-01', 'online'),
(3, 'Jiangning District',   'Nanjing, Jiangning', 31.950000, 118.850000, '2024-02-20', 'online'),
(4, 'Xuanwu Lake',          'Nanjing, Xuanwu',   32.075000, 118.810000, '2024-03-01', 'online'),
(5, 'Yuhuatai Garden',      'Nanjing, Yuhuatai',  32.030000, 118.770000, '2024-03-15', 'online'),
(6, 'Gaochun District',     'Nanjing, Gaochun',  31.330000, 118.850000, '2024-04-01', 'offline'),
(7, 'Lishui District',      'Nanjing, Lishui',   31.650000, 119.020000, '2024-04-15', 'online'),
(8, 'Nanjing Airport',      'Nanjing, Luhe',     31.740000, 118.870000, '2024-05-01', 'online'),
(9, 'Purple Mountain',      'Nanjing, Qixia',    32.070000, 118.830000, '2024-05-15', 'maintenance'),
(10, 'Yangtze River Bank',  'Nanjing, Jianye',   32.055000, 118.750000, '2024-06-01', 'online');

-- Sample readings: station 1 is recorded every 5 minutes for the
-- measurement window 08:00-08:30 used in the EXPLAIN test (7 rows).
-- Run the data generator in section 6 to reach the full ~6,048 rows.
INSERT INTO readings (reading_id, station_id, record_time, temperature, humidity, rainfall, wind_speed, pressure) VALUES
(1,  1, '2025-12-20 08:00:00', 12.30, 65.00, 0.00, 3.20, 1021.50),
(2,  1, '2025-12-20 08:05:00', 12.50, 64.00, 0.00, 3.50, 1021.40),
(3,  1, '2025-12-20 08:10:00', 12.70, 63.00, 0.00, 3.10, 1021.30),
(4,  1, '2025-12-20 08:15:00', 12.80, 63.00, 0.00, 3.00, 1021.20),
(5,  1, '2025-12-20 08:20:00', 13.00, 62.00, 0.00, 2.80, 1021.10),
(6,  1, '2025-12-20 08:25:00', 13.20, 61.00, 0.00, 2.50, 1021.00),
(7,  1, '2025-12-20 08:30:00', 13.30, 60.00, 0.00, 2.70, 1020.90),
(8,  1, '2025-12-20 12:00:00', 16.80, 48.00, 0.00, 4.10, 1018.50),
(9,  1, '2025-12-20 18:00:00', 14.20, 55.00, 0.00, 3.00, 1019.80),
(10, 1, '2025-12-20 00:00:00', 10.50, 75.00, 0.00, 1.80, 1023.00),
(11, 2, '2025-12-20 08:00:00', 11.80, 70.00, 0.00, 2.80, 1022.00),
(12, 2, '2025-12-20 08:05:00', 11.90, 69.00, 0.00, 2.90, 1021.90),
(13, 2, '2025-12-20 08:10:00', 12.00, 69.00, 0.00, 3.00, 1021.80),
(14, 3, '2025-12-20 08:00:00', 13.10, 58.00, 0.00, 4.50, 1020.50),
(15, 3, '2025-12-20 08:05:00', 13.20, 57.00, 0.00, 4.60, 1020.40),
(16, 4, '2025-12-20 08:00:00', 12.00, 67.00, 0.00, 3.00, 1021.80),
(17, 5, '2025-12-20 08:00:00', 12.50, 64.00, 0.00, 3.30, 1021.20),
(18, 7, '2025-12-20 08:00:00', 11.50, 72.00, 0.00, 2.50, 1022.50),
(19, 8, '2025-12-20 08:00:00', 11.00, 74.00, 0.00, 2.20, 1023.00),
(20, 10,'2025-12-20 08:00:00', 12.80, 62.00, 0.00, 3.80, 1020.80),
-- Heavy rainfall readings that trigger alerts
(21, 1, '2025-12-20 14:00:00', 14.50, 85.00, 35.20, 8.50, 1015.00),
(22, 1, '2025-12-20 14:05:00', 14.00, 88.00, 42.10, 9.20, 1014.50),
(23, 2, '2025-12-20 15:00:00', 13.50, 82.00, 28.50, 7.80, 1016.00),
-- High temperature readings (summer scenario)
(24, 1, '2025-07-15 14:00:00', 38.50, 35.00, 0.00, 2.50, 1008.00),
(25, 2, '2025-07-15 14:00:00', 39.20, 32.00, 0.00, 2.80, 1007.50);

-- Alerts triggered by threshold crossings.
-- reading_id is written explicitly so the rows stay correct if the
-- data is reloaded and AUTO_INCREMENT starts from a different value.
INSERT INTO alerts (station_id, reading_id, alert_type, threshold_value, measured_value, message, created_at, confirmed) VALUES
(1, 21, 'heavy_rain', 25.00, 35.20,  'Rainfall 35.2mm exceeds threshold 25mm', '2025-12-20 14:00:30', FALSE),
(1, 22, 'heavy_rain', 25.00, 42.10,  'Rainfall 42.1mm exceeds threshold 25mm', '2025-12-20 14:05:30', FALSE),
(1, 22, 'high_wind',  8.00,  9.20,   'Wind speed 9.2 m/s exceeds threshold 8 m/s', '2025-12-20 14:05:31', FALSE),
(2, 23, 'heavy_rain', 25.00, 28.50,  'Rainfall 28.5mm exceeds threshold 25mm', '2025-12-20 15:00:30', TRUE),
(1, 24, 'high_temp',  37.00, 38.50,  'Temperature 38.5°C exceeds threshold 37°C', '2025-07-15 14:00:30', TRUE),
(2, 25, 'high_temp',  37.00, 39.20,  'Temperature 39.2°C exceeds threshold 37°C', '2025-07-15 14:00:30', TRUE);

-- =====================================================================
-- 4. VERIFICATION AND ANALYSIS QUERIES
-- =====================================================================

-- Q1. Latest reading of every station (station list on the dashboard)
SELECT s.station_id, s.station_name, s.location, s.status,
       MAX(r.record_time) AS last_reading_time
FROM stations s
LEFT JOIN readings r ON r.station_id = s.station_id
GROUP BY s.station_id, s.station_name, s.location, s.status
ORDER BY s.station_name;

-- Q2. Average temperature for one day (chart request)
SELECT DATE_FORMAT(record_time, '%Y-%m-%d %H:00') AS hour,
       AVG(temperature) AS avg_temp,
       AVG(humidity)    AS avg_humidity,
       SUM(rainfall)    AS total_rain
FROM readings
WHERE station_id = 1
  AND record_time BETWEEN '2025-12-20 00:00:00' AND '2025-12-20 23:59:59'
GROUP BY hour
ORDER BY hour;

-- Q3. Station with the highest temperature
SELECT s.station_name, r.record_time, r.temperature
FROM readings r
JOIN stations s ON s.station_id = r.station_id
ORDER BY r.temperature DESC
LIMIT 1;

-- Q4. Readings that exceed the alert threshold (unresolved alerts)
SELECT s.station_name, a.alert_type, a.measured_value, a.threshold_value, a.created_at
FROM alerts a
JOIN stations s ON a.station_id = s.station_id
WHERE a.confirmed = FALSE
ORDER BY a.created_at DESC;

-- Q5. Number of readings per station
SELECT s.station_id, s.station_name, COUNT(r.reading_id) AS reading_count
FROM stations s
LEFT JOIN readings r ON r.station_id = s.station_id
GROUP BY s.station_id, s.station_name
ORDER BY reading_count DESC;

-- =====================================================================
-- 5. PERFORMANCE TESTS (EXPLAIN + timing)
-- =====================================================================

-- ---- TEST 1: time-range query on station 1 (dashboard chart request) ----

EXPLAIN SELECT record_time, temperature, humidity
FROM readings
WHERE station_id = 1 AND record_time BETWEEN '2025-12-20 08:00:00' AND '2025-12-20 08:30:00'
ORDER BY record_time;

-- Expected output (demo data, 25 readings):
--   type = range, key = idx_station_time, key_len = 9, rows ~= 7,
--   Extra = "Using where"  (no filesort, because the index already
--   returns record_time in order; "Using index" does NOT appear because
--   temperature and humidity are not part of idx_station_time).
--
-- After loading ~6,048 generated rows, the same query still examines
-- about 7 rows while the unindexed plan scans the whole table:
--
-- Without index:
--   ALTER TABLE readings DROP INDEX idx_station_time;
--   type = ALL, key = NULL, rows ~= 6048, Extra = "Using where; Using filesort"
--   CREATE INDEX idx_station_time ON readings(station_id, record_time);

-- ---- TEST 2: dashboard station list with the latest reading ----
-- Rewritten without GROUP BY on non-aggregated columns, so it also runs
-- under MySQL 8 with ONLY_FULL_GROUP_BY enabled (default).

EXPLAIN SELECT s.station_id, s.station_name, s.status,
               lr.record_time AS last_reading,
               lr.temperature, lr.humidity
FROM stations s
JOIN readings lr ON lr.reading_id = (
    SELECT r.reading_id
    FROM readings r
    WHERE r.station_id = s.station_id
    ORDER BY r.record_time DESC, r.reading_id DESC
    LIMIT 1
);

-- Expected: index lookup on idx_station_time for the correlated subquery,
-- then PRIMARY lookup for the returned reading_id.

-- ---- TEST 3: three-table JOIN (alerts dashboard) ----

EXPLAIN SELECT s.station_name, s.location,
              a.alert_type, a.measured_value, a.threshold_value,
              a.created_at, a.confirmed,
              r.record_time, r.temperature
FROM alerts a
JOIN readings r ON a.reading_id = r.reading_id
JOIN stations s ON a.station_id = s.station_id
WHERE a.confirmed = FALSE
ORDER BY a.created_at DESC;

-- Expected: type = ref (or range) on alerts using idx_alerts_confirmed,
-- eq_ref on readings (PRIMARY) and eq_ref on stations (PRIMARY).
-- idx_alerts_confirmed = (confirmed, created_at) also removes the filesort
-- of the ORDER BY created_at clause.

-- ---- TEST 4: aggregation for one station over one day ----

EXPLAIN SELECT DATE_FORMAT(record_time, '%Y-%m-%d %H:00') AS hour,
               AVG(temperature)   AS avg_temp,
               AVG(humidity)      AS avg_humidity,
               SUM(rainfall)      AS total_rain,
               AVG(wind_speed)    AS avg_wind
FROM readings
WHERE station_id = 1
  AND record_time BETWEEN '2025-12-20 00:00:00' AND '2025-12-20 23:59:59'
GROUP BY hour
ORDER BY hour;

-- Expected: range scan on idx_station_time (or idx_station_time_temp_hum).

-- ---- TEST 5: index scan vs full table scan timing ----
-- NOW(6) is used because NOW() has only one-second resolution and short
-- queries would otherwise always report 0 microseconds.

SET @start = NOW(6);
SELECT COUNT(*) FROM readings WHERE station_id = 1 AND record_time >= '2025-12-01';
SET @end = NOW(6);
SELECT TIMESTAMPDIFF(MICROSECOND, @start, @end) AS elapsed_microseconds;

SET @start = NOW(6);
SELECT COUNT(*) FROM readings WHERE temperature > 20;
SET @end = NOW(6);
SELECT TIMESTAMPDIFF(MICROSECOND, @start, @end) AS elapsed_microseconds;

-- =====================================================================
-- 6. DATA GENERATOR (for the scalability test)
--    CALL generate_readings(3, 7)  -> 3 x 7 x 288 = 6,048 rows
--    CALL generate_readings(10, 30) -> 10 x 30 x 288 = 86,400 rows
-- =====================================================================

DROP PROCEDURE IF EXISTS generate_readings;

DELIMITER //
CREATE PROCEDURE generate_readings(IN num_stations INT, IN days INT)
BEGIN
    DECLARE v_station INT DEFAULT 1;
    DECLARE v_day INT DEFAULT 0;
    DECLARE v_min INT DEFAULT 0;
    WHILE v_station <= num_stations DO
        SET v_day = 0;
        WHILE v_day < days DO
            SET v_min = 0;
            WHILE v_min < 288 DO
                INSERT INTO readings (station_id, record_time, temperature,
                                      humidity, rainfall, wind_speed, pressure)
                VALUES (v_station,
                        DATE_ADD(DATE_SUB(CURDATE(), INTERVAL v_day DAY),
                                 INTERVAL v_min * 5 MINUTE),
                        ROUND(10 + RAND() * 20, 2),
                        ROUND(40 + RAND() * 40, 2),
                        ROUND(RAND() * 5, 2),
                        ROUND(1 + RAND() * 5, 2),
                        ROUND(1010 + RAND() * 15, 2));
                SET v_min = v_min + 1;
            END WHILE;
            SET v_day = v_day + 1;
        END WHILE;
        SET v_station = v_station + 1;
    END WHILE;
END //
DELIMITER ;

-- CALL generate_readings(3, 7);     -- 6,048 rows for the tests above
-- CALL generate_readings(10, 30);   -- 86,400 rows for a larger scale test

-- =====================================================================
-- 7. VERIFICATION QUERIES
-- =====================================================================

SELECT 'Stations count:' AS info, COUNT(*) AS count FROM stations
UNION ALL
SELECT 'Readings count:', COUNT(*) FROM readings
UNION ALL
SELECT 'Alerts count:', COUNT(*) FROM alerts;

SELECT s.station_name, r.record_time, r.temperature, r.humidity, r.rainfall
FROM readings r JOIN stations s ON r.station_id = s.station_id
ORDER BY r.record_time DESC LIMIT 10;
