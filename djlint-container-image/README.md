# djlint-container-image

djLint is a linter and formatter for HTML templates.

- Read the documentation and more at https://djlint.com/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/djlint

## Available Docker image versions

| Docker tags          | Base image  | Content        |
| -------------------- | ----------- | -------------- |
| `latest`, `<djLint>` | Debian slim | Python, djLint |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as a non-root user (UID 1000). Use `docker run --user root` if root is required.

## Docker run command

```bash
docker run --rm -v ${PWD}:/ws -w /ws kubenoir/djlint:latest djlint .
```
