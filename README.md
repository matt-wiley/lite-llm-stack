# LiteLLM Docker Compose Setup

This Docker Compose configuration runs LiteLLM proxy with PostgreSQL database on a custom network.

## Architecture

- **LiteLLM Proxy**: Runs on port 4000 (published to host)
- **PostgreSQL**: Database for LiteLLM persistence
- **Custom Network**: `litellm-network` (bridge driver)
- **Host Connectivity**: LiteLLM can reach host services via `host.docker.internal`
- **Persistent Storage**: PostgreSQL data volume

## Quick Start

1. **Start the services:**
   ```bash
   ./setup.sh
   ```

2. **Or manually:**
   ```bash
   docker compose up -d
   ```

## Configuration

### Environment Variables

- `LITELLM_MASTER_KEY`: API key for LiteLLM proxy (default: `sk-1234`)
- `DATABASE_URL`: PostgreSQL connection string (auto-configured)

### Database Configuration

- **Database**: `litellm`
- **User**: `litellm`
- **Password**: `litellm_password`
- **Host**: `postgres` (internal network)
- **Port**: `5432`

### LiteLLM Configuration

The configuration file [`../config.yaml`](config.yaml) includes:

- **Model**: Qwen3-8B via LM Studio (expects LM Studio on `http://host.docker.internal:1234`)
- **Reasoning Support**: Enabled for `<think>` tag processing
- **Tool Calling**: Enabled with MCP gateway support
- **Database**: PostgreSQL (configured via environment variable)

## Usage

### Health Checks

```bash
# Check proxy health
curl http://localhost:4000/health

# Check available models
curl -H "Authorization: Bearer sk-1234" http://localhost:4000/v1/models
```

### API Example

```bash
curl -X POST "http://localhost:4000/v1/chat/completions" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer sk-1234" \
  -d '{
    "model": "qwen3-8b-reasoning",
    "messages": [{"role": "user", "content": "Hello, this is a test"}]
  }'
```

## Management Commands

```bash
# View logs
docker compose logs -f litellm
docker compose logs -f postgres

# Check service status
docker compose ps

# Stop services
docker compose down

# Stop and remove volumes
docker compose down -v

# Restart services
docker compose restart
```

## Network Details

- **Network Name**: `litellm-network`
- **Driver**: bridge
- **Internal Communication**: Services communicate via service names
- **Host Access**: LiteLLM can reach host services via `host.docker.internal`
- **External Access**: Only LiteLLM port 4000 is published to host

### Connecting to Host Services

The LiteLLM container can connect to services running on the host machine using:

- **`host.docker.internal`**: Works on Docker Desktop (Windows/Mac) and Linux with recent Docker versions
- **Example**: If LM Studio runs on host port 1234, use `http://host.docker.internal:1234`

#### Alternative Methods (if host.docker.internal doesn't work):

1. **Use host network mode** (removes network isolation):
   ```yaml
   litellm:
     network_mode: "host"
     # Remove ports and networks sections
   ```

2. **Use host IP directly**:
   ```bash
   # Find host IP from container perspective
   docker run --rm alpine ip route show default | awk '/default/ {print $3}'
   ```

3. **Add custom host mapping**:
   ```yaml
   extra_hosts:
     - "myhost:192.168.1.100"  # Replace with actual host IP
   ```

## Prerequisites

- Docker and Docker Compose installed
- LM Studio running on host port 1234 (if using the default model configuration)
- At least 2GB RAM available for containers

## Troubleshooting

### LiteLLM won't start
- Check if port 4000 is already in use: `netstat -tlnp | grep 4000`
- Verify PostgreSQL is healthy: `docker compose logs postgres`

### Database connection issues
- Ensure PostgreSQL container is running and healthy
- Check database logs: `docker compose logs postgres`

### LM Studio connection issues
- Verify LM Studio is running on host port 1234
- Test connection: `curl http://localhost:1234/v1/models`
- Update `api_base` in config.yaml if LM Studio runs on different port

## Security Notes

- Change the default `LITELLM_MASTER_KEY` in production
- Use strong PostgreSQL credentials in production
- Consider using Docker secrets for sensitive data
- The database is not exposed to the host network for security