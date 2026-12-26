# pipeline-test-container-image

Python with git, the Docker CLI, Docker Compose, flake8 and pytest for the test jobs of `common-gitlab-pipeline`.

- Read the documentation and more at https://docs.pytest.org/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/pipeline-test

## Available Docker image versions

| Docker tags          | Base image  | Content                                                 |
| -------------------- | ----------- | ------------------------------------------------------- |
| `latest`, `<Python>` | Debian slim | Python, pytest, flake8, git, Docker CLI, Docker Compose |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The Python packages are listed in `requirements.txt`, next to the `Dockerfile`. Keep it in sync with the file of `common-gitlab-pipeline`.

The image runs as root, because the test jobs work with git in a checkout that belongs to root.

## Docker run command

```bash
docker run --rm -v ${PWD}:/ws -w /ws kubenoir/pipeline-test:latest flake8 tests/
```
