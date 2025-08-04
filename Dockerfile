FROM phusion/baseimage:noble-1.0.2 AS base

ARG REPO_URL=""

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    LC_CTYPE=en_US.UTF-8

COPY packs/ /tmp/packs/
COPY scripts/ /tmp/build/

RUN /tmp/build/packages.sh
RUN /tmp/build/user.sh

USER developer
WORKDIR /app

# Start init system
CMD ["/sbin/my_init"]
