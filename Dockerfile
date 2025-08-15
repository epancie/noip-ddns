FROM alpine:3.20
RUN apk add --no-cache bash curl ca-certificates tzdata
ENV TZ=America/Argentina/Buenos_Aires

COPY noip-update.sh /usr/local/bin/noip-update.sh
COPY entrypoint.sh  /entrypoint.sh
RUN chmod +x /usr/local/bin/noip-update.sh /entrypoint.sh

# Crear user primero y luego dar ownership de /state
RUN adduser -D -H -s /sbin/nologin ddns \
    && mkdir -p /state \
    && chown -R ddns:ddns /state

ENV INTERVAL_SECONDS=600 UPDATE_IPV6=false
VOLUME ["/state"]
USER ddns
ENTRYPOINT ["/entrypoint.sh"]

