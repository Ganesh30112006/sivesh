# Expense Tracker - Docker Deployment

## Docker Images

The application has been containerized and pushed to Docker Hub:

- **Backend**: `ganesh301106/expense-tracker-backend:latest`
- **Frontend**: `ganesh301106/expense-tracker-frontend:latest`

## Quick Start

### Using Docker Compose (Recommended)

1. Make sure Docker and Docker Compose are installed
2. Navigate to the project directory
3. Run:
```bash
docker-compose up -d
```

This will start:
- MySQL database on port 3307
- Backend API on port 8086
- Frontend web application on port 80

Access the application at: `http://localhost`

### Using Individual Docker Commands

#### Start MySQL Database
```bash
docker run -d \
  --name expense-tracker-mysql \
  -e MYSQL_ROOT_PASSWORD=root \
  -e MYSQL_DATABASE=expense_tracker \
  -p 3307:3306 \
  mysql:8.0
```

#### Start Backend
```bash
docker run -d \
  --name expense-tracker-backend \
  --link expense-tracker-mysql:mysql \
  -e SPRING_PROFILES_ACTIVE=mysql \
  -e SPRING_DATASOURCE_URL=jdbc:mysql://mysql:3306/expense_tracker?createDatabaseIfNotExist=true&useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true \
  -e SPRING_DATASOURCE_USERNAME=root \
  -e SPRING_DATASOURCE_PASSWORD=root \
  -p 8086:8086 \
  ganesh301106/expense-tracker-backend:latest
```

#### Start Frontend
```bash
docker run -d \
  --name expense-tracker-frontend \
  --link expense-tracker-backend:backend \
  -p 80:80 \
  ganesh301106/expense-tracker-frontend:latest
```

## Stopping the Application

```bash
docker-compose down
```

Or stop individual containers:
```bash
docker stop expense-tracker-frontend expense-tracker-backend expense-tracker-mysql
docker rm expense-tracker-frontend expense-tracker-backend expense-tracker-mysql
```

## Environment Variables

### Backend
- `SPRING_PROFILES_ACTIVE`: Set to `mysql` or `h2`
- `SPRING_DATASOURCE_URL`: MySQL connection URL
- `SPRING_DATASOURCE_USERNAME`: Database username
- `SPRING_DATASOURCE_PASSWORD`: Database password

## Ports

- **Frontend**: 80 (HTTP)
- **Backend**: 8086 (API)
- **MySQL**: 3307 (mapped from container's 3306)

## API Endpoints

- Base URL: `http://localhost:8086/expense-tracker-api`
- Health Check: `http://localhost:8086/expense-tracker-api/auth/health`
- Register: `POST /auth/register`
- Login: `POST /auth/login`

## Notes

- The MySQL data is persisted in a Docker volume named `mysql_data`
- The backend waits for MySQL to be healthy before starting
- All services are connected via a custom bridge network for inter-service communication
