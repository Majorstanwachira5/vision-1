#!/bin/bash

# BioVision Vision Service - Docker Build and Push Script
# Usage: ./build-and-push.sh [environment] [registry_url]

set -e

# Configuration
SERVICE_NAME="biovision-vision-service"
VERSION=${VERSION:-$(date +%Y%m%d_%H%M%S)}
ENVIRONMENT=${1:-development}
REGISTRY_URL=${2:-"registry.webmasters.co.ke/biovision"}
IMAGE_NAME="${REGISTRY_URL}/${SERVICE_NAME}"

echo "🏗️  Building ${SERVICE_NAME} for ${ENVIRONMENT} environment..."
echo "📦 Image: ${IMAGE_NAME}:${VERSION}"
echo "📦 Latest: ${IMAGE_NAME}:latest"

# Build the image
if [ "$ENVIRONMENT" = "production" ]; then
    echo "🔨 Building production image..."
    docker build \
        --target production \
        -t "${IMAGE_NAME}:${VERSION}" \
        -t "${IMAGE_NAME}:latest" \
        -f docker/Dockerfile \
        --build-arg NODE_ENV=production \
        .
else
    echo "🔨 Building development image..."
    docker build \
        --target development \
        -t "${IMAGE_NAME}:${VERSION}-dev" \
        -t "${IMAGE_NAME}:dev" \
        -f docker/Dockerfile \
        --build-arg NODE_ENV=development \
        .
fi

echo "✅ Build completed successfully!"

# Push to registry if registry URL is provided
if [ -n "$REGISTRY_URL" ]; then
    echo "📤 Pushing images to registry..."
    
    # Login to registry (you might need to configure this)
    echo "🔐 Please ensure you're logged into the registry: $REGISTRY_URL"
    
    if [ "$ENVIRONMENT" = "production" ]; then
        docker push "${IMAGE_NAME}:${VERSION}"
        docker push "${IMAGE_NAME}:latest"
        echo "✅ Production images pushed successfully!"
    else
        docker push "${IMAGE_NAME}:${VERSION}-dev"
        docker push "${IMAGE_NAME}:dev"
        echo "✅ Development images pushed successfully!"
    fi
else
    echo "ℹ️  No registry URL provided. Images built locally only."
fi

# Display image information
echo "📊 Image Information:"
if [ "$ENVIRONMENT" = "production" ]; then
    docker images | grep "${SERVICE_NAME}" | grep -E "(${VERSION}|latest)" || true
else
    docker images | grep "${SERVICE_NAME}" | grep -E "(${VERSION}-dev|dev)" || true
fi

echo "🎉 Docker build and push completed!"

# Usage examples
echo ""
echo "📚 Usage Examples:"
echo "  Development: ./build-and-push.sh development"
echo "  Production:  ./build-and-push.sh production registry.webmasters.co.ke/biovision"
echo "  With Docker Compose:"
echo "    Development: docker-compose -f docker/docker-compose.yml up --build"
echo "    Production:  docker-compose -f docker/docker-compose.prod.yml up --build"