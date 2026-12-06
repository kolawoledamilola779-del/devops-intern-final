
# DevOps Intern Final Assessment

## Project Overview

This project demonstrates an end-to-end DevOps workflow for a containerised NGINX web application.

It covers source control, Linux scripting, Docker containerisation, CI/CD automation, HashiCorp Nomad orchestration, Consul service discovery, and centralised log aggregation using Grafana Loki, Promtail, and Grafana.

## Author

Damilola Kolawole


## Technologies Used

- Linux (Ubuntu)
- Git and GitHub
- Docker
- NGINX
- GitHub Actions
- GitHub Container Registry (GHCR)
- HashiCorp Nomad
- HashiCorp Consul
- Grafana Loki
- Promtail
- Grafana

## Project Structure

```text
devops-intern-final/
├── .github/
│   └── workflows/
│       └── ci.yml
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
├── docs/
│   └── screenshots/
│       └── grafana-loki-logs.png
├── monitoring/
│   ├── docker-compose.yaml
│   ├── loki-config.yaml
│   ├── promtail-config.yaml
│   └── loki_setup.md
├── nomad/
│   ├── agent.hcl
│   └── nginx-app.nomad.hcl
├── scripts/
│   ├── healthcheck.sh
│   └── sysinfo.sh
├── .gitignore
└── README.md
```

## Prerequisites

The following tools are required to reproduce the project:

- Git
- Docker Engine or Docker Desktop with Docker Compose
- Linux environment or WSL2 with Ubuntu
- HashiCorp Nomad
- HashiCorp Consul
- curl

## 1. Clone the Repository

```bash
git clone https://github.com/kolawoledamilola779-del/devops-intern-final.git

cd devops-intern-final
```

## 2. Local Application Setup with Docker

The application is packaged using a custom NGINX Docker image.

Build the image:

```bash
docker build -t devops-intern-app:local ./app
```

Start the application:

```bash
docker run -d \
  --name devops-intern-container \
  -p 8080:8080 \
  devops-intern-app:local
```

Verify the application:

```bash
curl http://localhost:8080
```

Check the health endpoint:

```bash
curl http://localhost:8080/healthz
```

Expected response:

```text
OK
```

The application is available at:

http://localhost:8080

To stop and remove the container:

```bash
docker rm -f devops-intern-container
```

## 3. Linux System Administration Scripts

Two shell scripts were created to demonstrate basic Linux system administration and application health monitoring.

### System Information Script

The `sysinfo.sh` script displays:

- Current user and effective user ID
- Hostname
- Kernel version
- Current date
- Disk usage
- Memory usage
- Docker daemon status

Run:

```bash
./scripts/sysinfo.sh
```

### Application Health Check Script

The `healthcheck.sh` script checks whether the application responds with HTTP 200.

Run:

```bash
./scripts/healthcheck.sh http://localhost:8080
```

The script returns a success message when the application is healthy and an error when it is unavailable or returns a different HTTP status.

## 4. CI/CD Pipeline with GitHub Actions

The project uses GitHub Actions to automate code validation, Docker image building, application testing, and image publishing.

![CI/CD Pipeline](https://github.com/kolawoledamilola779-del/devops-intern-final/actions/workflows/ci.yml/badge.svg)

### Pipeline Jobs

1. **Lint:** Runs ShellCheck on Linux scripts and Hadolint on the Dockerfile.
2. **Build:** Builds the Docker image using the Git commit SHA as the build identifier.
3. **Test:** Starts the Docker container and verifies application health.
4. **Publish:** Publishes the Docker image to GitHub Container Registry after successful checks on pushes to `main`.

### Workflow Triggers

- Pushes to the `main` branch.
- Pull requests targeting `main`.

Publishing is restricted to successful pushes to `main`.

### Docker Image

The published image is available from GitHub Container Registry:

```text
ghcr.io/kolawoledamilola779-del/devops-intern-app
```

Available tags:

- `latest`
- Git commit SHA

## 5. HashiCorp Nomad and Consul Orchestration

HashiCorp Nomad is used to schedule and manage the NGINX application, while Consul provides service discovery and health monitoring.

### Architecture

- **Nomad:** Schedules and manages the application.
- **Docker:** Runs the application container.
- **Consul:** Registers the application and monitors its health.
- **GHCR:** Provides the published Docker image.

### Starting Consul

Start a Consul development agent:

```bash
consul agent -dev
```

Keep it running in a separate terminal.

### Starting Nomad

In another terminal, start the Nomad development agent:

```bash
sudo nomad agent -dev -config=nomad/agent.hcl
```

The configuration connects Nomad to Consul at `127.0.0.1:8500`.

### Deploying the Application

The Nomad job configuration is located at:

`nomad/nginx-app.nomad.hcl`

After the GitHub Actions pipeline successfully publishes the image for the current commit, obtain its commit SHA:

```bash
git rev-parse HEAD
```

Use that SHA as the image tag when validating, planning, and deploying the job.

```bash
nomad job validate -var="image_tag=<GIT_COMMIT_SHA>" nomad/nginx-app.nomad.hcl

nomad job plan -var="image_tag=<GIT_COMMIT_SHA>" nomad/nginx-app.nomad.hcl

nomad job run -var="image_tag=<GIT_COMMIT_SHA>" nomad/nginx-app.nomad.hcl
```

Replace `<GIT_COMMIT_SHA>` with the actual commit SHA.

### Deployment Verification

Check the job status:

```bash
nomad job status nginx-app
```

Check Nomad nodes:

```bash
nomad node status
```

Check the allocation:

```bash
nomad job allocs nginx-app
```

Inspect an allocation:

```bash
nomad alloc status <ALLOCATION_ID>
```

The job uses dynamic host port allocation, mapping an available host port to container port 8080.

Use the allocated host port to test the application:

```bash
curl http://127.0.0.1:<DYNAMIC_PORT>/healthz
```

### Consul Verification

Check registered services:

```bash
consul catalog services
```

Check the application health:

```bash
curl -s http://127.0.0.1:8500/v1/health/checks/nginx-app
```

### Deployment Configuration

The Nomad job includes:

- One NGINX task group.
- Docker driver for container execution.
- GHCR image using a parameterised Git commit SHA tag.
- Dynamic host port allocation.
- CPU allocation of 100 MHz.
- Memory allocation of 64 MB.
- Consul service registration.
- HTTP health check against `/healthz`.
- Rolling updates with automatic rollback.
- Restart and rescheduling policies.

The deployment was successfully verified with one running and healthy allocation.

## 6. Centralised Log Aggregation with Grafana Loki

The monitoring stack uses three services:

- **Loki:** Stores and indexes log streams.
- **Promtail:** Discovers Docker containers, collects logs, and forwards them to Loki.
- **Grafana:** Provides a visual interface for searching and analysing logs.

### Starting the Monitoring Stack

Start the services:

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

Check their status:

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

### Accessing Grafana

Open:

http://localhost:3000

On a fresh Grafana installation, the default credentials are:

```text
Username: admin
Password: admin
```

Change the default password when prompted.

### Connecting Grafana to Loki

Add Loki as a data source in Grafana.

Use the following URL:

```text
http://loki:3100
```

Save and test the connection.

### Log Collection and Labels

Promtail discovers Docker containers through the Docker socket and collects logs from the Nomad-managed NGINX application.

The following labels are attached to collected log streams:

- `job`: Identifies the monitoring job.
- `container`: Identifies the Docker container.
- `nomad_alloc_id`: Identifies the Nomad allocation.
- `stream`: Identifies stdout or stderr.

### LogQL Queries

In Grafana Explore, select Loki as the data source.

Retrieve NGINX application logs:

```logql
{job="nginx-app"}
```

Filter for the deliberately generated missing-page request:

```logql
{job="nginx-app"} |= "/does-not-exist"
```

### Verification Result

The query successfully returned the NGINX access log containing:

```text
GET /does-not-exist HTTP/1.1" 404
```

This confirmed that Promtail collected the application logs, Loki stored them, and Grafana successfully displayed them.

### Screenshot Evidence

The Grafana Explore screenshot showing the captured HTTP 404 access log is available at:

`docs/screenshots/grafana-loki-logs.png`

For additional monitoring configuration details and troubleshooting, see:

`monitoring/loki_setup.md`

## 7. Project Verification Results

The following components were successfully tested:

| Component | Verification |
|---|---|
| Docker application | Application accessible |
| NGINX health endpoint | HTTP 200 OK |
| Linux