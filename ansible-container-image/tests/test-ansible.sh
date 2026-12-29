#!/bin/sh
set -eu

DIR="/tmp/some_directory"

echo "Run test..."

ansible-playbook /tests/test-ansible-playbook.yml -v

if [ -d "$DIR" ]; then
  echo "OK: ${DIR} was created."
else
  echo "Error: ${DIR} not found. Test failed."
  exit 1
fi
