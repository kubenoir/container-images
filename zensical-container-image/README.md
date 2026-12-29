# zensical-container-image

Zensical is a static site generator for documentation.

- Read the documentation and more at https://zensical.org/docs/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/zensical

## Available Docker image versions

| Docker tags            | Base image | Content          |
| ---------------------- | ---------- | ---------------- |
| `latest`, `<Zensical>` | Alpine     | Python, Zensical |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as a non-root user (UID 1000). Use `docker run --user root` if root is required.

## Docker run command

```bash
docker run --rm -v ${PWD}:/ws -w /ws kubenoir/zensical:latest zensical build
```
