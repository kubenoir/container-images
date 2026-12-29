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

## Build

Every version of an image has its own directory, `<image>/<version>`, with the `Dockerfile` and a short `Makefile`. The common rules are in [mk](mk).
The tests and the README are shared by the versions of an image. GNU Make, Docker with Buildx and Bash are needed.

```bash
make -C djlint-container-image/1.54.11 test
```

| Target | What it does |
| ------ | ------------ |
| `build` (default) | builds the image for the architecture of this machine |
| `test` | `build`, then runs the test in the image |
| `scan` | `build`, then scans the image with Trivy |
| `push` | `test` and `scan` for amd64 and arm64, then uploads both to Docker Hub |
| `clean_images` | removes the local images that `build` made |

- Run a target in the directory of a version, of an image (all of its versions) or of the repository (all images).
- `ARCH=arm64` builds for the other architecture, with emulation: on Linux it needs QEMU (`qemu-user-static` and `binfmt-support`).
- `scan` keeps the database of Trivy in the Docker volume `container-images-trivy`. Do not run two scans at the same time.
- `push` needs `docker login` with the `kubenoir` account. It **overwrites the published tags**, `latest` too if it is the newest version, so use it from an up-to-date `main`.
  `registry=<host>/<path>` uploads to another registry: `make push registry=localhost:5000/kubenoir`.

### New version

The name of the directory is the tag, and `make test` fails if the `Dockerfile` has another version. For Renovate the [workflow](#handling-a-pull-request-of-renovate) does this. After a change of the version by hand, in the newest `Dockerfile`, run one of these and commit the result:

```bash
scripts/new-version.sh djlint-container-image
scripts/new-version.sh --replace djlint-container-image
```

The first one keeps the old version too: it is still built every week, but Renovate does not update it any more.
The second one renames the directory, so the old version is not built again. Its tag stays on Docker Hub in both cases.

Alpine and Debian delete the old builds of their packages, so an old version of `ansible`, `cpp-lint` or `gitflow` stops building after a while: delete its directory then.

## CI

The [workflow](.github/workflows/docker-images.yml) runs on pull requests, on `main`, every Monday and by hand. It finds the versions by their directories, and uses the same `make` targets.

| Change | What is built |
| ------ | ------------- |
| Files of a version | that version |
| `tests` or `Makefile` of an image | all versions of the image |
| `mk`, the main `Makefile`, the scan or the workflow | everything |
| Only READMEs or other files | nothing |
| None: the weekly or a manual run | everything |

If a run on `main` fails, run its failed jobs again: the next commit does not build that image, only the weekly run does.

For each version it:

1. builds and tests it on an amd64 and on an arm64 runner,
2. scans it with Trivy,
3. on `main`, pushes both architectures under the version tag, and the newest version under `latest` too.

The images of one architecture have technical tags, `build-<version>-amd64` and `build-<version>-arm64`: do not use them.

**The weekly run** rebuilds everything from the current base images and upgrades their packages, so security fixes get in without a commit.
The version tags are overwritten by it; pin an image by digest if it must not change.
GitHub disables the schedule of a public repository after 60 days without activity; turn it on again on the Actions page.

**The scan** lists every HIGH and CRITICAL vulnerability in the summary of the job. A CRITICAL one that has a fix stops the push of that image.
Exceptions go into a `.trivyignore` file next to the Dockerfile, with the reason in a comment.

Required repository secret: `DOCKER_PASSWORD`, a Docker Hub access token of the `kubenoir` account with read and write permission.

### Checks of the repository

The [CI workflow](.github/workflows/ci.yml) runs on pull requests, on `main` and on `develop`. It runs `scripts/lint.sh` (scripts, workflows, data files, relative links and the descriptions below) and looks for secrets in the history with gitleaks.
It builds no image and needs no secret. The tools are pinned with checksums in [`.github/install_tools.sh`](.github/install_tools.sh); Renovate does not update them.

### Descriptions on Docker Hub

The [descriptions workflow](.github/workflows/descriptions.yml) writes the README of each image to Docker Hub when one changes on `main`.
The short description is the "Content" column of the table above (at most 100 bytes). See the result before a push with `scripts/update_descriptions.py --dry-run <directory>`.

Required repository secret: `DOCKERHUB_DESCRIPTION_TOKEN`, a second access token with read, write and delete permission, which Docker Hub needs for this.

## Version updates

Renovate opens the pull requests, with the settings in [`renovate.json`](renovate.json). It needs the [Renovate GitHub App](https://github.com/apps/renovate) on this repository.
It waits 3 days after a release, except for the Alpine packages, so a new version does not appear at once. Nothing is merged automatically.

### Handling a pull request of Renovate

Merge it when its checks are green: the workflow on `main` publishes the image.

Renovate raises only the version numbers. The [Renovate workflow](.github/workflows/renovate.yml) completes the pull request with a second commit:

- if the version of the image changed, it renames the directory to the new version (`scripts/new-version.sh --replace`),
- if a tool that is pinned with a checksum changed, it updates the checksums (`scripts/update-checksums.sh`).

The first checks can fail until this commit arrives. After it they start again.

| Problem | What to do |
| ------- | ---------- |
| The Renovate workflow fails with `the vendor published` another checksum | Do not merge it: the download is not the file that the vendor released. |
| The Renovate workflow fails at the push | Renovate changed the branch in the meantime, and the next run completes it; or the deploy key is missing or wrong (see below). |
| Another check fails | Read the log of the job. If the new version cannot be used yet, for example because a plugin does not support it, leave the pull request open. If you close it, Renovate does not offer that version again; after closing a major update, it does not offer that major version. |

AWS publishes no checksum of the AWS CLI, only a PGP signature, which is not checked: there the download is trusted.

**To keep the old version too,** restore its directory on the branch of the pull request, and add it to `matchFileNames` of the "Frozen versions" rule in `renovate.json`, for example as `"djlint-container-image/1.54.11/**"`:

```bash
git fetch && git switch renovate/djlint-1.x
git restore --source origin/main -- djlint-container-image/1.54.11
```

**Without the workflow** the same can be done by hand on the branch: run the two scripts, then `make -C <directory of the image> test`, commit and push.

### Deploy key of the Renovate workflow

The workflow pushes with a deploy key, because the push of its own token would not start the checks without an approval. The key can write only this repository, and it does not expire.

1. Create a key pair without a passphrase:

   ```bash
   ssh-keygen -t ed25519 -N "" -C "renovate workflow" -f ~/renovate-deploy-key
   ```

2. **Settings > Deploy keys > Add deploy key:** the content of `~/renovate-deploy-key.pub`, with **Allow write access**.
3. **Settings > Secrets and variables > Actions > New repository secret:** `RENOVATE_DEPLOY_KEY`, with the whole content of `~/renovate-deploy-key`.
4. Delete both files. To replace the key, delete it on the Deploy keys page and repeat the steps.

### Rules

- A new `ARG <NAME>_VERSION` needs a `# renovate:` comment above it, like the others have.
- Terraform, Terragrunt, TFLint, the AWS CLI and geckodriver are pinned with checksums too. After a change by hand run `scripts/update-checksums.sh`.
- The files of `node-lint`, `ansible-lint` and `pipeline-test` are copies from common-gitlab-pipeline: update both repositories together.
- After a new Ubuntu release change `suite=` in the comment of the Azure CLI by hand.
