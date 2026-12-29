# minify-container-image

Minify is a minifier for HTML, CSS and JavaScript files.

- Read the documentation and more at https://github.com/coderaiser/minify
- Open Docker Hub at https://hub.docker.com/r/kubenoir/minify

## Available Docker image versions

| Docker tags          | Base image | Content         |
| -------------------- | ---------- | --------------- |
| `latest`, `<minify>` | Alpine     | Node.js, minify |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as root, because the website jobs rewrite files and artifacts that belong to root.

## Docker run command

```bash
docker run --rm -v ${PWD}:/ws -w /ws kubenoir/minify:latest minify index.html
```
