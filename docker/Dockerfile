FROM eclipse-temurin:25-jre

ARG SERVER_URL=https://piston-data.mojang.com/v1/objects/97ccd4c0ed3f81bbb7bfacddd1090b0c56f9bc51/server.jar

RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --system --create-home --home-dir /data minecraft \
    && mkdir -p /opt/minecraft \
    && curl -fsSL -o /opt/minecraft/server.jar "${SERVER_URL}" \
    && chown -R minecraft:minecraft /opt/minecraft /data

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /data
EXPOSE 25565
STOPSIGNAL SIGTERM
USER minecraft
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
