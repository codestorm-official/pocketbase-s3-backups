#!/bin/sh
set -e

: "${PORT:=8080}"
: "${DATA_DIR:=/data}"

: "${LITESTREAM_ENABLED:=true}"
: "${LITESTREAM_DB_PATH:=${DATA_DIR}/data.db}"
: "${LITESTREAM_CONFIG_TEMPLATE:=/etc/litestream.yml.template}"
: "${LITESTREAM_CONFIG_PATH:=/etc/litestream.yml}"
: "${LITESTREAM_REPLICA_PATH:=pocketbase/data.db}"
: "${LITESTREAM_REGION:=}"
: "${LITESTREAM_FORCE_PATH_STYLE:=true}"
: "${LITESTREAM_RESTORE_ON_START:=false}"

mkdir -p "$DATA_DIR"

if [ "$(id -u)" = "0" ]; then
  chown -R pocketbase:pocketbase "$DATA_DIR" || true
fi

has_litestream_config() {
  [ -n "$LITESTREAM_BUCKET" ] && \
  [ -n "$LITESTREAM_ENDPOINT" ] && \
  [ -n "$LITESTREAM_ACCESS_KEY_ID" ] && \
  [ -n "$LITESTREAM_SECRET_ACCESS_KEY" ]
}

render_litestream_config() {
  if [ ! -f "$LITESTREAM_CONFIG_TEMPLATE" ]; then
    echo "Litestream skipped: config template not found at $LITESTREAM_CONFIG_TEMPLATE"
    return 1
  fi

  export LITESTREAM_DB_PATH
  export LITESTREAM_BUCKET
  export LITESTREAM_ENDPOINT
  export LITESTREAM_REGION
  export LITESTREAM_ACCESS_KEY_ID
  export LITESTREAM_SECRET_ACCESS_KEY
  export LITESTREAM_REPLICA_PATH
  export LITESTREAM_FORCE_PATH_STYLE

  envsubst < "$LITESTREAM_CONFIG_TEMPLATE" > "$LITESTREAM_CONFIG_PATH"
}

restore_database_if_needed() {
  if [ "$LITESTREAM_RESTORE_ON_START" = "true" ]; then
    if [ -f "$LITESTREAM_DB_PATH" ]; then
      echo "Restore skipped: database already exists at $LITESTREAM_DB_PATH"
    else
      echo "Restoring database from Litestream replica..."
      litestream restore -config "$LITESTREAM_CONFIG_PATH" "$LITESTREAM_DB_PATH" || echo "Restore skipped or no replica found."
    fi
  fi
}

start_litestream_when_db_exists() {
  if [ "$LITESTREAM_ENABLED" != "true" ]; then
    echo "Litestream disabled."
    return 0
  fi

  if ! has_litestream_config; then
    echo "Litestream skipped: S3 configuration is incomplete."
    echo "Required: LITESTREAM_BUCKET, LITESTREAM_ENDPOINT, LITESTREAM_ACCESS_KEY_ID, LITESTREAM_SECRET_ACCESS_KEY"
    return 0
  fi

  if ! render_litestream_config; then
    return 0
  fi

  restore_database_if_needed

  if [ ! -f "$LITESTREAM_DB_PATH" ]; then
    echo "Waiting for PocketBase database to be created at $LITESTREAM_DB_PATH..."
    while [ ! -f "$LITESTREAM_DB_PATH" ]; do
      sleep 2
    done
  fi

  echo "Starting Litestream replication for $LITESTREAM_DB_PATH"
  litestream replicate -config "$LITESTREAM_CONFIG_PATH" &
}

start_litestream_when_db_exists &

echo "Starting PocketBase on port ${PORT}"
exec su-exec pocketbase /usr/local/bin/pocketbase serve \
  --http=0.0.0.0:${PORT} \
  --dir="${DATA_DIR}"