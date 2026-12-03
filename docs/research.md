# Gotenberg Research Notes

## 1. What Gotenberg Does

Gotenberg is a Docker-based HTTP API for document conversion and PDF processing. It allows applications to submit documents through HTTP requests and receive generated PDFs.

Its main conversion capabilities include:

- HTML and web pages converted to PDF using Chromium.
- Office documents converted to PDF using LibreOffice.
- PDF processing operations such as merging, splitting, stamping, and signing.

Gotenberg is useful for applications that need to generate PDFs without implementing document-conversion logic themselves.

Official documentation: [Gotenberg Documentation](https://gotenberg.dev/docs)

## 2. Runtime Requirements and Networking

Gotenberg runs as a Docker container and exposes its HTTP API on port `3000` by default.

The Nomad deployment uses:

| Requirement | Configuration | Reason |
|---|---|---|
| Container runtime | Docker | Gotenberg is distributed as a Docker image |
| Container port | `3000` | Default Gotenberg HTTP API port |
| Host port | Dynamic | Nomad assigns the host port to avoid a fixed-port dependency |
| Task count | `1` | A single instance is sufficient for this standalone lab |
| Service discovery | Consul | Allows services to discover the registered Gotenberg service |
| Health endpoint | `/health` | Used to check API and engine availability |

During the successful test deployment, the host mapping was:

`127.0.0.1:23501 -> 3000`

The dynamic host port can change after redeployment. The current allocation should be checked through Nomad rather than assuming this port remains fixed.

Official references:

- [Gotenberg Installation](https://gotenberg.dev/docs/getting-started/installation)
- [Gotenberg Routes](https://gotenberg.dev/docs/getting-started/routes)
- [Gotenberg Health Endpoint](https://gotenberg.dev/docs/system/health)

## 3. Image Version Selection

The deployment uses:

`gotenberg/gotenberg:9.11.1`

The image is pinned to an exact release instead of using the floating `latest` tag.

Pinning an exact version improves deployment reproducibility and makes upgrades deliberate. It also makes it easier to identify which version was tested and to roll back to a known version if a later upgrade causes problems.

The selected release was checked against the official project release information.

Official source: [Gotenberg 9.11.1 Release](https://github.com/gotenberg/gotenberg/releases/tag/9.11.1)

## 4. Resource Allocation and Measurement

The Nomad task is configured with:

| Resource | Configured value | Reason |
|---|---:|---|
| CPU | 1000 MHz | Initial allocation for a single-instance development and testing workload |
| Memory | 1024 MB | Provides memory for the API and its document-conversion engines during the test |
| Task count | 1 | Keeps the standalone deployment simple |

Document conversion can consume different amounts of CPU and memory depending on document size, conversion engine, and concurrent requests. These values are initial lab settings and should be reviewed after representative load testing.

### Memory measurement

During the HTML-to-PDF conversion test, Docker reported approximately:

- Memory usage: **258.3 MiB**
- Memory allocation: **1 GiB**
- Memory utilization: **25.23%**

This is the observed memory usage during one conversion. It is not a guaranteed maximum for larger documents or concurrent workloads.

The measurement was captured using Docker resource statistics and saved in:

`screenshots/gotenberg-docker-stats.png`

## 5. Health and Service Discovery

Gotenberg provides a health endpoint:

`GET /health`

The endpoint is used by the Nomad service check to verify that Gotenberg is available.

The service is registered in Consul under:

`gotenberg`

Consul health was verified using the Consul HTTP API. The response is saved in:

`test/consul-gotenberg-health.json`

The corresponding screenshot is:

`screenshots/consul-gotenberg-health.png`

## 6. Conversion Test

A sample HTML document was created at:

`test/index.html`

The conversion request was sent from the WSL host to the running Nomad allocation. This demonstrates that the API answered a real request from a host outside the container.

The request used the Chromium HTML conversion route:

`POST /forms/chromium/convert/html`

The generated PDF was saved as:

`test/gotenberg-test.pdf`

The PDF was inspected and identified as a valid PDF file.

Evidence includes:

- `screenshots/gotenberg-conversion-terminal.png`
- `screenshots/gotenberg-conversion-result.png`
- `test/gotenberg-test.pdf`

Official reference: [Convert HTML to PDF](https://gotenberg.dev/docs/getting-started/first-pdf)

## 7. Potential Service Consumers

No existing application in this standalone repository was identified as currently calling Gotenberg.

Potential future consumers are applications that need to generate documents, such as:

- A booking or rental application generating booking confirmations or rental contracts.
- An application generating invoices or reports.
- A document-management service generating PDF previews.

These are possible use cases only. They were not implemented or tested as integrations in this project.

## 8. Security Considerations

Gotenberg should be deployed on a trusted internal network and should not be exposed directly to the public internet without appropriate security controls.

The API processes submitted documents and may load URLs supplied by request callers. Access should therefore be restricted to trusted services and users.

The test used sample data and did not process confidential documents.

Official reference: [Gotenberg Installation and Security Guidance](https://gotenberg.dev/docs/getting-started/installation)

## 9. License and Internal Use

Gotenberg is distributed under the **MIT License**.

The MIT License permits use, copying, modification, merging, publishing, distribution, sublicensing, and selling copies of the software. It also permits commercial and internal organizational use.

The license does not require an organization to publish its source code merely because it uses Gotenberg internally. When distributing copies or substantial portions of the software, the required copyright and license notice must be included.

The software is provided without warranty, as stated in the license.

Official license: [Gotenberg MIT License](https://github.com/gotenberg/gotenberg/blob/main/LICENSE)

## 10. Official Sources

1. [Gotenberg Documentation](https://gotenberg.dev/docs)
2. [Installation and Image Versioning](https://gotenberg.dev/docs/getting-started/installation)
3. [Gotenberg Routes](https://gotenberg.dev/docs/getting-started/routes)
4. [Health Endpoint](https://gotenberg.dev/docs/system/health)
5. [HTML-to-PDF Conversion](https://gotenberg.dev/docs/getting-started/first-pdf)
6. [Gotenberg 9.11.1 Release](https://github.com/gotenberg/gotenberg/releases/tag/9.11.1)
7. [Gotenberg MIT License](https://github.com/gotenberg/gotenberg/blob/main/LICENSE)
8. [Nomad Documentation](https://developer.hashicorp.com/nomad/docs)
9. [Consul Documentation](https://developer.hashicorp.com/consul/docs)