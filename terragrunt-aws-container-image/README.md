# terragrunt-aws-container-image

Terraform, Terragrunt, TFLint and the AWS CLI, with git and an SSH client for the module sources.

- Read the documentation and more at https://docs.terragrunt.com/
- Read the documentation and more at https://developer.hashicorp.com/terraform/docs
- Read the documentation and more at https://docs.aws.amazon.com/cli/
- Open Docker Hub at https://hub.docker.com/r/kubenoir/terragrunt-aws

## Available Docker image versions

| Docker tags                                    | Base image  | Content                                |
| ---------------------------------------------- | ----------- | -------------------------------------- |
| `latest`, `<Terraform>-terragrunt<Terragrunt>` | Debian slim | Terraform, Terragrunt, TFLint, AWS CLI |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image has no credentials. Mount the AWS configuration read-only or pass the `AWS_*` variables at run time, never bake them into an image.

The image runs as a non-root user (UID 1000). Use `docker run --user root` if root is required.

## Docker run command

```bash
docker run --rm -it -v ${PWD}:/ws -v ${HOME}/.aws:/home/terragrunt/.aws:ro -w /ws -e AWS_PROFILE kubenoir/terragrunt-aws:latest terragrunt run -- plan
```
