#!/usr/bin/env bash
# deploy.sh — pulls the built image from Docker Hub and (re)deploys it on this server
# Usage: ./deploy.sh <full-image-name:tag>
#   e.g. ./deploy.sh myuser/devops-build-dev:latest
#   e.g. ./deploy.sh myuser/devops-build-prod:v1.2
set -euo pipefail

IMAGE="${1:?Usage: ./deploy.sh <dockerhub-image:tag>}"
CONTAINER_NAME="devops-build-app"
PORT=80

echo ">> Pulling image: ${IMAGE}"
docker pull "${IMAGE}"

if [ "$(docker ps -aq -f name=^${CONTAINER_NAME}$)" ]; then
  echo ">> Removing existing container: ${CONTAINER_NAME}"
  docker rm -f "${CONTAINER_NAME}"
fi

echo ">> Starting new container on port ${PORT}"
docker run -d \
  --name "${CONTAINER_NAME}" \
  --restart unless-stopped \
  -p ${PORT}:80 \
  "${IMAGE}"

echo ">> Deployed. Verifying container health..."
sleep 3
docker ps --filter "name=${CONTAINER_NAME}"
echo ">> Done. App should be live on http://<server-ip>:${PORT}/"