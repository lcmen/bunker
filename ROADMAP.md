# Bunker Roadmap

## Goal

Create a portable local development VM powered by Docker, where each project defines its environment through `bunker/Dockerfile` and Bunker provides the runtime conventions around it.

The system should provide:

- Explicit buildpack-based environment configuration
- Managed service containers started from inside the dev VM
- Minimal host pollution
- Reusable global cache for service image archives
- Predictable local developer workflow via the `bunker` wrapper

## Product Model

### 1. Project Contract

Each project defines its Bunker environment under the `bunker/` directory.

`bunker/Dockerfile` declares:

- Base image
- Buildpacks to install
- Managed services to enable

Example:

```dockerfile
FROM bunker:base

RUN buildpack ruby:3.4.2
RUN buildpack nodejs:24.5.0
RUN service postgres:17
RUN service redis:7
```

Autodetection is intentionally out of scope. Configuration must be explicit.

### 2. Runtime Model

One Bunker container acts as a local development VM for a project.

Inside the container:

- `fish` shell
- `tmux`
- Language runtimes installed through buildpacks
- `runit` for supervision
- Inner Docker daemon
- Managed Postgres / Redis containers started by runit scripts

The app container is interactive and shell-first. Services are launched automatically during boot based on image metadata produced from `bunker/Dockerfile`.

### 3. Service Image Strategy

Managed services are not baked into the final image as live Docker daemon state.

Instead:

- `RUN service ...` stores service metadata in the image
- `bunker provision` downloads required service images into a global cache as archives
- `bunker run` mounts that global cache into the VM
- Boot scripts load the required archives into the inner Docker daemon
- `runit` starts service containers after Docker is ready

This keeps the image contract explicit while allowing global cache reuse across projects.

### 4. Wrapper Responsibilities

The `bunker` wrapper remains a thin runtime layer over Docker commands.

It should know how to derive and apply:

- Container name
- Hostname and DNS-friendly naming
- Bind mounts
- Dependency volumes
- Shared cache mounts
- Environment variables and `bunker/env`
- Log access

Initial command scope:

- `bunker build`
- `bunker provision`
- `bunker run`
- `bunker exec`
- `bunker logs`
- `bunker upgrade`

### 5. Filesystem and Volume Strategy

#### Source code

- Bind mount project source from host into the VM

#### Dependency volumes

- `node_modules`
- `vendor/bundle`
- Other dependency directories as needed per stack

#### Shared cache volumes

- Bundler cache
- npm / yarn cache
- Other package manager caches

#### Global service archive cache

- Shared across projects
- Stores cached service image archives such as Postgres and Redis
- Refreshed by `bunker provision` and `bunker upgrade`

Example mount model:

```text
/workspace                -> bind mount
/workspace/node_modules   -> named volume
/workspace/vendor/bundle  -> named volume
/cache                    -> shared cache volumes
/var/cache/bunker/images  -> global service archive cache
```

### 6. Environment Model

Bunker should support predictable runtime configuration for:

- `DATABASE_URL`
- `REDIS_URL`
- `RAILS_ENV`
- API keys
- Project-specific env files and `bunker/env`

`bunker/env` is a dotenv-style runtime env file. The wrapper is responsible for reading it and injecting those variables into the container for both the app shell and service launch scripts.

## Tradeoffs

### Pros

- Explicit and reproducible project configuration
- Framework-agnostic via buildpacks
- Smaller app images than bundling service archives into every image
- Global service archive reuse across projects
- Local runtime stays VM-like and self-contained

### Cons

- Docker-in-Docker still adds complexity
- Boot includes archive load into inner Docker daemon
- Requires clear service metadata and startup sequencing
- Local-only design for now

## Notes

- Local development is the primary target
- `bunker/Dockerfile` is the source of truth for image structure and managed services
- Entry point and boot sequencing are critical
- Service startup should fail loudly and diagnosably
- Archive cache is safe to share globally because it is file-based, unlike shared `/var/lib/docker`
- `bunker/env` should use the same format as the Ruby `dotenv` gem
- The `bunker/` directory leaves room for future Bunker-specific files without polluting the repo root

## Next Steps

1. Define the `bunker/Dockerfile` command contract for `buildpack` and `service`
2. Define `bunker/env` support as the runtime env file for launched containers
3. Refactor the base image to expose those commands cleanly
4. Add image metadata generation for declared services and buildpacks
5. Implement `bunker build` and `bunker provision`
6. Implement inner Docker boot and service archive loading
7. Implement Postgres and Redis managed service launchers
8. Implement `bunker run`, `exec`, `logs`, and `upgrade`
9. Add fixture projects and smoke tests

## Summary

Bunker is a local Docker-based dev VM whose environment is declared explicitly in `bunker/Dockerfile`, with managed services defined as image metadata, provisioned into a global archive cache, and launched inside the VM through `runit` plus an inner Docker daemon.
