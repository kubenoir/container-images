# ansible-lint-container-image

ansible-lint with git for the `ansibleLint` job of `common-gitlab-pipeline`.

- Read the documentation and more at https://docs.ansible.com/projects/lint/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/ansible-lint

## Available Docker image versions

| Docker tags                | Base image | Content              |
| -------------------------- | ---------- | -------------------- |
| `latest`, `<ansible-lint>` | Alpine     | Python, ansible-lint |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The packages are pinned with their hashes in `requirements.txt`, next to the `Dockerfile`. Keep it in sync with `ci-src/scm/code_quality/ansible/requirements.txt` of `common-gitlab-pipeline`.

The image runs as root, because the lint jobs work with git in a checkout that belongs to root.

## Docker run command

```bash
docker run --rm -v ${PWD}:/ws -w /ws kubenoir/ansible-lint:latest ansible-lint
```
