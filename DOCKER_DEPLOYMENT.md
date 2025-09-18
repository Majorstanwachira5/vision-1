# BioVision Vision Service - Docker Deployment Guide

This guide covers containerization and deployment of the BioVision Vision microservice using Docker.

## Quick Start

### Development Environment
```bash
# Copy environment template
cp .env.template .env

# Start development stack
docker-compose -f docker/docker-compose.yml up --build
```

### Production Environment
```bash
# Set up production environment variables
cp .env.template .env.production
# Edit .env.production with actual values

# Start production stack
docker-compose -f docker/docker-compose.prod.yml up --build -d
```

## Docker Configuration

### Multi-Stage Dockerfile
The Dockerfile uses multi-stage builds for optimization:
- **base**: Common layer with Node.js and dependencies
- **development**: Development dependencies and dev server
- **build**: Production build with optimized dependencies
- **production**: Minimal production image with security hardening

### Build Targets
- `development`: Includes dev dependencies, runs with nodemon
- `production`: Optimized image, runs with Node.js directly

## Container Registry

### Building and Pushing Images

Use the provided build script:
```bash
# Development build
./docker/build-and-push.sh development

# Production build and push
./docker/build-and-push.sh production registry.webmasters.co.ke/biovision
```

### Manual Build Commands
```bash
# Development image
docker build --target development -t biovision-vision-service:dev -f docker/Dockerfile .

# Production image
docker build --target production -t biovision-vision-service:latest -f docker/Dockerfile .

# Push to registry
docker tag biovision-vision-service:latest registry.webmasters.co.ke/biovision/biovision-vision-service:latest
docker push registry.webmasters.co.ke/biovision/biovision-vision-service:latest
```

## Environment Configuration

### Development (.env)
```bash
NODE_ENV=development
DB_HOST=localhost
DB_PORT=5433
GEOCODE_API_KEY=your_key_here
USER_SERVICE_URL=http://localhost:3001/api/v1
```

### Production (.env.production)
```bash
NODE_ENV=production
DATABASE_URL=postgresql://user:pass@host:port/db
GEOCODE_API_KEY=${GEOCODE_API_KEY}
USER_SERVICE_URL=${USER_SERVICE_URL}
```

## Service Architecture

### Container Stack
- **app**: Vision service application
- **db**: PostgreSQL with PostGIS extension
- **redis**: Redis cache server

### Network Configuration
- Development: Default Docker network
- Production: Custom `biovision-network` bridge

### Volume Management
- **Development**: Source code bind mount for hot reload
- **Production**: Named volumes for data persistence

## Health Checks

### Application Health Check
```bash
curl http://localhost:5000/health
```

Response:
```json
{
  "status": "OK",
  "redis": "connected",
  "db": "connected"
}
```

### Container Health Checks
All containers include health checks:
- **Database**: `pg_isready` command
- **Redis**: `redis-cli ping`
- **Application**: HTTP health endpoint

## Deployment Strategies

### Development Deployment
```bash
# Start with hot reload
docker-compose -f docker/docker-compose.yml up --build

# Scale services if needed
docker-compose -f docker/docker-compose.yml up --scale app=2
```

### Production Deployment
```bash
# Deploy production stack
docker-compose -f docker/docker-compose.prod.yml up -d

# Update deployment
docker-compose -f docker/docker-compose.prod.yml pull
docker-compose -f docker/docker-compose.prod.yml up -d --no-deps app

# Monitor logs
docker-compose -f docker/docker-compose.prod.yml logs -f app
```

### Rolling Updates
```bash
# Build new image
./docker/build-and-push.sh production registry.webmasters.co.ke/biovision

# Update service
docker service update --image registry.webmasters.co.ke/biovision/biovision-vision-service:latest biovision-vision-service
```

## Security Considerations

### Production Security
- Non-root user in containers
- Resource limits configured
- Health checks for reliability
- Secrets management via environment variables
- Network isolation with custom bridge

### Best Practices
1. Use specific image tags in production
2. Implement proper logging and monitoring
3. Regular security updates
4. Backup database volumes
5. Use HTTPS in production
6. Implement container scanning

## Monitoring and Logging

### Container Logs
```bash
# View application logs
docker-compose logs -f app

# View all services
docker-compose logs -f

# Production logging
docker-compose -f docker/docker-compose.prod.yml logs --tail=100 -f app
```

### Resource Monitoring
```bash
# Container stats
docker stats

# Detailed inspection
docker inspect biovision-vision-service-prod
```

## Troubleshooting

### Common Issues

1. **Port Conflicts**
   ```bash
   # Check port usage
   lsof -i :5000
   # Update PORT in .env file
   ```

2. **Database Connection Issues**
   ```bash
   # Check database container
   docker-compose logs db
   # Verify credentials in .env
   ```

3. **API Key Issues**
   ```bash
   # Check environment variables
   docker-compose exec app env | grep API
   ```

### Debugging Commands
```bash
# Shell into running container
docker-compose exec app sh

# Check container health
docker inspect --format='{{.State.Health.Status}}' biovision-vision-service

# View container resources
docker stats biovision-vision-service
```

## Integration with BioVision Admin

The containerized vision service integrates with the admin interface at `/Users/macbookpro/biovision`:

1. **Service Discovery**: Use `api-config.json` for endpoint configuration
2. **Authentication**: JWT tokens and API keys via headers
3. **Health Monitoring**: Use `/health` endpoint for service status
4. **Load Balancing**: Configure multiple instances if needed

### Admin Integration Steps
1. Update `api-config.json` with container URLs
2. Configure authentication tokens
3. Set up health check monitoring
4. Test all endpoint integrations

## Backup and Recovery

### Database Backup
```bash
# Create backup
docker-compose exec db pg_dump -U postgres biovision > backup.sql

# Restore backup
docker-compose exec -T db psql -U postgres biovision < backup.sql
```

### Volume Backup
```bash
# Backup data volumes
docker run --rm -v biovision_pgdata_prod:/data -v $(pwd):/backup alpine tar czf /backup/db-backup.tar.gz -C /data .
```

This deployment guide ensures reliable, scalable, and secure containerization of the BioVision Vision microservice.