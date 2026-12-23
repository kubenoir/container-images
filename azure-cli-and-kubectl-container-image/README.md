# azure-cli-and-kubectl-container-image

- Read the documentation and more at https://kubernetes.io/docs/setup/
- Read the documentation and more at https://docs.microsoft.com/en-GB/cli/azure/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/azure-cli-kubectl

## Available Docker image versions

| Docker tags                                | Base image | Content            |
| ------------------------------------------ | ---------- | ------------------ |
| `latest`, `az<Azure CLI>-kubectl<kubectl>` | Ubuntu     | Azure CLI, kubectl |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the [Dockerfile](Dockerfile).

## Docker run command

```bash
docker run --rm -it kubenoir/azure-cli-kubectl:latest
```
