#!/bin/bash
set -euo pipefail

echo "Run test..."

az version
kubectl version --client

echo "OK: az and kubectl are working."
