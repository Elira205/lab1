#!/bin/bash

# Configuration
IMAGE_NAME="arithmetic-api"
DOCKERHUB_USERNAME=""  # Add your Docker Hub username here
VERSION="1.0.0"

# Check if username is set
if [ -z "$DOCKERHUB_USERNAME" ]; then
    echo "Error: Please set DOCKERHUB_USERNAME in the script"
    echo "Usage: Edit this script and set DOCKERHUB_USERNAME variable"
    exit 1
fi

echo "Docker Hub Push Script"
echo "======================"

# Build the image
echo "Building Docker image..."
docker build -t $IMAGE_NAME:latest . || {
    echo "Build failed!"
    exit 1
}

# Tag the image with version
echo "Tagging image as $DOCKERHUB_USERNAME/$IMAGE_NAME:$VERSION"
docker tag $IMAGE_NAME:latest $DOCKERHUB_USERNAME/$IMAGE_NAME:$VERSION

# Tag the image as latest
echo "Tagging image as $DOCKERHUB_USERNAME/$IMAGE_NAME:latest"
docker tag $IMAGE_NAME:latest $DOCKERHUB_USERNAME/$IMAGE_NAME:latest

# Login to Docker Hub
echo "Logging into Docker Hub..."
echo "Please enter your Docker Hub credentials:"
docker login || {
    echo "Login failed!"
    exit 1
}

# Push versioned image
echo "Pushing $DOCKERHUB_USERNAME/$IMAGE_NAME:$VERSION to Docker Hub..."
docker push $DOCKERHUB_USERNAME/$IMAGE_NAME:$VERSION || {
    echo "Push failed!"
    exit 1
}

# Push latest tag
echo "Pushing $DOCKERHUB_USERNAME/$IMAGE_NAME:latest to Docker Hub..."
docker push $DOCKERHUB_USERNAME/$IMAGE_NAME:latest || {
    echo "Push failed!"
    exit 1
}

echo ""
echo "Success! Images pushed to Docker Hub:"
echo "  - $DOCKERHUB_USERNAME/$IMAGE_NAME:$VERSION"
echo "  - $DOCKERHUB_USERNAME/$IMAGE_NAME:latest"
echo ""
echo "To pull this image, use:"
echo "  docker pull $DOCKERHUB_USERNAME/$IMAGE_NAME:latest"
