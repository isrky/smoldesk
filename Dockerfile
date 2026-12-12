FROM debian:trixie-slim

ARG KASMVNC_VERSION=1.5.2
ARG TARGETARCH

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl \
 && curl -fsSL -o /tmp/kasmvnc.deb \
    "https://github.com/kasmtech/KasmVNC/releases/download/v${KASMVNC_VERSION}/kasmvncserver_debian_trixie_${KASMVNC_VERSION}_${TARGETARCH}.deb" \
 && apt-get install -y --no-install-recommends \
    /tmp/kasmvnc.deb \
    openbox \
    pcmanfm \
    chromium \
    fonts-liberation \
    dbus-x11 \
    x11-xserver-utils \
 && apt-get purge -y curl \
 && apt-get autoremove -y \
 && rm -rf /tmp/kasmvnc.deb /var/lib/apt/lists/*

RUN useradd -m -u 1000 -s /bin/bash -G ssl-cert desk

COPY kasmvnc.yaml /etc/kasmvnc/kasmvnc.yaml
COPY openbox/autostart openbox/menu.xml /etc/xdg/openbox/
COPY chromium-flags /etc/chromium.d/smoldesk
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

USER desk
WORKDIR /home/desk
ENV HOME=/home/desk
EXPOSE 8444
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
