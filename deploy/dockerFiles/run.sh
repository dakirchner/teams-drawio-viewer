#!/bin/bash

# Run script for Teams Draw.io Viewer Docker Container

set -e

# Configuration
IMAGE_NAME="teams-drawio-viewer"
IMAGE_TAG="latest"
CONTAINER_NAME="teams-drawio-viewer"
HOST_PORT="8080"
CONTAINER_PORT="80"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if container already exists
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo -e "${YELLOW}Container '${CONTAINER_NAME}' already exists. Removing...${NC}"
    docker rm -f ${CONTAINER_NAME}
fi

echo -e "${BLUE}Starting Teams Draw.io Viewer container...${NC}"
echo "Image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo "Container name: ${CONTAINER_NAME}"
echo "Port mapping: ${HOST_PORT}:${CONTAINER_PORT}"
echo ""

# Run the container
docker run -d \
  --name ${CONTAINER_NAME} \
  --platform linux/amd64 \
  -p ${HOST_PORT}:${CONTAINER_PORT} \
  --restart unless-stopped \
  ${IMAGE_NAME}:${IMAGE_TAG}

echo ""
echo -e "${GREEN}Container started successfully!${NC}"
echo ""
echo "Access the application at: http://localhost:${HOST_PORT}"
echo ""
echo "Useful commands:"
echo "  View logs:        docker logs ${CONTAINER_NAME}"
echo "  Follow logs:      docker logs -f ${CONTAINER_NAME}"
echo "  Stop container:   docker stop ${CONTAINER_NAME}"
echo "  Start container:  docker start ${CONTAINER_NAME}"
echo "  Remove container: docker rm -f ${CONTAINER_NAME}"
echo ""
echo "Container status:"
docker ps --filter "name=${CONTAINER_NAME}"
