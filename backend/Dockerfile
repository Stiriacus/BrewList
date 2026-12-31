# BrewList Backend – PocketBase (Go + SQLite) in einem schlanken Alpine-Container.
FROM alpine:3.21

ARG PB_VERSION=0.40.6
ARG TARGETARCH

RUN apk add --no-cache ca-certificates unzip wget tzdata \
 && ARCH="${TARGETARCH:-amd64}" \
 && wget -q "https://github.com/pocketbase/pocketbase/releases/download/v${PB_VERSION}/pocketbase_${PB_VERSION}_linux_${ARCH}.zip" -O /tmp/pb.zip \
 && unzip /tmp/pb.zip pocketbase -d /pb \
 && rm /tmp/pb.zip \
 && apk del unzip

WORKDIR /pb
COPY pb_migrations /pb/pb_migrations
COPY pb_hooks /pb/pb_hooks
ARG APP_VERSION=1.1.0
RUN echo "module.exports = \"${APP_VERSION}\";" > /pb/pb_hooks/lib/version.js
COPY entrypoint.sh /pb/entrypoint.sh
RUN chmod +x /pb/entrypoint.sh

ENV TZ=Europe/Berlin
EXPOSE 8090
VOLUME /pb/pb_data

HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=5 \
  CMD wget -q --spider http://127.0.0.1:8090/api/health || exit 1

ENTRYPOINT ["/pb/entrypoint.sh"]
