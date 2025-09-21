# Welcome to the CMS Documentation Wiki

This documentation wiki provides comprehensive information about our GraphQL-based Content Management System built with .NET 9 and Hot Chocolate v13.9.0 with complete containerized observability.

## 🚀 Quick Start

Get started with our **one-command setup**:

```powershell
.\start.ps1
```

This automatically sets up the complete containerized stack with observability, monitoring, and automated dashboard configuration.

## 📚 Documentation Sections

Start by exploring the following sections:

- [Architecture Overview](./graphql-architecture.md) - Complete system architecture and design decisions
- [API Documentation](./api/index.md) - GraphQL schema and endpoint documentation  
- [Development Guide](./development/index.md) - Containerized setup and development instructions
- [Monitoring Setup](../../monitoring/README.md) - Observability stack configuration
- [Main Setup Guide](../../SETUP.md) - Complete setup and deployment procedures

## 🛠️ Core Features

### Observability Stack
- **Complete monitoring**: Grafana, Prometheus, Jaeger, OpenTelemetry
- **Containerized deployment**: Docker Compose orchestration
- **Automated configuration**: Virgin setup approach
- **Load testing**: Built-in performance validation

### Development Experience  
- **One-command setup**: `.\start.ps1` for complete environment
- **Hot reloading**: Real-time development feedback
- **GraphQL Playground**: Interactive API exploration
- **Automated dashboards**: Pre-configured monitoring views

### Architecture
- **GraphQL Gateway**: Hot Chocolate v13.9.0 with .NET 9
- **Distributed tracing**: OpenTelemetry integration
- **Metrics collection**: Prometheus with custom metrics
- **Health monitoring**: Comprehensive service health checks

## 🔗 Service URLs

After running `.\start.ps1`, these services are available:

| Service | URL | Credentials |
|---------|-----|-------------|
| **CMS Gateway** | http://localhost:5000 | - |
| **Grafana** | http://localhost:3000 | admin/admin |
| **Prometheus** | http://localhost:9090 | - |
| **Jaeger** | http://localhost:16686 | - |

## 🎯 Quick Navigation

### For Developers
- **[Development Guide](./development/index.md)**: Complete setup instructions
- **[Architecture](./graphql-architecture.md)**: System design overview
- **[API Reference](./api/index.md)**: GraphQL schema documentation

### For DevOps
- **[Monitoring Setup](../../monitoring/README.md)**: Observability configuration
- **[Setup Guide](../../SETUP.md)**: Complete deployment procedures
- **Load Testing**: Performance validation with `.\load-test.ps1`

### For Operations
- **Metrics**: http://localhost:5000/metrics (Prometheus format)
- **Health Check**: http://localhost:5000/health
- **Tracing**: Distributed request tracing in Jaeger UI

## 🚀 Getting Started

### Prerequisites
- .NET 9 SDK
- Docker Desktop
- PowerShell (Windows) or PowerShell Core (Cross-platform)

### One-Command Setup
```powershell
# Clone and setup
git clone https://github.com/your-org/cms.git
cd cms
.\start.ps1
```

That's it! The script will:
- ✅ Clean any existing setup
- ✅ Start all containerized services
- ✅ Configure Grafana data sources
- ✅ Create monitoring dashboards
- ✅ Validate everything is working

### Validation
After setup, test the GraphQL API:
```powershell
$query = @{ query = "{ __schema { types { name } } }" }
Invoke-RestMethod -Uri "http://localhost:5000/graphql" -Method Post -Body ($query | ConvertTo-Json) -ContentType "application/json"
```

## 📊 Load Testing

Validate your setup with built-in load testing:

```powershell
# Moderate load (1000 requests)
.\load-test.ps1

# Stress test (100,000 requests)  
.\extreme-load-test.ps1
```

## 🔧 Maintenance

### Reset Everything
```powershell
.\cleanup.ps1
.\start.ps1
```

### View Logs
```powershell
docker-compose -f docker-compose.full.yml logs -f [service-name]
```

## Contributing

For development and contribution guidelines, please refer to our [Development Guide](./development/index.md).