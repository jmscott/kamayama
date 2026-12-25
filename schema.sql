/*
 *  Synopsis:
 *	Schema for web site kamayama.com.
 */

\set ON_ERROR_STOP on

BEGIN TRANSACTION;

DROP SCHEMA IF EXISTS kamayama CASCADE;
CREATE SCHEMA kamayama;

SET search_path TO kamayama;

--  output of golang function net/url.ParseRequestURI(rawURL string)

DROP DOMAIN IF EXISTS kamatime CASCADE;
CREATE DOMAIN kamatime AS timestamp CHECK (

	-- birthday of kamayama
	value >= '2026-05-14 02:14:15.406082-05'
) NOT NULL DEFAULT now();
COMMENT ON DOMAIN kamatime
  IS
  	'Birthday of kamayama schema'
;

DROP DOMAIN IF EXISTS fftext_15 CASCADE;
CREATE DOMAIN fftext_15 AS text CHECK (
	length(value) BETWEEN 1 AND 15
	AND
	value ~ '^[[:graph:]]'
	AND
	value ~ '[[:graph:]]$'
	AND
	value !~ '[[:space:]][[:space:]]'	--  spaces must be collapsed
) NOT NULL;
COMMENT ON DOMAIN fftext_15
  IS
  	'Text from a filled in form field of max length 15 chars'
;

CREATE OR REPLACE FUNCTION scrub_fftext(txt text) RETURNS text AS
$$
  DECLARE
  	scrubbed text;
  BEGIN
	SELECT
		regexp_replace(rtrim(ltrim(txt)), '[[:space:]][[:space:]]+', '')
		INTO scrubbed
	;
	RETURN scrubbed;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION scrub_fftext(text)
  IS
        'Scrub text so suitable for any fftext type'
;

CREATE OR REPLACE FUNCTION is_fftext_15(text) RETURNS bool AS
  $$
  BEGIN
	PERFORM $1::kamayama.fftext_15;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
  $$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_fftext_15(text)
  IS
        'Is a text value a fftext_15 value'
;

DROP DOMAIN IF EXISTS csvtext_15 CASCADE;
CREATE DOMAIN csvtext_15 AS text CHECK (
	length(value) BETWEEN 0 AND 15
	AND ((
		value ~ '^[[:graph:]]'
		AND
		value ~ '[[:graph:]]$'
		AND
		value !~ '[[:space:]][[:space:]]'
	)	OR value = ''
	)
) NOT NULL;
COMMENT ON DOMAIN csvtext_15
  IS
  	'Text from a csv of max length 15 chars'
;

CREATE OR REPLACE FUNCTION is_csvtext_15(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_15;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_csvtext_15(text)
  IS
        'Is a text value a csvtext_15 value'
;

DROP DOMAIN IF EXISTS fftext_31 CASCADE;
CREATE DOMAIN fftext_31 AS text CHECK (
	length(value) BETWEEN 1 AND 31
	AND
	value ~ '^[[:graph:]]'
	AND
	value ~ '[[:graph:]]$'
	AND
	value !~ '[[:space:]][[:space:]]'	--  spaces must be collapsed
) NOT NULL;
COMMENT ON DOMAIN fftext_31
  IS
  	'Text from a form field or csv of max length 31 chars'
;

CREATE OR REPLACE FUNCTION is_fftext_31(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.fftext_31;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_fftext_31(text)
  IS
        'Is a text value a fftext_31 value'
;

DROP DOMAIN IF EXISTS csvtext_31 CASCADE;
CREATE DOMAIN csvtext_31 AS text CHECK (
	length(value) BETWEEN 0 AND 31
	AND ((
		value ~ '^[[:graph:]]'
		AND
		value ~ '[[:graph:]]$'
		AND
		value !~ '[[:space:]][[:space:]]'
	) OR value = '')
) NOT NULL;
COMMENT ON DOMAIN csvtext_31
  IS
  	'Text from a csv of max length 31 chars'
;

CREATE OR REPLACE FUNCTION is_csvtext_31(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_31;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_csvtext_31(text)
  IS
        'Is a text value a csvtext_31 value'
;

DROP DOMAIN IF EXISTS fftext_63 CASCADE;
CREATE DOMAIN fftext_63 AS text CHECK (
	length(value) BETWEEN 1 AND 63
	AND
	value ~ '^[[:graph:]]'
	AND
	value ~ '[[:graph:]]$'
	AND
	value !~ '[[:space:]][[:space:]]'	--  spaces must be collapsed
) NOT NULL;
COMMENT ON DOMAIN fftext_63
  IS
  	'Text from a filled in form field max length 63 chars'
;

CREATE OR REPLACE FUNCTION is_fftext_63(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.fftext_63;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_fftext_63(text)
  IS
        'Is a text value a fftext_63 value'
;

DROP DOMAIN IF EXISTS csvtext_63 CASCADE;
CREATE DOMAIN csvtext_63 AS text CHECK (
	length(value) BETWEEN 0 AND 63
	AND ((
		value ~ '^[[:graph:]]'
		AND
		value ~ '[[:graph:]]$'
		AND
		value !~ '[[:space:]][[:space:]]'
	) OR value = '')
) NOT NULL;
COMMENT ON DOMAIN csvtext_63
  IS
  	'Text from a csv of max length 63 chars'
;

CREATE OR REPLACE FUNCTION is_csvtext_63(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_63;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_csvtext_63(text)
  IS
        'Is a text value a csvtext_63 value'
;

DROP DOMAIN IF EXISTS fftext_127 CASCADE;
CREATE DOMAIN fftext_127 AS text CHECK (
	length(value) BETWEEN 1 AND 127
	AND
	value ~ '^[[:graph:]]'
	AND
	value ~ '[[:graph:]]$'
	AND
	value !~ '[[:space:]][[:space:]]'	--  spaces must be collapsed
) NOT NULL;
COMMENT ON DOMAIN fftext_127
  IS
  	'Text from a filled in field form field max length 127 chars'
;

CREATE OR REPLACE FUNCTION is_fftext_127(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.fftext_127;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_fftext_127(text)
  IS
        'Is a text value a fftext_127 value'
;

DROP DOMAIN IF EXISTS csvtext_127 CASCADE;
CREATE DOMAIN csvtext_127 AS text CHECK (
	length(value) BETWEEN 0 AND 127
	AND ((
		value ~ '^[[:graph:]]'
		AND
		value ~ '[[:graph:]]$'
		AND
		value !~ '[[:space:]][[:space:]]'
	) OR value = '')
) NOT NULL;
COMMENT ON DOMAIN csvtext_127
  IS
  	'Text from a csv of max length 127 chars'
;

CREATE OR REPLACE FUNCTION is_csvtext_127(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_127;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_csvtext_127(text)
  IS
        'Is a text value a csvtext_127 value'
;

DROP DOMAIN IF EXISTS fftext_255 CASCADE;
CREATE DOMAIN fftext_255 AS text CHECK (
	length(value) BETWEEN 1 AND 255
	AND
	value ~ '^[[:graph:]]'
	AND
	value ~ '[[:graph:]]$'
	AND
	value !~ '[[:space:]][[:space:]]'	--  spaces must be collapsed
) NOT NULL;
COMMENT ON DOMAIN fftext_255
  IS
  	'Text from a filled in form field of max length 255 chars'
;

CREATE OR REPLACE FUNCTION is_fftext_127(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.fftext_127;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_fftext_127(text)
  IS
        'Is a text value a fftext_127 value'
;

DROP DOMAIN IF EXISTS csvtext_255 CASCADE;
CREATE DOMAIN csvtext_255 AS text CHECK (
	length(value) BETWEEN 0 AND 255
	AND ((
		value ~ '^[[:graph:]]'
		AND
		value ~ '[[:graph:]]$'
		AND
		value !~ '[[:space:]][[:space:]]'
	) OR value = '')
) NOT NULL;
COMMENT ON DOMAIN csvtext_255
  IS
  	'Text from a csv of max length 255 chars'
;

CREATE OR REPLACE FUNCTION is_csvtext_255(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_255;
	RETURN true;
  EXCEPTION WHEN others THEN
        RETURN false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION is_csvtext_255(text)
  IS
        'Is a text value a csvtext_255 value'
;

CREATE OR REPLACE FUNCTION update_update_time()
  RETURNS TRIGGER AS
  $$
  BEGIN
        NEW.update_time = now();
        RETURN NEW;
  END;
  $$
  LANGUAGE plpgsql
;

DROP TABLE IF EXISTS geon_feature_class CASCADE;
CREATE TABLE geon_feature_class 
(
	feature_class	text CHECK (
				feature_class ~ '[A-Z]'
			) PRIMARY KEY,
	description	fftext_127
);
INSERT INTO geon_feature_class(feature_class, description)
  VALUES
	('A', 'Administrative features'),
	('H', 'Hydrographic features'),
	('L', 'Area features'),
	('P', 'Populated places features'),
	('R', 'Road/Railroad features'),
	('S', 'Spot features'),
	('T', 'Hypsographic features'),
	('U', 'Undersea features'),
	('V', 'Vegetation features')
;

DROP TABLE IF EXISTS golang_net_url_ParseRequestURI CASCADE;
CREATE TABLE golang_net_url_ParseRequestURI
(
	rawURL		text PRIMARY KEY,

	error		text,

	Scheme		text,

	--  the String() value of UserInfo structure
	UserInfo	text,
	Username	text,

	Host		text,
	Hostname	text,

	Path		text,
	Fragment	text,

	EscapedPath	text,
	EscapedFragment	text,

	RawQuery	text,
	RawPath		text,
	RawFragment	text,
	ForceQuery	bool,
	OmitHost	bool,

	IsAbs		bool,

	Port		text CHECK (
				Port ~ '^[0-9]{1,5}$'
				OR
				Port = ''
			),

	insert_time	kamatime,

	/*
	 *  Can have either an error and no other values
	 *  OR
	 *  No error and some values.
	 */
	--  insure we do not have both errors and parsed values.
	CONSTRAINT error_nullness CHECK ((
		--  error happened, so other fields must be null
		error IS NOT NULL
		AND
		(
			Scheme, UserInfo,
			Host, Hostname,
			Path, EscapedPath, EscapedFragment,
			RawQuery, RawPath, RawFragment,
			ForceQuery, OmitHost, IsAbs,
			Port
		) IS NULL
	     ) OR (
	     	--  no error so some of other fields must exist
	     	error IS NULL
		AND
		(
			Scheme, UserInfo,
			Host, Hostname,
			Path, EscapedPath, EscapedFragment,
			RawQuery, RawPath, RawFragment,
			ForceQuery, OmitHost, IsAbs,
			Port
		) IS NOT NULL
	    )
	)
);
CREATE INDEX idx_golang_net_url_ParseRequestURI_itime
  ON
  	golang_net_url_ParseRequestURI(insert_time)
;
COMMENT ON TABLE golang_net_url_ParseRequestURI
  IS
  	'Request URL Frisjed by golang fun net.url.ParseRequestURI()'
;

DROP TABLE IF EXISTS golang_net_url_Query;
CREATE TABLE golang_net_url_Query
(
	rawURL		text
				REFERENCES golang_net_url_ParseRequestURI,
	--  arg can be ""
	arg		text NOT NULL,

	PRIMARY KEY	(rawURL, arg)
);
COMMENT ON TABLE golang_net_url_Query
  IS
  	'Query args for frisked request url'
;

DROP TABLE IF EXISTS golang_net_url_Query_Values CASCADE;
CREATE TABLE golang_net_url_Query_Values
(
	rawURL		text,
	arg		text,
	array_order	smallint,

	value		text NOT NULL,

	PRIMARY KEY	(rawURL, arg, array_order),

	FOREIGN KEY (rawURL, arg)
			REFERENCES golang_net_url_Query
);

DROP TABLE IF EXISTS geon_featureCodes_en CASCADE;
CREATE TABLE geon_featureCodes_en 
(
	class_code	text CHECK (
				class_code ~ '^[A-Z][.][A-Z0-9]{1,10}$'
			) PRIMARY KEY,
	short_name	fftext_63,
	description	fftext_255,

	feature_class	text
			  GENERATED ALWAYS AS (
			  	substring(class_code FROM 1 FOR 1)
			  ) STORED
			  NOT NULL,

	feature_code	text
			  GENERATED ALWAYS AS (
			  	substring(class_code FROM 3)
			  ) STORED
			  UNIQUE
			  NOT NULL,
	UNIQUE		(feature_class, feature_code),

	insert_time	kamatime,
	update_time	kamatime
);
COMMENT ON TABLE geon_featureCodes_en
  IS
  	'Feature codes (featureCodes_en.txt) from geonames.org'
;
CREATE TRIGGER geon_featureCodes_en
    BEFORE UPDATE ON geon_featureCodes_en
    FOR EACH ROW
    EXECUTE FUNCTION update_update_time()
;

DROP TABLE IF EXISTS geon_countryInfo CASCADE;
CREATE TABLE geon_countryInfo
(
	iso		text CHECK (
				iso ~ '^[A-Z][A-Z]$'
			) PRIMARY KEY,
	iso3		text CHECK (
				iso3 ~ '^[A-Z][A-Z][A-Z]$'
			) UNIQUE NOT NULL,
	iso_numeric	text CHECK (
				iso_numeric ~ '^[0-9][0-9][0-9]$'
				OR
				iso_numeric = '0'
			) UNIQUE NOT NULL,
	fips		text CHECK (
				fips ~ '^[A-Z][A-Z]$'
				OR
				fips = ''
			) NOT NULL,
	country		fftext_63,
	capital		csvtext_63,

	area_sq_km	integer CHECK (
				area_sq_km >= 0
				AND
				area_sq_km < 150*1000*1000
			) NOT NULL,

	population	integer CHECK (
				population >= 0
			),
	continent	text CHECK (
				continent IN (
					'AF', 'AN', 'AS', 'EU', 'NA', 'OC', 'SA'
				)
			) NOT NULL,
	tld		text CHECK (
				tld ~ '[.][a-z][a-z]'
				OR
				tld = ''
			) NOT NULL,
	currency_code	text CHECK (
				currency_code ~ '^[A-Z][A-Z][A-Z]$'
				OR
				currency_code = ''
			) NOT NULL,
	currency_name	csvtext_63,
	phone		csvtext_31,
	postal_code_format	csvtext_127,
	postal_code_regex	csvtext_255,
	languages	csvtext_255,
	geonameid	integer CHECK (
				geonameid > 0
			) NOT NULL,
	neighbours	csvtext_63 CHECK (
				neighbours ~ '^[A-Za-z, .]+$'
				OR
				neighbours = ''
			),
	equivalent_fips_code text CHECK (
				equivalent_fips_code ~ '^[A-Z]{0,7}$'
				OR
				equivalent_fips_code = ''
			) NOT NULL,
			
	insert_time	kamatime,
	update_time	kamatime
);

CREATE TRIGGER utrg_geon_countryInfo
    BEFORE UPDATE ON geon_featureCodes_en
    FOR EACH ROW
    EXECUTE FUNCTION update_update_time()
;

COMMIT TRANSACTION;
