#!/usr/bin/env bash
set -euo pipefail
cd /data
echo "eula=${EULA:-true}" > eula.txt
exec java ${JVM_OPTS:--Xms1G -Xmx4G} -jar /opt/minecraft/server.jar nogui
