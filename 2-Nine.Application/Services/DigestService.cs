using Nine.Core.Constants;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Nine.Application.Services;

/// <summary>
/// Service responsible for generating and sending daily and weekly digest emails to users.
/// Consolidates activity metrics and notifications into scheduled email summaries.
/// </summary>
public class DigestService
{
    private readonly ILogger<DigestService> _logger;
    private readonly ApplicationDbContext _dbContext;
    private readonly NotificationService _notificationService;

    public DigestService(
        ILogger<DigestService> logger,
        ApplicationDbContext dbContext,
        NotificationService notificationService)
    {
        _logger = logger;
        _dbContext = dbContext;
        _notificationService = notificationService;
    }

}
