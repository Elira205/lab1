#!/bin/bash

# Configuration
IMAGE_NAME="arithmetic-api"
CONTAINER_NAME="arithmetic-api-container"
PORT=5000
BRANCH="main"  # Change to your branch name
CHECK_INTERVAL=30  # Check every 30 seconds

echo "Starting Git repository monitoring..."

# Function to build and deploy
build_and_deploy() {
    echo "[$(date)] New commit detected! Starting build process..."
    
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

# Get current commit hash
get_current_commit() {
    git rev-parse HEAD 2>/dev/null
}

# Initial commit hash
previous_commit=$(get_current_commit)

# Initial build
build_and_deploy

# Monitor loop
while true; do
    sleep $CHECK_INTERVAL
    
    # Fetch latest changes from remote
    echo "Checking for new commits..."
    git fetch origin $BRANCH 2>/dev/null
    
    # Get latest commit from remote
    remote_commit=$(git rev-parse origin/$BRANCH 2>/dev/null)
    current_commit=$(get_current_commit)
    
    # Check if there are new commits
    if [ "$remote_commit" != "$current_commit" ]; then
        echo "New commits detected on remote repository!"
        
        # Pull changes
        echo "Pulling latest changes..."
        git pull origin $BRANCH || {
            echo "Git pull failed!"
            continue
        }
        
        # Update commit tracking
        previous_commit=$(get_current_commit)
        
        # Build and deploy
        build_and_deploy
    fi
done
