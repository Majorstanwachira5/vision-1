# Multi-stage build for optimal image size
FROM node:22-alpine AS base

# Set working directory
WORKDIR /app

# Copy package files
COPY ../package*.json ./

# Development stage
FROM base AS development
RUN npm ci --include=dev
COPY .. .
EXPOSE 5000
CMD ["npm", "run", "dev"]

# Production build stage
FROM base AS build
RUN npm ci --only=production && npm cache clean --force

# Production stage
FROM node:22-alpine AS production
WORKDIR /app

# Create non-root user for security
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

# Copy only production dependencies
COPY --from=build /app/node_modules ./node_modules

# Copy source code
COPY --chown=nodejs:nodejs .. .

# Remove development files
RUN rm -rf docker/ tests/ *.md

# Switch to non-root user
USER nodejs

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:5000/health', (res) => { process.exit(res.statusCode === 200 ? 0 : 1) })"

EXPOSE 5000
CMD ["node", "src/index.js"]
