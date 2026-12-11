# syntax=docker/dockerfile:1.7

ARG JAVA_IMAGE
FROM ${JAVA_IMAGE:-eclipse-temurin:21-jre-noble}

ARG DATALEVIN_VERSION=1.2.11

LABEL maintainer="Huahai Yang <huahai.yang@gmail.com>" \
      org.opencontainers.image.title="Datalevin" \
      org.opencontainers.image.version="${DATALEVIN_VERSION}" \
      org.opencontainers.image.source="https://github.com/datalevin/datalevin"

RUN echo "#!/bin/sh\nexit 0" > /usr/sbin/policy-rc.d

RUN set -eux; \
  release_url="https://github.com/datalevin/datalevin/releases/download/${DATALEVIN_VERSION}"; \
  apt-get update; \
  apt-get install --no-install-recommends -y ca-certificates libgomp1 supervisor wget; \
  wget -O /opt/datalevin.jar "${release_url}/datalevin-${DATALEVIN_VERSION}-standalone.jar"; \
  apt-get clean; \
  rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

COPY ./docker-entrypoint.sh /
COPY --chmod=0755 dtlv /usr/bin/dtlv

ENV DATALEVIN_ROOT=/data DATALEVIN_PORT=8898

VOLUME ["/data"]

EXPOSE 8898

ENTRYPOINT ["/docker-entrypoint.sh"]

CMD ["supervisord"]
