# Bunker base image

FROM phusion/baseimage:noble-1.0.2 AS base

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    LC_CTYPE=en_US.UTF-8

COPY bunker/ /opt/bunker/
COPY image/ /tmp/build/

# Run all build scripts
RUN for file in /tmp/build/*.sh; do \
        if [ -f "$file" ]; then \
            "$file"; \
        fi; \
    done

# Clean up
RUN rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

USER developer
WORKDIR /app

# Start init system
ENTRYPOINT ["/opt/bunker/bin/entrypoint"]

CMD ["/usr/bin/fish"]
