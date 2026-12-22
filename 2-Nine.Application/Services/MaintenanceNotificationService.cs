using Nine.Core.Constants;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Nine.Application.Services;

/// <summary>
/// Service responsible for generating and sending maintenance status summaries.
/// Provides weekly reports on maintenance request metrics, pending work, and alerts.
/// </summary>
public class MaintenanceNotificationService
{
    private readonly ILogger<MaintenanceNotificationService> _logger;
    private readonly ApplicationDbContext _dbContext;
    private readonly NotificationService _notificationService;

    public MaintenanceNotificationService(
        ILogger<MaintenanceNotificationService> logger,
        ApplicationDbContext dbContext,
        NotificationService notificationService)
    {
        _logger = logger;
        _dbContext = dbContext;
        _notificationService = notificationService;
    }
}
