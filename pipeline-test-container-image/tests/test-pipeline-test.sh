#!/bin/sh
set -eu

echo "Run test..."

git --version
docker --version
docker-compose version
flake8 --version
pytest --version
python3 -c "import docker, playwright, requests, testinfra, yaml"

echo "OK: the test tools of common-gitlab-pipeline are working."
