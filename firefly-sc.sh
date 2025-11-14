#!/bin/sh
set -eu

# Write crontab, run every 5 minutes:
# Firefly's static cron token endpoint
echo "*/5 * * * * /usr/bin/curl -fsS http://firefly_iii_core:8080/api/cron/${STATIC_CRON_TOKEN} >/dev/null" | crontab -

# Start cron in foreground so the container stays up
crond -f -l 8