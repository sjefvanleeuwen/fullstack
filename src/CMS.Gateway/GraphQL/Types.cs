namespace CMS.Gateway.GraphQL;

public class Query
{
    public string GetHello() => "Hello from CMS Gateway!";
    
    public async Task<string> GetVersion()
    {
        await Task.CompletedTask;
        return "1.0.0";
    }
    
    public HealthStatus GetHealth()
    {
        return new HealthStatus
        {
            Status = "Healthy",
            Timestamp = DateTimeOffset.UtcNow,
            Version = "1.0.0"
        };
    }
}

public class Mutation
{
    public async Task<string> Echo(string message)
    {
        await Task.CompletedTask;
        return $"Echo: {message}";
    }
}

public class Subscription
{
    public async IAsyncEnumerable<string> OnHeartbeat()
    {
        while (true)
        {
            await Task.Delay(5000);
            yield return $"Heartbeat at {DateTimeOffset.UtcNow:yyyy-MM-dd HH:mm:ss}";
        }
    }
}

public class HealthStatus
{
    public string Status { get; set; } = string.Empty;
    public DateTimeOffset Timestamp { get; set; }
    public string Version { get; set; } = string.Empty;
}