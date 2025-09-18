# BioVision Vision Service - API Setup Guide

This document explains how to configure API keys and service endpoints for the BioVision Vision microservice.

## Environment Configuration

### 1. Create Environment Files

Copy the template file to create your environment configuration:

```bash
cp .env.template .env
```

### 2. Required API Keys & Configuration

Update the following values in your `.env` file:

#### Database Configuration
- `DB_HOST`: Database host (default: localhost)
- `DB_PORT`: Database port (default: 5433)
- `DB_NAME`: Database name (default: biovision)
- `DB_USERNAME`: Database username
- `DB_PASSWORD`: Database password

For production, use:
- `DATABASE_URL`: Full PostgreSQL connection string

#### External API Keys
- `GEOCODE_API_KEY`: OpenCage Data API key for geocoding
  - Sign up at: https://opencagedata.com/
  - Free tier: 2,500 requests/day

#### Service URLs
- `USER_SERVICE_URL`: URL for user authentication service
- `SEARCH_SERVICE_URL`: URL for search/elasticsearch service
- `API_GATEWAY_URL`: URL for API gateway (if using one)

#### Security
- `JWT_SECRET`: Strong secret key for JWT token verification
- `INTERNAL_API_KEY`: API key for inter-service communication

### 3. Infrastructure Services

#### Redis Cache
- `REDIS_HOST`: Redis server host
- `REDIS_PORT`: Redis server port

#### Kafka (Optional)
- `KAFKA_BROKERS`: Comma-separated list of Kafka brokers
- `KAFKA_CLIENT_ID`: Unique client identifier

## Service Integration

### Authentication Flow
1. Admin service sends requests with `Authorization: Bearer <token>` header
2. Vision service verifies token with User Service
3. API key validation via `x-api-key` header

### Available Endpoints
See `api-config.json` for complete endpoint documentation.

### Key Endpoints:
- `GET /health` - Service health check
- `GET /api/v1/products` - Product management
- `GET /api/v1/surveys` - Survey management
- `GET /api/v1/map` - Outlet mapping
- `GET /api/v1/events` - Event management

## For BioVision Admin Integration

The `api-config.json` file contains all endpoint configurations needed by the admin interface at `/Users/macbookpro/biovision`.

### Integration Steps:
1. Ensure all services are running with proper environment variables
2. Update `api-config.json` with production URLs if deploying
3. Configure admin service to use these endpoints
4. Test authentication flow between services

## Docker Configuration

When running with Docker:
1. Environment variables are set via Docker Compose
2. Service discovery uses container names
3. Update URLs in `api-config.json` for containerized deployment

## Security Notes

- Never commit `.env` files to version control
- Use strong, unique API keys for production
- Rotate API keys regularly
- Use HTTPS in production
- Implement rate limiting for external APIs

## Troubleshooting

### Common Issues:
1. **Geocoding Fails**: Check `GEOCODE_API_KEY` is valid
2. **Auth Errors**: Verify `USER_SERVICE_URL` is accessible
3. **DB Connection**: Check database credentials and network access
4. **Redis Connection**: Verify Redis service is running

### Health Checks:
```bash
curl http://localhost:5000/health
```

Should return service status including database and Redis connectivity.