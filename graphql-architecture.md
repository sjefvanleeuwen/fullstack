# GraphQL Application Architecture

## Overview

This document outlines the architecture for a scalable GraphQL-based Content Management System built with .NET 9 and Hot Chocolate v16. The architecture leverages GraphQL Federation with Hot Chocolate Fusion to create a distributed, maintainable, and performant system.

## Architecture Diagram

![GraphQL CMS Architecture](./diagrams/output/graphql-architecture.svg)

*The architecture diagram shows the complete Azure-based GraphQL CMS implementation with Hot Chocolate Gateway, federated microservices, and comprehensive observability.*

## Technology Stack

### Core Technologies
- **.NET 9**: Latest version of .NET for optimal performance and modern features
- **Hot Chocolate v16**: GraphQL server with advanced federation capabilities
- **Entity Framework Core**: Latest version for data access layer
- **SQL Server**: Primary database for relational data
- **Azure Service Bus / RabbitMQ**: Message queuing for async operations
- **Redis**: Caching and session management
- **OpenTelemetry**: Observability and performance monitoring

### GraphQL-Specific Components
- **Hot Chocolate Fusion**: Schema federation and composition
- **DataLoader**: Efficient data fetching and N+1 problem resolution
- **Query Cost Analysis**: Resource management and DoS protection
- **Schema Registry**: Centralized schema management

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
    .AddRedisSubscriptions()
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

### 3. Error Handling Strategy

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
- **Redis**: Managed cache service or container
- **Monitoring**: Separate container for observability stack

### Scaling Considerations
- **Horizontal Scaling**: Multiple instances behind load balancer
- **Database Scaling**: Read replicas for query optimization
- **Cache Strategy**: Distributed caching with Redis Cluster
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

## Performance Optimization

### Caching Strategy
1. **Response Caching**: Redis-based GraphQL response caching
2. **DataLoader Caching**: Batch and cache database queries
3. **Schema Caching**: Compiled schema caching for gateway
4. **CDN Caching**: Static asset and image caching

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