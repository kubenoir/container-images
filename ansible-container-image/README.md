# ansible-container-image

Ansible Dockerfile and Containerfile for trusted automated system build.

Ansible is a simple IT automation tool. It handles configuration-management, application deployment, cloud provisioning zero downtime rolling updates.

- Read the documentation and more at https://docs.ansible.com/ansible/latest/index.html
- Open Docker Hub at https://hub.docker.com/r/kubenoir/ansible

## Available Docker image versions

The following Ansible Docker images are as small as possible and only contain Ansible itself.

| Docker tags           | Base image | Content |
| --------------------- | ---------- | ------- |
| `latest`, `<Ansible>` | Alpine     | Ansible |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the [Dockerfile](Dockerfile).

## Docker run command

```bash
docker run --rm -it -v ${PWD}:/ws -w /ws kubenoir/ansible:latest ansible-playbook playbook.yml
```
