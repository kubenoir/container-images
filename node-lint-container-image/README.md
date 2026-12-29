# node-lint-container-image

ESLint, Stylelint and html-validate with git for the `nodeLint` and `webLint` jobs of `common-gitlab-pipeline`.

- Read the documentation and more at https://eslint.org/docs/latest/
- Read the documentation and more at https://stylelint.io/
- Read the documentation and more at https://html-validate.org/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/node-lint

## Available Docker image versions

| Docker tags          | Base image | Content                                   |
| -------------------- | ---------- | ----------------------------------------- |
| `latest`, `<ESLint>` | Alpine     | Node.js, ESLint, Stylelint, html-validate |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The packages are in `/opt/node-lint/node` and `/opt/node-lint/web`. Keep the `package.json` and `package-lock.json` files of `node` and `web`, next to the `Dockerfile`, in sync with `ci-src/scm/code_quality` of `common-gitlab-pipeline`.

The image runs as root, because the lint jobs work with git in a checkout that belongs to root.

## Docker run command

```bash
docker run --rm -v ${PWD}:/ws -w /ws kubenoir/node-lint:latest eslint .
```
