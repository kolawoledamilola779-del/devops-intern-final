# Grafana Loki Log Aggregation Setup

## 1. Overview

This project uses Grafana Loki, Promtail, and Grafana to implement centralised log aggregation for the NGINX application running in a Docker container managed by Nomad.

- **Loki:** Stores and indexes log streams.
- **Promtail:** Collects Docker container logs and forwards them to Loki.
- **Grafana:** Provides a visual interface for searching and analysing logs.
## 2. Starting the Monitoring Stack

The monitoring services are defined in `monitoring/docker-compose.yaml`.

To start the services, run:

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

This starts Loki, Promtail, and Grafana in the background.

To check their status, run:

```bash
docker compose -f monitoring/docker-compose.yaml ps
```

The services communicate through a dedicated Docker network called `monitoring`.

## 3. Log Collection and Labels

Promtail discovers Docker containers through the Docker socket and collects logs from the NGINX application managed by Nomad.

The following labels are attached to collected log streams:

job: Identifies the monitoring job as nginx-app.

container: Identifies the Docker container.

nomad_alloc_id: Identifies the Nomad allocation.

stream: Identifies whether logs come from stdout or stderr.

These labels make it easier to filter and identify logs in Loki.

## 4. Log Queries and Verification

Grafana Explore was used to search and filter logs collected by Loki.

The following LogQL query retrieves logs from the NGINX application:

```logql
{job="nginx-app"}
```

To isolate the deliberately generated 404 request, the following query was used:

```logql
{job="nginx-app"} |= "/does-not-exist"
```

### Verification Result

The query successfully returned the NGINX access log containing:

```text
GET /does-not-exist HTTP/1.1" 404
```

This confirmed that Promtail successfully collected the container logs and Loki made them available for querying through Grafana.

## 5. Troubleshooting and Resolutions

During setup, the following issues were encountered:

1. **Loki configuration error:** Loki failed to start because retention was enabled without configuring a delete-request store. Retention was disabled to resolve the issue.
2. **Loki readiness delay:** Loki initially reported that the ingester was not ready. The service became ready after its startup period.
3. **Promtail connection error:** Promtail temporarily failed to resolve Loki while Loki was restarting. Log forwarding worked after Loki became available.
4. **Grafana query error:** An initial instant query was rejected because log queries require a range query. The query was corrected in Grafana Explore.

## 6. Screenshot Evidence

The Grafana Explore screenshot below shows the NGINX access log for the deliberately generated HTTP 404 request.

Screenshot location:

`docs/screenshots/grafana-loki-logs.png`


## 7. Conclusion

The monitoring stack successfully centralised NGINX container logs using Promtail and Loki, with Grafana providing a visual interface for log exploration and troubleshooting.