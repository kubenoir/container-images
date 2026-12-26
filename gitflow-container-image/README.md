# gitflow-container-image

Alpine with git and curl for the GitFlow, GitHub Flow, GitLab Flow and customScripts jobs of `common-gitlab-pipeline`.

- Read the documentation and more at https://git-scm.com/docs
- Open Docker Hub at https://hub.docker.com/r/kubenoir/gitflow

## Available Docker image versions

| Docker tags       | Base image | Content |
| ----------------- | ---------- | ------- |
| `latest`, `<git>` | Alpine     | git     |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as root, because the pipeline jobs call `apk add` in it.

## Docker run command

```bash
docker run --rm -it -v ${PWD}:/ws -w /ws kubenoir/gitflow:latest sh
```
