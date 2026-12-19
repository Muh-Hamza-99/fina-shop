#!/bin/bash
# Postgres init (first boot only): the app connects as an ordinary role that owns its databases.
# It must not be a superuser, or the row-level security policies would be bypassed.
set -euo pipefail

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<SQL
CREATE ROLE fina_shop LOGIN PASSWORD '${FINA_SHOP_DATABASE_PASSWORD}' NOSUPERUSER NOCREATEROLE NOBYPASSRLS;
CREATE DATABASE fina_shop_production OWNER fina_shop;
CREATE DATABASE fina_shop_production_cache OWNER fina_shop;
CREATE DATABASE fina_shop_production_queue OWNER fina_shop;
CREATE DATABASE fina_shop_production_cable OWNER fina_shop;
SQL
