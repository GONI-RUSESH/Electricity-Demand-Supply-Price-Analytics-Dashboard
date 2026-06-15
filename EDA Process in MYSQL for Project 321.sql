CREATE DATABASE Power_Market_Analysis;
 -- Creates a new database named Power_Market_Analysis to store Power_Market_Analysis records. This database will be used for subsequent analysis.
DELIMITER $$

CREATE PROCEDURE column_stats(IN col_name VARCHAR(100))
BEGIN
    SET @query = CONCAT(
        'SELECT 
            "', col_name, '" AS Column_Name,
            AVG(`', col_name, '`) AS Mean,
            STDDEV(`', col_name, '`) AS Std_Dev,
            VARIANCE(`', col_name, '`) AS Variance,
            MIN(`', col_name, '`) AS Min_Value,
            MAX(`', col_name, '`) AS Max_Value,
            MAX(`', col_name, '`) - MIN(`', col_name, '`) AS Range_Value
         FROM power_data;'
    );

    PREPARE stmt FROM @query;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE `MCP (Rs/MWh) *`(IN `MCP (Rs/MWh) *` VARCHAR(100))
BEGIN
    SET @query = CONCAT(
        'SELECT 
            "', `MCP (Rs/MWh) *`, '" AS Column_Name,
            AVG(`', `MCP (Rs/MWh) *`, '`) AS Mean,
            STDDEV(`', `MCP (Rs/MWh) *`, '`) AS Std_Dev,
            VARIANCE(`', `MCP (Rs/MWh) *`, '`) AS Variance,
            MIN(`', `MCP (Rs/MWh) *`, '`) AS Min_Value,
            MAX(`', `MCP (Rs/MWh) *`, '`) AS Max_Value,
            MAX(`', `MCP (Rs/MWh) *`, '`) - MIN(`', `MCP (Rs/MWh) *`, '`) AS Range_Value
         FROM power_data;'
    );

    PREPARE stmt FROM @query;
    EXECUTE stmt;
    DEALLOCATE PREPARE stmt;
END$$

DELIMITER ;
call `MCP (Rs/MWh) *`(`MCP (Rs/MWh) *`);
CALL column_stats('MCP (Rs/MWh) *');
SHOW COLUMNS FROM power_data;

-- Sets the current database context to IVF. All subsequent queries will apply to this database.

-- import data into a table from the file given

# Check Data Types & Structure for iex_combined_csv
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_combined_csv';

# Identify ONLY INT / NUMERIC Columns
SELECT 
  COLUMN_NAME,
  DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_combined_csv'
  AND TABLE_SCHEMA = DATABASE()
  AND DATA_TYPE IN ('int', 'bigint', 'smallint', 'tinyint', 'mediumint');
  
  # List ONLY DOUBLE Columns
SELECT 
  COLUMN_NAME,
  DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_combined_csv'
  AND TABLE_SCHEMA = DATABASE()
  AND DATA_TYPE = 'double';
  
# Check Data Types & Structure for iex_weather_final_csv
SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_weather_final_csv';

# Identify ONLY INT / NUMERIC Columns
SELECT 
  COLUMN_NAME,
  DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_weather_final_csv'
  AND TABLE_SCHEMA = DATABASE()
  AND DATA_TYPE IN ('int', 'bigint', 'smallint', 'tinyint', 'mediumint');
  
  # List ONLY DOUBLE Columns
SELECT 
  COLUMN_NAME,
  DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_weather_final_csv'
  AND TABLE_SCHEMA = DATABASE()
  AND DATA_TYPE = 'double';

# Find ALL Numerical Columns in a Table iex_combined_csv
SELECT 
  COLUMN_NAME,
  DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_weather_final_csv'
  AND TABLE_SCHEMA = DATABASE()
  AND DATA_TYPE IN (
      'int', 'bigint', 'smallint', 'mediumint', 'tinyint',
      'decimal', 'numeric',
      'float', 'double'
  );

# Find ALL Numerical Columns in a Table iex_weather_final_csv
SELECT 
  COLUMN_NAME,
  DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'iex_weather_final_csv'
  AND TABLE_SCHEMA = DATABASE()
  AND DATA_TYPE IN (
      'int', 'bigint', 'smallint', 'mediumint', 'tinyint',
      'decimal', 'numeric',
      'float', 'double'
  );
# finding Mean, Median, Mode, Standard Deviation, Variance, Range, Skewness, Kurtosis for NUMERIC Columns

# 'Final Scheduled Volume (MW)'
-- Mean
SELECT AVG('Final Scheduled Volume (MW)') AS `mean_Final_Scheduled_Volume_(MW)`
FROM iex_weather_final_csv; # 0

-- Median
SELECT `Final Scheduled Volume (MW)` AS `median_Final Scheduled Volume (MW)`
FROM (
    SELECT `Final Scheduled Volume (MW)`, ROW_NUMBER() OVER (ORDER BY `Final Scheduled Volume (MW)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '6516.94'

-- Mode
SELECT `Final Scheduled Volume (MW)` AS `mode_Final Scheduled Volume (MW)`
FROM (
    SELECT `Final Scheduled Volume (MW)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Final Scheduled Volume (MW)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 5297.9
 



-- Standard Deviation
SELECT STDDEV(`Final Scheduled Volume (MW)`) AS `stddev_Final Scheduled Volume (MW)`
FROM iex_weather_final_csv; #  '2004.7275409894528' 

-- Variance
SELECT VARIANCE(`Final Scheduled Volume (MW)`) AS `variance_Final Scheduled Volume (MW)`
FROM iex_weather_final_csv; # 4018932.5136016184 

-- Range
SELECT MAX(`Final Scheduled Volume (MW)`) - MIN(`Final Scheduled Volume (MW)`) AS `range_Final Scheduled Volume (MW)`
FROM iex_weather_final_csv; # 15507.800000000001
 
-- Skewness
SELECT 
    (SUM(POWER(`Final Scheduled Volume (MW)` - (SELECT AVG(`Final Scheduled Volume (MW)`) FROM iex_combined_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Final Scheduled Volume (MW)`) FROM iex_weather_final_csv), 3))) AS `skewness_Final Scheduled Volume (MW)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Final Scheduled Volume (MW)` - (SELECT AVG(`Final Scheduled Volume (MW)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Final Scheduled Volume (MW)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Final Scheduled Volume (MW)`
FROM iex_weather_final_csv; #      '0.25402139418907055'    

# `Hour`
-- Mean
SELECT AVG(`Hour`) AS `mean Hour`
FROM iex_weather_final_csv; # 12.5000

-- Median
SELECT `Hour` AS `median Hour`
FROM (
    SELECT `Hour`, ROW_NUMBER() OVER (ORDER BY `Hour`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '13' 

-- Mode
SELECT `Hour` AS `mode Hour`
FROM (
    SELECT `Hour`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Hour`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Hour`) AS `stddev Hour`
FROM iex_weather_final_csv; #  '6.922186552431752' 

-- Variance
SELECT VARIANCE(`Hour`) AS `variance Hour`
FROM iex_weather_final_csv; # 47.91666666666698 

-- Range
SELECT MAX(`Hour`) - MIN(`Hour`) AS `Hour`
FROM iex_weather_final_csv; # 23
 
-- Skewness
SELECT 
    (SUM(POWER(`Hour` - (SELECT AVG(`Hour`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hour`) FROM iex_weather_final_csv), 3))) AS `skewness Hour`
FROM iex_weather_final_csv; #  '' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hour` - (SELECT AVG(`Hour`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hour`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Hour`
FROM iex_weather_final_csv; #      '-1.204173913043502'   

# 'Final Scheduled Volume (MW)'
-- Mean
SELECT AVG('Hour') AS `mean_Hour`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Hour` AS `median_Hour`
FROM (
    SELECT `Hour`, ROW_NUMBER() OVER (ORDER BY `Hour`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Hour` AS `mode_Hour`
FROM (
    SELECT `Hour`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Hour`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Hour`) AS `stddev_Hour`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Hour`) AS `variance_Hour`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Hour`) - MIN(`Hour`) AS `range_Hour`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Hour` - (SELECT AVG(`Hour`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hour`) FROM iex_weather_final_csv), 3))) AS `skewness_Hour`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hour` - (SELECT AVG(`Hour`) FROM iex_combined_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hour`) FROM iex_combined_csv), 4))) - 3) AS `kurtosis Hour`
FROM iex_combined_csv; #      '0.25402139418907055'   

# `Akaltara_cloud_cover (%)`
-- Mean
SELECT AVG(`Akaltara_cloud_cover (%)`) AS `mean_Akaltara_cloud_cover (%)`
FROM iex_weather_final_csv; # '-1.204173913043502' 

-- Median
SELECT `Akaltara_cloud_cover (%)` AS `median_Akaltara_cloud_cover (%)`
FROM (
    SELECT `Akaltara_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Akaltara_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '28' 

-- Mode
SELECT `Akaltara_cloud_cover (%)` AS `mode_Akaltara_cloud_cover (%)`
FROM (
    SELECT `Akaltara_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Akaltara_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 0 



-- Standard Deviation
SELECT STDDEV(`Akaltara_cloud_cover (%)`) AS `stddev_Akaltara_cloud_cover (%)`
FROM iex_weather_final_csv; #  '43.75213799210516' 
-- Variance
SELECT VARIANCE(`Akaltara_cloud_cover (%)`) AS `varianceAkaltara_cloud_cover (%)`
FROM iex_weather_final_csv; # 1914.2495788802116

-- Range
SELECT MAX(`Akaltara_cloud_cover (%)`) - MIN(`Akaltara_cloud_cover (%)`) AS `range_Akaltara_cloud_cover (%)`
FROM iex_weather_final_csv; # 100
-- Skewness
SELECT 
    (SUM(POWER(`Akaltara_cloud_cover (%)` - (SELECT AVG(`Akaltara_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Akaltara_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.23528927195026003' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Akaltara_cloud_cover (%)` - (SELECT AVG(`Akaltara_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Akaltara_cloud_cover (%)`
FROM iex_weather_final_csv; #   -1.7593985888501533  

# 'Final Scheduled Volume (MW)'
-- Mean
SELECT AVG(Hour) AS `MCP (Rs/MWh) *`
FROM iex_weather_final_csv; # '12.5000' 

-- Median
SELECT `MCP (Rs/MWh) *` AS `MCP (Rs/MWh) *`
FROM (
    SELECT `MCP (Rs/MWh) *`, ROW_NUMBER() OVER (ORDER BY `MCP (Rs/MWh) *`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '3600.4' 

-- Mode
SELECT `MCP (Rs/MWh) *` AS `MCP (Rs/MWh) *`
FROM (
    SELECT `MCP (Rs/MWh) *`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `MCP (Rs/MWh) *`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 10000

-- Standard Deviation
SELECT STDDEV(`MCP (Rs/MWh) *`) AS `stddev_MCP (Rs/MWh) *`
FROM iex_weather_final_csv; #  '2750.9991393817845' 

-- Variance
SELECT VARIANCE(`MCP (Rs/MWh) *`) AS `variance_MCP (Rs/MWh) *`
FROM iex_weather_final_csv; # 7567996.264879319 

-- Range
SELECT MAX(`MCP (Rs/MWh) *`) - MIN(`MCP (Rs/MWh) *`) AS `range_MCP (Rs/MWh) *`
FROM iex_weather_final_csv; # 11950.49

-- Skewness
SELECT 
    (SUM(POWER(`MCP (Rs/MWh) *` - (SELECT AVG(`MCP (Rs/MWh) *`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`MCP (Rs/MWh) *`) FROM iex_weather_final_csv), 3))) AS `skewness_MCP (Rs/MWh) *`
FROM iex_weather_final_csv; #  '1.1210063036909854' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`MCP (Rs/MWh) *` - (SELECT AVG(`MCP (Rs/MWh) *`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`MCP (Rs/MWh) *`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis MCP (Rs/MWh) *`
FROM iex_weather_final_csv; #      '0.04063271021254433'

# 'Akaltara_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Akaltara_relative_humidity_2m (%)') AS `mean_Akaltara_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '0' 

-- Median
SELECT `Akaltara_relative_humidity_2m (%)` AS `median_Akaltara_relative_humidity_2m (%)`
FROM (
    SELECT `Akaltara_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Akaltara_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '62'

-- Mode
SELECT `Akaltara_relative_humidity_2m (%)` AS `mode_Akaltara_relative_humidity_2m (%)`
FROM (
    SELECT `Akaltara_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Akaltara_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 96



-- Standard Deviation
SELECT STDDEV(`Akaltara_relative_humidity_2m (%)`) AS `stddev_Akaltara_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '23.99707090789716'

-- Variance
SELECT VARIANCE(`Akaltara_relative_humidity_2m (%)`) AS `variance_Akaltara_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 575.8594121586442 

-- Range
SELECT MAX(`Akaltara_relative_humidity_2m (%)`) - MIN(`Akaltara_relative_humidity_2m (%)`) AS `range_Akaltara_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 93
 
-- Skewness
SELECT 
    (SUM(POWER(`Akaltara_relative_humidity_2m (%)` - (SELECT AVG(`Akaltara_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Akaltara_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '-0.18228455050912684'

-- Kurtosis
SELECT 
    ((SUM(POWER(`Akaltara_relative_humidity_2m (%)` - (SELECT AVG(`Akaltara_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Akaltara_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '-1.1274298943634524'

# 'Akaltara_shortwave_radiation (W/m²)'
-- Mean
SELECT AVG('Akaltara_shortwave_radiation (W/m²)') AS `mean_Akaltara_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '0' 
-- Median
SELECT `Akaltara_shortwave_radiation (W/m²)` AS `median_Akaltara_shortwave_radiation (W/m²)`
FROM (
    SELECT `Akaltara_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Akaltara_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '11'

-- Mode
SELECT `Akaltara_shortwave_radiation (W/m²)` AS `mode_Akaltara_shortwave_radiation (W/m²)`
FROM (
    SELECT `Akaltara_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Akaltara_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 0 



-- Standard Deviation
SELECT STDDEV(`Akaltara_shortwave_radiation (W/m²)`) AS `stddev_Akaltara_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  286.4759242382223

-- Variance
SELECT VARIANCE(`Akaltara_shortwave_radiation (W/m²)`) AS `variance_Akaltara_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 82068.4551681437

-- Range
SELECT MAX(`Akaltara_shortwave_radiation (W/m²)`) - MIN(`Akaltara_shortwave_radiation (W/m²)`) AS `range_Akaltara_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 995
-- Skewness
SELECT 
    (SUM(POWER(`Akaltara_shortwave_radiation (W/m²)` - (SELECT AVG(`Akaltara_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness_Akaltara_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  1.0118120141814821

-- Kurtosis
SELECT 
    ((SUM(POWER(`Akaltara_shortwave_radiation (W/m²)` - (SELECT AVG(`Akaltara_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Akaltara_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # -0.4793664013401733

# 'Akaltara_temperature_2m (°C)'
-- Mean
SELECT AVG('Akaltara_temperature_2m (°C)') AS `mean_Akaltara_temperature_2m (°C)`
FROM iex_weather_final_csv; # '0'

-- Median
SELECT `Akaltara_temperature_2m (°C)` AS `median_Akaltara_temperature_2m (°C)`
FROM (
    SELECT `Akaltara_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Akaltara_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '26.1' 

-- Mode
SELECT `Akaltara_temperature_2m (°C)` AS `mode_Akaltara_temperature_2m (°C)`
FROM (
    SELECT `Akaltara_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Akaltara_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 25 



-- Standard Deviation
SELECT STDDEV(`Akaltara_temperature_2m (°C)`) AS `stddev_Akaltara_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '6.038058806392737

-- Variance
SELECT VARIANCE(`Akaltara_temperature_2m (°C)`) AS `variance_Akaltara_temperature_2m (°C)`
FROM iex_weather_final_csv; # 36.45815414945688

-- Range
SELECT MAX(`Akaltara_temperature_2m (°C)`) - MIN(`Akaltara_temperature_2m (°C)`) AS `range_Akaltara_temperature_2m (°C)`
FROM iex_weather_final_csv; # 36.6
-- Skewness
SELECT 
    (SUM(POWER(`Akaltara_temperature_2m (°C)` - (SELECT AVG(`Akaltara_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness_Akaltara_temperature_2m (°C)`
FROM iex_weather_final_csv; #  0.052786387054879896 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Akaltara_temperature_2m (°C)` - (SELECT AVG(`Akaltara_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Akaltara_temperature_2m (°C))`
FROM iex_weather_final_csv; #   0.06334832611427021  

# 'Akaltara_wind_speed_10m (km/h)'
-- Mean
SELECT AVG('Akaltara_wind_speed_10m (km/h)') AS `mean_Akaltara_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Akaltara_wind_speed_10m (km/h)` AS `median_Akaltara_wind_speed_10m (km/h)`
FROM (
    SELECT `Akaltara_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Akaltara_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # 7.7

-- Mode
SELECT `Akaltara_wind_speed_10m (km/h)` AS `mode_Akaltara_wind_speed_10m (km/h)`
FROM (
    SELECT `Akaltara_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Akaltara_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 7.6 



-- Standard Deviation
SELECT STDDEV(`Akaltara_wind_speed_10m (km/h)`) AS `stddev_Akaltara_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  4.232016431005288

-- Variance
SELECT VARIANCE(`Akaltara_wind_speed_10m (km/h)`) AS `variance_Akaltara_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 17.909963072298737

-- Range
SELECT MAX(`Akaltara_wind_speed_10m (km/h)`) - MIN(`Akaltara_wind_speed_10m (km/h)`) AS `range_Akaltara_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 33.4
-- Skewness
SELECT 
    (SUM(POWER(`Akaltara_wind_speed_10m (km/h)` - (SELECT AVG(`Akaltara_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness_Akaltara_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  0.9004858203196283

-- Kurtosis
SELECT 
    ((SUM(POWER(`Akaltara_wind_speed_10m (km/h)` - (SELECT AVG(`Akaltara_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Akaltara_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Akaltara_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      1.3727937953733216
   

# 'Bhadla_cloud_cover (%)'
-- Mean
SELECT AVG('Bhadla_cloud_cover (%)') AS `mean_Bhadla_cloud_cover (%)`
FROM iex_weather_final_csv; # 0

-- Median
SELECT `Bhadla_cloud_cover (%)` AS `median_Bhadla_cloud_cover (%)`
FROM (
    SELECT `Bhadla_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Bhadla_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # 1

-- Mode
SELECT `Bhadla_cloud_cover (%)` AS `mode_Bhadla_cloud_cover (%)`
FROM (
    SELECT `Bhadla_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Bhadla_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Bhadla_cloud_cover (%)`) AS `stddev_Bhadla_cloud_cover (%)`
FROM iex_weather_final_csv; #  38.445169434121276

-- Variance
SELECT VARIANCE(`Bhadla_cloud_cover (%)`) AS `variance_Bhadla_cloud_cover (%)`
FROM iex_weather_final_csv; # 1478.0310528182927 

-- Range
SELECT MAX(`Bhadla_cloud_cover (%)`) - MIN(`Bhadla_cloud_cover (%)`) AS `range_Bhadla_cloud_cover (%)`
FROM iex_weather_final_csv; # 100
-- Skewness
SELECT 
    (SUM(POWER(`Bhadla_cloud_cover (%)` - (SELECT AVG(`Bhadla_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Bhadla_cloud_cover (%)`
FROM iex_weather_final_csv; #  1.1059386807084246

-- Kurtosis
SELECT 
    ((SUM(POWER(`Bhadla_cloud_cover (%)` - (SELECT AVG(`Bhadla_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Bhadla_cloud_cover (%)`
FROM iex_weather_final_csv; #     -0.5197265839686782
   

# 'Bhadla_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Bhadla_relative_humidity_2m (%)') AS `mean_Bhadla_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971'

-- Median
SELECT `Bhadla_relative_humidity_2m (%)` AS `median_Bhadla_relative_humidity_2m (%)`
FROM (
    SELECT `Bhadla_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Bhadla_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' median__`Final Scheduled Volume (MW)`

-- Mode
SELECT `Bhadla_relative_humidity_2m (%)` AS `mode_Bhadla_relative_humidity_2m (%)`
FROM (
    SELECT `Bhadla_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Bhadla_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Bhadla_relative_humidity_2m (%)`) AS `stddev_Bhadla_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  23.242908998714185

-- Variance
SELECT VARIANCE(`Bhadla_relative_humidity_2m (%)`) AS `variance_Bhadla_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 540.2328187225088 

-- Range
SELECT MAX(`Bhadla_relative_humidity_2m (%)`) - MIN(`Bhadla_relative_humidity_2m (%)`) AS `range_Bhadla_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 97
-- Skewness
SELECT 
    (SUM(POWER(`Bhadla_relative_humidity_2m (%)` - (SELECT AVG(`Bhadla_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Bhadla_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  0.3445069300937798 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Bhadla_relative_humidity_2m (%)` - (SELECT AVG(`Bhadla_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Bhadla_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #    -0.89489071022426


# Bhadla_shortwave_radiation (W/m²)
-- Mean
SELECT AVG('Bhadla_shortwave_radiation (W/m²)') AS `mean_Bhadla_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 0

-- Median
SELECT `Bhadla_shortwave_radiation (W/m²)` AS `medianB hadla_shortwave_radiation (W/m²) `
FROM (
    SELECT `Bhadla_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Bhadla_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # 9

-- Mode
SELECT `Bhadla_shortwave_radiation (W/m²)` AS `mode_Bhadla_shortwave_radiation (W/m²)`
FROM (
    SELECT `Bhadla_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Bhadla_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 0



-- Standard Deviation
SELECT STDDEV(`Bhadla_shortwave_radiation (W/m²)`) AS `stddev_Bhadla_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  283.80807831975335 

-- Variance
SELECT VARIANCE(`Bhadla_shortwave_radiation (W/m²)`) AS `variance_FBhadla_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 80547.02531955126

-- Range
SELECT MAX(`Bhadla_shortwave_radiation (W/m²)`) - MIN(`Bhadla_shortwave_radiation (W/m²)`) AS `range_Bhadla_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 961
-- Skewness
SELECT 
    (SUM(POWER(`Bhadla_shortwave_radiation (W/m²)` - (SELECT AVG(`Bhadla_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness_Bhadla_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  0.9603675097136006

-- Kurtosis
SELECT 
    ((SUM(POWER(`Bhadla_shortwave_radiation (W/m²)` - (SELECT AVG(`Bhadla_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Bhadla_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  -0.6068476331083583  

# 'Bhadla_temperature_2m (°C)'
-- Mean
SELECT AVG('Bhadla_temperature_2m (°C)') AS `mean_Bhadla_temperature_2m (°C)`
FROM iex_weather_final_csv; # 0 
-- Median
SELECT `Bhadla_temperature_2m (°C)` AS `median_Bhadla_temperature_2m (°C)`
FROM (
    SELECT `Bhadla_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Bhadla_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # 27.8

-- Mode
SELECT `Bhadla_temperature_2m (°C)` AS `mode_Bhadla_temperature_2m (°C)`
FROM (
    SELECT `Bhadla_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Bhadla_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 27.5



-- Standard Deviation
SELECT STDDEV(`Bhadla_temperature_2m (°C)`) AS `stddev_Bhadla_temperature_2m (°C)`
FROM iex_weather_final_csv; # 8.610673674575036 

-- Variance
SELECT VARIANCE(`Bhadla_temperature_2m (°C)`) AS `variance_Bhadla_temperature_2m (°C)`
FROM iex_weather_final_csv; # 74.14370113001955
-- Range
SELECT MAX(`Bhadla_temperature_2m (°C)`) - MIN(`Bhadla_temperature_2m (°C)`) AS `range_Bhadla_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Bhadla_temperature_2m (°C)` - (SELECT AVG(`Bhadla_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness_Bhadla_temperature_2m (°C)`
FROM iex_weather_final_csv; # -0.3411928973424244

-- Kurtosis
SELECT 
    ((SUM(POWER(`Bhadla_temperature_2m (°C)` - (SELECT AVG(`Bhadla_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Bhadla_temperature_2m (°C)`
FROM iex_weather_final_csv; #  -0.5486603909455221

# 'Bhadla_wind_speed_10m (km/h)'
-- Mean
SELECT AVG('Bhadla_wind_speed_10m (km/h)') AS `mean_Bhadla_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Bhadla_wind_speed_10m (km/h)` AS `median_Bhadla_wind_speed_10m (km/h)`
FROM (
    SELECT `Bhadla_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Bhadla_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' median__`Final Scheduled Volume (MW)`

-- Mode
SELECT `Bhadla_wind_speed_10m (km/h)` AS `mode_Bhadla_wind_speed_10m (km/h)`
FROM (
    SELECT `Bhadla_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Bhadla_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Bhadla_wind_speed_10m (km/h)`) AS `stddev_Bhadla_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Bhadla_wind_speed_10m (km/h)`) AS `variance_Bhadla_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Bhadla_wind_speed_10m (km/h)`) - MIN(`Bhadla_wind_speed_10m (km/h)`) AS `range_Bhadla_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 range_value_Cycle_Number
-- Skewness
SELECT 
    (SUM(POWER(`Bhadla_wind_speed_10m (km/h)` - (SELECT AVG(`Bhadla_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness_Bhadla_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Bhadla_wind_speed_10m (km/h)` - (SELECT AVG(`Bhadla_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Bhadla_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Bhadla_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'    

# 'Blr_cloud_cover (%)'
-- Mean
SELECT AVG('Blr_cloud_cover (%)') AS `mean_Blr_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Blr_cloud_cover (%)` AS `median_Blr_cloud_cover (%)`
FROM (
    SELECT `Blr_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Blr_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Blr_cloud_cover (%)` AS `mode_Blr_cloud_cover (%)`
FROM (
    SELECT `Blr_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Blr_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Blr_cloud_cover (%)`) AS `stddev_Blr_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' Standard Deviation_value_Cycle_Number

-- Variance
SELECT VARIANCE(`Blr_cloud_cover (%)`) AS `variance_Blr_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Blr_cloud_cover (%)`) - MIN(`Blr_cloud_cover (%)`) AS `range_Blr_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Blr_cloud_cover (%)` - (SELECT AVG(`Blr_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Blr_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Blr_cloud_cover (%)` - (SELECT AVG(`Blr_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Blr_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'    

# 'Blr_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Blr_relative_humidity_2m (%)') AS `mean_Blr_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971'

-- Median
SELECT `Blr_relative_humidity_2m (%)` AS `median_Blr_relative_humidity_2m (%)`
FROM (
    SELECT `Blr_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Blr_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' median__`Final Scheduled Volume (MW)`

-- Mode
SELECT `Blr_relative_humidity_2m (%)` AS `mode_Blr_relative_humidity_2m (%)`
FROM (
    SELECT `Blr_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Blr_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Blr_relative_humidity_2m (%)`) AS `stddev_Blr_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Blr_relative_humidity_2m (%)`) AS `variance_Blr_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Blr_relative_humidity_2m (%)`) - MIN(`Blr_relative_humidity_2m (%)`) AS `range_Blr_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Blr_relative_humidity_2m (%)` - (SELECT AVG(`Blr_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Blr_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' skewness _value_Cycle_Number

-- Kurtosis
SELECT 
    ((SUM(POWER(`Blr_relative_humidity_2m (%)` - (SELECT AVG(`Blr_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Blr_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'    Kurtosis_value_`Final Scheduled Volume (MW)`

# 'Blr_shortwave_radiation (W/m²)'
-- Mean
SELECT AVG('Blr_shortwave_radiation (W/m²)') AS `mean_Blr_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Blr_shortwave_radiation (W/m²)` AS `median_Blr_Blr_shortwave_radiation (W/m²)`
FROM (
    SELECT `Blr_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Blr_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Blr_shortwave_radiation (W/m²)` AS `mode_Blr_shortwave_radiation (W/m²)`
FROM (
    SELECT `Blr_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Blr_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Blr_shortwave_radiation (W/m²)`) AS `stddev_Blr_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Blr_shortwave_radiation (W/m²)`) AS `variance_Blr_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Blr_shortwave_radiation (W/m²)`) - MIN(`Blr_shortwave_radiation (W/m²)`) AS `range_Blr_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Blr_shortwave_radiation (W/m²)` - (SELECT AVG(`Blr_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness_Blr_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Blr_shortwave_radiation (W/m²)` - (SELECT AVG(`Blr_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Blr_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# 'Blr_temperature_2m (°C)'
-- Mean
SELECT AVG('Blr_temperature_2m (°C)') AS `mean_Blr_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Blr_temperature_2m (°C)` AS `median_Blr_temperature_2m (°C)`
FROM (
    SELECT `Blr_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Blr_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Blr_temperature_2m (°C)` AS `mode_Blr_temperature_2m (°C)`
FROM (
    SELECT `Blr_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Blr_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Blr_temperature_2m (°C)`) AS `stddev_Blr_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Blr_temperature_2m (°C)`) AS `variance_Blr_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Blr_temperature_2m (°C)`) - MIN(`Blr_temperature_2m (°C)`) AS `range_Blr_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Blr_temperature_2m (°C)` - (SELECT AVG(`Blr_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness_Blr_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Blr_temperature_2m (°C)` - (SELECT AVG(`Blr_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Blr_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Blr_wind_speed_10m (km/h)'
-- Mean
SELECT AVG('Blr_wind_speed_10m (km/h)') AS `mean_Blr_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Blr_wind_speed_10m (km/h)` AS `median_Blr_wind_speed_10m (km/h)`
FROM (
    SELECT `Blr_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Blr_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Blr_wind_speed_10m (km/h)` AS `mode_Blr_wind_speed_10m (km/h)`
FROM (
    SELECT `Blr_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Blr_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Blr_wind_speed_10m (km/h)`) AS `stddev_Blr_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Blr_wind_speed_10m (km/h)`) AS `variance_Blr_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Blr_wind_speed_10m (km/h)`) - MIN(`Blr_wind_speed_10m (km/h)`) AS `range_Blr_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Blr_wind_speed_10m (km/h)` - (SELECT AVG(`Blr_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness_Blr_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Blr_wind_speed_10m (km/h)` - (SELECT AVG(`Blr_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Blr_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Blr_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Chn_cloud_cover (%)'
-- Mean
SELECT AVG('Chn_cloud_cover (%)') AS `mean_Chn_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Chn_cloud_cover (%)` AS `median_Chn_cloud_cover (%)`
FROM (
    SELECT `Chn_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Hour`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Chn_cloud_cover (%)` AS `mode_Chn_cloud_cover (%)`
FROM (
    SELECT `Chn_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Chn_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Chn_cloud_cover (%)`) AS `stddev_Chn_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Hour`) AS `variance_Chn_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Chn_cloud_cover (%)`) - MIN(`Chn_cloud_cover (%)`) AS `range_Chn_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Chn_cloud_cover (%)` - (SELECT AVG(`Chn_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Chn_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Chn_cloud_cover (%)` - (SELECT AVG(`Chn_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Chn_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Chn_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Chn_relative_humidity_2m (%)') AS `mean_Chn_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Chn_relative_humidity_2m (%)` AS `median_Chn_relative_humidity_2m (%)`
FROM (
    SELECT `Chn_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Chn_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Chn_relative_humidity_2m (%)` AS `mode_Chn_relative_humidity_2m (%)`
FROM (
    SELECT `Chn_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Chn_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Chn_relative_humidity_2m (%)`) AS `stddev_Chn_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Chn_relative_humidity_2m (%)`) AS `variance_Chn_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Chn_relative_humidity_2m (%)`) - MIN(`Chn_relative_humidity_2m (%)`) AS `range_Chn_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Chn_relative_humidity_2m (%)` - (SELECT AVG(`Chn_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Chn_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hour` - (SELECT AVG(`Chn_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Chn_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Chn_shortwave_radiation (W/m²)'
-- Mean
SELECT AVG('Chn_shortwave_radiation (W/m²)') AS `mean_Chn_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Chn_shortwave_radiation (W/m²)` AS `median_Chn_shortwave_radiation (W/m²)`
FROM (
    SELECT `Chn_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Chn_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Chn_shortwave_radiation (W/m²)` AS `mode_Chn_shortwave_radiation (W/m²)`
FROM (
    SELECT `Chn_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Chn_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Chn_shortwave_radiation (W/m²)`) AS `stddev_Chn_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Chn_shortwave_radiation (W/m²)`) AS `variance_Chn_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Chn_shortwave_radiation (W/m²)`) - MIN(`Chn_shortwave_radiation (W/m²)`) AS `range_Chn_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Chn_shortwave_radiation (W/m²)` - (SELECT AVG(`Chn_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness_Chn_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Chn_shortwave_radiation (W/m²)` - (SELECT AVG(`Chn_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Chn_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Chn_temperature_2m (°C)'
-- Mean
SELECT AVG('Chn_temperature_2m (°C)') AS `mean_Chn_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Chn_temperature_2m (°C)` AS `median_Chn_temperature_2m (°C)`
FROM (
    SELECT `Chn_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Chn_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Chn_temperature_2m (°C)` AS `mode_Chn_temperature_2m (°C)`
FROM (
    SELECT `Chn_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Chn_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Chn_temperature_2m (°C)`) AS `stddev_Chn_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Chn_temperature_2m (°C)`) AS `variance_Chn_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Chn_temperature_2m (°C)`) - MIN(`Chn_temperature_2m (°C)`) AS `range_Chn_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Chn_temperature_2m (°C)` - (SELECT AVG(`Chn_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness_Chn_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Chn_temperature_2m (°C)` - (SELECT AVG(`Chn_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Chn_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Chn_wind_speed_10m (km/h)'
-- Mean
SELECT AVG('Chn_wind_speed_10m (km/h)') AS `mean_Chn_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Chn_wind_speed_10m (km/h)` AS `median_Chn_wind_speed_10m (km/h)`
FROM (
    SELECT `Chn_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Chn_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Chn_wind_speed_10m (km/h)` AS `mode_Chn_wind_speed_10m (km/h)`
FROM (
    SELECT `Chn_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Chn_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Chn_wind_speed_10m (km/h)`) AS `stddev_Chn_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Chn_wind_speed_10m (km/h)`) AS `variance_Chn_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Chn_wind_speed_10m (km/h)`) - MIN(`Chn_wind_speed_10m (km/h)`) AS `range_Chn_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Chn_wind_speed_10m (km/h)` - (SELECT AVG(`Chn_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness_Chn_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Chn_wind_speed_10m (km/h)` - (SELECT AVG(`Chn_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Chn_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Chn_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Delhi_cloud_cover (%)'
-- Mean
SELECT AVG('Delhi_cloud_cover (%)') AS `mean_Delhi_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Delhi_cloud_cover (%)` AS `median_Delhi_cloud_cover (%)`
FROM (
    SELECT `Delhi_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Delhi_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Delhi_cloud_cover (%)` AS `mode_Delhi_cloud_cover (%)`
FROM (
    SELECT `Delhi_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Delhi_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Delhi_cloud_cover (%)`) AS `stddev_Delhi_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Delhi_cloud_cover (%)`) AS `variance_Delhi_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Delhi_cloud_cover (%)`) - MIN(`Delhi_cloud_cover (%)`) AS `range_Delhi_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Delhi_cloud_cover (%)` - (SELECT AVG(`Delhi_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Delhi_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Delhi_cloud_cover (%)` - (SELECT AVG(`Delhi_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Delhi_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Delhi_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Delhi_relative_humidity_2m (%)') AS `mean_Delhi_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Delhi_relative_humidity_2m (%)` AS `median_Delhi_relative_humidity_2m (%)`
FROM (
    SELECT `Delhi_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Delhi_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Delhi_relative_humidity_2m (%)` AS `mode_Delhi_relative_humidity_2m (%)`
FROM (
    SELECT `Delhi_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Delhi_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Delhi_relative_humidity_2m (%)`) AS `stddev_Delhi_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Delhi_relative_humidity_2m (%)`) AS `variance_Delhi_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Delhi_relative_humidity_2m (%)`) - MIN(`Delhi_relative_humidity_2m (%)`) AS `range_Delhi_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Delhi_relative_humidity_2m (%)` - (SELECT AVG(`Delhi_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Delhi_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Delhi_relative_humidity_2m (%)` - (SELECT AVG(`Delhi_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Delhi_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Delhi_shortwave_radiation (W/m²)'
-- Mean
SELECT AVG('Delhi_shortwave_radiation (W/m²)') AS `mean_Delhi_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Delhi_shortwave_radiation (W/m²)` AS `median_Delhi_shortwave_radiation (W/m²)`
FROM (
    SELECT `Delhi_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Delhi_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Delhi_shortwave_radiation (W/m²)` AS `mode_Delhi_shortwave_radiation (W/m²)`
FROM (
    SELECT `Delhi_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Delhi_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Delhi_shortwave_radiation (W/m²)`) AS `stddev_Delhi_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Delhi_shortwave_radiation (W/m²)`) AS `variance_Delhi_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Delhi_shortwave_radiation (W/m²)`) - MIN(`Delhi_shortwave_radiation (W/m²)`) AS `range_Delhi_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Delhi_shortwave_radiation (W/m²)` - (SELECT AVG(`Delhi_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness_Delhi_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Delhi_shortwave_radiation (W/m²)` - (SELECT AVG(`Delhi_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Delhi_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Delhi_temperature_2m (°C)'
-- Mean
SELECT AVG('Delhi_temperature_2m (°C)') AS `mean_Delhi_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Delhi_temperature_2m (°C)` AS `median_Delhi_temperature_2m (°C)`
FROM (
    SELECT `Delhi_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Delhi_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Delhi_temperature_2m (°C)` AS `mode_Delhi_temperature_2m (°C)`
FROM (
    SELECT `Delhi_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Delhi_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Delhi_temperature_2m (°C)`) AS `stddev_Delhi_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Delhi_temperature_2m (°C)`) AS `variance_Delhi_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Delhi_temperature_2m (°C)`) - MIN(`Delhi_temperature_2m (°C)`) AS `range_Delhi_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Delhi_temperature_2m (°C)` - (SELECT AVG(`Delhi_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness_Delhi_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Delhi_temperature_2m (°C)` - (SELECT AVG(`Delhi_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Delhi_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Delhi_wind_speed_10m (km/h)'
-- Mean
SELECT AVG('Delhi_wind_speed_10m (km/h)') AS `mean_Delhi_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Delhi_wind_speed_10m (km/h)` AS `median_Delhi_wind_speed_10m (km/h)`
FROM (
    SELECT `Delhi_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Delhi_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Delhi_wind_speed_10m (km/h)` AS `mode_Delhi_wind_speed_10m (km/h)`
FROM (
    SELECT `Delhi_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Delhi_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Delhi_wind_speed_10m (km/h)`) AS `stddev_Delhi_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Delhi_wind_speed_10m (km/h)`) AS `variance_Delhi_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Delhi_wind_speed_10m (km/h)`) - MIN(`Delhi_wind_speed_10m (km/h)`) AS `range_Delhi_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Delhi_wind_speed_10m (km/h)` - (SELECT AVG(`Delhi_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness_Delhi_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Delhi_wind_speed_10m (km/h)` - (SELECT AVG(`Delhi_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Delhi_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Delhi_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Hyd_cloud_cover (%)'
-- Mean
SELECT AVG('Hyd_cloud_cover (%)') AS `mean_Hyd_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Hyd_cloud_cover (%)` AS `median_Hyd_cloud_cover (%)`
FROM (
    SELECT `Hyd_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Hyd_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Hyd_cloud_cover (%)` AS `mode_Hyd_cloud_cover (%)`
FROM (
    SELECT `Hyd_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Hyd_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Hyd_cloud_cover (%)`) AS `stddev_Hyd_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Hyd_cloud_cover (%)`) AS `variance_Hyd_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Hyd_cloud_cover (%)`) - MIN(`Hyd_cloud_cover (%)`) AS `range_Hyd_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Hyd_cloud_cover (%)` - (SELECT AVG(`Hyd_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Hyd_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hyd_cloud_cover (%)` - (SELECT AVG(`Hyd_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Hyd_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Hyd_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Hyd_relative_humidity_2m (%)') AS `mean_Hyd_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Hyd_relative_humidity_2m (%)` AS `median_Hyd_relative_humidity_2m (%)`
FROM (
    SELECT `Hyd_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Hyd_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Hyd_relative_humidity_2m (%)` AS `mode_Hyd_relative_humidity_2m (%)`
FROM (
    SELECT `Hyd_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Hyd_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Hyd_relative_humidity_2m (%)`) AS `stddev_Hyd_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Hyd_relative_humidity_2m (%)`) AS `variance_Hyd_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Hyd_relative_humidity_2m (%)`) - MIN(`Hyd_relative_humidity_2m (%)`) AS `range_Hyd_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Hyd_relative_humidity_2m (%)` - (SELECT AVG(`Hyd_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Hyd_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hyd_relative_humidity_2m (%)` - (SELECT AVG(`Hyd_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Hyd_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Hyd_shortwave_radiation (W/m²)'
-- Mean
SELECT AVG('Hyd_shortwave_radiation (W/m²)') AS `mean_Hyd_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Hyd_shortwave_radiation (W/m²)` AS `median_Hyd_shortwave_radiation (W/m²)`
FROM (
    SELECT `Hyd_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Hyd_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Hyd_shortwave_radiation (W/m²)` AS `mode_Hyd_shortwave_radiation (W/m²)`
FROM (
    SELECT `Hyd_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Hyd_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Hyd_shortwave_radiation (W/m²)`) AS `stddev_Hyd_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Hyd_shortwave_radiation (W/m²)`) AS `variance_Hyd_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Hyd_shortwave_radiation (W/m²)`) - MIN(`Hyd_shortwave_radiation (W/m²)`) AS `range_Hyd_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Hyd_shortwave_radiation (W/m²)` - (SELECT AVG(`Hyd_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness Hyd_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hyd_shortwave_radiation (W/m²)` - (SELECT AVG(`Hyd_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Hyd_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Hyd_temperature_2m (°C)'
-- Mean
SELECT AVG('Hyd_temperature_2m (°C)') AS `mean_Hyd_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Hyd_temperature_2m (°C)` AS `median_Hyd_temperature_2m (°C)`
FROM (
    SELECT `Hyd_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Hyd_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Hyd_temperature_2m (°C)` AS `mode_Hyd_temperature_2m (°C)`
FROM (
    SELECT `Hyd_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Hyd_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Hyd_temperature_2m (°C)`) AS `stddev_Hyd_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Hyd_temperature_2m (°C)`) AS `variance_Hyd_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Hyd_temperature_2m (°C)`) - MIN(`Hyd_temperature_2m (°C)`) AS `range_Hyd_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Hyd_temperature_2m (°C)` - (SELECT AVG(`Hyd_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness_Hyd_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hyd_temperature_2m (°C)` - (SELECT AVG(`Hyd_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Hyd_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Hyd_wind_speed_10m (km/h)'
-- Mean
SELECT AVG('Hyd_wind_speed_10m (km/h)') AS `mean_Hyd_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Hyd_wind_speed_10m (km/h)` AS `median_Hyd_wind_speed_10m (km/h)`
FROM (
    SELECT `Hyd_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Hyd_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Hyd_wind_speed_10m (km/h)` AS `mode_Hyd_wind_speed_10m (km/h)`
FROM (
    SELECT `Hyd_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Hyd_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Hyd_wind_speed_10m (km/h)`) AS `stddev_Hyd_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Hyd_wind_speed_10m (km/h)`) AS `variance_Hyd_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Hyd_wind_speed_10m (km/h)`) - MIN(`Hyd_wind_speed_10m (km/h)`) AS `range_Hyd_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Hyd_wind_speed_10m (km/h)` - (SELECT AVG(`Hyd_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness_Hyd_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Hyd_wind_speed_10m (km/h)` - (SELECT AVG(`Hyd_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Hyd_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Hyd_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Khavda_cloud_cover (%)'
-- Mean
SELECT AVG('Khavda_cloud_cover (%)') AS `mean_Khavda_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Khavda_cloud_cover (%)` AS `median_Khavda_cloud_cover (%)`
FROM (
    SELECT `Khavda_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Khavda_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Khavda_cloud_cover (%)` AS `mode_Khavda_cloud_cover (%)`
FROM (
    SELECT `Khavda_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Khavda_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Khavda_cloud_cover (%)`) AS `stddev_Khavda_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Khavda_cloud_cover (%)`) AS `variance_Khavda_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Khavda_cloud_cover (%)`) - MIN(`Khavda_cloud_cover (%)`) AS `range_Khavda_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Khavda_cloud_cover (%)` - (SELECT AVG(`Khavda_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Khavda_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Khavda_cloud_cover (%)` - (SELECT AVG(`Khavda_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Khavda_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Khavda_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Khavda_relative_humidity_2m (%)') AS `mean_Khavda_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Khavda_relative_humidity_2m (%)` AS `median_Khavda_relative_humidity_2m (%)`
FROM (
    SELECT `Khavda_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Khavda_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Khavda_relative_humidity_2m (%)` AS `mode_Khavda_relative_humidity_2m (%)`
FROM (
    SELECT `Khavda_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Khavda_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Khavda_relative_humidity_2m (%)`) AS `stddev_Khavda_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Khavda_relative_humidity_2m (%)`) AS `variance_Khavda_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Khavda_relative_humidity_2m (%)`) - MIN(`Khavda_relative_humidity_2m (%)`) AS `range_Khavda_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Khavda_relative_humidity_2m (%)` - (SELECT AVG(`Khavda_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Khavda_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Khavda_relative_humidity_2m (%)` - (SELECT AVG(`Khavda_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Khavda_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Khavda_shortwave_radiation (W/m²)'
-- Mean
SELECT AVG('Khavda_shortwave_radiation (W/m²)') AS `mean_Khavda_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Khavda_shortwave_radiation (W/m²)` AS `median_Khavda_shortwave_radiation (W/m²)`
FROM (
    SELECT `Khavda_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Khavda_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Khavda_shortwave_radiation (W/m²)` AS `mode_Khavda_shortwave_radiation (W/m²)`
FROM (
    SELECT `Khavda_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Khavda_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Khavda_shortwave_radiation (W/m²)`) AS `stddev_Khavda_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Khavda_shortwave_radiation (W/m²)`) AS `variance_Khavda_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Khavda_shortwave_radiation (W/m²)`) - MIN(`Khavda_shortwave_radiation (W/m²)`) AS `range_Khavda_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Khavda_shortwave_radiation (W/m²)` - (SELECT AVG(`Khavda_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness_Khavda_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Khavda_shortwave_radiation (W/m²)` - (SELECT AVG(`Khavda_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Khavda_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  


# 'Khavda_temperature_2m (°C)'
-- Mean
SELECT AVG('Khavda_temperature_2m (°C)') AS `mean_Khavda_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Khavda_temperature_2m (°C)` AS `median_Khavda_temperature_2m (°C)`
FROM (
    SELECT `Khavda_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Khavda_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Khavda_temperature_2m (°C)` AS `mode_Khavda_temperature_2m (°C)`
FROM (
    SELECT `Khavda_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Khavda_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Khavda_temperature_2m (°C)`) AS `stddev_Khavda_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Khavda_temperature_2m (°C)`) AS `variance_Khavda_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Khavda_temperature_2m (°C)`) - MIN(`Khavda_temperature_2m (°C)`) AS `range_Khavda_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Khavda_temperature_2m (°C)` - (SELECT AVG(`Khavda_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness_Khavda_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Khavda_temperature_2m (°C)` - (SELECT AVG(`Khavda_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Khavda_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Khavda_wind_speed_10m (km/h)'
-- Mean
SELECT AVG('Khavda_wind_speed_10m (km/h)') AS `mean_Khavda_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Khavda_wind_speed_10m (km/h)` AS `median_Khavda_wind_speed_10m (km/h)`
FROM (
    SELECT `Khavda_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Khavda_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Khavda_wind_speed_10m (km/h)` AS `mode_Khavda_wind_speed_10m (km/h)`
FROM (
    SELECT `Khavda_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Khavda_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Khavda_wind_speed_10m (km/h)`) AS `stddev_Khavda_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Khavda_wind_speed_10m (km/h)`) AS `variance_Khavda_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Khavda_wind_speed_10m (km/h)`) - MIN(`Khavda_wind_speed_10m (km/h)`) AS `range_Khavda_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Khavda_wind_speed_10m (km/h)` - (SELECT AVG(`Khavda_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness_Khavda_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Khavda_wind_speed_10m (km/h)` - (SELECT AVG(`Khavda_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Khavda_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Khavda_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'MCV (MW)'
-- Mean
SELECT AVG('MCV (MW)') AS `mean_MCV (MW)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `MCV (MW)` AS `median_MCV (MW)`
FROM (
    SELECT `MCV (MW)`, ROW_NUMBER() OVER (ORDER BY `MCV (MW)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `MCV (MW)` AS `mode_MCV (MW)`
FROM (
    SELECT `MCV (MW)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `MCV (MW)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`MCV (MW)`) AS `stddev_MCV (MW)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`MCV (MW)`) AS `variance_MCV (MW)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`MCV (MW)`) - MIN(`MCV (MW)`) AS `range_MCV (MW)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`MCV (MW)` - (SELECT AVG(`MCV (MW)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`MCV (MW)`) FROM iex_weather_final_csv), 3))) AS `skewness_MCV (MW)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`MCV (MW)` - (SELECT AVG(`MCV (MW)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`MCV (MW)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis MCV (MW)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Mumbai_cloud_cover (%)'
-- Mean
SELECT AVG('Mumbai_cloud_cover (%)') AS `mean_Mumbai_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mumbai_cloud_cover (%)` AS `median_Mumbai_cloud_cover (%)`
FROM (
    SELECT `Mumbai_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Mumbai_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Mumbai_cloud_cover (%)` AS `mode_Mumbai_cloud_cover (%)`
FROM (
    SELECT `Mumbai_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mumbai_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Mumbai_cloud_cover (%)`) AS `stddev_Mumbai_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mumbai_cloud_cover (%)`) AS `variance_Mumbai_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mumbai_cloud_cover (%)`) - MIN(`Mumbai_cloud_cover (%)`) AS `range_Mumbai_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mumbai_cloud_cover (%)` - (SELECT AVG(`Mumbai_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Mumbai_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mumbai_cloud_cover (%)` - (SELECT AVG(`Mumbai_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mumbai_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# 'Mumbai_relative_humidity_2m (%)'
-- Mean
SELECT AVG('Mumbai_relative_humidity_2m (%)') AS `mean_Mumbai_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mumbai_relative_humidity_2m (%)` AS `median_Mumbai_relative_humidity_2m (%)`
FROM (
    SELECT `Mumbai_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Mumbai_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2'

-- Mode
SELECT `Mumbai_relative_humidity_2m (%)` AS `mode_Mumbai_relative_humidity_2m (%)`
FROM (
    SELECT `Mumbai_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mumbai_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1



-- Standard Deviation
SELECT STDDEV(`Mumbai_relative_humidity_2m (%)`) AS `stddev_Mumbai_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mumbai_relative_humidity_2m (%)`) AS `variance_Mumbai_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mumbai_relative_humidity_2m (%)`) - MIN(`Mumbai_relative_humidity_2m (%)`) AS `range_Mumbai_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mumbai_relative_humidity_2m (%)` - (SELECT AVG(`Mumbai_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness_Mumbai_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mumbai_relative_humidity_2m (%)` - (SELECT AVG(`Mumbai_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mumbai_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'  

# `Mumbai_shortwave_radiation (W/m²)`
-- Mean
SELECT AVG(`Mumbai_shortwave_radiation (W/m²)`) AS `mean Mumbai_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mumbai_shortwave_radiation (W/m²)` AS `median Mumbai_shortwave_radiation (W/m²)`
FROM (
    SELECT `Mumbai_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Mumbai_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mumbai_shortwave_radiation (W/m²)` AS `mode Mumbai_shortwave_radiation (W/m²)`
FROM (
    SELECT `Mumbai_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mumbai_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mumbai_shortwave_radiation (W/m²)`) AS `stddev Mumbai_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mumbai_shortwave_radiation (W/m²)`) AS `variance Mumbai_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mumbai_shortwave_radiation (W/m²)`) - MIN(`Mumbai_shortwave_radiation (W/m²)`) AS `Mumbai_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mumbai_shortwave_radiation (W/m²)` - (SELECT AVG(`Mumbai_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness Mumbai_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mumbai_shortwave_radiation (W/m²)` - (SELECT AVG(`Mumbai_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mumbai_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Mumbai_temperature_2m (°C)`
-- Mean
SELECT AVG(`Mumbai_temperature_2m (°C)`) AS `mean Mumbai_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mumbai_temperature_2m (°C)` AS `median Mumbai_temperature_2m (°C)`
FROM (
    SELECT `Mumbai_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Mumbai_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mumbai_temperature_2m (°C)` AS `mode Mumbai_temperature_2m (°C)`
FROM (
    SELECT `Mumbai_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mumbai_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mumbai_temperature_2m (°C)`) AS `stddev Mumbai_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mumbai_temperature_2m (°C)`) AS `variance Mumbai_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mumbai_temperature_2m (°C)`) - MIN(`Mumbai_temperature_2m (°C)`) AS `Mumbai_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mumbai_temperature_2m (°C)` - (SELECT AVG(`Mumbai_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness Mumbai_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mumbai_temperature_2m (°C)` - (SELECT AVG(`Mumbai_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mumbai_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Mumbai_wind_speed_10m (km/h)`
-- Mean
SELECT AVG(`Mumbai_wind_speed_10m (km/h)`) AS `mean Mumbai_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mumbai_wind_speed_10m (km/h)` AS `median Mumbai_wind_speed_10m (km/h)`
FROM (
    SELECT `Mumbai_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Mumbai_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mumbai_wind_speed_10m (km/h)` AS `mode Mumbai_wind_speed_10m (km/h)`
FROM (
    SELECT `Mumbai_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mumbai_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mumbai_wind_speed_10m (km/h)`) AS `stddev Mumbai_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mumbai_wind_speed_10m (km/h)`) AS `variance Mumbai_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mumbai_wind_speed_10m (km/h)`) - MIN(`Mumbai_wind_speed_10m (km/h)`) AS `Mumbai_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mumbai_wind_speed_10m (km/h)` - (SELECT AVG(`Mumbai_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness Mumbai_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mumbai_wind_speed_10m (km/h)` - (SELECT AVG(`Mumbai_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mumbai_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mumbai_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Mundra_cloud_cover (%)`
-- Mean
SELECT AVG(`Mundra_cloud_cover (%)`) AS `mean Mundra_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mundra_cloud_cover (%)` AS `median Mundra_cloud_cover (%)`
FROM (
    SELECT `Mundra_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Mundra_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mundra_cloud_cover (%)` AS `mode Mundra_cloud_cover (%)`
FROM (
    SELECT `Mundra_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mundra_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mundra_cloud_cover (%)`) AS `stddev Mundra_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mundra_cloud_cover (%)`) AS `variance Mundra_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mundra_cloud_cover (%)`) - MIN(`Mundra_cloud_cover (%)`) AS `Mundra_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mundra_cloud_cover (%)` - (SELECT AVG(`Mundra_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Mundra_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mundra_cloud_cover (%)` - (SELECT AVG(`Mundra_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mundra_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Mundra_relative_humidity_2m (%)`
-- Mean
SELECT AVG(`Mundra_relative_humidity_2m (%)`) AS `mean Mundra_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mundra_relative_humidity_2m (%)` AS `median Mundra_relative_humidity_2m (%)`
FROM (
    SELECT `Mundra_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Mundra_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mundra_relative_humidity_2m (%)` AS `mode Mundra_relative_humidity_2m (%)`
FROM (
    SELECT `Mundra_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mundra_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mundra_relative_humidity_2m (%)`) AS `stddev Mundra_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mundra_relative_humidity_2m (%)`) AS `variance Mundra_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mundra_relative_humidity_2m (%)`) - MIN(`Mundra_relative_humidity_2m (%)`) AS `Mundra_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mundra_relative_humidity_2m (%)` - (SELECT AVG(`Mundra_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Mundra_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mundra_relative_humidity_2m (%)` - (SELECT AVG(`Mundra_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mundra_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Mundra_shortwave_radiation (W/m²)`
-- Mean
SELECT AVG(`Mundra_shortwave_radiation (W/m²)`) AS `mean Mundra_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mundra_shortwave_radiation (W/m²)` AS `median Mundra_shortwave_radiation (W/m²)`
FROM (
    SELECT `Mundra_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Mundra_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mundra_shortwave_radiation (W/m²)` AS `mode Mundra_shortwave_radiation (W/m²)`
FROM (
    SELECT `Mundra_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mundra_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mundra_shortwave_radiation (W/m²)`) AS `stddev Mundra_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mundra_shortwave_radiation (W/m²)`) AS `variance Mundra_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mundra_shortwave_radiation (W/m²)`) - MIN(`Mundra_shortwave_radiation (W/m²)`) AS `Mundra_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mundra_shortwave_radiation (W/m²)` - (SELECT AVG(`Mundra_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness Mundra_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mundra_shortwave_radiation (W/m²)` - (SELECT AVG(`Mundra_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mundra_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Mundra_temperature_2m (°C)`
-- Mean
SELECT AVG(`Mundra_temperature_2m (°C)`) AS `mean Mundra_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mundra_temperature_2m (°C)` AS `median Mundra_temperature_2m (°C)`
FROM (
    SELECT `Mundra_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Mundra_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mundra_temperature_2m (°C)` AS `mode Mundra_temperature_2m (°C)`
FROM (
    SELECT `Mundra_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mundra_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mundra_temperature_2m (°C)`) AS `stddev Mundra_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mundra_temperature_2m (°C)`) AS `variance Mundra_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mundra_temperature_2m (°C)`) - MIN(`Mundra_temperature_2m (°C)`) AS `Mundra_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mundra_temperature_2m (°C)` - (SELECT AVG(`Mundra_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness Mundra_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mundra_temperature_2m (°C)` - (SELECT AVG(`Mundra_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mundra_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Mundra_wind_speed_10m (km/h)`
-- Mean
SELECT AVG(`Mundra_wind_speed_10m (km/h)`) AS `mean Mundra_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Mundra_wind_speed_10m (km/h)` AS `median Mundra_wind_speed_10m (km/h)`
FROM (
    SELECT `Mundra_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Mundra_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Mundra_wind_speed_10m (km/h)` AS `mode Mundra_wind_speed_10m (km/h)`
FROM (
    SELECT `Mundra_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Mundra_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Mundra_wind_speed_10m (km/h)`) AS `stddev Mundra_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Mundra_wind_speed_10m (km/h)`) AS `variance Mundra_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Mundra_wind_speed_10m (km/h)`) - MIN(`Mundra_wind_speed_10m (km/h)`) AS `Mundra_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Mundra_wind_speed_10m (km/h)` - (SELECT AVG(`Mundra_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness Mundra_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Mundra_wind_speed_10m (km/h)` - (SELECT AVG(`Mundra_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Mundra_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Mundra_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Muppandal_cloud_cover (%)`
-- Mean
SELECT AVG(`Muppandal_cloud_cover (%)`) AS `mean Muppandal_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Muppandal_cloud_cover (%)` AS `median Muppandal_cloud_cover (%)`
FROM (
    SELECT `Muppandal_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Muppandal_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Muppandal_cloud_cover (%)` AS `mode Muppandal_cloud_cover (%)`
FROM (
    SELECT `Muppandal_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Muppandal_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Muppandal_cloud_cover (%)`) AS `stddev Muppandal_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Muppandal_cloud_cover (%)`) AS `variance Muppandal_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Muppandal_cloud_cover (%)`) - MIN(`Muppandal_cloud_cover (%)`) AS `Muppandal_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Muppandal_cloud_cover (%)` - (SELECT AVG(`Muppandal_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Muppandal_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Muppandal_cloud_cover (%)` - (SELECT AVG(`Muppandal_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Muppandal_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Muppandal_relative_humidity_2m (%)`
-- Mean
SELECT AVG(`Muppandal_relative_humidity_2m (%)`) AS `mean Muppandal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Muppandal_relative_humidity_2m (%)` AS `median Muppandal_relative_humidity_2m (%)`
FROM (
    SELECT `Muppandal_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Muppandal_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Muppandal_relative_humidity_2m (%)` AS `mode Muppandal_relative_humidity_2m (%)`
FROM (
    SELECT `Muppandal_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Muppandal_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Muppandal_relative_humidity_2m (%)`) AS `stddev Muppandal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Muppandal_relative_humidity_2m (%)`) AS `variance Muppandal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Muppandal_relative_humidity_2m (%)`) - MIN(`Muppandal_relative_humidity_2m (%)`) AS `Muppandal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Muppandal_relative_humidity_2m (%)` - (SELECT AVG(`Muppandal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Muppandal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Muppandal_relative_humidity_2m (%)` - (SELECT AVG(`Muppandal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Muppandal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Muppandal_shortwave_radiation (W/m²)`
-- Mean
SELECT AVG(`Muppandal_shortwave_radiation (W/m²)`) AS `mean Muppandal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Muppandal_shortwave_radiation (W/m²)` AS `median Muppandal_shortwave_radiation (W/m²)`
FROM (
    SELECT `Muppandal_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Muppandal_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Muppandal_shortwave_radiation (W/m²)` AS `mode Muppandal_shortwave_radiation (W/m²)`
FROM (
    SELECT `Muppandal_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Muppandal_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Muppandal_shortwave_radiation (W/m²)`) AS `stddev Muppandal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Muppandal_shortwave_radiation (W/m²)`) AS `variance Muppandal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Muppandal_shortwave_radiation (W/m²)`) - MIN(`Muppandal_shortwave_radiation (W/m²)`) AS `Muppandal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Muppandal_shortwave_radiation (W/m²)` - (SELECT AVG(`Muppandal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness Muppandal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Muppandal_shortwave_radiation (W/m²)` - (SELECT AVG(`Muppandal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Muppandal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Muppandal_temperature_2m (°C)`
-- Mean
SELECT AVG(`Muppandal_temperature_2m (°C)`) AS `mean Muppandal_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Muppandal_temperature_2m (°C)` AS `median Muppandal_temperature_2m (°C)`
FROM (
    SELECT `Muppandal_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Muppandal_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Muppandal_temperature_2m (°C)` AS `mode Muppandal_temperature_2m (°C)`
FROM (
    SELECT `Muppandal_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Muppandal_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Muppandal_temperature_2m (°C)`) AS `stddev Muppandal_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Muppandal_temperature_2m (°C)`) AS `variance Muppandal_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Muppandal_temperature_2m (°C)`) - MIN(`Muppandal_temperature_2m (°C)`) AS `Muppandal_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Muppandal_temperature_2m (°C)` - (SELECT AVG(`Muppandal_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness Muppandal_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Muppandal_temperature_2m (°C)` - (SELECT AVG(`Muppandal_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Muppandal_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Muppandal_wind_speed_10m (km/h)`
-- Mean
SELECT AVG(`Muppandal_wind_speed_10m (km/h)`) AS `mean Muppandal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Muppandal_wind_speed_10m (km/h)` AS `median Muppandal_wind_speed_10m (km/h)`
FROM (
    SELECT `Muppandal_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Muppandal_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Muppandal_wind_speed_10m (km/h)` AS `mode Muppandal_wind_speed_10m (km/h)`
FROM (
    SELECT `Muppandal_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Muppandal_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Muppandal_wind_speed_10m (km/h)`) AS `stddev Muppandal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Muppandal_wind_speed_10m (km/h)`) AS `variance Muppandal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Muppandal_wind_speed_10m (km/h)`) - MIN(`Muppandal_wind_speed_10m (km/h)`) AS `Muppandal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Muppandal_wind_speed_10m (km/h)` - (SELECT AVG(`Muppandal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness Muppandal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Muppandal_wind_speed_10m (km/h)` - (SELECT AVG(`Muppandal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Muppandal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Muppandal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Purchase Bid (MW)`
-- Mean
SELECT AVG(`Purchase Bid (MW)`) AS `mean Purchase Bid (MW)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Purchase Bid (MW)` AS `median Purchase Bid (MW)`
FROM (
    SELECT `Purchase Bid (MW)`, ROW_NUMBER() OVER (ORDER BY `Purchase Bid (MW)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Purchase Bid (MW)` AS `mode Purchase Bid (MW)`
FROM (
    SELECT `Purchase Bid (MW)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Purchase Bid (MW)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Purchase Bid (MW)`) AS `stddev Purchase Bid (MW)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Purchase Bid (MW)`) AS `variance Purchase Bid (MW)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Purchase Bid (MW)`) - MIN(`Purchase Bid (MW)`) AS `Purchase Bid (MW)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Purchase Bid (MW)` - (SELECT AVG(`Purchase Bid (MW)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Purchase Bid (MW)`) FROM iex_weather_final_csv), 3))) AS `skewness Purchase Bid (MW)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Purchase Bid (MW)` - (SELECT AVG(`Purchase Bid (MW)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Purchase Bid (MW)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Purchase Bid (MW)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `RamaGundem_cloud_cover (%)`
-- Mean
SELECT AVG(`RamaGundem_cloud_cover (%)`) AS `mean RamaGundem_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `RamaGundem_cloud_cover (%)` AS `median RamaGundem_cloud_cover (%)`
FROM (
    SELECT `RamaGundem_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `RamaGundem_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `RamaGundem_cloud_cover (%)` AS `mode RamaGundem_cloud_cover (%)`
FROM (
    SELECT `RamaGundem_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `RamaGundem_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`RamaGundem_cloud_cover (%)`) AS `stddev RamaGundem_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`RamaGundem_cloud_cover (%)`) AS `variance RamaGundem_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`RamaGundem_cloud_cover (%)`) - MIN(`RamaGundem_cloud_cover (%)`) AS `RamaGundem_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`RamaGundem_cloud_cover (%)` - (SELECT AVG(`RamaGundem_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness RamaGundem_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`RamaGundem_cloud_cover (%)` - (SELECT AVG(`RamaGundem_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis RamaGundem_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `RamaGundem_relative_humidity_2m (%)`
-- Mean
SELECT AVG(`RamaGundem_relative_humidity_2m (%)`) AS `mean RamaGundem_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `RamaGundem_relative_humidity_2m (%)` AS `median RamaGundem_relative_humidity_2m (%)`
FROM (
    SELECT `RamaGundem_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `RamaGundem_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `RamaGundem_relative_humidity_2m (%)` AS `mode RamaGundem_relative_humidity_2m (%)`
FROM (
    SELECT `RamaGundem_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `RamaGundem_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`RamaGundem_relative_humidity_2m (%)`) AS `stddev RamaGundem_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`RamaGundem_relative_humidity_2m (%)`) AS `variance RamaGundem_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`RamaGundem_relative_humidity_2m (%)`) - MIN(`RamaGundem_relative_humidity_2m (%)`) AS `RamaGundem_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`RamaGundem_relative_humidity_2m (%)` - (SELECT AVG(`RamaGundem_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness RamaGundem_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`RamaGundem_relative_humidity_2m (%)` - (SELECT AVG(`RamaGundem_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis RamaGundem_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `RamaGundem_shortwave_radiation (W/m²)`
-- Mean
SELECT AVG(`RamaGundem_shortwave_radiation (W/m²)`) AS `mean RamaGundem_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `RamaGundem_shortwave_radiation (W/m²)` AS `median RamaGundem_shortwave_radiation (W/m²)`
FROM (
    SELECT `RamaGundem_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `RamaGundem_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `RamaGundem_shortwave_radiation (W/m²)` AS `mode RamaGundem_shortwave_radiation (W/m²)`
FROM (
    SELECT `RamaGundem_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `RamaGundem_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`RamaGundem_shortwave_radiation (W/m²)`) AS `stddev RamaGundem_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`RamaGundem_shortwave_radiation (W/m²)`) AS `variance RamaGundem_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`RamaGundem_shortwave_radiation (W/m²)`) - MIN(`RamaGundem_shortwave_radiation (W/m²)`) AS `RamaGundem_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`RamaGundem_shortwave_radiation (W/m²)` - (SELECT AVG(`RamaGundem_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness RamaGundem_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`RamaGundem_shortwave_radiation (W/m²)` - (SELECT AVG(`RamaGundem_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis RamaGundem_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `RamaGundem_temperature_2m (°C)`
-- Mean
SELECT AVG(`RamaGundem_temperature_2m (°C)`) AS `mean RamaGundem_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `RamaGundem_temperature_2m (°C)` AS `median RamaGundem_temperature_2m (°C)`
FROM (
    SELECT `RamaGundem_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `RamaGundem_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `RamaGundem_temperature_2m (°C)` AS `mode RamaGundem_temperature_2m (°C)`
FROM (
    SELECT `RamaGundem_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `RamaGundem_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`RamaGundem_temperature_2m (°C)`) AS `stddev RamaGundem_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`RamaGundem_temperature_2m (°C)`) AS `variance RamaGundem_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`RamaGundem_temperature_2m (°C)`) - MIN(`RamaGundem_temperature_2m (°C)`) AS `RamaGundem_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`RamaGundem_temperature_2m (°C)` - (SELECT AVG(`RamaGundem_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness RamaGundem_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`RamaGundem_temperature_2m (°C)` - (SELECT AVG(`RamaGundem_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis RamaGundem_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `RamaGundem_wind_speed_10m (km/h)`
-- Mean
SELECT AVG(`RamaGundem_wind_speed_10m (km/h)`) AS `mean RamaGundem_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `RamaGundem_wind_speed_10m (km/h)` AS `median RamaGundem_wind_speed_10m (km/h)`
FROM (
    SELECT `RamaGundem_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `RamaGundem_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `RamaGundem_wind_speed_10m (km/h)` AS `mode RamaGundem_wind_speed_10m (km/h)`
FROM (
    SELECT `RamaGundem_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `RamaGundem_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`RamaGundem_wind_speed_10m (km/h)`) AS `stddev RamaGundem_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`RamaGundem_wind_speed_10m (km/h)`) AS `variance RamaGundem_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`RamaGundem_wind_speed_10m (km/h)`) - MIN(`RamaGundem_wind_speed_10m (km/h)`) AS `RamaGundem_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`RamaGundem_wind_speed_10m (km/h)` - (SELECT AVG(`RamaGundem_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness RamaGundem_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`RamaGundem_wind_speed_10m (km/h)` - (SELECT AVG(`RamaGundem_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`RamaGundem_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis RamaGundem_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Sell Bid (MW)`
-- Mean
SELECT AVG(`Sell Bid (MW)`) AS `mean Sell Bid (MW)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Sell Bid (MW)` AS `median Sell Bid (MW)`
FROM (
    SELECT `Sell Bid (MW)`, ROW_NUMBER() OVER (ORDER BY `Sell Bid (MW)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Sell Bid (MW)` AS `mode Sell Bid (MW)`
FROM (
    SELECT `Sell Bid (MW)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Sell Bid (MW)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Sell Bid (MW)`) AS `stddev Sell Bid (MW)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Sell Bid (MW)`) AS `variance Sell Bid (MW)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Sell Bid (MW)`) - MIN(`Sell Bid (MW)`) AS `Sell Bid (MW)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Sell Bid (MW)` - (SELECT AVG(`Sell Bid (MW)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Sell Bid (MW)`) FROM iex_weather_final_csv), 3))) AS `skewness Sell Bid (MW)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Sell Bid (MW)` - (SELECT AVG(`Sell Bid (MW)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Sell Bid (MW)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Sell Bid (MW)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Srisailam_cloud_cover (%)`
-- Mean
SELECT AVG(`Srisailam_cloud_cover (%)`) AS `mean Srisailam_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Srisailam_cloud_cover (%)` AS `median Srisailam_cloud_cover (%)`
FROM (
    SELECT `Srisailam_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Srisailam_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Srisailam_cloud_cover (%)` AS `mode Srisailam_cloud_cover (%)`
FROM (
    SELECT `Srisailam_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Srisailam_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Srisailam_cloud_cover (%)`) AS `stddev Srisailam_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Srisailam_cloud_cover (%)`) AS `variance Srisailam_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Srisailam_cloud_cover (%)`) - MIN(`Srisailam_cloud_cover (%)`) AS `Srisailam_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Srisailam_cloud_cover (%)` - (SELECT AVG(`Srisailam_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Srisailam_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Srisailam_cloud_cover (%)` - (SELECT AVG(`Srisailam_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Srisailam_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Srisailam_relative_humidity_2m (%)`
-- Mean
SELECT AVG(`Srisailam_relative_humidity_2m (%)`) AS `mean Srisailam_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Srisailam_relative_humidity_2m (%)` AS `median Srisailam_relative_humidity_2m (%)`
FROM (
    SELECT `Srisailam_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Srisailam_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Srisailam_relative_humidity_2m (%)` AS `mode Srisailam_relative_humidity_2m (%)`
FROM (
    SELECT `Srisailam_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Srisailam_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Srisailam_relative_humidity_2m (%)`) AS `stddev Srisailam_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Srisailam_relative_humidity_2m (%)`) AS `variance Srisailam_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Srisailam_relative_humidity_2m (%)`) - MIN(`Srisailam_relative_humidity_2m (%)`) AS `Srisailam_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Srisailam_relative_humidity_2m (%)` - (SELECT AVG(`Srisailam_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Srisailam_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Srisailam_relative_humidity_2m (%)` - (SELECT AVG(`Srisailam_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Srisailam_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Srisailam_shortwave_radiation (W/m²)`
-- Mean
SELECT AVG(`Srisailam_shortwave_radiation (W/m²)`) AS `mean Srisailam_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Srisailam_shortwave_radiation (W/m²)` AS `median Srisailam_shortwave_radiation (W/m²)`
FROM (
    SELECT `Srisailam_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Srisailam_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Srisailam_shortwave_radiation (W/m²)` AS `mode Srisailam_shortwave_radiation (W/m²)`
FROM (
    SELECT `Srisailam_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Srisailam_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Srisailam_shortwave_radiation (W/m²)`) AS `stddev Srisailam_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Srisailam_shortwave_radiation (W/m²)`) AS `variance Srisailam_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Srisailam_shortwave_radiation (W/m²)`) - MIN(`Srisailam_shortwave_radiation (W/m²)`) AS `Srisailam_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Srisailam_shortwave_radiation (W/m²)` - (SELECT AVG(`Srisailam_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness Srisailam_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Srisailam_shortwave_radiation (W/m²)` - (SELECT AVG(`Srisailam_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Srisailam_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Srisailam_temperature_2m (°C)`
-- Mean
SELECT AVG(`Srisailam_temperature_2m (°C)`) AS `mean Srisailam_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Srisailam_temperature_2m (°C)` AS `median Srisailam_temperature_2m (°C)`
FROM (
    SELECT `Srisailam_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Srisailam_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Srisailam_temperature_2m (°C)` AS `mode Srisailam_temperature_2m (°C)`
FROM (
    SELECT `Srisailam_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Srisailam_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Srisailam_temperature_2m (°C)`) AS `stddev Srisailam_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Srisailam_temperature_2m (°C)`) AS `variance Srisailam_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Srisailam_temperature_2m (°C)`) - MIN(`Srisailam_temperature_2m (°C)`) AS `Srisailam_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Srisailam_temperature_2m (°C)` - (SELECT AVG(`Srisailam_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness Srisailam_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Srisailam_temperature_2m (°C)` - (SELECT AVG(`Srisailam_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Srisailam_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Srisailam_wind_speed_10m (km/h)`
-- Mean
SELECT AVG(`Srisailam_wind_speed_10m (km/h)`) AS `mean Srisailam_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Srisailam_wind_speed_10m (km/h)` AS `median Srisailam_wind_speed_10m (km/h)`
FROM (
    SELECT `Srisailam_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Srisailam_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Srisailam_wind_speed_10m (km/h)` AS `mode Srisailam_wind_speed_10m (km/h)`
FROM (
    SELECT `Srisailam_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Srisailam_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Srisailam_wind_speed_10m (km/h)`) AS `stddev Srisailam_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Srisailam_wind_speed_10m (km/h)`) AS `variance Srisailam_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Srisailam_wind_speed_10m (km/h)`) - MIN(`Srisailam_wind_speed_10m (km/h)`) AS `Srisailam_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Srisailam_wind_speed_10m (km/h)` - (SELECT AVG(`Srisailam_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness Srisailam_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Srisailam_wind_speed_10m (km/h)` - (SELECT AVG(`Srisailam_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Srisailam_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Srisailam_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Tehri_cloud_cover (%)`
-- Mean
SELECT AVG(`Tehri_cloud_cover (%)`) AS `mean Tehri_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Tehri_cloud_cover (%)` AS `median Tehri_cloud_cover (%)`
FROM (
    SELECT `Tehri_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Tehri_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Tehri_cloud_cover (%)` AS `mode Tehri_cloud_cover (%)`
FROM (
    SELECT `Tehri_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Tehri_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Tehri_cloud_cover (%)`) AS `stddev Tehri_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Tehri_cloud_cover (%)`) AS `variance Tehri_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Tehri_cloud_cover (%)`) - MIN(`Tehri_cloud_cover (%)`) AS `Tehri_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Tehri_cloud_cover (%)` - (SELECT AVG(`Tehri_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Tehri_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Tehri_cloud_cover (%)` - (SELECT AVG(`Tehri_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Tehri_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Tehri_relative_humidity_2m (%)`
-- Mean
SELECT AVG(`Tehri_relative_humidity_2m (%)`) AS `mean Tehri_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Tehri_relative_humidity_2m (%)` AS `median Tehri_relative_humidity_2m (%)`
FROM (
    SELECT `Tehri_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Tehri_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Tehri_relative_humidity_2m (%)` AS `mode Tehri_relative_humidity_2m (%)`
FROM (
    SELECT `Tehri_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Tehri_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Tehri_relative_humidity_2m (%)`) AS `stddev Tehri_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Tehri_relative_humidity_2m (%)`) AS `variance Tehri_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Tehri_relative_humidity_2m (%)`) - MIN(`Tehri_relative_humidity_2m (%)`) AS `Tehri_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Tehri_relative_humidity_2m (%)` - (SELECT AVG(`Tehri_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Tehri_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Tehri_relative_humidity_2m (%)` - (SELECT AVG(`Tehri_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Tehri_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Tehri_shortwave_radiation (W/m²)`
-- Mean
SELECT AVG(`Tehri_shortwave_radiation (W/m²)`) AS `mean Tehri_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Tehri_shortwave_radiation (W/m²)` AS `median Tehri_shortwave_radiation (W/m²)`
FROM (
    SELECT `Tehri_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Tehri_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Tehri_shortwave_radiation (W/m²)` AS `mode Tehri_shortwave_radiation (W/m²)`
FROM (
    SELECT `Tehri_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Tehri_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Tehri_shortwave_radiation (W/m²)`) AS `stddev Tehri_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Tehri_shortwave_radiation (W/m²)`) AS `variance Tehri_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Tehri_shortwave_radiation (W/m²)`) - MIN(`Tehri_shortwave_radiation (W/m²)`) AS `Tehri_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Tehri_shortwave_radiation (W/m²)` - (SELECT AVG(`Tehri_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness Tehri_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Tehri_shortwave_radiation (W/m²)` - (SELECT AVG(`Tehri_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Tehri_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Tehri_temperature_2m (°C)`
-- Mean
SELECT AVG(`Tehri_temperature_2m (°C)`) AS `mean Tehri_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Tehri_temperature_2m (°C)` AS `median Tehri_temperature_2m (°C)`
FROM (
    SELECT `Tehri_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Tehri_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Tehri_temperature_2m (°C)` AS `mode Tehri_temperature_2m (°C)`
FROM (
    SELECT `Tehri_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Tehri_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Tehri_temperature_2m (°C)`) AS `stddev Tehri_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Tehri_temperature_2m (°C)`) AS `variance Tehri_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Tehri_temperature_2m (°C)`) - MIN(`Tehri_temperature_2m (°C)`) AS `Tehri_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Tehri_temperature_2m (°C)` - (SELECT AVG(`Tehri_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness Tehri_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Tehri_temperature_2m (°C)` - (SELECT AVG(`Tehri_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Tehri_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Tehri_wind_speed_10m (km/h)`
-- Mean
SELECT AVG(`Tehri_wind_speed_10m (km/h)`) AS `mean Tehri_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Tehri_wind_speed_10m (km/h)` AS `median Tehri_wind_speed_10m (km/h)`
FROM (
    SELECT `Tehri_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Tehri_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Tehri_wind_speed_10m (km/h)` AS `mode Tehri_wind_speed_10m (km/h)`
FROM (
    SELECT `Tehri_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Tehri_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Tehri_wind_speed_10m (km/h)`) AS `stddev Tehri_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Tehri_wind_speed_10m (km/h)`) AS `variance Tehri_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Tehri_wind_speed_10m (km/h)`) - MIN(`Tehri_wind_speed_10m (km/h)`) AS `Tehri_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Tehri_wind_speed_10m (km/h)` - (SELECT AVG(`Tehri_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness Tehri_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Tehri_wind_speed_10m (km/h)` - (SELECT AVG(`Tehri_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Tehri_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Tehri_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Vindhyachal_cloud_cover (%)`
-- Mean
SELECT AVG(`Vindhyachal_cloud_cover (%)`) AS `mean Vindhyachal_cloud_cover (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Vindhyachal_cloud_cover (%)` AS `median Vindhyachal_cloud_cover (%)`
FROM (
    SELECT `Vindhyachal_cloud_cover (%)`, ROW_NUMBER() OVER (ORDER BY `Vindhyachal_cloud_cover (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Vindhyachal_cloud_cover (%)` AS `mode Vindhyachal_cloud_cover (%)`
FROM (
    SELECT `Vindhyachal_cloud_cover (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Vindhyachal_cloud_cover (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Vindhyachal_cloud_cover (%)`) AS `stddev Vindhyachal_cloud_cover (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Vindhyachal_cloud_cover (%)`) AS `variance Vindhyachal_cloud_cover (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Vindhyachal_cloud_cover (%)`) - MIN(`Vindhyachal_cloud_cover (%)`) AS `Vindhyachal_cloud_cover (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Vindhyachal_cloud_cover (%)` - (SELECT AVG(`Vindhyachal_cloud_cover (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_cloud_cover (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Vindhyachal_cloud_cover (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Vindhyachal_cloud_cover (%)` - (SELECT AVG(`Vindhyachal_cloud_cover (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_cloud_cover (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Vindhyachal_cloud_cover (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Vindhyachal_relative_humidity_2m (%)`
-- Mean
SELECT AVG(`Vindhyachal_relative_humidity_2m (%)`) AS `mean Vindhyachal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Vindhyachal_relative_humidity_2m (%)` AS `median Vindhyachal_relative_humidity_2m (%)`
FROM (
    SELECT `Vindhyachal_relative_humidity_2m (%)`, ROW_NUMBER() OVER (ORDER BY `Vindhyachal_relative_humidity_2m (%)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Vindhyachal_relative_humidity_2m (%)` AS `mode Vindhyachal_relative_humidity_2m (%)`
FROM (
    SELECT `Vindhyachal_relative_humidity_2m (%)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Vindhyachal_relative_humidity_2m (%)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Vindhyachal_relative_humidity_2m (%)`) AS `stddev Vindhyachal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Vindhyachal_relative_humidity_2m (%)`) AS `variance Vindhyachal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Vindhyachal_relative_humidity_2m (%)`) - MIN(`Vindhyachal_relative_humidity_2m (%)`) AS `Vindhyachal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Vindhyachal_relative_humidity_2m (%)` - (SELECT AVG(`Vindhyachal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 3))) AS `skewness Vindhyachal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Vindhyachal_relative_humidity_2m (%)` - (SELECT AVG(`Vindhyachal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_relative_humidity_2m (%)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Vindhyachal_relative_humidity_2m (%)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Vindhyachal_shortwave_radiation (W/m²)`
-- Mean
SELECT AVG(`Vindhyachal_shortwave_radiation (W/m²)`) AS `mean Vindhyachal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Vindhyachal_shortwave_radiation (W/m²)` AS `median Vindhyachal_shortwave_radiation (W/m²)`
FROM (
    SELECT `Vindhyachal_shortwave_radiation (W/m²)`, ROW_NUMBER() OVER (ORDER BY `Vindhyachal_shortwave_radiation (W/m²)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Vindhyachal_shortwave_radiation (W/m²)` AS `mode Vindhyachal_shortwave_radiation (W/m²)`
FROM (
    SELECT `Vindhyachal_shortwave_radiation (W/m²)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Vindhyachal_shortwave_radiation (W/m²)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Vindhyachal_shortwave_radiation (W/m²)`) AS `stddev Vindhyachal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Vindhyachal_shortwave_radiation (W/m²)`) AS `variance Vindhyachal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Vindhyachal_shortwave_radiation (W/m²)`) - MIN(`Vindhyachal_shortwave_radiation (W/m²)`) AS `Vindhyachal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Vindhyachal_shortwave_radiation (W/m²)` - (SELECT AVG(`Vindhyachal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 3))) AS `skewness Vindhyachal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Vindhyachal_shortwave_radiation (W/m²)` - (SELECT AVG(`Vindhyachal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_shortwave_radiation (W/m²)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Vindhyachal_shortwave_radiation (W/m²)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Vindhyachal_temperature_2m (°C)`
-- Mean
SELECT AVG(`Vindhyachal_temperature_2m (°C)`) AS `mean Vindhyachal_temperature_2m (°C)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Vindhyachal_temperature_2m (°C)` AS `median Vindhyachal_temperature_2m (°C)`
FROM (
    SELECT `Vindhyachal_temperature_2m (°C)`, ROW_NUMBER() OVER (ORDER BY `Vindhyachal_temperature_2m (°C)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Vindhyachal_temperature_2m (°C)` AS `mode Vindhyachal_temperature_2m (°C)`
FROM (
    SELECT `Vindhyachal_temperature_2m (°C)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Vindhyachal_temperature_2m (°C)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Vindhyachal_temperature_2m (°C)`) AS `stddev Vindhyachal_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Vindhyachal_temperature_2m (°C)`) AS `variance Vindhyachal_temperature_2m (°C)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Vindhyachal_temperature_2m (°C)`) - MIN(`Vindhyachal_temperature_2m (°C)`) AS `Vindhyachal_temperature_2m (°C)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Vindhyachal_temperature_2m (°C)` - (SELECT AVG(`Vindhyachal_temperature_2m (°C)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_temperature_2m (°C)`) FROM iex_weather_final_csv), 3))) AS `skewness Vindhyachal_temperature_2m (°C)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Vindhyachal_temperature_2m (°C)` - (SELECT AVG(`Vindhyachal_temperature_2m (°C)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_temperature_2m (°C)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Vindhyachal_temperature_2m (°C)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

# `Vindhyachal_wind_speed_10m (km/h)`
-- Mean
SELECT AVG(`Vindhyachal_wind_speed_10m (km/h)`) AS `mean Vindhyachal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # '2.0971' 

-- Median
SELECT `Vindhyachal_wind_speed_10m (km/h)` AS `median Vindhyachal_wind_speed_10m (km/h)`
FROM (
    SELECT `Vindhyachal_wind_speed_10m (km/h)`, ROW_NUMBER() OVER (ORDER BY `Vindhyachal_wind_speed_10m (km/h)`) AS row_num,
           COUNT(*) OVER () AS total_count
    FROM iex_weather_final_csv
) AS subquery
WHERE row_num = (total_count + 1) / 2 OR row_num = (total_count + 2) / 2; # '2' 

-- Mode
SELECT `Vindhyachal_wind_speed_10m (km/h)` AS `mode Vindhyachal_wind_speed_10m (km/h)`
FROM (
    SELECT `Vindhyachal_wind_speed_10m (km/h)`, COUNT(*) AS frequency
    FROM iex_weather_final_csv
    GROUP BY `Vindhyachal_wind_speed_10m (km/h)`
    ORDER BY frequency DESC
    LIMIT 1
) AS subquery; # 1 



-- Standard Deviation
SELECT STDDEV(`Vindhyachal_wind_speed_10m (km/h)`) AS `stddev Vindhyachal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '1.183055929124487' 

-- Variance
SELECT VARIANCE(`Vindhyachal_wind_speed_10m (km/h)`) AS `variance Vindhyachal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 1.3996213314366035 

-- Range
SELECT MAX(`Vindhyachal_wind_speed_10m (km/h)`) - MIN(`Vindhyachal_wind_speed_10m (km/h)`) AS `Vindhyachal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; # 4 
-- Skewness
SELECT 
    (SUM(POWER(`Vindhyachal_wind_speed_10m (km/h)` - (SELECT AVG(`Vindhyachal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 3))) AS `skewness Vindhyachal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #  '0.41688198221541395' 

-- Kurtosis
SELECT 
    ((SUM(POWER(`Vindhyachal_wind_speed_10m (km/h)` - (SELECT AVG(`Vindhyachal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4)) / 
    (COUNT(*) * POWER((SELECT STDDEV(`Vindhyachal_wind_speed_10m (km/h)`) FROM iex_weather_final_csv), 4))) - 3) AS `kurtosis Vindhyachal_wind_speed_10m (km/h)`
FROM iex_weather_final_csv; #      '0.25402139418907055'   

SELECT COUNT(*) 
FROM iex_weather_final_csv
WHERE `Akaltara_wind_speed_10m (km/h)` = 0;

SELECT AVG(NULLIF(`Akaltara_wind_speed_10m (km/h)`, 0))
FROM iex_weather_final_csv;

SELECT COUNT(*) 
FROM iex_weather_final_csv
WHERE `Bhadla_relative_humidity_2m (%)` = 0;

SELECT AVG(NULLIF(`Bhadla_relative_humidity_2m (%)`, 0))
FROM iex_weather_final_csv;

SELECT AVG(`Bhadla_shortwave_radiation (W/m²)`)
FROM iex_weather_final_csv
WHERE `Bhadla_shortwave_radiation (W/m²)` > 0;

SELECT COUNT(*) 
FROM iex_weather_final_csv
WHERE `Bhadla_temperature_2m (°C)` = 0;

SELECT AVG(NULLIF(`Bhadla_temperature_2m (°C)`, 0))
FROM iex_weather_final_csv;

SELECT COUNT(*) 
FROM iex_weather_final_csv
WHERE `Bhadla_wind_speed_10m (km/h)` = 0;

SELECT AVG(NULLIF( `Bhadla_wind_speed_10m (km/h)`, 0))
FROM iex_weather_final_csv;

SELECT 
     AVG(NULLIF(`Akaltara_relative_humidity_2m (%)`, 0)),
     AVG(NULLIF(`Akaltara_shortwave_radiation (W/m²)`, 0)),
     AVG(NULLIF(`Akaltara_temperature_2m (°C)`, 0)),
     AVG(NULLIF(`Blr_cloud_cover (%)`, 0)),
     AVG(NULLIF(`Blr_relative_humidity_2m (%)`, 0)),
     AVG(NULLIF(`Blr_shortwave_radiation (W/m²)`, 0)),
     AVG(NULLIF(`Blr_temperature_2m (°C)`, 0)),
     AVG(NULLIF(`Blr_wind_speed_10m (km/h)`, 0)),
     AVG(NULLIF(`Chn_cloud_cover (%)`, 0)),
     AVG(NULLIF(`Chn_relative_humidity_2m (%)`, 0)),
     AVG(NULLIF(`Chn_shortwave_radiation (W/m²)`, 0)),
     AVG(NULLIF(`Chn_temperature_2m (°C)`, 0)),
     AVG(NULLIF(`Chn_wind_speed_10m (km/h)`, 0)),
     AVG(NULLIF(`Delhi_cloud_cover (%)`, 0)),
     AVG(NULLIF(`Delhi_relative_humidity_2m (%)`, 0)),
     AVG(NULLIF(`Delhi_shortwave_radiation (W/m²)`, 0)),
     AVG(NULLIF(`Delhi_temperature_2m (°C)`, 0)),
     AVG(NULLIF(`Delhi_wind_speed_10m (km/h)`, 0)),
		AVG(NULLIF(`Final Scheduled Volume (MW)`, 0)),
     AVG(NULLIF(`Hyd_cloud_cover (%)`, 0)),
     AVG(NULLIF(`Hyd_relative_humidity_2m (%)`, 0)),
     AVG(NULLIF(`Hyd_shortwave_radiation (W/m²)`, 0)),
     AVG(NULLIF(`Hyd_temperature_2m (°C)`, 0)),
     AVG(NULLIF(`Hyd_wind_speed_10m (km/h)`, 0)),
     AVG(NULLIF(`Khavda_cloud_cover (%)`, 0)),
     AVG(NULLIF(`Khavda_relative_humidity_2m (%)`, 0)),
     AVG(NULLIF(`Khavda_shortwave_radiation (W/m²)`, 0)),
     AVG(NULLIF(`Khavda_temperature_2m (°C)`, 0)),
     AVG(NULLIF(`Khavda_wind_speed_10m (km/h)`, 0)),
     AVG(NULLIF(`Khavda_temperature_2m (°C)`, 0)),
          AVG(NULLIF(`Khavda_wind_speed_10m (km/h)`, 0)),
          
     AVG(NULLIF(`Mumbai_cloud_cover (%)`, 0)),
     AVG(NULLIF(`Mumbai_relative_humidity_2m (%)`, 0))
FROM iex_weather_final_csv;

SELECT 
AVG(NULLIF(`Hyd_temperature_2m (°C)`,0)),
AVG(NULLIF(`Hyd_wind_speed_10m (km/h)`,0)),
AVG(CASE WHEN `Khavda_cloud_cover (%)` <=100 THEN `Khavda_cloud_cover (%)` END),
AVG(CASE WHEN `Khavda_shortwave_radiation (W/m²)` <=1000 THEN `Khavda_shortwave_radiation (W/m²)` END)
FROM iex_weather_final_csv;

SELECT MIN(`MCV (MW)`), MAX(`MCV (MW)`)
FROM iex_weather_final_csv;
SELECT AVG(NULLIF(`MCV (MW)`, 0)) AS Correct_Mean
FROM iex_weather_final_csv;
SELECT 
AVG(`MCV (MW)`),
AVG(`Khavda_shortwave_radiation (W/m²)`)
FROM iex_weather_final_csv;

SELECT AVG(CASE 
    WHEN `Khavda_relative_humidity_2m (%)` BETWEEN 0 AND 100 
    THEN `Khavda_relative_humidity_2m (%)` 
END) AS Correct_Mean
FROM iex_weather_final_csv;



-- Range
SELECT
min(`Hour`),
min(`Time Block`),
min(`Purchase Bid (MW)`),
min(`Sell Bid (MW)`),
min(`MCV (MW)`),
min(`Final Scheduled Volume (MW)`),
min(`MCP (Rs/MWh) *`),
min(`time`),
min(`Mundra_temperature_2m (°C)`),
min(`Mundra_relative_humidity_2m (%)`),
min(`Mundra_cloud_cover (%)`),
min(`Mundra_wind_speed_10m (km/h)`),
min(`Mundra_shortwave_radiation (W/m²)`),
min(`RamaGundem_temperature_2m (°C)`),
min(`RamaGundem_relative_humidity_2m (%)`),
min(`RamaGundem_cloud_cover (%)`),
min(`RamaGundem_wind_speed_10m (km/h)`),
min(`RamaGundem_shortwave_radiation (W/m²)`),
min(`Vindhyachal_temperature_2m (°C)`),
min(`Vindhyachal_relative_humidity_2m (%)`),
min(`Vindhyachal_cloud_cover (%)`),
min(`Vindhyachal_wind_speed_10m (km/h)`),
min(`Vindhyachal_shortwave_radiation (W/m²)`),
min(`Bhadla_temperature_2m (°C)`),
min(`Bhadla_relative_humidity_2m (%)`),
min(`Bhadla_cloud_cover (%)`),
min(`Bhadla_wind_speed_10m (km/h)`),
min(`Bhadla_shortwave_radiation (W/m²)`),
min(`Akaltara_temperature_2m (°C)`),
min(`Akaltara_relative_humidity_2m (%)`),
min(`Akaltara_cloud_cover (%)`),
min(`Akaltara_wind_speed_10m (km/h)`),
min(`Akaltara_shortwave_radiation (W/m²)`),
min(`Khavda_temperature_2m (°C)`),
min(`Khavda_relative_humidity_2m (%)`),
min(`Khavda_cloud_cover (%)`),
min(`Khavda_wind_speed_10m (km/h)`),
min(`Khavda_shortwave_radiation (W/m²)`),
min(`Muppandal_temperature_2m (°C)`),
min(`Muppandal_relative_humidity_2m (%)`),
min(`Muppandal_cloud_cover (%)`),
min(`Muppandal_wind_speed_10m (km/h)`),
min(`Muppandal_shortwave_radiation (W/m²)`),
min(`Srisailam_temperature_2m (°C)`),
min(`Srisailam_relative_humidity_2m (%)`),
min(`Srisailam_cloud_cover (%)`),
min(`Srisailam_cloud_cover (%)`),
min(`Srisailam_wind_speed_10m (km/h)`),
min(`Srisailam_shortwave_radiation (W/m²)`),
min(`Tehri_temperature_2m (°C)`),
min(`Tehri_relative_humidity_2m (%)`),
min(`Tehri_cloud_cover (%)`),
min(`Tehri_wind_speed_10m (km/h)`),
min(`Tehri_shortwave_radiation (W/m²)`),
min(`Blr_temperature_2m (°C)`),
min(`Blr_relative_humidity_2m (%)`),
min(`Blr_cloud_cover (%)`),
min(`Blr_wind_speed_10m (km/h)`),
min(`Blr_shortwave_radiation (W/m²)`),
min(`Chn_temperature_2m (°C)`),
min(`Chn_relative_humidity_2m (%)`),
min(`Chn_cloud_cover (%)`),
min(`Chn_wind_speed_10m (km/h)`),
min(`Chn_shortwave_radiation (W/m²)`),
min(`Delhi_temperature_2m (°C)`),
min(`Delhi_relative_humidity_2m (%)`),
min(`Delhi_cloud_cover (%)`),
min(`Delhi_wind_speed_10m (km/h)`),
min(`Delhi_shortwave_radiation (W/m²)`),
min(`Hyd_temperature_2m (°C)`),
min(`Hyd_relative_humidity_2m (%)`),
min(`Hyd_cloud_cover (%)`),
min(`Hyd_wind_speed_10m (km/h)`),
min(`Hyd_shortwave_radiation (W/m²)`),
min(`Mumbai_temperature_2m (°C)`),
min(`Mumbai_relative_humidity_2m (%)`),
  min(`Mumbai_relative_humidity_2m (%)`),
  min(`Mumbai_cloud_cover (%)`),
  min(`Mumbai_wind_speed_10m (km/h)`),
  min(`Mumbai_shortwave_radiation (W/m²)`)
FROM iex_weather_final_csv;