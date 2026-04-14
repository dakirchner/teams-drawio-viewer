# Multi-stage build for Teams Draw.io Viewer

# Stage 1: Build the application
FROM node:24-alpine AS builder

# Set working directory
WORKDIR /app

# Copy package files
COPY package.json yarn.lock ./

# Install dependencies
RUN yarn install --frozen-lockfile --production=false

# Copy source code
COPY . .

# Switch to root to create build directory with proper permissions
USER root
RUN mkdir -p /app/build/assets && \
    chown -R node:node /app/build && \
    chmod -R 755 /app/build

# Switch back to node user
USER node

# Build the application
RUN yarn build


# Stage 2: Production image with nginx
FROM nginx:stable-alpine AS production

# Copy built assets from builder stage
COPY --from=builder /app/build /usr/share/nginx/html

# Copy custom nginx configuration (optional)
# COPY deploy/dockerFiles/nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
