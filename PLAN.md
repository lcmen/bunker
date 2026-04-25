# Implementation Plan

## Objective

Build Bunker as a local development VM platform where:

- Each project declares its environment in `bunker/Dockerfile`
- Buildpacks are explicit, not autodetected
- Services such as Postgres and Redis are declared explicitly
- Service images are cached globally as archives
- The `bunker` wrapper drives build, provision, run, exec, logs, and upgrade flows

This plan is intentionally high level. Feature-level design should be done per milestone during implementation.

## Phase 1: Freeze Contracts

Define the contracts that the rest of the system will rely on.

Deliverables:

- `bunker/Dockerfile` syntax for `buildpack` and `service`
- `bunker/env` format for runtime environment variables
- Canonical project slug / container naming rules
- Naming rules for dependency volumes and shared caches
- Global service archive cache layout
- Image metadata format generated during build
- Boot sequence contract from entrypoint to runit-managed services

Questions to settle before implementation in this phase:

- Whether `buildpack` and `service` are shell commands, wrappers, or Dockerfile frontend primitives
- `bunker/env` should use dotenv-compatible syntax, matching the Ruby `dotenv` gem
- How much stack-specific behavior belongs in buildpacks versus wrapper conventions

Exit criteria:

- One short design doc or README section that defines these contracts precisely enough to code against

## Phase 2: Refactor Base Image Into a Platform

Turn the current base image and scripts into reusable building blocks for `bunker/Dockerfile`.

Deliverables:

- Base image with common tooling, `runit`, and inner Docker prerequisites
- Stable internal commands such as `buildpack` and `service`
- Removal or de-emphasis of current autodetection-oriented behavior
- Clear directory structure for metadata, service launchers, and helper scripts

Key work:

- Separate image authoring commands from runtime commands
- Make buildpack installs explicit and versioned
- Ensure the image can be extended cleanly by projects

Exit criteria:

- A sample `bunker/Dockerfile` can build a project image using explicit commands only

## Phase 3: Metadata and Declarations

Make `RUN service ...` and `RUN buildpack ...` compile into explicit metadata stored in the image.

Deliverables:

- Metadata files describing enabled buildpacks
- Metadata files describing enabled services and versions
- Per-service templates or adapters for Postgres and Redis
- Validation for unsupported or malformed declarations

Key work:

- Define how service declarations map to runtime launcher configuration
- Keep service declaration separate from service image fetching
- Make metadata readable by both provisioning and boot scripts

Exit criteria:

- Built image contains all metadata needed to provision and boot services without repo autodetection

## Phase 4: Provisioning and Global Service Archive Cache

Implement the global cache model for service images.

Deliverables:

- `bunker provision`
- Global archive cache location and naming format
- Logic to download missing service images as archives
- Cache manifest or metadata for tracking refresh time and image reference

Key work:

- Provision from service metadata produced during image build
- Make repeated provision runs idempotent
- Ensure archives are reusable across projects that declare the same service refs

Exit criteria:

- Provisioning a project populates the global cache without requiring the project image to embed service archives

## Phase 5: Boot Flow and Inner Docker Runtime

Implement the main VM boot flow so that services can start predictably.

Deliverables:

- Reliable inner Docker startup under `runit`
- Boot script that loads required archives into the inner daemon
- Readiness checks for Docker before service start
- Failure reporting when a required archive is missing or cannot be loaded

Key work:

- Sequence entrypoint, init, Docker readiness, image load, and service launch
- Keep boot deterministic and observable
- Avoid hidden retries that mask real failures

Exit criteria:

- A VM can boot with inner Docker ready and service images loaded from the cache automatically

## Phase 6: Managed Service Launchers

Implement service runners for declared databases and infrastructure services.

Deliverables:

- Postgres launcher
- Redis launcher
- Health checks for both services
- Deterministic naming and cleanup conventions for child containers
- Persistent data volume strategy for service state

Key work:

- Map declared services to concrete `docker run` arguments
- Generate connection env such as `DATABASE_URL` and `REDIS_URL`
- Decide default credentials and developer-friendly conventions

Exit criteria:

- Declared services start automatically inside the VM and are consumable by app processes without manual setup

## Phase 7: Wrapper Runtime Commands

Expand the `bunker` wrapper into a stable runtime interface.

Deliverables:

- `bunker build`
- `bunker provision`
- `bunker run`
- `bunker exec`
- `bunker logs`
- `bunker upgrade`

Key work:

- Build from `bunker/Dockerfile`
- Start container with correct bind mounts, dependency volumes, shared caches, and service archive cache
- Resolve runtime environment variables from `bunker/env`
- Resolve container name and host identity consistently
- Surface logs from both the main VM and managed services

Exit criteria:

- A developer can build, provision, boot, inspect, and update a Bunker environment using the wrapper only

## Phase 8: Dependencies, Env, and DX Polish

Complete the day-to-day developer experience.

Deliverables:

- Dependency volume handling for supported stacks
- Shared cache mounts for package managers
- Env file support and `bunker/env`
- Better shell experience, including optional tmux integration
- Clear diagnostics for boot failures, missing archives, or unhealthy services

Exit criteria:

- The system is pleasant enough for repeated local use without manual Docker troubleshooting

## Phase 9: Fixtures and Verification

Add a verification layer so the platform can evolve without constant breakage.

Deliverables:

- At least one Ruby fixture project
- At least one Node fixture project
- Smoke tests covering build, provision, run, exec, logs, and managed services
- Documentation for expected local workflow

Key work:

- Verify service archive caching works as intended
- Verify Postgres and Redis boot reliably from cached archives
- Verify wrapper commands are stable after rebuilds and upgrades

Exit criteria:

- The repository has repeatable validation for the core platform promises

## Recommended Implementation Order

1. Phase 1: Freeze contracts
2. Phase 2: Refactor base image
3. Phase 3: Metadata and declarations
4. Phase 4: Provisioning and archive cache
5. Phase 5: Boot flow and inner Docker
6. Phase 6: Managed service launchers
7. Phase 7: Wrapper runtime commands
8. Phase 8: DX polish
9. Phase 9: Fixtures and verification

## Main Risks

- Inner Docker lifecycle may be more fragile than expected
- Service image archive format and load path need to stay simple
- Wrapper logic can become too implicit if naming and env rules are not frozen early
- Global cache invalidation and upgrade behavior must stay understandable
- Boot-time service loading may become a bottleneck if too many large images are declared

## Explicit Non-Goals For Now

- Git worktree orchestration
- Remote or VPS-first workflows
- Autodetected buildpacks or services
- Multi-project orchestration beyond local single-project usage
