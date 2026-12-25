ARG MINT_VERSION
FROM linuxmintd/mint${MINT_VERSION}-amd64:latest AS builder
USER root
ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /src
COPY debian/control debian/control
RUN apt-get update -o APT::Update::Error-Mode=any && apt-get build-dep -y --no-install-recommends ./
COPY . .
ARG VERSION
RUN ./.github/scripts/build-deb.sh "$VERSION" && dpkg -i /xed-restore-tabs-plugin_*.deb
RUN cd /usr/lib/x86_64-linux-gnu/xed/plugins \
 && grep -Fx "Version=v$(dpkg-query -W -f='${Version}' xed-restore-tabs-plugin)" restore-tabs.plugin \
 && ldd -r librestore-tabs.so > /tmp/link-check 2>&1 \
 && ! grep -E 'not found|undefined symbol' /tmp/link-check
RUN gsettings list-keys com.github.tudo75.xed-restore-tabs-plugin | grep -Fx uris
FROM scratch
COPY --from=builder /*.deb /
