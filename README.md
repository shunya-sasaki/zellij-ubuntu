# zellij-ubuntu

![Ubuntu](https://img.shields.io/badge/Ubuntu-E95420?logo=ubuntu&labelColor=gray&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&labelColor=gray&logoColor=white)
ze
Docker image for the [Zellij] web server on Ubuntu.

## 📦 Requirements

- Docker

## ⚙️ Setup

```sh
docker pull ghcr.io/shunya-sasaki/zellij-ubuntu:latest
```

## 🚀 Usage

### Run the container

#### Start the zellij web server

Run the container, mapping port 8082 for the web server:

```sh
docker run -p 8082:8082 ghcr.io/shunya-sasaki/zellij-ubuntu:latest
```

#### Create token

Run the following command to create a token for the web client:

```sh
docker run <container_name> zellij web --create-token
```

#### Access the web client

Access to the web client is protected by a token.
Use the token generated in the previous step to log in.

The server binds `0.0.0.0`, so open the web client at `https://localhost:8082`
(or `https://<host-ip>:8082` from another machine on your network).

### Run the container in Docker Compose

First, create a `compose.yaml` file with the following content:

```yaml
services:
  zellij:
    image: ghcr.io/shunya-sasaki/zellij-ubuntu:latest
    ports:
      - "8082:8082"
    volumes:
      - ./data/zellij:/home/ubuntu/.local/share/zellij:rw
      - ./config/zellij/config.kdl:/home/ubuntu/.config/zellij/config.kdl:ro # optional
      - ./config/zellij/layouts:/home/ubuntu/.config/zellij/layouts:ro       # optional
```

Then, run the container with Docker Compose:

```sh
docker compose up -d
```

After running the container, create a token.

```sh
docker compose exec zellij zellij web --create-token
```

Finally, access to the web client is protected by a token.

### Build locally

```sh
docker build --build-arg UBUNTU_VERSION=26.04 -t zellij-ubuntu .
```

| Build arg        | Default  | Description                           |
| ---------------- | -------- | ------------------------------------- |
| `UBUNTU_VERSION` | `latest` | Ubuntu base image tag (e.g. `26.04`). |
| `ZELLIJ_VERSION` | `latest` | Zellij tag (e.g. `0.44.3`).           |

## 📚 Reference

- [zellij](https://github.com/zellij-org/zellij):
  A terminal workspace with batteries included.

- [mkcert](https://github.com/FiloSottile/mkcert):
  Make locally-trusted development certificates.

- [Ubuntu (Docker Official Image)](https://hub.docker.com/_/ubuntu):
  Official minimal Ubuntu base image by Canonical.

## 📄 License

[MIT](./LICENSE)
