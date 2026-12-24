/*
 *  Synopsis:
 *	Load CSV for featureCodes from geonames.org.
 */
\set ON_ERROR_STOP 1

SET search_path TO 'kamayama';

--  scrub featchCodes_en before loading
CREATE TEMP TABLE sync_featureCodes_en
(
	class_code	text PRIMARY KEY,
	short_name	text,
	description	text,

	syncability	text DEFAULT 'Unchanged'
);
\copy sync_featureCodes_en(class_code, short_name, description) from featureCodes_en.txt

VACUUM VERBOSE ANALYZE sync_featureCodes_en;

\echo zapping goofy null entry
DELETE FROM sync_featureCodes_en
  WHERE
  	class_code = 'null'
;

\echo trim leading white space
UPDATE sync_featureCodes_en
  SET
  	syncability = 'Leading Space',
	short_name = ltrim(short_name),
	description = ltrim(description)
  WHERE
  	(
		short_name ~ '^[[:space:]]+'
		OR
		description ~ '^[[:space:]]+'
	)
	AND
	syncability = 'Unchanged'
;

\echo trim trailing white space
UPDATE sync_featureCodes_en
  SET
  	syncability = 'Trailing Space',
	short_name = rtrim(short_name),
	description = rtrim(description)
  WHERE
	(
		short_name ~ '[[:space:]]+$'
		OR
		description ~ '[[:space:]]+$'
	)
	AND
	syncability = 'Unchanged'
;

\echo compress spaces ...
UPDATE sync_featureCodes_en
  SET
  	syncability = 'Compress Spaces',
	short_name = regexp_replace(
				short_name,
				'[[:space:]][[:space:]]+',
				' '
			),
	description = regexp_replace(
				description,
				'[[:space:]][[:space:]]+',
				' '
			)
  WHERE
	(
		short_name ~ '[[:space:]][[:space:]]+'
		OR
		description ~ '[[:space:]][[:space:]]+'
	)
	AND
	syncability = 'Unchanged'
;

\echo update missing description
UPDATE sync_featureCodes_en
  SET
  	syncability = 'Missing Description',
	description = short_name
  WHERE
	description ~ '^[[:space:]]*$'
	AND
	syncability = 'Unchanged'
;

\echo new features
UPDATE sync_featureCodes_en lf
  SET
  	syncability = 'New Feature'
  WHERE
  	NOT EXISTS (
	  SELECT
	  	class_code
	    FROM
	    	geon_featureCodes_en f
	    WHERE
	    	f.class_code = lf.class_code
	)
	AND
	lf.syncability = 'Unchanged'
;

\echo summarize changes
SELECT
	syncability,
	count(*) AS feature_count
  FROM
  	sync_featureCodes_en
  GROUP BY
  	syncability
  ORDER BY
  	feature_count DESC
;

BEGIN;
\echo inserting new features ...
INSERT INTO geon_featureCodes_en(class_code, short_name, description)
  SELECT
  	lf.class_code,
	lf.short_name,
	lf.description
    FROM
    	sync_featureCodes_en lf
    WHERE
    	NOT EXISTS (
	  SELECT
	  	f.class_code
	    FROM
	    	geon_featureCodes_en f
	    WHERE
	    	f.class_code = lf.class_code
	)
;

\echo updating features that changed
UPDATE geon_featureCodes_en f
  SET
  	short_name = lf.short_name,
	description = lf.description
  FROM
  	sync_featureCodes_en lf
  WHERE
  	f.class_code = lf.class_code
	AND
	(
		f.short_name != lf.short_name
		OR
		f.description != lf.description
	)
	AND
	lf.syncability NOT IN ('Unchanged', 'New Feature')
;
\echo copy temporary countryInfo.txt
CREATE TEMP TABLE sync_countryInfo AS
  SELECT
	iso,
	iso3,
	iso_numeric,
	fips,
	country::text,				--  csvtext_63,
	capital::text,				--  csvtext_63,
	area_sq_km::text,
	population::text,
	continent::text,
	tld::text,
	currency_code::text,			--  csvtext_63,
	currency_name::text,			--  csvtext_63,
	phone::text,				--  csvtext_31,
	postal_code_format::text,		--  csvtext_15,
	postal_code_regex::text,		--  csvtext_255,
	languages::text,			--  csvtext_255,
	geonameid::text,
	neighbours::text,			--  csvtext_63,
	equivalent_fips_code::text
    FROM
	geon_countryInfo
;
\copy sync_countryInfo from countryInfo.csv

\echo summarize countries by continenet
SELECT
	continent,
	count(*) as country_count
  FROM
  	sync_countryInfo
  GROUP BY
  	continent
  ORDER BY
  	country_count DESC
;

COMMIT;

\echo summarize commited by class
SELECT
	f.feature_class,
	COALESCE(gfc.description, f.feature_class) AS description,
	count(*) AS feature_count
  FROM
  	geon_featureCodes_en f
	  LEFT OUTER JOIN geon_feature_class gfc ON (
	  	gfc.feature_class = f.feature_class
	  )
  GROUP BY
  	f.feature_class,
	gfc.description
  ORDER BY
  	f.feature_class ASC
;


\echo vacuum/analyze
VACUUM ANALYZE geon_featureCodes_en;
