# Gotenberg Research Notes

## What Gotenberg Does

Gotenberg is a Docker-based HTTP API for document-to-PDF conversion and PDF processing.

It can convert:
- HTML and web pages using Chromium
- Office documents using LibreOffice
- Existing PDF files through its PDF processing routes

It can also perform PDF operations such as merging, splitting, stamping, and validating documents.

## Runtime and Port

Gotenberg runs inside a Docker container and exposes its HTTP API on port `3000` by default.

The Nomad job uses container port `3000` and a dynamic host port.

## Health Check

The documented health endpoint is:

`GET /health`

It reports the availability of Gotenberg and its engines. This endpoint is suitable for service health checks and load-balancer probes.

## Version Pinning

The deployment uses:

`gotenberg/gotenberg:9.11.1`

An exact image version was selected instead of the floating `latest` tag to improve reproducibility and make upgrades deliberate.

## Resource Considerations

The initial Nomad task allocation is:

- CPU: 1000 MHz
- Memory: 1024 MB

The allocation was tested with a sample HTML conversion. Docker reported approximately 258.3 MiB of memory usage during the observed test.

This measurement is workload-specific. Larger documents, office conversions, and concurrent requests may require additional resources.

## Security

Gotenberg should be deployed behind a firewall or on a trusted internal network.

The API accepts documents and can load URLs supplied by request callers. Access should therefore be restricted to trusted services and users.

## License

The upstream project uses the MIT License. The license permits internal and commercial use, subject to its terms and preservation of the required copyright and license notice when distributing copies.

## Official Sources

1. Gotenberg documentation: https://gotenberg.dev/docs
2. Installation, Docker, and image pinning: https://gotenberg.dev/docs/getting-started/installation
3. Gotenberg routes: https://gotenberg.dev/docs/getting-started/routes
4. Health endpoint: https://gotenberg.dev/docs/system/health
5. Upstream source and license: https://github.com/gotenberg/gotenberg
