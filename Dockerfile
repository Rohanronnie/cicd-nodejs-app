# ─────────────────────────────────────────────
# STAGE 1: builder
# This stage installs ALL dependencies
# including dev tools like jest and supertest
# ─────────────────────────────────────────────
FROM node:20-alpine AS builder

# Set working directory inside the container
# All following commands run from this path
WORKDIR /app

# Copy package files FIRST (before app code)
# Docker caches this layer — if package.json
# does not change, npm ci is skipped on next build
COPY package*.json ./

# Install exact versions from package-lock.json
# npm ci = clean install, faster than npm install
# and guaranteed to match package-lock.json exactly
RUN npm ci

# Copy the rest of the app code
COPY . .

# ─────────────────────────────────────────────
# STAGE 2: production image
# This is the FINAL image that gets pushed
# to ECR and deployed to Kubernetes
# It contains ONLY what is needed to run
# ─────────────────────────────────────────────
FROM node:20-alpine

# Run as non-root user — security best practice
# Kubernetes security policies require this
# in most company environments
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

WORKDIR /app

# Copy only production node_modules from stage 1
# This excludes jest, supertest, and other dev tools
COPY --from=builder /app/node_modules ./node_modules

# Copy the application source code
COPY --from=builder /app/app.js ./app.js
COPY --from=builder /app/package.json ./package.json

# Switch to non-root user
USER appuser

# Tell Docker your app listens on port 3000
# This is documentation — does not actually open a port
EXPOSE 3000

# Health check — Docker and Kubernetes use this
# to know if the container started correctly
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider \
  http://localhost:3000/health || exit 1

# Command to start the app
# Uses exec form (array) — NOT shell form ("node app.js")
# Exec form makes the process PID 1 so Docker can
# send shutdown signals correctly
CMD ["node", "app.js"]
