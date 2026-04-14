#!/bin/bash

# Build script for Teams Draw.io Viewer Docker Image
# Platform: AMD64 (linux/amd64)

set -e

# Configuration
IMAGE_NAME="teams-drawio-viewer"
IMAGE_TAG="latest"
PLATFORM="linux/amd64"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Building Docker image for AMD64 platform...${NC}"
echo "Image: ${IMAGE_NAME}:${IMAGE_TAG}"
echo "Platform: ${PLATFORM}"
echo ""

# Build the image
docker build \
  --platform ${PLATFORM} \
  -f deploy/dockerFiles/Dockerfile \
  -t ${IMAGE_NAME}:${IMAGE_TAG} \
  .

echo ""
echo -e "${GREEN}Build completed successfully!${NC}"
echo ""
echo "Image details:"
docker images ${IMAGE_NAME}:${IMAGE_TAG}
