# Arithmetic API - CI/CD Pipeline

A simple Python Flask API for arithmetic operations with automated Docker deployment.

## Project Structure

```
arithmetic-api/
├── app.py                        # Flask API application
├── requirements.txt              # Python dependencies
├── Dockerfile                    # Docker image definition
├── monitor_and_deploy.sh        # File change monitoring script
├── git_monitor_and_deploy.sh   # Git repository monitoring script
├── push_to_dockerhub.sh         # Docker Hub push script
└── README.md                     # This file
```

## Setup Instructions

### 1. Initialize Git Repository

```bash
# Create project directory
mkdir arithmetic-api
cd arithmetic-api

# Initialize git
git init

# Create all project files (app.py, requirements.txt, Dockerfile, etc.)

# Add files to git
git add .
git commit -m "Initial commit: Arithmetic API"

# Add remote repository (replace with your repo URL)
git remote add origin https://github.com/YOUR_USERNAME/arithmetic-api.git
git branch -M main
git push -u origin main
```

### 2. Make Scripts Executable

```bash
chmod +x monitor_and_deploy.sh
chmod +x git_monitor_and_deploy.sh
chmod +x push_to_dockerhub.sh
```

### 3. Test the API Locally

```bash
# Install dependencies
pip install -r requirements.txt

# Run the app
python app.py

# Test endpoints (in another terminal)
curl -X POST http://localhost:5000/add \
  -H "Content-Type: application/json" \
  -d '{"a": 5, "b": 3}'
```

### 4. Run File Monitoring Script

This script monitors local file changes and rebuilds/redeploys automatically:

```bash
./monitor_and_deploy.sh
```

The script will:
- Monitor `app.py`, `requirements.txt`, and `Dockerfile`
- Rebuild Docker image when changes are detected
- Stop old container and start new one
- Run continuously until stopped (Ctrl+C)

### 5. Run Git Monitoring Script

This script monitors the Git repository for new commits:

```bash
./git_monitor_and_deploy.sh
```

The script will:
- Check for new commits every 30 seconds
- Pull latest changes from remote
- Rebuild and redeploy when new commits are found

### 6. Push to Docker Hub

Edit `push_to_dockerhub.sh` and set your Docker Hub username:

```bash
DOCKERHUB_USERNAME="your_dockerhub_username"
```

Then run:

```bash
./push_to_dockerhub.sh
```

This will:
1. Build the Docker image
2. Tag it with version and latest
3. Prompt for Docker Hub login
4. Push to your Docker Hub account

## API Endpoints

### Add
```bash
curl -X POST http://localhost:5000/add \
  -H "Content-Type: application/json" \
  -d '{"a": 10, "b": 5}'
# Response: {"result": 15}
```

### Subtract
```bash
curl -X POST http://localhost:5000/subtract \
  -H "Content-Type: application/json" \
  -d '{"a": 10, "b": 5}'
# Response: {"result": 5}
```

### Multiply
```bash
curl -X POST http://localhost:5000/multiply \
  -H "Content-Type: application/json" \
  -d '{"a": 10, "b": 5}'
# Response: {"result": 50}
```

### Divide
```bash
curl -X POST http://localhost:5000/divide \
  -H "Content-Type: application/json" \
  -d '{"a": 10, "b": 5}'
# Response: {"result": 2.0}
```

### Health Check
```bash
curl http://localhost:5000/health
# Response: {"status": "healthy"}
```

## Manual Docker Commands

If you prefer to run Docker commands manually:

```bash
# Build image
docker build -t arithmetic-api:latest .

# Run container
docker run -d --name arithmetic-api-container -p 5000:5000 arithmetic-api:latest

# Stop container
docker stop arithmetic-api-container

# Remove container
docker rm arithmetic-api-container

# View logs
docker logs arithmetic-api-container

# Tag for Docker Hub
docker tag arithmetic-api:latest YOUR_USERNAME/arithmetic-api:latest

# Push to Docker Hub
docker push YOUR_USERNAME/arithmetic-api:latest
```

## Workflow Summary

1. **Development**: Make changes to code locally
2. **File Monitoring**: `monitor_and_deploy.sh` detects changes and rebuilds
3. **Git Commit**: Commit and push changes to repository
4. **Git Monitoring**: `git_monitor_and_deploy.sh` detects new commits and rebuilds
5. **Docker Hub**: Use `push_to_dockerhub.sh` to publish to Docker Hub

## Requirements

- Python 3.11+
- Docker
- Git
- bash shell
- md5sum utility (usually pre-installed on Linux/Mac)

## Notes

- The monitoring scripts run indefinitely until stopped with Ctrl+C
- Port 5000 must be available on your host machine
- Ensure Docker daemon is running before executing scripts
- For production use, consider using proper CI/CD tools like GitHub Actions, Jenkins, or GitLab CI
