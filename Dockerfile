FROM phusion/baseimage:noble-1.0.2 AS base

ARG REPO_URL=""

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    LC_CTYPE=en_US.UTF-8

COPY bunker/ /opt/bunker/
COPY image/ /tmp/build/

RUN /tmp/build/packages.sh
RUN /tmp/build/user.sh
RUN /tmp/build/init.sh

RUN rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

USER developer
WORKDIR /app

# Start init system
ENTRYPOINT ["/opt/bunker/bin/entrypoint"]

CMD ["/usr/bin/fish"]
