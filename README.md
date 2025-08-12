# Bunker

Your isolated environment for development and testing powered by Docker.

## Usage

- Cloning existing repository: `bunker.sh init <repo-url>`
- Creating new repository: `bunker.sh init <repo-name>`

## Development

To use locally build Docker image from `Dockerfile`, use `DEVELOPMENT=1` environment variable:

```bash
DEVELOPMENT=1 bunker.sh init <repo>
```
