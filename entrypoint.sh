#!/bin/sh
set -eu

FORUM_DB_DIR=$(dirname ${FORUM_DB_PATH:-/data/forum.db})

if [ "$(id -u)" = "0" ]; then
    mkdir -p "$FORUM_DB_DIR"
    chown www-data:www-data "$FORUM_DB_DIR"
    chmod 775 "$FORUM_DB_DIR"
    for f in "$FORUM_DB_PATH" "$FORUM_DB_PATH-wal" "$FORUM_DB_PATH-shm" "$FORUM_DB_PATH-journal"; do
        if [ -e "$f" ]; then
            chown www-data:www-data "$f"
            chmod 664 "$f"
        fi
    done
else
    chmod g+rwX "$FORUM_DB_DIR" 2>/dev/null || echo "warning: cannot fix perms on $FORUM_DB_DIR (not root)" >&2
fi

if [ ! -e "$FORUM_DB_PATH" ]; then
    echo "warning: sqlite db not found at $FORUM_DB_PATH (FORUM_DB_PATH)" >&2
    exit 1
fi

php-fpm --daemonize
nginx -g "daemon off;"
