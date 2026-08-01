#!/usr/bin/env bash
# build.sh — builds the Docker image for this app
# Usage:
#   ./build.sh dev  <tag>     -> builds & tags for the DEV Docker Hub repo
#   ./build.sh prod <tag>     -> builds & tags for the PROD Docker Hub repo
set -euo pipefail

DOCKERHUB_USERNAME="${DOCKERHUB_USERNAME:?Set DOCKERHUB_USERNAME env var}"
ENVIRONMENT="${1:-dev}"          # dev | prod
TAG="${2:-latest}"

if [[ "$ENVIRONMENT" != "dev" && "$ENVIRONMENT" != "prod" ]]; then
  echo "First argument must be 'dev' or 'prod'"
  exit 1
fi

IMAGE_NAME="${DOCKERHUB_USERNAME}/devops-build-${ENVIRONMENT}"
FULL_TAG="${IMAGE_NAME}:${TAG}"

echo ">> Building image: ${FULL_TAG}"
docker build -t "${FULL_TAG}" .

echo ">> Tagging as latest"
docker tag "${FULL_TAG}" "${IMAGE_NAME}:latest"

echo ">> Build complete: ${FULL_TAG}"