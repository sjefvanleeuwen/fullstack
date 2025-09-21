# CMS Gateway Observability Stack

Complete containerized observability solution with automated configuration and virgin setup approach.

## 🚀 Quick Start

```powershell
# One command to rule them all
.\start.ps1
```

This automatically provides:
- ✅ **Complete containerized stack** (Jaeger, Prometheus, Grafana, OTEL Collector)
- ✅ **Automated Grafana configuration** (data sources, dashboards)
- ✅ **Virgin setup approach** (fresh deployment every time)
- ✅ **CMS Gateway container** with full telemetry
- ✅ **Ready-to-use monitoring** with zero manual configuration

## 📊 Observability Stack

| Component | Port | Purpose | URL |
|-----------|------|---------|-----|
| **CMS Gateway** | 5000 | GraphQL API | http://localhost:5000 |
| **Grafana** | 3000 | Visualization dashboards | http://localhost:3000 |
| **Prometheus** | 9090 | Metrics collection | http://localhost:9090 |
| **Jaeger** | 16686 | Distributed tracing UI | http://localhost:16686 |
| **OTEL Collector** | 4317/4318 | Telemetry processing | Internal |

### Default Credentials
- **Grafana**: admin/admin

## 🏗️ Architecture Overview

```
CMS Gateway → OTEL Collector → Prometheus/Jaeger
     ↓              ↓              ↓
  Metrics      Routing/         Long-term
  Traces      Processing        Storage
  Logs       Enrichment       Visualization
```
### Telemetry Pipeline
- **Traces**: CMS Gateway → OTEL Collector → Jaeger (4317/GRPC)
- **Metrics**: CMS Gateway → Prometheus (direct scraping + OTEL routing)
- **Health**: All services include health checks and monitoring

### Networking
- **Docker Network**: `cms-network` (bridge mode)
- **Service Discovery**: Internal DNS resolution
- **Port Binding**: All services accessible on localhost

## 🛠️ PowerShell Automation Scripts

### Primary Scripts
```powershell
# Complete setup (recommended)
.\start.ps1

# Complete cleanup
.\cleanup.ps1

# Load testing
.\load-test.ps1          # 1,000 requests
.\extreme-load-test.ps1  # 100,000 requests
```

### Configuration Scripts (Auto-called by start.ps1)
```powershell
# Manual Grafana setup (if needed)
.\configure-grafana.ps1

# Manual dashboard creation (if needed)
.\create-http-dashboard.ps1
```

## 📈 Monitoring Capabilities

### HTTP Metrics Dashboard
Automatically created with panels for:
- **Total Requests**: Cumulative request count
- **Request Rate**: Requests per second over time
- **Service Health**: Up/down status monitoring
- **Response Times**: Duration and latency metrics

### Distributed Tracing
- **Full request tracing** through GraphQL gateway
- **Automatic span creation** for HTTP requests
- **Custom span support** for business logic
- **Error tracking** and exception details

### Application Metrics
- **.NET Runtime metrics**: GC, memory, threads
- **HTTP request metrics**: Duration, status codes, methods
- **GraphQL metrics**: Query execution times, resolver performance
- **Custom metrics**: Business-specific counters and gauges

## 🔧 Configuration Details

### Docker Compose Services
```yaml
# docker-compose.full.yml structure
services:
  cms-gateway:     # .NET 9 GraphQL gateway
  jaeger:          # Distributed tracing
  prometheus:      # Metrics collection  
  grafana:         # Visualization
  otel-collector:  # Telemetry processing
```

### Prometheus Targets
- `cms-gateway:8080/metrics` - Application metrics
- `grafana:3000/metrics` - Grafana internal metrics
- `otel-collector:8889/metrics` - Collector metrics

### Data Persistence
- **Grafana**: Configuration and dashboards in Docker volumes
- **Prometheus**: Time-series data in Docker volumes
- **Jaeger**: In-memory storage (development mode)

## 🚨 Troubleshooting

### Common Issues

**Services not starting:**
```powershell
# Check Docker status
docker ps

# View service logs
docker-compose -f docker-compose.full.yml logs [service-name]

# Complete reset
.\cleanup.ps1
.\start.ps1
```

**Grafana shows "No Data":**
```powershell
# Reconfigure data sources
.\configure-grafana.ps1

# Recreate dashboard
.\create-http-dashboard.ps1
```

**Metrics endpoint not working:**
```powershell
# Test metrics directly
Invoke-RestMethod -Uri "http://localhost:5000/metrics"

# Check Prometheus targets
# Visit: http://localhost:9090/targets
```

**Gateway connection issues:**
```powershell
# Test GraphQL endpoint
$query = @{ query = "{ __schema { types { name } } }" }
Invoke-RestMethod -Uri "http://localhost:5000/graphql" -Method Post -Body ($query | ConvertTo-Json) -ContentType "application/json"
```

### Debug Commands
```powershell
# Container status
docker ps

# Service logs
docker-compose -f docker-compose.full.yml logs -f cms-gateway

# Network connectivity
docker network ls
docker network inspect cms-network

# Volume inspection
docker volume ls
docker volume inspect cms_grafana-data
```

## 🎯 Load Testing & Validation

### Performance Testing
```powershell
# Moderate load (development)
.\load-test.ps1

# High load (stress testing)
.\extreme-load-test.ps1
```

### Expected Results
After load testing, you should observe:
- **Jaeger**: Thousands of traces showing request flows
- **Prometheus**: HTTP request metrics and rates increasing
- **Grafana**: Real-time visualization of request patterns
- **Gateway**: Stable performance under load

### Performance Baselines
- **Request Rate**: ~20-30 requests/second for GraphQL queries
- **Memory Usage**: Stable container memory consumption
- **Error Rate**: 0% under normal load conditions
- **Trace Coverage**: 100% of requests traced in Jaeger

## 🔄 Virgin Setup Philosophy

This monitoring stack follows a **virgin setup** approach:

### Benefits
- **Eliminates configuration drift**: Fresh setup every time
- **Consistent deployments**: Same result across environments
- **Automated provisioning**: No manual configuration steps
- **Troubleshooting simplicity**: Known good state every time

### How It Works
1. `start.ps1` automatically calls cleanup first
2. Fresh containers created with clean volumes
3. Grafana data sources configured automatically
4. Dashboards created and configured automatically
5. All services health-checked before completion

## 📚 Additional Resources

- **[Main Setup Guide](../SETUP.md)** - Complete project setup
- **[Development Guide](../wiki/docs/development/index.md)** - Development workflow
- **[Wiki Documentation](../wiki/docs/index.md)** - Full documentation hub