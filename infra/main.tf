terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.9.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

resource "docker_network" "lab" {
  name = "pa3-net"
}

resource "docker_volume" "out" {
  name = "pa3-out"
}

data "docker_image" "app" {
  name = "net2008-pa3:1.0"
}

resource "docker_image" "debian" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

resource "docker_container" "app" {
  name     = "pa3-app"
  image    = data.docker_image.app.id
  command  = ["/data/access.log", "/out"]
  must_run = false
  attach   = true

  networks_advanced {
    name = docker_network.lab.name
  }

  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.out.name
    container_path = "/out"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

resource "docker_container" "report" {
  name    = "pa3-report"
  image   = docker_image.debian.image_id
  command = ["sleep", "infinity"]

  depends_on = [docker_container.app]

  networks_advanced {
    name = docker_network.lab.name
  }

  volumes {
    volume_name    = docker_volume.out.name
    container_path = "/out"
  }

  ports {
    internal = 80
    external = var.report_port
    ip       = "127.0.0.1"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}
