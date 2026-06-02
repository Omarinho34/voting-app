packer {
  required_plugins {
    docker = {
      source  = "github.com/hashicorp/docker"
      version = "~> 1"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = "~> 1"
    }
  }
}

source "docker" "voting_app" {
  image  = "python:3.13"
  commit = true

  changes = [
    "WORKDIR /app",
    "ENV REDIS=azure-vote-dbcache",
    "EXPOSE 80",
    "CMD [\"python\", \"main.py\"]",
  ]
}

build {
  name    = "voting-app"
  sources = ["source.docker.voting_app"]

  provisioner "shell" {
    inline = [
      "apt-get update",
      "apt-get install -y sudo",
    ]
  }

  provisioner "ansible" {
    playbook_file = "./playbook.yml"
  }

  post-processor "docker-tag" {
    repository = "voting-app"
    tags       = ["latest"]
  }
}
