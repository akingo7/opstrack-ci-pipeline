# ==============================================================================
# OpsTrack CI Pipeline Edition - Production Dockerfile
# Base: Alpine Linux with Nginx 1.27
# ==============================================================================

FROM nginx:1.27-alpine

# Metadata & Labels
LABEL maintainer="DevOps Engineering Team <devops@opstrack.internal>"
LABEL description="OpsTrack CI Pipeline Edition web dashboard with build provenance"

# Build Arguments injected during CI pipeline execution
ARG GIT_COMMIT_SHA="local-dev"
ARG CI_RUN_NUMBER="0"
ARG BUILD_TIMESTAMP="unknown"

# Persist Build Arguments as Container Environment Variables
ENV GIT_COMMIT_SHA=${GIT_COMMIT_SHA} \
    CI_RUN_NUMBER=${CI_RUN_NUMBER} \
    BUILD_TIMESTAMP=${BUILD_TIMESTAMP}

# Install curl for container healthchecking
RUN apk add --no-cache curl

# Copy application assets
COPY index.html /usr/share/nginx/html/index.html
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh

# Expose HTTP port
EXPOSE 80

# Health check polling generated telemetry endpoint
HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost/telemetry.json || exit 1

# Configure custom entrypoint and default Nginx command
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
