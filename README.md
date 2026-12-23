# container-images

Container images published to Docker Hub under [`kubenoir`](https://hub.docker.com/u/kubenoir).

| Image | Directory | Content |
| ----- | --------- | ------- |
| [`kubenoir/ansible`](https://hub.docker.com/r/kubenoir/ansible) | [ansible-container-image](ansible-container-image) | Ansible on Alpine Linux |
| [`kubenoir/azure-cli-kubectl`](https://hub.docker.com/r/kubenoir/azure-cli-kubectl) | [azure-cli-and-kubectl-container-image](azure-cli-and-kubectl-container-image) | Azure CLI and kubectl on Ubuntu LTS |
| [`kubenoir/selenium-chrome`](https://hub.docker.com/r/kubenoir/selenium-chrome) | [selenium-chrome-container-image](selenium-chrome-container-image) | Python, Selenium, Chrome for Testing and ChromeDriver for browser tests |
| [`kubenoir/gitflow`](https://hub.docker.com/r/kubenoir/gitflow) | [gitflow-container-image](gitflow-container-image) | Alpine Linux with git and curl for the branching jobs of GitLab CI |
| [`kubenoir/cpp-lint`](https://hub.docker.com/r/kubenoir/cpp-lint) | [cpp-lint-container-image](cpp-lint-container-image) | Cppcheck and Doxygen for checking C and C++ code in CI |
| [`kubenoir/pipeline-test`](https://hub.docker.com/r/kubenoir/pipeline-test) | [pipeline-test-container-image](pipeline-test-container-image) | Python, pytest, flake8, git, Docker CLI and Docker Compose for testing CI pipelines |
| [`kubenoir/zensical`](https://hub.docker.com/r/kubenoir/zensical) | [zensical-container-image](zensical-container-image) | Zensical, a static site generator for documentation |
| [`kubenoir/djlint`](https://hub.docker.com/r/kubenoir/djlint) | [djlint-container-image](djlint-container-image) | djLint, a linter and formatter for HTML templates |
| [`kubenoir/minify`](https://hub.docker.com/r/kubenoir/minify) | [minify-container-image](minify-container-image) | minify for HTML, CSS and JavaScript files, on Node.js |
| [`kubenoir/selenium-firefox`](https://hub.docker.com/r/kubenoir/selenium-firefox) | [selenium-firefox-container-image](selenium-firefox-container-image) | Python, Selenium, Firefox ESR and geckodriver for browser tests |
| [`kubenoir/ansible-lint`](https://hub.docker.com/r/kubenoir/ansible-lint) | [ansible-lint-container-image](ansible-lint-container-image) | ansible-lint with git for checking playbooks and roles in CI |
| [`kubenoir/terragrunt-aws`](https://hub.docker.com/r/kubenoir/terragrunt-aws) | [terragrunt-aws-container-image](terragrunt-aws-container-image) | Terraform, Terragrunt, TFLint and AWS CLI with git and an SSH client |
| [`kubenoir/node-lint`](https://hub.docker.com/r/kubenoir/node-lint) | [node-lint-container-image](node-lint-container-image) | ESLint, Stylelint and html-validate for checking web code in CI |

The images run as a non-root user (UID 1000), except `gitflow`, `cpp-lint`, `ansible-lint`, `node-lint`, `pipeline-test` and `minify`: their GitLab jobs need root.
Use `docker run --user root` if root is required in the others.

All images are available for `linux/amd64` and `linux/arm64`.

## CI

The [workflow](.github/workflows/docker-images.yml) runs on pull requests, on `main`, every Monday and by hand. For each image it:

1. builds and tests it on an amd64 and on an arm64 runner,
2. scans it with Trivy,
3. on `main`, pushes both architectures under the `latest` and the version tag.

The version comes from the `ARG` values in the Dockerfile. The images of one architecture have the technical tags `build-amd64` and `build-arm64`: do not use them.

**The weekly run** rebuilds everything from the current base images and upgrades their packages, so security fixes get in without a commit.
The version tags are overwritten by it; pin an image by digest if it must not change.
GitHub disables the schedule of a public repository after 60 days without activity; turn it on again on the Actions page.

**The scan** lists every HIGH and CRITICAL vulnerability in the summary of the job. A CRITICAL one that has a fix stops the push of that image.
Exceptions go into a `.trivyignore` file next to the Dockerfile, with the reason in a comment.

Required repository secret: `DOCKER_PASSWORD`, a Docker Hub access token of the `kubenoir` account with read and write permission.

### Descriptions on Docker Hub

The [descriptions workflow](.github/workflows/descriptions.yml) writes the README of each image to Docker Hub when one changes on `main`.
The short description is the "Content" column of the table above (at most 100 bytes). See the result before a push with `scripts/update_descriptions.py --dry-run <directory>`.

Required repository secret: `DOCKERHUB_DESCRIPTION_TOKEN`, a second access token with read, write and delete permission, which Docker Hub needs for this.

## Version updates

Renovate opens the pull requests, with the settings in [`renovate.json`](renovate.json). It needs the [Renovate GitHub App](https://github.com/apps/renovate) on this repository.

- A new `ARG <NAME>_VERSION` needs a `# renovate:` comment above it, like the others have.
- Terraform, Terragrunt, TFLint, the AWS CLI and geckodriver are pinned with checksums too. Renovate raises only the version, so the build fails until you run
  `scripts/update-checksums.sh` on the branch of the pull request and commit the result.
- The files of `node-lint`, `ansible-lint` and `pipeline-test` are copies from common-gitlab-pipeline: update both repositories together.
- After a new Ubuntu release change `suite=` in the comment of the Azure CLI by hand.
