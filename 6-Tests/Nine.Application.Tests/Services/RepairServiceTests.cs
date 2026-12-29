using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Moq;
using Nine.Application.Services;
using Nine.Core.Constants;
using Nine.Core.Entities;
using Nine.Core.Interfaces;
using Nine.Core.Interfaces.Services;
using Nine.Infrastructure.Data;

namespace Nine.Application.Tests;

public sealed class RepairServiceTests : IDisposable
{
    private readonly SqliteConnection _connection = new("DataSource=:memory:");
    private readonly TestApplicationDbContext _context;
    private readonly Mock<ICalendarEventService> _calendarEventService = new();
    private readonly RepairService _service;
    private readonly Guid _organizationId = Guid.NewGuid();
    private readonly Guid _propertyId = Guid.NewGuid();
    private readonly List<DateTime?> _calendarDates = new();
    private const string UserId = "repair-test-user";

    public RepairServiceTests()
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

        _calendarEventService
            .Setup(service => service.CreateOrUpdateEventAsync(It.IsAny<Repair>()))
            .Callback<Repair>(repair => _calendarDates.Add(repair.CompletedOn))
            .ReturnsAsync((CalendarEvent?)null);

        _context.Users.Add(new ApplicationUser
        {
            Id = UserId,
            UserName = "repair-test",
            Email = "repair@test.example",
            ActiveOrganizationId = _organizationId
        });
        _context.Organizations.Add(new Organization
        {
            Id = _organizationId,
            Name = "Repair Test Organization",
            OwnerId = UserId,
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow
        });
        _context.Properties.Add(new Property
        {
            Id = _propertyId,
            OrganizationId = _organizationId,
            Address = "1 Repair Lane",
            City = "Test City",
            State = "TS",
            ZipCode = "12345",
            PropertyType = ApplicationConstants.PropertyTypes.House,
            Status = ApplicationConstants.PropertyStatuses.Available,
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow
        });
        _context.SaveChanges();

        _service = new RepairService(
            _context,
            Mock.Of<ILogger<RepairService>>(),
            userContext.Object,
            Options.Create(new ApplicationSettings()),
            _calendarEventService.Object);
    }

    [Fact]
    public async Task CreateAndUpdateAsync_SynchronizeRepairCalendarEvent()
    {
        Repair repair = await _service.CreateAsync(new Repair
        {
            PropertyId = _propertyId,
            Description = "Replace exterior light",
            RepairType = ApplicationConstants.RepairTypes.Electrical,
            CreatedBy = UserId,
            CreatedOn = DateTime.UtcNow
        });

        repair.CompletedOn = DateTime.UtcNow;
        await _service.UpdateAsync(repair);

        _calendarEventService.Verify(
            service => service.CreateOrUpdateEventAsync(It.IsAny<Repair>()),
            Times.Exactly(2));
        Assert.Null(_calendarDates[0]);
        Assert.NotNull(_calendarDates[1]);
    }

    public void Dispose()
    {
        _context.Dispose();
        _connection.Dispose();
    }
}
