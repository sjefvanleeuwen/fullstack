using CMS.Gateway.Security;
using HotChocolate;
using System.Security.Claims;

namespace CMS.Gateway.Middleware;

public class RateLimitingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly IRateLimitingService _rateLimitingService;
    private readonly ILogger<RateLimitingMiddleware> _logger;

    public RateLimitingMiddleware(
        RequestDelegate next,
        IRateLimitingService rateLimitingService,
        ILogger<RateLimitingMiddleware> logger)
    {
        _next = next;
        _rateLimitingService = rateLimitingService;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        // Skip rate limiting for non-GraphQL requests
        if (!context.Request.Path.StartsWithSegments("/graphql"))
        {
            await _next(context);
            return;
        }

        var userId = GetUserId(context);
        var userRole = GetUserRole(context);
        
        // For GraphQL, we'll handle rate limiting in the query execution phase
        // This middleware is more for setting up the context
        context.Items["UserId"] = userId;
        context.Items["UserRole"] = userRole;

        var rateLimitInfo = await _rateLimitingService.GetRateLimitInfoAsync(userId, userRole);
        
        // Add rate limit headers
        context.Response.Headers["X-RateLimit-Limit"] = rateLimitInfo.Limit.ToString();
        context.Response.Headers["X-RateLimit-Remaining"] = rateLimitInfo.Remaining.ToString();
        context.Response.Headers["X-RateLimit-Reset"] = rateLimitInfo.Reset.ToUnixTimeSeconds().ToString();
        context.Response.Headers["X-CostLimit-Limit"] = rateLimitInfo.CostLimit.ToString();
        context.Response.Headers["X-CostLimit-Remaining"] = rateLimitInfo.CostRemaining.ToString();

        await _next(context);
    }

    private static string GetUserId(HttpContext context)
    {
        var userId = context.User?.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        return userId ?? context.Connection.RemoteIpAddress?.ToString() ?? "anonymous";
    }

    private static string GetUserRole(HttpContext context)
    {
        return context.User?.FindFirst(ClaimTypes.Role)?.Value ?? "Anonymous";
    }
}

public class GlobalErrorHandler
{
    private readonly ILogger<GlobalErrorHandler> _logger;

    public GlobalErrorHandler(ILogger<GlobalErrorHandler> logger)
    {
        _logger = logger;
    }

    public IError OnError(IError error)
    {
        // Log the error
        _logger.LogError(error.Exception, "GraphQL Error: {Message}", error.Message);

        // Handle different types of exceptions
        return error.Exception switch
        {
            UnauthorizedAccessException => CreateUnauthorizedError(),
            ArgumentException argEx => CreateValidationError(argEx),
            InvalidOperationException opEx => CreateBusinessLogicError(opEx),
            TimeoutException => CreateTimeoutError(),
            _ => CreateSystemError(error)
        };
    }

    private static IError CreateUnauthorizedError()
    {
        return new Error(
            "You are not authorized to perform this operation.",
            code: "UNAUTHORIZED");
    }

    private static IError CreateValidationError(ArgumentException exception)
    {
        return new Error(
            exception.Message,
            code: "VALIDATION_ERROR",
            extensions: new Dictionary<string, object?>
            {
                ["field"] = exception.ParamName
            });
    }

    private static IError CreateBusinessLogicError(InvalidOperationException exception)
    {
        return new Error(
            exception.Message,
            code: "BUSINESS_LOGIC_ERROR");
    }

    private static IError CreateTimeoutError()
    {
        return new Error(
            "The operation timed out. Please try again.",
            code: "TIMEOUT");
    }

    private static IError CreateSystemError(IError originalError)
    {
        return new Error(
            "An internal server error occurred.",
            code: "INTERNAL_ERROR",
            extensions: new Dictionary<string, object?>
            {
                ["originalMessage"] = originalError.Message,
                ["timestamp"] = DateTimeOffset.UtcNow
            });
    }
}