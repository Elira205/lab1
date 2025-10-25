#!/bin/bash

# Configuration
IMAGE_NAME="arithmetic-api"
CONTAINER_NAME="arithmetic-api-container"
PORT=5000

# Files to monitor
WATCH_FILES=("app.py" "requirements.txt" "Dockerfile")

echo "Starting file monitoring for ${WATCH_FILES[*]}..."

# Function to build and deploy
build_and_deploy() {
    echo "[$(date)] Change detected! Starting build process..."
    
    # Stop and remove existing container
    if docker ps -a | grep -q $CONTAINER_NAME; then
        echo "Stopping existing container..."
        docker stop $CONTAINER_NAME 2>/dev/null
        docker rm $CONTAINER_NAME 2>/dev/null
    fi
    
    # Build new image
    echo "Building Docker image..."
    docker build -t $IMAGE_NAME:latest . || {
        echo "Build failed!"
        return 1
    }
    
    # Run new container
    echo "Starting new container..."
    docker run -d --name $CONTAINER_NAME -p $PORT:5000 $IMAGE_NAME:latest || {
        echo "Container start failed!"
        return 1
    }
    
    echo "Deployment successful! API running on http://localhost:$PORT"
}

# Get initial checksums
declare -A checksums
for file in "${WATCH_FILES[@]}"; do
    if [ -f "$file" ]; then
        checksums[$file]=$(md5sum "$file" | awk '{print $1}')
    fi
done

# Initial build
build_and_deploy

# Monitor loop
while true; do
    sleep 5
    
    for file in "${WATCH_FILES[@]}"; do
        if [ -f "$file" ]; then
            current=$(md5sum "$file" | awk '{print $1}')
            if [ "${checksums[$file]}" != "$current" ]; then
                echo "Change detected in $file"
                checksums[$file]=$current
                build_and_deploy
                break
            fi
        fi
    done
done
