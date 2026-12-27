#!/bin/bash
# Make Zen the default browser. mimeapps.list itself is not tracked: /etc/skel
# ships one and apps keep adding their own handlers to it, so set only ours.
set -uo pipefail

if [ ! -e /usr/share/applications/zen.desktop ] || ! command -v xdg-mime >/dev/null 2>&1; then
    echo "==> zen.desktop or xdg-mime missing; cannot set default browser" >&2
    exit 1
fi

failed=0
for type in x-scheme-handler/{http,https,chrome} text/html application/xhtml+xml \
    application/x-extension-{htm,html,shtml,xhtml,xht}; do
    [ "$(xdg-mime query default "$type")" = zen.desktop ] && continue
    echo "==> $type -> zen.desktop"
    xdg-mime default zen.desktop "$type" || failed=1
done
exit "$failed"
