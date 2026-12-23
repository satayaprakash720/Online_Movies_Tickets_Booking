#!/bin/sh
# Make Tomcat listen on the port provided by the hosting platform.
set -e

PORT="${PORT:-8080}"
SERVER_XML="${CATALINA_HOME}/conf/server.xml"

if [ -f "$SERVER_XML" ]; then
    sed -i "s/port=\"8080\"/port=\"${PORT}\"/g" "$SERVER_XML"
fi

exec "$@"
