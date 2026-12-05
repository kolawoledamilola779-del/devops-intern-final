
# DevOps Intern Final Assessment

## Project Overview

This project demonstrates an end-to-end DevOps workflow for a containerised NGINX web application.

The project covers source control, Linux scripting, Docker containerisation, CI/CD automation, HashiCorp Nomad orchestration, and centralised log aggregation using Grafana Loki.

## Author

Damilola Kolawole

## Project Status

In Progress

## CI/CD Pipeline

![CI/CD Pipeline](https://github.com/kolawoledamilola779-del/devops-intern-final/actions/workflows/ci.yml/badge.svg)

This project uses GitHub Actions to automate code validation, Docker image building, application testing, and image publishing.

### Pipeline Jobs

1. **Lint:** Runs ShellCheck on Linux scripts and Hadolint on the Dockerfile.
2. **Build:** Builds the Docker image using the Git commit SHA as the build identifier.
3. **Test:** Starts the Docker container and verifies application health using the health-check script.
4. **Publish:** Publishes the Docker image to GitHub Container Registry (GHCR) after all previous jobs succeed on pushes to main.

### Workflow Triggers

- Pushes to the main branch.
- Pull requests targeting the main branch.

Publishing is restricted to successful pushes to main.

### Docker Image

The application image is published to GitHub Container Registry.

Image name:

`ghcr.io/kolawoledamilola779-del/devops-intern-app`

Available tags:

- `latest`
- Git commit SHA

## HashiCorp Nomad and Consul Orchestration

This phase uses HashiCorp Nomad to deploy and manage the containerised NGINX application, while Consul provides service discovery and health monitoring.

### Architecture

- **Nomad:** Schedules and manages the NGINX application.
- **Docker:** Runs the application container.
- **Consul:** Registers the application and monitors its health.
- **GHCR:** Provides the published Docker image.

### Nomad Job Configuration

The deployment configuration is located at:

`nomad/nginx-app.nomad.hcl`

The job configuration includes:

- One NGINX task group.
- Docker driver for container execution.
- GHCR image using a parameterised Git commit SHA tag.
- Dynamic host port allocation mapped to container port 8080.
- CPU allocation of 100 MHz.
- Memory allocation of 64 MB.
- Consul service registration.
- HTTP health check against `/healthz` every 10 seconds, with a 2-second timeout.
- Rolling update configuration with automatic rollback.
- Restart and rescheduling policies.

### Consul Integration

Nomad registers the NGINX application with Consul under the service name `nginx-app`.

Consul monitors the application through its `/healthz` endpoint and reports the service health status.

### Deployment and Verification

The following commands were used to validate, plan, and deploy the Nomad job:

```bash
nomad job validate -var="image_tag=<GIT_COMMIT_SHA>" nomad/nginx-app.nomad.hcl

nomad job plan -var="image_tag=<GIT_COMMIT_SHA>" nomad/nginx-app.nomad.hcl

nomad job run -var="image_tag=<GIT_COMMIT_SHA>" nomad/nginx-app.nomad.hcl
```

Deployment verification:

```bash
nomad status nginx-app

nomad node status

nomad alloc status <ALLOCATION_ID>

consul catalog services
```

Application health verification:

```bash
curl http://127.0.0.1:<DYNAMIC_PORT>/healthz
```

Consul health verification:

```bash
curl -s http://127.0.0.1:8500/v1/health/checks/nginx-app
```

### Deployment Result

The NGINX application was successfully deployed using Nomad.

- Nomad deployment status: Successful.
- Running allocations: 1.
- Healthy allocations: 1.
- Unhealthy allocations: 0.
- Application health endpoint: HTTP 200 OK.
- Consul service registration: Successful.
- Consul health check: Passing.

The deployment was tested using local development agents for Nomad and Consul.