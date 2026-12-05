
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

In Progress
