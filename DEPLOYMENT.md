# Docker Deployment Guide

This guide explains how to deploy both the frontend and backend services using Docker.

## Prerequisites

- Docker installed on your system
- Docker Compose installed (usually comes with Docker Desktop)

## Quick Start

1. **Build and start both services:**
   ```bash
   docker-compose up --build
   ```

2. **Run in detached mode (background):**
   ```bash
   docker-compose up -d --build
   ```

3. **Access the application:**
   - Frontend: http://localhost
   - Backend API: http://localhost:9090/api/weather?city=London

## Services

### Weather Backend
- **Container name:** `weather-backend`
- **Port:** `9090`
- **Technology:** Spring Boot (Java 21)
- **API Endpoint:** `/api/weather?city={cityName}`

### Weather Frontend
- **Container name:** `weather-frontend`
- **Port:** `80`
- **Technology:** React + Vite + Nginx
- **Access:** http://localhost

## Useful Commands

### View logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f weather-backend
docker-compose logs -f weather-frontend
```

### Stop services
```bash
docker-compose down
```

### Stop and remove volumes
```bash
docker-compose down -v
```

### Rebuild specific service
```bash
docker-compose build weather-backend
docker-compose build weather-frontend
```

### Restart services
```bash
docker-compose restart
```

## Network Configuration

Both services are connected via a Docker bridge network (`weather-network`), allowing them to communicate using their container names:
- Frontend can reach backend at: `http://weather-backend:9090`
- The nginx configuration in the frontend proxies `/api/*` requests to the backend

## Environment Variables

The backend uses environment variables from `application.properties`. To override:
1. Create a `.env` file in the root directory
2. Add variables like:
   ```
   WEATHERAPI_API_KEY=your_api_key_here
   ```
3. Update `docker-compose.yml` to use these variables

## Troubleshooting

### Port already in use
If port 80 or 9090 is already in use, modify the port mappings in `docker-compose.yml`:
```yaml
ports:
  - "8080:80"  # Change frontend port
  - "9091:9090"  # Change backend port
```

### Check container status
```bash
docker-compose ps
```

### Access container shell
```bash
docker-compose exec weather-backend sh
docker-compose exec weather-frontend sh
```

