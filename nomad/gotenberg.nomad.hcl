job "gotenberg" {
  datacenters = ["dc1"]
  type        = "service"

  group "gotenberg" {
    count = 1

    network {
      mode = "bridge"

      port "http" {
        to = 3000
      }
    }

    service {
      name     = "gotenberg"
      provider = "consul"
      port     = "http"

      tags = [
        "pdf",
        "document-conversion",
        "http"
      ]

      check {
        name     = "gotenberg-http-health"
        type     = "http"
        path     = "/health"
        interval = "15s"
        timeout  = "5s"
      }
    }

    task "gotenberg" {
      driver = "docker"

      shutdown_delay = "5s"

      config {
        image = "gotenberg/gotenberg:9.11.1"
        ports = ["http"]
      }

      resources {
        cpu        = 1000
        memory     = 1024
        
      }
    }
  }
}
