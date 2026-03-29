# Use Node.js 18 Alpine as base image (small, efficient)
FROM node:18-alpine

# Set working directory inside container
WORKDIR /app

# Copy package.json first (layer caching optimization)
COPY package.json .

# Install production dependencies
RUN npm install --production

# Copy application source code
COPY src/ ./src/

# Expose port 3000
EXPOSE 3000

# Health check for container orchestration
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/api/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

# Start the application
CMD ["npm", "start"]
