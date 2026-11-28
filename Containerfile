# --- Fetch stage ---
FROM registry.access.redhat.com/ubi9/ubi@sha256:6636b79fba9e5044360366f189333c30b5ce528efd92c40c68b074592b971fcd AS fetch
ARG URL
ARG SHA256
ARG VERSION
ARG BRANCH
RUN curl --fail --silent --show-error --location --output /tmp/app.tar.gz "$URL" \
 && echo "$SHA256  /tmp/app.tar.gz" | sha256sum --check \
 && mkdir --parents /app/bin \
 && tar --extract --gzip --file /tmp/app.tar.gz --directory /app/bin --strip-components=1 \
 && printf '%s\n' \
    "PackageVersion=$VERSION" \
    "PackageAuthor=ddund/servarr-containers" \
    "UpdateMethod=Docker" \
    "UpdateMethodMessage=Update by pulling a newer image" \
    "Branch=$BRANCH" > /app/package_info

# --- Runtime stage ---
FROM registry.access.redhat.com/ubi9/ubi-minimal@sha256:08d4c70f1baf6537a0728656cf7942d561e74a35916509d205b6519861266352
RUN microdnf install --assumeyes --nodocs --setopt=install_weak_deps=0 libicu tzdata \
 && microdnf clean all \
 && mkdir /config
COPY --from=fetch /app /opt/app
COPY entrypoint.sh /usr/local/bin/entrypoint

ARG APP_NAME
ARG VERSION
ARG REVISION
ARG PORT
ENV APP_NAME=${APP_NAME} \
    HOME=/config
EXPOSE ${PORT}/tcp
ENTRYPOINT ["entrypoint"]
CMD ["-nobrowser", "-data=/config"]

LABEL org.opencontainers.image.title="${APP_NAME}" \
      org.opencontainers.image.description="${APP_NAME} repackaged from official release" \
      org.opencontainers.image.source="https://github.com/ddund/servarr-containers" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.revision="${REVISION}"
