\echo '==> Multi-app DB init (Nextcloud, Firefly III, n8n, NocoDB)'
\set ON_ERROR_STOP on

-- Work in the bootstrap DB
\connect postgres

-- Load env → psql vars
\getenv NC_DB_NAME        NEXTCLOUD_DB
\getenv NC_DB_USER        NEXTCLOUD_USER
\getenv NC_DB_PASS        NEXTCLOUD_PASS

\getenv FF_DB_NAME        FIREFLY_DB
\getenv FF_DB_USER        FIREFLY_USER
\getenv FF_DB_PASS        FIREFLY_PASS

\getenv N8N_DB_NAME       N8N_DB_NAME
\getenv N8N_DB_USER       N8N_DB_USER
\getenv N8N_DB_PASS       N8N_DB_PASS

\getenv NOCODB_DB_NAME    NOCODB_DB_NAME
\getenv NOCODB_DB_USER    NOCODB_DB_USER
\getenv NOCODB_DB_PASS    NOCODB_DB_PASS

-----------------------------
-- Nextcloud
-----------------------------
\if :{?NC_DB_NAME}
  -- DB
  SELECT format('CREATE DATABASE %I', :'NC_DB_NAME')
  WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'NC_DB_NAME');
  \gexec

  \if :{?NC_DB_USER}
    -- ROLE
    SELECT format(
      'CREATE USER %I WITH ENCRYPTED PASSWORD %L',
      :'NC_DB_USER', :'NC_DB_PASS'
    )
    WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'NC_DB_USER');
    \gexec

    -- GRANTS/OWNER
    SELECT format('GRANT ALL PRIVILEGES ON DATABASE %I TO %I', :'NC_DB_NAME', :'NC_DB_USER');
    \gexec
    SELECT format('ALTER DATABASE %I OWNER TO %I', :'NC_DB_NAME', :'NC_DB_USER');
    \gexec
  \endif
\endif

-----------------------------
-- Firefly III
-----------------------------
\if :{?FF_DB_NAME}
  SELECT format('CREATE DATABASE %I', :'FF_DB_NAME')
  WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'FF_DB_NAME');
  \gexec

  \if :{?FF_DB_USER}
    SELECT format(
      'CREATE USER %I WITH ENCRYPTED PASSWORD %L',
      :'FF_DB_USER', :'FF_DB_PASS'
    )
    WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'FF_DB_USER');
    \gexec

    SELECT format('GRANT ALL PRIVILEGES ON DATABASE %I TO %I', :'FF_DB_NAME', :'FF_DB_USER');
    \gexec
    SELECT format('ALTER DATABASE %I OWNER TO %I', :'FF_DB_NAME', :'FF_DB_USER');
    \gexec
  \endif
\endif

-----------------------------
-- n8n
-----------------------------
\if :{?N8N_DB_NAME}
  SELECT format('CREATE DATABASE %I', :'N8N_DB_NAME')
  WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'N8N_DB_NAME');
  \gexec

  \if :{?N8N_DB_USER}
    SELECT format(
      'CREATE USER %I WITH ENCRYPTED PASSWORD %L',
      :'N8N_DB_USER', :'N8N_DB_PASS'
    )
    WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'N8N_DB_USER');
    \gexec

    SELECT format('GRANT ALL PRIVILEGES ON DATABASE %I TO %I', :'N8N_DB_NAME', :'N8N_DB_USER');
    \gexec
    SELECT format('ALTER DATABASE %I OWNER TO %I', :'N8N_DB_NAME', :'N8N_DB_USER');
    \gexec
  \endif
\endif

-----------------------------
-- NocoDB
-----------------------------
\if :{?NOCODB_DB_NAME}
  SELECT format('CREATE DATABASE %I', :'NOCODB_DB_NAME')
  WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'NOCODB_DB_NAME');
  \gexec

  \if :{?NOCODB_DB_USER}
    SELECT format(
      'CREATE USER %I WITH ENCRYPTED PASSWORD %L',
      :'NOCODB_DB_USER', :'NOCODB_DB_PASS'
    )
    WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'NOCODB_DB_USER');
    \gexec

    SELECT format('GRANT ALL PRIVILEGES ON DATABASE %I TO %I', :'NOCODB_DB_NAME', :'NOCODB_DB_USER');
    \gexec
    SELECT format('ALTER DATABASE %I OWNER TO %I', :'NOCODB_DB_NAME', :'NOCODB_DB_USER');
    \gexec
  \endif
\endif

\echo '==> Multi-app DB init complete.'
