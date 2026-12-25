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

\echo create tmp table for countryInfo.csv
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
    WHERE
    	false
;

\echo copy into temp from countryInfo.csv
\copy sync_countryInfo from countryInfo.csv

\echo add column "syncability"

ALTER TABLE sync_countryInfo
  ADD COLUMN syncability text
    DEFAULT 'Unchanged'
; 

select count(*) from sync_countryInfo where iso = 'ER';
CREATE UNIQUE INDEX pk_sync_countryInfo ON sync_countryInfo(iso);

\echo summarize countries by continent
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

\echo tagging bad fixable in sync_countryInfo...
UPDATE sync_countryInfo syn
  SET
  	syncability = 'New, Fixable'
  WHERE
	--  a bad csvtext exists
	NOT (
		is_csvtext_63(country)				AND
		is_csvtext_63(capital)				AND
		is_csvtext_63(currency_name)			AND
		is_csvtext_31(phone)				AND
		is_csvtext_127(postal_code_format)		AND
		is_csvtext_255(postal_code_regex)
	)
	--  and scrubbing will fix
	AND  (
		--  and scrubbing will fix
		is_csvtext_63(scrub_fftext(country))		AND
		is_csvtext_63(scrub_fftext(capital))		AND
		is_csvtext_63(scrub_fftext(currency_name))	AND
		is_csvtext_31(scrub_fftext(phone))		AND
		is_csvtext_127(scrub_fftext(postal_code_format))AND
		is_csvtext_255(scrub_fftext(postal_code_regex))
	)
	AND
	syncability = 'Unchanged'
	AND
	NOT EXISTS (
	  SELECT
	  	c.iso
	    FROM
	    	geon_countryInfo c
	    WHERE
	    	c.iso = syn.iso
	)

;
\echo tagging new, broken csvtext in sync_countryInfo...
UPDATE sync_countryInfo syn
  SET
  	syncability = 'New, Broken'
  WHERE
	--  a bad csvtext exists
	NOT (
		is_csvtext_63(country)			AND
		is_csvtext_63(capital)			AND
		is_csvtext_63(currency_name)		AND
		is_csvtext_31(phone)			AND
		is_csvtext_127(postal_code_format)	AND
		is_csvtext_255(postal_code_regex)
	)
	--  and scrubbing will fix
	AND NOT  (
		--  and scrubbing will fix
		is_csvtext_63(scrub_fftext(country))		AND
		is_csvtext_63(scrub_fftext(capital))		AND
		is_csvtext_63(scrub_fftext(currency_name))	AND
		is_csvtext_31(scrub_fftext(phone))		AND
		is_csvtext_127(scrub_fftext(postal_code_format))	AND
		is_csvtext_255(scrub_fftext(postal_code_regex))
	)
	AND
	syncability = 'Unchanged'
	AND
	NOT EXISTS (
	  SELECT
	  	c.iso
	    FROM
	    	geon_countryInfo c
	    WHERE
	    	c.iso = syn.iso
	)

;

\echo tagging new countries
UPDATE sync_countryInfo syn
  SET
  	syncability = 'New Country'
  WHERE
  	NOT EXISTS (
	  SELECT
	  	ci.iso
	    FROM
	    	geon_countryInfo ci
	    WHERE
	    	ci.iso = syn.iso
	)
	AND
	syn.syncability = 'Unchanged'
;

\echo tagging countries that exist but have changed
UPDATE sync_countryInfo syn
  SET
  	syncability = 'Changed'
  FROM
  	geon_countryInfo ci
  WHERE
  	ci.iso = syn.iso
	AND NOT (
		ci.iso3 = syn.iso3
		AND
		ci.iso_numeric = syn.iso_numeric
		AND
		ci.fips = syn.fips
		AND
		ci.country = scrub_fftext(syn.country)
		OR
		ci.capital = scrub_fftext(syn.capital)
		OR
		ci.area_sq_km = syn.area_sq_km::real::integer
		OR
		ci.population = syn.population::integer
		OR
		ci.continent = syn.continent
		OR
		ci.tld = syn.tld
		OR
		ci.currency_code = syn.currency_code
		OR
		ci.currency_name = scrub_fftext(syn.currency_name)
		OR
		ci.phone = scrub_fftext(syn.phone)
		OR
		ci.postal_code_format = scrub_fftext(syn.postal_code_format)
		OR
		ci.postal_code_regex = scrub_fftext(syn.postal_code_regex)
		OR
		ci.languages = syn.languages
		OR
		ci.geonameid = syn.geonameid::integer
		OR
		ci.neighbours = syn.neighbours
		OR
		ci.equivalent_fips_code::text = syn.equivalent_fips_code::text
	)

	---  changes when commoared to scrubbed version
	AND NOT (
		syn.capital = scrub_fftext(syn.country)
		AND
		syn.capital = scrub_fftext(syn.capital)
		AND
		syn.currency_name = scrub_fftext(syn.currency_name)
		AND
		syn.phone = scrub_fftext(syn.phone)
		AND
		syn.postal_code_format = scrub_fftext(syn.postal_code_format)
		AND
		syn.postal_code_regex = scrub_fftext(syn.postal_code_regex)
	)
	AND
	syn.syncability = 'Unchanged'
;

\echo select random, unfixable country
\x on
SELECT
	*
  FROM
  	sync_countryInfo
  WHERE
  	syncability = 'New, Broken'
  ORDER BY
  	random()
  LIMIT
  	1
;
\x off

SELECT
	syncability,
	count(*) AS country_count
  FROM
  	sync_countryInfo
  GROUP BY
  	syncability
  ORDER BY
  	country_count ASC
;

VACUUM ANALYZE sync_featureCodes_en, sync_countryInfo;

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

\echo inserting new and fixable countries ...
INSERT INTO geon_countryInfo
  SELECT
	iso,
	iso3,
	iso_numeric,
	fips,
	scrub_fftext(country),
	scrub_fftext(capital),
	area_sq_km::real::integer,
	population::integer,
	continent,
	tld,
	currency_code,
	scrub_fftext(currency_name) AS currency_name,
	scrub_fftext(phone) AS phone,
	scrub_fftext(postal_code_format) AS postal_code_format,
	scrub_fftext(postal_code_regex) AS postal_code_regex,
	languages,
	geonameid::integer,
	neighbours,
	equivalent_fips_code
  FROM
  	sync_countryInfo
  WHERE
  	syncability IN ('New Country', 'New, Fixable')
;

\echo update changed countries ...
UPDATE geon_countryInfo c
  SET
  	iso3 = syn.iso3,
	iso_numeric = syn.iso_numeric,
	fips = syn.fips,
	country = syn.country,
	capital = syn.capital,
	area_sq_km = syn.area_sq_km::real::integer,
	population = syn.population::integer,
	continent = syn.continent,
	tld = syn.tld,
	currency_code = syn.currency_code,
	currency_name = syn.currency_name,
	phone = syn.phone,
	postal_code_format = syn.postal_code_format,
	postal_code_regex = syn.postal_code_regex,
	languages = syn.languages,
	geonameid = syn.geonameid::integer,
	neighbours = syn.neighbours,
	equivalent_fips_code = syn.equivalent_fips_code::text
  FROM
  	sync_countryInfo syn
  WHERE
  	syn.syncability = 'Changed'
	AND
	syn.iso = c.iso
	AND NOT (
		syn.capital = scrub_fftext(syn.country)
		AND
		syn.capital = scrub_fftext(syn.capital)
		AND
		syn.currency_name = scrub_fftext(syn.currency_name)
		AND
		syn.phone = scrub_fftext(syn.phone)
		AND
		syn.postal_code_format = scrub_fftext(syn.postal_code_format)
		AND
		syn.postal_code_regex = scrub_fftext(syn.postal_code_regex)
	)
;

UPDATE geon_countryInfo c
  SET
  	iso3 = syn.iso3,
	iso_numeric = syn.iso_numeric,
	fips = syn.fips,
	country = scrub_fftext(syn.country),
	capital = scrub_fftext(syn.capital),
	area_sq_km = syn.area_sq_km::real::integer,
	population = syn.population::integer,
	continent = syn.continent,
	tld = syn.tld,
	currency_code = syn.currency_code,
	currency_name = scrub_fftext(syn.currency_name),
	phone = scrub_fftext(syn.phone),
	postal_code_format = scrub_fftext(syn.postal_code_format),
	postal_code_regex = scrub_fftext(syn.postal_code_regex),
	languages = syn.languages,
	geonameid = syn.geonameid::integer,
	neighbours = syn.neighbours,
	equivalent_fips_code = syn.equivalent_fips_code::text
  FROM
  	sync_countryInfo syn
  WHERE
  	syn.syncability = 'Bad CSV Text'
	AND
	syn.iso = c.iso
;

COMMIT;

\echo summarize commited feature class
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
