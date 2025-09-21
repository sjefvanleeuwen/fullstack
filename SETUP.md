# CMS Gateway Setup with Observability

This document describes how to start the complete CMS Gateway setup with full observability stack (monitoring, tracing, dashboards).

## 📋 Overview

The setup includes:
- **CMS Gateway** - .NET 9 GraphQL API
- **Prometheus** - Metrics collection
- **Grafana** - Dashboards and visualization  
- **Jaeger** - Distributed tracing
- **OpenTelemetry Collector** - Telemetry pipeline

## 🚀 Quick Start

### One-Command Setup
```powershell
.\start.ps1
```

That's it! The script will automatically:
1. **Clean slate setup** - Removes any existing containers and volumes
2. Start all containers (CMS Gateway, Prometheus, Grafana, Jaeger, OTEL Collector)
3. Configure Grafana data sources from scratch
4. Create HTTP monitoring dashboard
5. Ensure virgin setup every time

### Alternative Options
```powershell
# Complete cleanup then fresh setup
.\cleanup.ps1           # Optional: Full cleanup
.\start.ps1             # Fresh virgin setup

# Load testing
.\load-test.ps1         # 1000 requests for testing
.\extreme-load-test.ps1 # 100,000 requests for stress testing

# Manual steps (if needed)
.\configure-grafana.ps1      # Grafana data sources only  
.\create-http-dashboard.ps1  # Dashboard creation only
```

## 📝 PowerShell Scripts Overview

### `start.ps1`
**Purpose:** One-command virgin setup for the complete containerized stack

**What it does:**
- **Ensures clean slate** - Removes existing containers and volumes first
- Starts Jaeger, Prometheus, Grafana, and OTEL Collector
- Builds and starts the CMS Gateway container
- Configures networking between all services
- Waits until all services are healthy
- **Always configures Grafana data sources** from scratch
- **Always creates HTTP monitoring dashboard** (fresh every time)

**Usage:**
```powershell
.\start.ps1
```

**Output:** Fresh observability stack ready with clean configuration

---

### `cleanup.ps1`
**Purpose:** Complete cleanup of all containers, volumes, and images

**What it does:**
- Stops and removes all containers and volumes
- Removes CMS Gateway Docker image to force fresh build
- Cleans up orphaned containers and networks
- Prepares for completely fresh setup

**Usage:**
```powershell
.\cleanup.ps1
```

**Output:** Clean slate ready for fresh deployment

---

### `load-test.ps1`
**Purpose:** Performance testing with moderate load

**What it does:**
- Sends 1000 GraphQL requests to the API
- Shows progress and performance metrics
- Generates monitoring data for dashboard validation
- Tests system reliability under load

**Usage:**
```powershell
.\load-test.ps1
```

**Output:** Performance metrics and monitoring data

---

### `extreme-load-test.ps1`
**Purpose:** Stress testing with high load

**What it does:**
- Sends 100,000 GraphQL requests to the API
- Intensive stress test for observability stack
- Generates massive amounts of monitoring data
- Validates system performance under extreme load

**Usage:**
```powershell
.\extreme-load-test.ps1
```

**Output:** Extensive performance data and stress test results

---

### `configure-grafana.ps1`
**Purpose:** Manual configuration of Grafana data sources (now optional)

**What it does:**
- Waits until Grafana is fully started
- Configures Prometheus data source (http://prometheus:9090)
- Configures Jaeger data source (http://jaeger:16686)
- Verifies that both data sources work correctly

**Usage:**
```powershell
.\configure-grafana.ps1
```

**Note:** This script is automatically called by `start.ps1`

---

### `create-http-dashboard.ps1`
**Purpose:** Manual creation of HTTP monitoring dashboard (now optional)

**What it does:**
- Creates dashboard with HTTP metrics panels
- Shows total requests, request rate, service health
- Contains time-series graphs for request patterns
- Uses correct Prometheus data source references

**Usage:**
```powershell
.\create-http-dashboard.ps1
```

**Note:** This script is automatically called by `start.ps1`

---

### `export-diagrams.ps1`
**Purpose:** Export PlantUML diagrams for documentation

**What it does:**
- Exports architecture diagrams to SVG format
- Uses Kroki service for diagram rendering
- Creates visual documentation assets

**Usage:**
```powershell
.\export-diagrams.ps1
```

**Output:** SVG diagram files for documentation
.\create-http-dashboard.ps1
```

**Note:** This script is automatically called by `start.ps1` if the dashboard doesn't exist

## 🔗 Service URLs

After successful setup, the following services are available:

| Service | URL | Description |
|---------|-----|-------------|
| **CMS Gateway** | http://localhost:5000 | GraphQL API endpoint |
| **Grafana** | http://localhost:3000 | Dashboards (admin/admin) |
| **Prometheus** | http://localhost:9090 | Metrics database |
| **Jaeger** | http://localhost:16686 | Distributed tracing UI |
| **Metrics Endpoint** | http://localhost:5000/metrics | Prometheus metrics scraping |

## 📊 Monitoring Endpoints

### GraphQL Endpoint
```
POST http://localhost:5000/graphql
Content-Type: application/json

{
  "query": "{ __schema { types { name } } }"
}
```

### Health Check
```
GET http://localhost:5000/health
```

### Metrics (Prometheus format)
```
GET http://localhost:5000/metrics
```

## 🔧 Configuration Details

### Docker Compose Stack
- **Network:** `cms-network` (bridge)
- **Volumes:** Persist Grafana and Prometheus data
- **Health Checks:** All services have health monitoring
- **Dependencies:** Correct startup order

### Telemetry Pipeline
```
CMS Gateway → OTEL Collector → Prometheus/Jaeger
     ↓              ↓              ↓
  Metrics      Routing      Long-term Storage
  Traces      Processing      Visualization
```

### Prometheus Targets
- `cms-gateway:8080/metrics` - Application metrics
- `grafana:3000/metrics` - Grafana internal metrics  
- `otel-collector:8889/metrics` - Collector metrics

## 🛠️ Troubleshooting

### Containers not started
```powershell
docker-compose -f docker-compose.full.yml ps
docker-compose -f docker-compose.full.yml logs [service-name]
```

### Grafana shows "No Data"
1. Check data source connectivity
2. Run configure-grafana.ps1 again
3. Restart Grafana container:
```powershell
docker restart cms-grafana
```

### Metrics not available
1. Test metrics endpoint:
```powershell
Invoke-RestMethod -Uri "http://localhost:5000/metrics"
```

2. Check Prometheus targets:
```
http://localhost:9090/targets
```

### Stop services
```powershell
docker-compose -f docker-compose.full.yml down
```

### Restart everything
```powershell
docker-compose -f docker-compose.full.yml down
.\start.ps1
```

**Note:** Since `start.ps1` now handles everything automatically, you only need these two commands to restart the complete setup.

## 📈 Monitoring Best Practices

### Adding Custom Metrics
Edit `src/CMS.Gateway/Program.cs` and add custom metrics:
```csharp
// Counter for custom events
var customCounter = Metrics.CreateCounter("cms_custom_events_total", "Custom events counter");
```

### Extending Dashboards
Use Grafana UI to add additional panels:
1. Go to http://localhost:3000
2. Open existing dashboard
3. Add panel with PromQL queries

### Alerting Setup
1. Configure notification channels in Grafana
2. Add alert rules to dashboard panels
3. Test alerts with threshold values

## 🎯 Performance Metrics

The setup automatically monitors:
- **HTTP Request Rate** - Requests per second
- **Response Times** - Request duration metrics  
- **Error Rates** - HTTP status codes
- **Service Health** - Up/down status
- **Resource Usage** - .NET memory, GC metrics

## 🔄 Maintenance

### View Logs
```powershell
# All services
docker-compose -f docker-compose.full.yml logs -f

# Specific service
docker logs cms-gateway -f
```

### Data Cleanup
```powershell
# Stop everything and remove volumes
docker-compose -f docker-compose.full.yml down -v

# Remove images
docker system prune -a
```

### Updates
1. Pull new images: `docker-compose pull`
2. Rebuild gateway: `docker-compose build cms-gateway`
3. Restart stack: rerun setup scripts