# cpp-lint-container-image

Cppcheck and Doxygen for the `cppLint` job of `common-gitlab-pipeline`.

- Read the documentation and more at https://cppcheck.sourceforge.io/
- Read the documentation and more at https://www.doxygen.nl/manual/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/cpp-lint

## Available Docker image versions

| Docker tags                             | Base image | Content           |
| --------------------------------------- | ---------- | ----------------- |
| `latest`, `<Cppcheck>-doxygen<Doxygen>` | Alpine     | Cppcheck, Doxygen |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as root, because the pipeline scripts work with git in a checkout that belongs to root.

## Docker run command

```bash
docker run --rm -v ${PWD}:/ws -w /ws kubenoir/cpp-lint:latest cppcheck .
```
