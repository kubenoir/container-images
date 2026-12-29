#!/bin/sh
set -eu

echo "Run test..."

git --version
ansible-lint --version

cd "$(mktemp -d)"
cat > good.yml <<'YAML'
---
- name: Test playbook
  hosts: localhost
  tasks:
    - name: Print a message
      ansible.builtin.debug:
        msg: "Test"
YAML
cat > bad.yml <<'YAML'
---
- hosts: localhost
  tasks:
    - shell: echo test
YAML

ansible-lint --offline good.yml

if ansible-lint --offline bad.yml; then
  echo "Error: ansible-lint accepted a bad playbook. Test failed."
  exit 1
fi

echo "OK: ansible-lint is working."
