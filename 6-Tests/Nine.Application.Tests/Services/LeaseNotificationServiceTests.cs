using Microsoft.AspNetCore.SignalR;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Moq;
using Nine.Application.Services;
using Nine.Core.Constants;
using Nine.Core.Entities;
using Nine.Core.Interfaces.Services;
using Nine.Infrastructure.Data;
using Nine.Infrastructure.Hubs;

namespace Nine.Application.Tests.Services;

public sealed class LeaseNotificationServiceTests : IDisposable
{
    private readonly SqliteConnection _connection = new("Data Source=:memory:");
    private readonly TestApplicationDbContext _context;
    private readonly LeaseNotificationService _service;
    private readonly Guid _organizationId = Guid.NewGuid();
    private const string UserId = "lease-notification-user";

    public LeaseNotificationServiceTests()
    {
        _connection.Open();
        DbContextOptions<ApplicationDbContext> options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseSqlite(_connection)
            .Options;
        _context = new TestApplicationDbContext(options);
        _context.Database.EnsureCreated();

        Mock<IUserContextService> userContext = new();
        userContext.Setup(service => service.GetUserIdAsync()).ReturnsAsync(UserId);
        userContext.Setup(service => service.GetActiveOrganizationIdAsync()).ReturnsAsync(_organizationId);

        ApplicationUser user = new()
        {
            Id = UserId,
            UserName = "lease-notification",
            Email = "lease-notification@example.com",
            ActiveOrganizationId = _organizationId
        };
        _context.Users.Add(user);
        _context.Organizations.Add(new Organization
        {
            Id = _organizationId,
            Name = "Lease Notification Test",
            OwnerId = UserId,
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow
        });
        _context.OrganizationUsers.Add(new OrganizationUser
        {
            Id = Guid.NewGuid(),
            OrganizationId = _organizationId,
            UserId = UserId,
            Role = ApplicationConstants.OrganizationRoles.Owner,
            GrantedBy = UserId,
            GrantedOn = DateTime.UtcNow,
            IsActive = true,
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow
        });
        _context.SaveChanges();

        NotificationService notificationService = new(
            _context,
            userContext.Object,
            Options.Create(new ApplicationSettings()),
            Mock.Of<IHubContext<NotificationHub>>(),
            Mock.Of<ILogger<NotificationService>>());
        _service = new LeaseNotificationService(
            Mock.Of<ILogger<LeaseNotificationService>>(),
            _context,
            notificationService);
    }

    [Fact]
    public async Task RenewalReminders_MixedData_CreatesSeparateSampleAndRealNotifications()
    {
        await AddLeaseAsync(isSampleData: false, endDate: DateTime.Today.AddDays(90));
        await AddLeaseAsync(isSampleData: true, endDate: DateTime.Today.AddDays(90));

        await _service.SendLeaseRenewalRemindersAsync(_organizationId);

        List<Notification> notifications = await _context.Notifications
            .Where(n => n.Title == "90-Day Lease Renewal Notification")
            .OrderBy(n => n.IsSampleData)
            .ToListAsync();
        Assert.Equal(2, notifications.Count);
        Assert.False(notifications[0].IsSampleData);
        Assert.True(notifications[1].IsSampleData);
        Assert.All(notifications, notification =>
            Assert.DoesNotContain(Environment.NewLine + Environment.NewLine + Environment.NewLine, notification.Message));
    }

    private async Task AddLeaseAsync(bool isSampleData, DateTime endDate)
    {
        Guid propertyId = Guid.NewGuid();
        Guid tenantId = Guid.NewGuid();
        _context.Properties.Add(new Property
        {
            Id = propertyId,
            OrganizationId = _organizationId,
            Address = $"{Guid.NewGuid():N} Street",
            City = "Test City",
            State = "TS",
            ZipCode = "12345",
            PropertyType = ApplicationConstants.PropertyTypes.House,
            Status = ApplicationConstants.PropertyStatuses.Occupied,
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow,
            IsSampleData = isSampleData
        });
        _context.Tenants.Add(new Tenant
        {
            Id = tenantId,
            OrganizationId = _organizationId,
            FirstName = "Test",
            LastName = "Tenant",
            Email = $"{Guid.NewGuid():N}@example.com",
            IdentificationNumber = Guid.NewGuid().ToString("N"),
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow,
            IsSampleData = isSampleData
        });
        _context.Leases.Add(new Lease
        {
            Id = Guid.NewGuid(),
            OrganizationId = _organizationId,
            PropertyId = propertyId,
            TenantId = tenantId,
            StartDate = endDate.AddYears(-1),
            EndDate = endDate,
            MonthlyRent = 1500,
            Status = ApplicationConstants.LeaseStatuses.Active,
            IsActive = true,
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow,
            IsSampleData = isSampleData
        });
        await _context.SaveChangesAsync();
    }

    public void Dispose()
    {
        _context.Dispose();
        _connection.Dispose();
    }
}
