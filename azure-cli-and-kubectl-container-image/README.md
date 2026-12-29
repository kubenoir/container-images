# azure-cli-and-kubectl-container-image

The Azure CLI and kubectl for managing Azure resources and Kubernetes clusters, such as AKS.

- Read the documentation and more at https://kubernetes.io/docs/reference/kubectl/
- Read the documentation and more at https://learn.microsoft.com/en-us/cli/azure/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/azure-cli-kubectl

## Available Docker image versions

| Docker tags                                | Base image | Content            |
| ------------------------------------------ | ---------- | ------------------ |
| `latest`, `az<Azure CLI>-kubectl<kubectl>` | Ubuntu     | Azure CLI, kubectl |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as a non-root user (UID 1000). Use `docker run --user root` if root is required.

## Docker run command

```bash
docker run --rm -it kubenoir/azure-cli-kubectl:latest
```
