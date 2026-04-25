# Bunker

Bunker is a Docker-based local development VM.

Each project defines its environment in `bunker/Dockerfile`, and the `bunker` wrapper is responsible for building the image, provisioning runtime assets, and launching the container with the expected mounts, environment, and service setup.

The current direction is:

- explicit buildpack configuration
- explicit managed services such as Postgres and Redis
- local runtime powered by `runit` and inner Docker
- global cache for service image archives

## Example

```dockerfile
FROM bunker:base

RUN buildpack ruby:3.4.2
RUN service postgres:17
```

`bunker/env` defines environment variables that should be injected into the container at runtime. It should use dotenv-compatible syntax, matching the Ruby `dotenv` gem.

## Development

To use the locally built base image from [Dockerfile](./bunker/Dockerfile), set `DEVELOPMENT=1` when running the wrapper:

```bash
DEVELOPMENT=1 ./bunker.sh
```
