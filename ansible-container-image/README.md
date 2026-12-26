# ansible-container-image

Ansible is an IT automation tool for configuration management, application deployment, cloud provisioning and rolling updates.

- Read the documentation and more at https://docs.ansible.com/ansible/latest/index.html
- Open Docker Hub at https://hub.docker.com/r/kubenoir/ansible

## Available Docker image versions

| Docker tags           | Base image | Content |
| --------------------- | ---------- | ------- |
| `latest`, `<Ansible>` | Alpine     | Ansible |

The image is available for `linux/amd64` and `linux/arm64`. The versions are the `FROM` and `ARG` values of the `Dockerfile` in the directory of the version.

The image runs as a non-root user (UID 1000). Use `docker run --user root` if root is required.

## Docker run command

```bash
docker run --rm -it -v ${PWD}:/ws -w /ws kubenoir/ansible:latest ansible-playbook playbook.yml
```
