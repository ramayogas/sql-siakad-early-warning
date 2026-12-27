-- RAW DATA
SELECT * FROM raw_siswa


-- CLEAN DATA
WITH 
	cleaned_data AS(
		SELECT 
		    TRIM(REGEXP_REPLACE(nis, '[^0-9]', '')) AS 'nis_clean',
		    TRIM(UPPER(nama)) AS 'name_clean',
		    CASE
		        WHEN TRIM(jenis_kelamin) IN ('L', 'Pria', 'LAKI-LAKI', 'laki laki') THEN 'Male'
		        WHEN TRIM(jenis_kelamin) IN ('perempuan', 'p', 'Wanita') THEN 'Female'
		        ELSE '-'
		    END AS gender_clean,
		    CONCAT(
		        CASE 
		            WHEN TRIM(UPPER(kelas)) LIKE '%12%' OR TRIM(UPPER(kelas)) LIKE '%XII%' THEN 'XII '
		            WHEN TRIM(UPPER(kelas)) LIKE '%11%' OR TRIM(UPPER(kelas)) LIKE '%XI%' THEN 'XI '
		            WHEN TRIM(UPPER(kelas)) LIKE '%10%' OR TRIM(UPPER(kelas)) LIKE '%X%' THEN 'X '
		        END,
		        CASE 
		            WHEN TRIM(UPPER(kelas)) LIKE '%IPA%' THEN 'IPA'
		            WHEN TRIM(UPPER(kelas)) LIKE '%IPS%' THEN 'IPS'
		        END,
		        CASE 
		            WHEN TRIM(UPPER(kelas)) LIKE '%1%' THEN ' 1'
		            WHEN TRIM(UPPER(kelas)) LIKE '%2%' THEN ' 2'
		        END
		    ) AS 'class_clean',
		    CASE
		        WHEN LEFT(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', ''), 1) <> '0' 
		         AND LEFT(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', ''), 2) <> '62' 
		            THEN CONCAT(0, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', ''))
		        ELSE REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', '')
		    END AS 'phone_clean',
		    CASE
		        WHEN UPPER(LEFT(alamat, 6)) = 'JALAN ' THEN TRIM(UPPER(CONCAT('Jl. ', SUBSTRING(alamat, 7))))
		        WHEN UPPER(LEFT(alamat, 3)) = 'JL ' THEN TRIM(UPPER(CONCAT('Jl.', SUBSTRING(alamat, 3))))
		        ELSE UPPER(TRIM(REGEXP_REPLACE(alamat, ' +', ' ')))
		    END AS 'address_clean',
		    sumber_data AS 'source',
			ROW_NUMBER() OVER (PARTITION BY TRIM(REGEXP_REPLACE(nis, '[^0-9]', '')) ) AS rn
		FROM 
			raw_siswa
		WHERE 
			nis <> ''     
)
SELECT
	nis_clean,
	name_clean,
	gender_clean,
	class_clean,
	phone_clean,
	address_clean,
	source
FROM 
	cleaned_data
WHERE 
	rn = 1

	

-- CREATE TABLE CLEAN
CREATE TABLE IF NOT EXISTS schooldb_lp.clean_siswa AS
WITH 
	clean_siswa AS(
		SELECT 
		    TRIM(REGEXP_REPLACE(nis, '[^0-9]', '')) AS 'nis_clean',
		    TRIM(UPPER(nama)) AS 'name_clean',
		    CASE
		        WHEN TRIM(jenis_kelamin) IN ('L', 'Pria', 'LAKI-LAKI', 'laki laki') THEN 'Male'
		        WHEN TRIM(jenis_kelamin) IN ('perempuan', 'p', 'Wanita') THEN 'Female'
		        ELSE '-'
		    END AS gender_clean,
		    CONCAT(
		        CASE 
		            WHEN TRIM(UPPER(kelas)) LIKE '%12%' OR TRIM(UPPER(kelas)) LIKE '%XII%' THEN 'XII '
		            WHEN TRIM(UPPER(kelas)) LIKE '%11%' OR TRIM(UPPER(kelas)) LIKE '%XI%' THEN 'XI '
		            WHEN TRIM(UPPER(kelas)) LIKE '%10%' OR TRIM(UPPER(kelas)) LIKE '%X%' THEN 'X '
		        END,
		        CASE 
		            WHEN TRIM(UPPER(kelas)) LIKE '%IPA%' THEN 'IPA'
		            WHEN TRIM(UPPER(kelas)) LIKE '%IPS%' THEN 'IPS'
		        END,
		        CASE 
		            WHEN TRIM(UPPER(kelas)) LIKE '%1%' THEN ' 1'
		            WHEN TRIM(UPPER(kelas)) LIKE '%2%' THEN ' 2'
		        END
		    ) AS 'class_clean',
		    CASE
		        WHEN LEFT(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', ''), 1) <> '0' 
		         AND LEFT(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', ''), 2) <> '62' 
		            THEN CONCAT(0, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', ''))
		        ELSE REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(no_hp, '-', ''), '+', ''), '(', ''), ')', ''), ' ', '')
		    END AS 'phone_clean',
		    CASE
		        WHEN UPPER(LEFT(alamat, 6)) = 'JALAN ' THEN TRIM(UPPER(CONCAT('Jl. ', SUBSTRING(alamat, 7))))
		        WHEN UPPER(LEFT(alamat, 3)) = 'JL ' THEN TRIM(UPPER(CONCAT('Jl.', SUBSTRING(alamat, 3))))
		        ELSE UPPER(TRIM(REGEXP_REPLACE(alamat, ' +', ' ')))
		    END AS 'address_clean',
		    sumber_data AS 'source',
			ROW_NUMBER() OVER (PARTITION BY TRIM(REGEXP_REPLACE(nis, '[^0-9]', '')) ) AS rn
		FROM 
			raw_siswa
		WHERE 
			nis <> ''     
	)
SELECT
	*
FROM
	clean_siswa	