# Development Guide

## 🚀 Quick Start (Recommended)

The fastest way to get started with development:

```powershell
# Clone the repository
git clone https://github.com/your-org/cms.git
cd cms

# One-command setup with complete observability
.\start.ps1
```

This automatically provides:
- ✅ **Complete containerized stack** with Docker Compose
- ✅ **GraphQL Gateway** with Hot Chocolate v13.9.0
- ✅ **Full observability** (Grafana, Prometheus, Jaeger)
- ✅ **Automated configuration** (virgin setup approach)
- ✅ **Ready-to-use dashboards** for monitoring

## Prerequisites

- **.NET 9 SDK** - Latest .NET runtime
- **Docker Desktop** - For containerized services
- **PowerShell** - For automation scripts (Windows/Cross-platform)
- **Visual Studio 2022** or **VS Code** - IDE of choice

## 🔧 Development Setup Options

### Option 1: Containerized Development (Recommended)

**Benefits:**
- Complete observability stack
- No local service dependencies
- Consistent across environments
- One-command setup and cleanup

**Setup:**
```powershell
.\start.ps1
```

**Services Available:**
- **GraphQL Gateway**: http://localhost:5000
- **GraphQL Playground**: http://localhost:5000/graphql
- **Grafana**: http://localhost:3000 (admin/admin)
- **Prometheus**: http://localhost:9090
- **Jaeger**: http://localhost:16686

### Option 2: Local Development (Manual)

For developers who prefer local .NET development:

```powershell
# Install dependencies
dotnet restore

# Start only observability services
docker-compose -f docker-compose.full.yml up jaeger prometheus grafana otel-collector -d

# Run gateway locally
cd src/CMS.Gateway
dotnet run
```

## 📁 Project Structure

```
📦 CMS Project
├── 📄 docker-compose.full.yml     # Complete containerized stack
├── 📄 start.ps1                   # One-command setup script
├── 📄 cleanup.ps1                 # Complete cleanup script
├── 📄 load-test.ps1               # Performance testing (1K requests)
├── 📄 extreme-load-test.ps1       # Stress testing (100K requests)
├── 📄 configure-grafana.ps1       # Grafana automation
├── 📄 create-http-dashboard.ps1   # Dashboard creation
├── 📄 SETUP.md                    # Complete setup documentation
│
├── 📂 src/
│   ├── 📂 CMS.Gateway/            # GraphQL gateway (.NET 9)
│   │   ├── 📄 Program.cs          # OpenTelemetry configuration
│   │   ├── 📄 Dockerfile          # Container definition
│   │   └── 📄 appsettings.json    # Service configuration
│   └── 📂 CMS.Shared/             # Shared libraries and models
│
├── 📂 wiki/
│   └── 📂 docs/                   # Documentation wiki
│       ├── 📄 index.md            # Main documentation hub
│       ├── 📄 graphql-architecture.md
│       ├── 📂 development/        # Development guides
│       └── 📂 api/                # API documentation
│
└── 📂 monitoring/
    └── 📄 README.md               # Observability setup guide
```

## 🔄 Development Workflow

### 1. Starting Development

```powershell
# Always start with a clean environment
.\start.ps1

# This provides you with:
# - Fresh containers and volumes
# - Configured observability stack  
# - Working dashboards
# - Ready-to-develop environment
```

### 2. Making Changes

```powershell
# For containerized development
# 1. Edit code in src/CMS.Gateway/
# 2. Rebuild and restart:
docker-compose -f docker-compose.full.yml build cms-gateway
docker-compose -f docker-compose.full.yml restart cms-gateway

# For local development
# 1. Edit code in src/CMS.Gateway/
# 2. The app will hot-reload automatically
```

### 3. Testing Changes

```powershell
# Test with GraphQL query
$query = @{ query = "{ __schema { types { name } } }" }
Invoke-RestMethod -Uri "http://localhost:5000/graphql" -Method Post -Body ($query | ConvertTo-Json) -ContentType "application/json"

# Moderate load testing
.\load-test.ps1

### 4. Branch Management

```powershell
# Create feature branch
git checkout -b feature/your-feature-name

# Implement changes
# ...edit code...

# Test with observability
.\start.ps1
.\load-test.ps1

# Commit and push
git add .
git commit -m "feat: your feature description"
git push origin feature/your-feature-name
```

### 5. Reset/Cleanup

```powershell
# Complete cleanup (fresh start)
.\cleanup.ps1

# Start fresh environment
.\start.ps1
```

## 🛠️ Available Scripts

### Setup and Management
- **`.\start.ps1`** - One-command virgin setup
- **`.\cleanup.ps1`** - Complete cleanup (containers, volumes, images)
- **`.\configure-grafana.ps1`** - Manual Grafana configuration
- **`.\create-http-dashboard.ps1`** - Manual dashboard creation

### Testing and Validation
- **`.\load-test.ps1`** - Moderate load testing (1,000 requests)
- **`.\extreme-load-test.ps1`** - Stress testing (100,000 requests)

### Development Commands
```powershell
# View logs
docker-compose -f docker-compose.full.yml logs -f [service-name]

# Restart specific service
docker-compose -f docker-compose.full.yml restart [service-name]

# Check container status
docker ps

# View metrics
Invoke-RestMethod -Uri "http://localhost:5000/metrics"
```

## 📊 Observability in Development

### Monitoring Your Code
- **Grafana**: http://localhost:3000 - Visual dashboards
- **Jaeger**: http://localhost:16686 - Distributed tracing
- **Prometheus**: http://localhost:9090 - Raw metrics
- **Metrics Endpoint**: http://localhost:5000/metrics - Application metrics

### Adding Custom Metrics
Edit `src/CMS.Gateway/Program.cs`:
```csharp
// Add custom counter
var customCounter = Metrics.CreateCounter("cms_custom_events_total", "Custom events counter");

// Use in your code
customCounter.Inc();
```

### Adding Custom Traces
OpenTelemetry is automatically configured. Add custom spans:
```csharp
using var activity = Activity.StartActivity("CustomOperation");
activity?.SetTag("custom.tag", "value");
// Your code here
```

## 🐛 Troubleshooting

### Common Issues

**Services not starting:**
```powershell
# Check Docker is running
docker ps

# View specific service logs
docker-compose -f docker-compose.full.yml logs cms-gateway
```

**Grafana shows "No Data":**
```powershell
# Reconfigure Grafana
.\configure-grafana.ps1
.\create-http-dashboard.ps1
```

**Metrics not working:**
```powershell
# Test metrics endpoint
Invoke-RestMethod -Uri "http://localhost:5000/metrics"

# Check Prometheus targets
# http://localhost:9090/targets
```

**Need fresh start:**
```powershell
.\cleanup.ps1
.\start.ps1
```

## 📚 Additional Resources

- **[Main Setup Guide](../../SETUP.md)** - Complete setup documentation
- **[Monitoring README](../../monitoring/README.md)** - Observability details
- **[Architecture Guide](../graphql-architecture.md)** - System design
- **[API Documentation](../api/index.md)** - GraphQL schema reference

## 🏗️ Development Best Practices

### Code Quality
- Use meaningful commit messages
- Add telemetry to new features
- Test with load scripts before PR
- Monitor your changes in Grafana

### Performance
- Check metrics after changes
- Use load testing to validate performance
- Monitor memory usage in dashboards
- Profile with distributed tracing

### Observability
- Add custom metrics for business logic
- Use structured logging
- Instrument new GraphQL resolvers
- Monitor error rates and latency
4. Register in `Program.cs`

### Add Database Migration

```bash
dotnet ef migrations add YourMigrationName --project src/CMS.Data
dotnet ef database update --project src/CMS.Data
```

### Add New Service

1. Create service interface in `Interfaces/`
2. Implement service in `Services/`
3. Register in dependency injection
4. Add unit tests

## Troubleshooting

### Common Issues

1. **Port conflicts**: Change ports in `launchSettings.json`
2. **Database connection**: Verify connection string and SQL Server is running
3. **Hot reload not working**: Restart with `dotnet watch run`

### Performance Issues

1. Enable query analysis:
   ```csharp
   services.AddGraphQLServer()
       .AddQueryRequestInterceptor<QueryAnalysisInterceptor>();
   ```

2. Monitor with Application Insights
3. Use DataLoader for N+1 query prevention

## Additional Resources

- [Hot Chocolate Documentation](https://chillicream.com/docs/hotchocolate)
- [GraphQL Best Practices](https://graphql.org/learn/best-practices/)
- [.NET 9 Documentation](https://docs.microsoft.com/en-us/dotnet/)