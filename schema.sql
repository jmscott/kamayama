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

CREATE OR REPLACE FUNCTION frisk_csvtext_15(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_15;
	return true;
  EXCEPTION WHEN others THEN
        return false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION frisk_csvtext_15(text)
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

CREATE OR REPLACE FUNCTION frisk_csvtext_31(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_31;
	return true;
  EXCEPTION WHEN others THEN
        return false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION frisk_csvtext_31(text)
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

CREATE OR REPLACE FUNCTION frisk_csvtext_63(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_63;
	return true;
  EXCEPTION WHEN others THEN
        return false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION frisk_csvtext_63(text)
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

CREATE OR REPLACE FUNCTION frisk_csvtext_127(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_127;
	return true;
  EXCEPTION WHEN others THEN
        return false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION frisk_csvtext_127(text)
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

CREATE OR REPLACE FUNCTION frisk_csvtext_255(text) RETURNS bool AS
$$
  BEGIN
	PERFORM $1::kamayama.csvtext_255;
	return true;
  EXCEPTION WHEN others THEN
        return false;
  END;
$$
  STRICT
  LANGUAGE plpgsql
  IMMUTABLE
;
COMMENT ON FUNCTION frisk_csvtext_255(text)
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

DROP TABLE IF EXISTS geon_cities500 CASCADE;
CREATE TABLE geon_cities500
(
	
	insert_time	kamatime
				DEFAULT now()
				NOT NULL
);
COMMENT ON TABLE geon_cities500
  IS
  	'The contents of all cities with population < 500 from geonames.org'
;

COMMIT TRANSACTION;
