using Microsoft.Extensions.Diagnostics.HealthChecks;

namespace CMS.Gateway.Extensions;

public static class ServiceCollectionExtensions
{
    public static IServiceCollection AddNatsHealthCheck(this IHealthChecksBuilder builder)
    {
        return builder.Services.AddHealthChecks()
            .AddCheck<NatsHealthCheck>("nats")
            .Services;
    }
}

public class NatsHealthCheck : IHealthCheck
{
    private readonly ILogger<NatsHealthCheck> _logger;

    public NatsHealthCheck(ILogger<NatsHealthCheck> logger)
    {
        _logger = logger;
    }

    public async Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context,
        CancellationToken cancellationToken = default)
    {
        try
        {
            // For now, just return healthy since we don't have NATS connection configured
            await Task.CompletedTask;
            return HealthCheckResult.Healthy("NATS connection check placeholder");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "NATS health check failed");
            return HealthCheckResult.Unhealthy("NATS connection failed", ex);
        }
    }
}

// Event Data Models for future NATS integration
public record ContentCreatedEvent(string ContentId, string Title, string AuthorId, DateTimeOffset CreatedAt);
public record ContentUpdatedEvent(string ContentId, DateTimeOffset UpdatedAt);
public record ContentPublishedEvent(string ContentId, DateTimeOffset PublishedAt);

public record UserCreatedEvent(string UserId, string Username, string Email, DateTimeOffset CreatedAt);
public record UserUpdatedEvent(string UserId, DateTimeOffset UpdatedAt);
public record UserLoginEvent(string UserId, DateTimeOffset LoginAt, string IpAddress);

public record PageViewEvent(string Page, string? UserId, string IpAddress, DateTimeOffset Timestamp);
public record ContentInteractionEvent(string ContentId, string Action, string? UserId, DateTimeOffset Timestamp);