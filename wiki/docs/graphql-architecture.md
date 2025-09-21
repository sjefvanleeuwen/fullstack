# GraphQL Application Architecture

## Overview

This document outlines the architecture for a scalable GraphQL-based Content Management System built with **.NET 9** and **Hot Chocolate v13.9.0**. The architecture includes complete containerized observability with automated configuration and virgin setup deployment.

## Architecture Diagram

![GraphQL CMS Architecture](../../diagrams/output/graphql-architecture.svg)

*The architecture diagram shows the complete containerized GraphQL CMS implementation with observability stack, distributed tracing, and automated monitoring.*

## Technology Stack

### Core Technologies
- **.NET 9**: Latest version of .NET for optimal performance and modern features
- **Hot Chocolate v13.9.0**: GraphQL server with advanced schema-first development
- **OpenTelemetry**: Complete observability with traces, metrics, and logs
- **Docker Compose**: Containerized deployment and orchestration
- **Prometheus**: Metrics collection and monitoring
- **Grafana**: Visualization dashboards and alerting
- **Jaeger**: Distributed tracing and performance analysis

### Observability Stack
- **OTEL Collector**: Telemetry data processing and routing
- **Prometheus**: Time-series metrics database
- **Grafana**: Real-time dashboards and visualization
- **Jaeger**: Distributed request tracing
- **prometheus-net**: .NET metrics collection integration

### Deployment & Automation
- **Docker**: Containerization for consistent deployments
- **PowerShell Scripts**: Automated setup and configuration
- **Virgin Setup**: Fresh deployment approach eliminating configuration drift

## Core Components

### 1. Hot Chocolate Gateway

The gateway serves as the entry point for all GraphQL requests and provides:

#### Features
- **Hot Reloadable Configuration**: Schema changes can be applied without downtime
- **Fusion Router**: Intelligent query planning and execution across federated services
- **Global Error Handling**: Centralized error management and logging
- **Authentication & Authorization**: JWT-based security with role-based access
- **Rate Limiting**: Request throttling based on query complexity
- **Caching**: Redis-based response caching for performance optimization

#### Configuration
```csharp
services
    .AddGraphQLServer()
    .AddQueryType<GatewayQuery>()
    .AddMutationType<GatewayMutation>()
    .AddSubscriptionType<GatewaySubscription>()
    .AddFusionGateway()
    .AddNatsSubscriptions() // Using NATS instead of Redis
    .AddAuthorization()
    .AddQueryCostAnalyzer()
    .AddInstrumentation()
    .ModifyRequestOptions(opt => opt.IncludeExceptionDetails = true);
```

### 2. Downstream GraphQL Services

Each service is a self-contained GraphQL API with specific domain responsibilities.

#### Service Structure
```
ServiceName.API/
├── Controllers/
├── Schema/
│   ├── Types/
│   ├── Resolvers/
│   └── Extensions/
├── Services/
├── Data/
│   ├── Entities/
│   ├── Configurations/
│   └── Migrations/
├── Infrastructure/
│   ├── Telemetry/
│   ├── ErrorHandling/
│   └── Caching/
└── appsettings.json
```

#### Example Services
1. **Content Service**: Article management, categories, tags
2. **User Service**: User management, authentication, profiles
3. **Media Service**: File upload, image processing, CDN integration
4. **Analytics Service**: Performance metrics, user behavior tracking

### 3. NATS Messaging Infrastructure

NATS serves as the unified messaging backbone for both service-to-service communication and GraphQL subscriptions, providing a single, high-performance solution.

#### Core NATS Features for CMS
- **Publish/Subscribe**: Real-time GraphQL subscriptions
- **Queue Groups**: Load-balanced task processing  
- **Request/Reply**: Synchronous inter-service communication
- **JetStream**: Persistent messaging and event sourcing
- **Key-Value Store**: Optional caching layer

#### GraphQL Subscriptions with NATS
```csharp
// NATS subscription configuration
services.AddNats(options =>
{
    options.Url = "nats://localhost:4222";
    options.Name = "GraphQL-Gateway";
});

services.AddGraphQLServer()
    .AddNatsSubscriptions(options =>
    {
        options.ConnectionFactory = sp => sp.GetRequiredService<INatsConnection>();
        options.TopicPrefix = "graphql.subscription";
    });
```

#### Service Bus Implementation
```csharp
// Publishing domain events via NATS
public class ContentService : IContentService
{
    private readonly INatsConnection _nats;
    
    public async Task<Content> CreateContentAsync(CreateContentInput input)
    {
        var content = new Content(input);
        await _repository.SaveAsync(content);
        
        // Publish event to NATS
        await _nats.PublishAsync("content.created", new ContentCreatedEvent
        {
            ContentId = content.Id,
            Title = content.Title,
            AuthorId = content.AuthorId,
            CreatedAt = content.CreatedAt
        });
        
        return content;
    }
}

// Subscribing to events in other services
[NatsSubscription("content.created", Queue = "analytics")]
public class ContentAnalyticsHandler : INatsHandler<ContentCreatedEvent>
{
    public async Task HandleAsync(ContentCreatedEvent @event)
    {
        // Update analytics data
        await _analyticsService.RecordContentCreation(@event);
    }
}
```

#### JetStream for Event Sourcing
```csharp
// Configure JetStream for persistent messaging
services.AddNatsJetStream(options =>
{
    options.Streams = new[]
    {
        new StreamConfig
        {
            Name = "content-events",
            Subjects = new[] { "content.*" },
            Retention = RetentionPolicy.Interest,
            MaxAge = TimeSpan.FromDays(30)
        },
        new StreamConfig
        {
            Name = "user-events", 
            Subjects = new[] { "user.*" },
            Retention = RetentionPolicy.WorkQueue,
            MaxMsgs = 100000
        }
    };
});
```

#### Real-time Subscription Examples
```csharp
// GraphQL subscription for content updates
public class ContentSubscription
{
    [Subscribe("content.updated.{contentId}")]
    public ContentUpdatedEvent OnContentUpdated(
        [EventMessage] ContentUpdatedEvent updateEvent,
        [Topic] string contentId) => updateEvent;
        
    [Subscribe("user.notifications.{userId}")]
    public NotificationEvent OnNotificationReceived(
        [EventMessage] NotificationEvent notification,
        [Topic] string userId) => notification;
}

// Client subscription
subscription {
  contentUpdated(contentId: "123") {
    id
    title
    updatedAt
    status
  }
}
```

### 4. Error Handling Strategy

#### GraphQL Error Standards Compliance
- **Structured Error Responses**: Following GraphQL specification
- **Error Classification**: Business logic, validation, system errors
- **Error Codes**: Standardized error codes for client handling
- **Contextual Information**: Detailed error context without sensitive data exposure

#### Implementation
```csharp
public class GlobalErrorFilter : IErrorFilter
{
    public IError OnError(IError error)
    {
        var exception = error.Exception;
        
        return exception switch
        {
            ValidationException validationEx => CreateValidationError(validationEx),
            UnauthorizedAccessException => CreateAuthError(),
            BusinessLogicException businessEx => CreateBusinessError(businessEx),
            _ => CreateSystemError(exception)
        };
    }
}
```

### 4. OpenTelemetry Integration

#### Monitoring Components
- **Distributed Tracing**: Request flow across federated services
- **Metrics Collection**: Query performance, error rates, resource usage
- **Logging**: Structured logging with correlation IDs
- **Custom Instrumentation**: Business-specific metrics

#### Configuration
```csharp
services.AddOpenTelemetry()
    .WithTracing(builder => builder
        .AddHotChocolateInstrumentation()
        .AddEntityFrameworkCoreInstrumentation()
        .AddHttpClientInstrumentation()
        .AddConsoleExporter()
        .AddJaegerExporter())
    .WithMetrics(builder => builder
        .AddHotChocolateInstrumentation()
        .AddRuntimeInstrumentation()
        .AddPrometheusExporter());
```

### 5. Entity Framework Core Data Layer

#### Design Principles
- **Domain-Driven Design**: Rich domain models with behavior
- **Repository Pattern**: Abstraction over data access
- **Unit of Work**: Transaction management
- **Query Optimization**: Efficient database queries with projections

#### Features
- **Global Query Filters**: Soft delete, tenant isolation
- **Change Tracking**: Audit trails and optimistic concurrency
- **Migrations**: Automated database schema management
- **Connection Resiliency**: Retry policies for transient failures

#### Example Configuration
```csharp
public class ContentDbContext : DbContext
{
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        // Global query filters
        modelBuilder.Entity<Article>()
            .HasQueryFilter(a => !a.IsDeleted);
        
        // Configurations
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(ContentDbContext).Assembly);
        
        // Indexes for GraphQL filtering
        modelBuilder.Entity<Article>()
            .HasIndex(a => new { a.CategoryId, a.PublishedAt })
            .HasDatabaseName("IX_Article_Category_Published");
    }
}
```

### 6. GraphQL Projections and Filtering

#### Dynamic Projections
- **SelectionSet Analysis**: Query field selection optimization
- **Automatic Includes**: Smart EF Core include generation
- **Performance Optimization**: Reduce over-fetching

#### Advanced Filtering
```csharp
[UseProjection]
[UseFiltering]
[UseSorting]
public async Task<IQueryable<Article>> GetArticlesAsync(
    [Service] ContentDbContext context,
    [Service] ISelection selection)
{
    return context.Articles
        .ProjectTo<ArticleType>(selection)
        .AsNoTracking();
}
```

## Query Cost Management

### Cost Analysis Engine

#### Cost Calculation Components
1. **Base Query Cost**: Fixed cost per query (10 points)
2. **Field Cost**: Variable cost per requested field (1-5 points)
3. **Complexity Multipliers**:
   - List fields: 2x multiplier
   - Nested objects: 1.5x multiplier per level
   - Computed fields: 3x multiplier
4. **Connection Costs**: Pagination-based costs
5. **Custom Field Costs**: Business-specific expensive operations

#### Cost Limits
```csharp
services
    .AddGraphQLServer()
    .AddQueryCostAnalyzer(options =>
    {
        options.MaximumAllowed = 1000;        // Per query
        options.DefaultCost = 1;              // Per field
        options.DefaultListCost = 10;         // Per list field
        options.IntrospectionCost = 1000;     // Introspection queries
        options.CreateCostLimitExceededError = CreateCostError;
    });
```

#### Cost Configuration Examples
```csharp
public class ArticleType : ObjectType<Article>
{
    protected override void Configure(IObjectTypeDescriptor<Article> descriptor)
    {
        descriptor.Field(a => a.Content)
            .Cost(5);  // Expensive text field
            
        descriptor.Field(a => a.Comments)
            .Cost(2)   // Base cost
            .ListCost(10); // Additional cost per item
            
        descriptor.Field(a => a.RelatedArticles)
            .Cost(25)  // Expensive computed field
            .Complexity(2); // Higher complexity multiplier
    }
}
```

### Rate Limiting Strategy

#### Multi-Tier Limits
1. **Anonymous Users**: 100 cost points per minute
2. **Authenticated Users**: 500 cost points per minute  
3. **Premium Users**: 2000 cost points per minute
4. **Admin Users**: 10000 cost points per minute

#### Implementation
```csharp
public class CostBasedRateLimitingMiddleware
{
    public async Task InvokeAsync(RequestDelegate context)
    {
        var costAnalysis = await CalculateQueryCost(context.Request);
        var userTier = GetUserTier(context.User);
        var remainingBudget = await GetRemainingBudget(userTier);
        
        if (costAnalysis.TotalCost > remainingBudget)
        {
            throw new RateLimitExceededException();
        }
        
        await DeductCost(userTier, costAnalysis.TotalCost);
        await next(context);
    }
}
```

## Deployment Architecture

### Container Strategy
- **Gateway**: Single container with hot reload capabilities
- **Services**: Individual containers per GraphQL service  
- **Databases**: Managed SQL instances or containerized for development
- **NATS Cluster**: High-availability NATS deployment with JetStream
- **Monitoring**: Separate container for observability stack

### Scaling Considerations
- **Horizontal Scaling**: Multiple instances behind load balancer
- **Database Scaling**: Read replicas for query optimization
- **NATS Clustering**: Multi-node NATS cluster for high availability
- **Message Persistence**: JetStream for guaranteed message delivery
- **CDN Integration**: Static asset delivery optimization

### Hot Reload Implementation
```csharp
services.AddGraphQLServer()
    .AddFusionGateway(builder => builder
        .ConfigureFromFile("gateway.fgp")
        .EnableHotReload()
        .UseFileWatcher());
```

## Security Considerations

### Authentication & Authorization
- **JWT Tokens**: Stateless authentication
- **Role-Based Access**: Granular permission system
- **Field-Level Security**: GraphQL directive-based authorization
- **Rate Limiting**: Cost-based and request-based limits

### Data Protection
- **Input Validation**: Comprehensive validation at all entry points
- **SQL Injection Prevention**: Parameterized queries through EF Core
- **Information Disclosure**: Careful error message handling
- **Audit Logging**: Complete request/response logging for security events

### Performance Optimization

#### NATS Performance Benefits
- **Low Latency**: Sub-millisecond message delivery
- **High Throughput**: Millions of messages per second capability
- **Memory Efficient**: Minimal memory footprint compared to traditional message brokers
- **Connection Multiplexing**: Single connection for all operations

### Caching Strategy
1. **NATS KV Store**: Simple key-value caching with TTL support
2. **DataLoader Caching**: Batch and cache database queries
3. **Schema Caching**: Compiled schema caching for gateway
4. **CDN Caching**: Static asset and image caching

#### NATS Configuration Example
```csharp
// Production NATS cluster configuration
services.AddNats(options =>
{
    options.Url = "nats://nats-1:4222,nats-2:4222,nats-3:4222";
    options.Name = "CMS-Service";
    options.MaxReconnects = -1; // Unlimited reconnects
    options.ReconnectWait = TimeSpan.FromSeconds(2);
    options.PingInterval = TimeSpan.FromMinutes(1);
    options.MaxPingsOut = 3;
});

// Enable JetStream with persistence
services.AddNatsJetStream(options =>
{
    options.RequestTimeout = TimeSpan.FromSeconds(5);
    options.PublishAsyncMaxPending = 1000;
});
```

### Database Optimization
- **Connection Pooling**: Efficient database connection management
- **Query Optimization**: Index strategies for GraphQL filtering
- **Lazy Loading**: Disabled in favor of explicit loading
- **Bulk Operations**: Efficient batch insert/update operations

### Monitoring & Alerting
- **Performance Metrics**: Response times, throughput, error rates
- **Business Metrics**: Query cost distribution, user activity
- **Infrastructure Metrics**: CPU, memory, database performance
- **Alert Thresholds**: Proactive issue detection and notification

## Development Guidelines

### Schema Design Principles
1. **Consistency**: Naming conventions and patterns
2. **Backward Compatibility**: Versioning through schema evolution
3. **Documentation**: Comprehensive field and type descriptions
4. **Testing**: Unit and integration tests for all resolvers

### Code Organization
- **Clean Architecture**: Separation of concerns
- **SOLID Principles**: Maintainable and testable code
- **Domain-Driven Design**: Rich domain models
- **Dependency Injection**: Loose coupling and testability

This architecture provides a robust, scalable foundation for a GraphQL-based CMS with enterprise-grade features including comprehensive cost management, observability, and performance optimization.