using System.Security.Claims;

namespace CMS.Gateway.Security;

public interface IRateLimitingService
{
    Task<bool> IsAllowedAsync(string userId, string userRole, int queryCost);
    Task<RateLimitInfo> GetRateLimitInfoAsync(string userId, string userRole);
}

public class RateLimitInfo
{
    public int Remaining { get; set; }
    public int Limit { get; set; }
    public DateTimeOffset Reset { get; set; }
    public int CostRemaining { get; set; }
    public int CostLimit { get; set; }
}

public class CostBasedRateLimitingService : IRateLimitingService
{
    private readonly ILogger<CostBasedRateLimitingService> _logger;
    private readonly IConfiguration _configuration;
    private readonly Dictionary<string, UserRateLimit> _rateLimits = new();
    private readonly SemaphoreSlim _semaphore = new(1, 1);

    public CostBasedRateLimitingService(
        ILogger<CostBasedRateLimitingService> logger,
        IConfiguration configuration)
    {
        _logger = logger;
        _configuration = configuration;
    }

    public async Task<bool> IsAllowedAsync(string userId, string userRole, int queryCost)
    {
        await _semaphore.WaitAsync();
        try
        {
            var key = $"{userRole}:{userId}";
            var now = DateTimeOffset.UtcNow;
            
            if (!_rateLimits.TryGetValue(key, out var rateLimit))
            {
                rateLimit = CreateRateLimit(userRole, now);
                _rateLimits[key] = rateLimit;
            }

            // Reset window if expired
            if (now >= rateLimit.WindowReset)
            {
                rateLimit.RequestsUsed = 0;
                rateLimit.CostUsed = 0;
                rateLimit.WindowReset = now.AddMinutes(1);
            }

            // Check limits
            var limits = GetLimitsForRole(userRole);
            if (rateLimit.RequestsUsed >= limits.RequestsPerWindow ||
                rateLimit.CostUsed + queryCost > limits.CostPerWindow)
            {
                _logger.LogWarning("Rate limit exceeded for user {UserId} with role {UserRole}. " +
                    "Requests: {RequestsUsed}/{RequestLimit}, Cost: {CostUsed}/{CostLimit}",
                    userId, userRole, rateLimit.RequestsUsed, limits.RequestsPerWindow,
                    rateLimit.CostUsed + queryCost, limits.CostPerWindow);
                return false;
            }

            // Update counters
            rateLimit.RequestsUsed++;
            rateLimit.CostUsed += queryCost;
            
            return true;
        }
        finally
        {
            _semaphore.Release();
        }
    }

    public async Task<RateLimitInfo> GetRateLimitInfoAsync(string userId, string userRole)
    {
        await _semaphore.WaitAsync();
        try
        {
            var key = $"{userRole}:{userId}";
            var now = DateTimeOffset.UtcNow;
            var limits = GetLimitsForRole(userRole);

            if (!_rateLimits.TryGetValue(key, out var rateLimit))
            {
                rateLimit = CreateRateLimit(userRole, now);
                _rateLimits[key] = rateLimit;
            }

            // Reset window if expired
            if (now >= rateLimit.WindowReset)
            {
                rateLimit.RequestsUsed = 0;
                rateLimit.CostUsed = 0;
                rateLimit.WindowReset = now.AddMinutes(1);
            }

            return new RateLimitInfo
            {
                Remaining = Math.Max(0, limits.RequestsPerWindow - rateLimit.RequestsUsed),
                Limit = limits.RequestsPerWindow,
                Reset = rateLimit.WindowReset,
                CostRemaining = Math.Max(0, limits.CostPerWindow - rateLimit.CostUsed),
                CostLimit = limits.CostPerWindow
            };
        }
        finally
        {
            _semaphore.Release();
        }
    }

    private UserRateLimit CreateRateLimit(string userRole, DateTimeOffset now)
    {
        return new UserRateLimit
        {
            UserRole = userRole,
            RequestsUsed = 0,
            CostUsed = 0,
            WindowReset = now.AddMinutes(1)
        };
    }

    private (int RequestsPerWindow, int CostPerWindow) GetLimitsForRole(string role)
    {
        return role switch
        {
            "Admin" => (50000, 100000),
            "Premium" => (5000, 10000),
            "Basic" => (1000, 2000),
            _ => (100, 500) // Anonymous
        };
    }

    private class UserRateLimit
    {
        public string UserRole { get; set; } = string.Empty;
        public int RequestsUsed { get; set; }
        public int CostUsed { get; set; }
        public DateTimeOffset WindowReset { get; set; }
    }
}

[AttributeUsage(AttributeTargets.Method | AttributeTargets.Class)]
public class AuthorizeAttribute : Attribute
{
    public string? Roles { get; set; }
    public string? Policy { get; set; }
}

public static class AuthorizationPolicies
{
    public const string Admin = "Admin";
    public const string Editor = "Editor";
    public const string Author = "Author";
    public const string Viewer = "Viewer";

    public static void Configure(IServiceCollection services)
    {
        services.AddAuthorization(options =>
        {
            options.AddPolicy(Admin, policy => 
                policy.RequireRole("Admin"));
                
            options.AddPolicy(Editor, policy => 
                policy.RequireRole("Admin", "Editor"));
                
            options.AddPolicy(Author, policy => 
                policy.RequireRole("Admin", "Editor", "Author"));
                
            options.AddPolicy(Viewer, policy => 
                policy.RequireAuthenticatedUser());
        });
    }
}