namespace CMS.Gateway.Configuration;

public class NatsOptions
{
    public string ConnectionString { get; set; } = "nats://localhost:4222";
    public string ServiceName { get; set; } = "CMS.Gateway";
    public int MaxReconnects { get; set; } = -1; // Unlimited
    public int ReconnectWaitSeconds { get; set; } = 2;
    public int PingIntervalMinutes { get; set; } = 1;
    public int MaxPingsOut { get; set; } = 3;
    public bool EnableJetStream { get; set; } = true;
    public int RequestTimeoutSeconds { get; set; } = 5;
    public int PublishAsyncMaxPending { get; set; } = 1000;
}

public class JwtOptions
{
    public string Issuer { get; set; } = "cms-gateway";
    public string Audience { get; set; } = "cms-api";
    public string SecretKey { get; set; } = "your-super-secret-key-minimum-256-bits";
    public int ExpirationMinutes { get; set; } = 60;
    public int RefreshTokenExpirationDays { get; set; } = 7;
}

public class CostAnalysisOptions
{
    public int MaximumAllowed { get; set; } = 1000;
    public int DefaultCost { get; set; } = 1;
    public int DefaultListCost { get; set; } = 10;
    public int IntrospectionCost { get; set; } = 1000;
    public Dictionary<string, int> UserTierLimits { get; set; } = new()
    {
        ["Anonymous"] = 100,
        ["Basic"] = 500,
        ["Premium"] = 2000,
        ["Admin"] = 10000
    };
}

public class RateLimitingOptions
{
    public int WindowSizeMinutes { get; set; } = 1;
    public Dictionary<string, RateLimitRule> Rules { get; set; } = new()
    {
        ["Anonymous"] = new() { RequestsPerWindow = 100, CostPerWindow = 500 },
        ["Basic"] = new() { RequestsPerWindow = 1000, CostPerWindow = 2000 },
        ["Premium"] = new() { RequestsPerWindow = 5000, CostPerWindow = 10000 },
        ["Admin"] = new() { RequestsPerWindow = 50000, CostPerWindow = 100000 }
    };
}

public class RateLimitRule
{
    public int RequestsPerWindow { get; set; }
    public int CostPerWindow { get; set; }
}

public class TelemetryOptions
{
    public bool EnableTracing { get; set; } = true;
    public bool EnableMetrics { get; set; } = true;
    public bool EnableLogging { get; set; } = true;
    public string ServiceName { get; set; } = "CMS.Gateway";
    public string ServiceVersion { get; set; } = "1.0.0";
    public JaegerOptions Jaeger { get; set; } = new();
    public PrometheusOptions Prometheus { get; set; } = new();
}

public class JaegerOptions
{
    public string Endpoint { get; set; } = "http://localhost:14268/api/traces";
    public bool Enabled { get; set; } = false;
}

public class PrometheusOptions
{
    public string Endpoint { get; set; } = "/metrics";
    public bool Enabled { get; set; } = true;
}