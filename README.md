# Gotenberg PDF API on HashiCorp Nomad

## Project Overview

This project deploys Gotenberg as a containerized PDF conversion API using HashiCorp Nomad, with service registration and health monitoring through Consul.

Gotenberg accepts HTTP requests containing HTML, web pages, and supported office documents, then returns generated PDF files. It uses conversion engines such as Chromium and LibreOffice.

## Architecture

```text
Client / Application
        |
        | HTTP POST
        v
Nomad Gotenberg Allocation
        |
        | Container port 3000
        v
Gotenberg PDF API
        |
        | Service registration and health
        v
      Consul
```

The Nomad job runs one Gotenberg task. Nomad assigns a dynamic host port and registers the service as `gotenberg` in Consul.

## Image Version

The deployment uses:

`gotenberg/gotenberg:9.11.1`

The image is pinned to an exact version instead of using `latest`. This makes deployments more reproducible and allows upgrades to be performed deliberately.

The version was checked against the official Gotenberg release information.

## Requirements and Resource Allocation

The Nomad task is configured with the following resources:

| Resource | Configured value |
|---|---:|
| CPU | 1000 MHz |
| Memory | 1024 MB |
| Task count | 1 |

Gotenberg performs document conversion using browser and document-processing engines. CPU and memory usage depend on document size, conversion type, and concurrent requests.

The initial allocation is intended for a single-instance development and testing workload.

During the HTML-to-PDF test, Docker reported approximately:

- Memory usage: 258.3 MiB
- Memory allocation: 1 GiB
- Memory utilization: 25.23%

This is an observed measurement from one test, not a guaranteed maximum for larger documents or concurrent workloads. Resource settings should be reviewed after load testing.

## Network and Service Discovery

Gotenberg listens on container port `3000`.

Nomad maps this to a dynamic host port. During the successful test deployment, the mapping was:

`127.0.0.1:23501 -> 3000`

The host port may change after a redeployment. Retrieve the current mapping with:

```bash
nomad job allocs gotenberg
```

Consul registers the service under:

`gotenberg`

The Nomad service health check uses the Gotenberg `/health` endpoint.

## Deployment

### Validate the job

```bash
nomad job validate nomad/gotenberg.nomad.hcl
```

### Run the job

```bash
nomad job run nomad/gotenberg.nomad.hcl
```

### Check the job

```bash
nomad job status gotenberg
```

### Inspect allocations

```bash
nomad job allocs gotenberg
```

## Health Verification

Gotenberg exposes a health endpoint:

`GET /health`

Example request:

```bash
curl http://127.0.0.1:23501/health
```

The endpoint reports whether Gotenberg and its conversion engines are available.

Consul health was also verified using the Consul HTTP API:

```bash
curl -s "http://127.0.0.1:8500/v1/health/service/gotenberg?passing"
```

## Conversion Test

A sample HTML file was created at:

`test/index.html`

The conversion request was sent from the WSL host to the running Nomad allocation:

```bash
curl --fail-with-body \
  -X POST \
  -F "files=@test/index.html" \
  http://127.0.0.1:23501/forms/chromium/convert/html \
  -o test/gotenberg-test.pdf
```

The request completed successfully and generated a PDF.

The resulting file was inspected with:

```bash
file test/gotenberg-test.pdf
```

The generated document was identified as a valid PDF file.

## Service Consumers

No existing application in this repository is currently integrated with Gotenberg.

Potential future consumers include applications that generate invoices, contracts, reports, or document previews. These are possible use cases and are not claimed as completed integrations.

## Persistence

This test deployment does not configure a persistent data volume for Gotenberg.

Gotenberg processes the submitted files for the request and returns the generated result. The test PDF is saved on the host in the repository's `test/` directory.

## Security Considerations

Gotenberg should remain on a private or trusted network and should not be exposed directly to the public internet without appropriate controls.

The API processes submitted documents and may load URLs supplied in requests. Only trusted applications and users should be allowed to submit requests.

The test used sample data and did not process confidential documents.

## License

Gotenberg is released under the MIT License.

The MIT License permits use, copying, modification, and distribution, including commercial use, provided the required copyright and license notice are retained when distributing the software.

See the upstream license for the complete terms.

## Screenshots and Evidence

The following screenshots demonstrate the deployment, service health, successful PDF conversion, and resource usage.

### Consul Service Health

![Gotenberg service registered and healthy in Consul](screenshots/consul-gotenberg-health.png)

### PDF Conversion Request

The following screenshot shows the HTTP request sent to Gotenberg and the successful response.

![Gotenberg HTML-to-PDF conversion request](screenshots/gotenberg-conversion-terminal.png)

### Generated PDF

The returned PDF was opened and inspected to verify the conversion result.

![Generated PDF document](screenshots/gotenberg-conversion-result.png)

### Resource Usage

Docker resource statistics were captured during the conversion test.

![Gotenberg Docker memory and CPU usage](screenshots/gotenberg-docker-stats.png)

### Additional Test Artifacts

- Consul health response: `test/consul-gotenberg-health.json`
- Sample HTML input: `test/index.html`
- Generated PDF: `test/gotenberg-test.pdf`

## Official References

- [Gotenberg Documentation](https://gotenberg.dev/docs)
- [Gotenberg Installation and Version Pinning](https://gotenberg.dev/docs/getting-started/installation)
- [Gotenberg Conversion Routes](https://gotenberg.dev/docs/getting-started/routes)
- [Gotenberg Health Endpoint](https://gotenberg.dev/docs/system/health)
- [Gotenberg Source Repository and License](https://github.com/gotenberg/gotenberg)
- [HashiCorp Nomad Documentation](https://developer.hashicorp.com/nomad/docs)
- [HashiCorp Consul Documentation](https://developer.hashicorp.com/consul/docs)
