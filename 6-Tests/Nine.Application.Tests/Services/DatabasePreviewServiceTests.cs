using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging.Abstractions;
using Moq;
using Nine.Application.Services;
using Nine.Core.Entities;
using Nine.Core.Interfaces;
using Nine.Core.Interfaces.Services;
using Nine.Infrastructure.Data;
using Nine.Infrastructure.Interfaces;

namespace Nine.Application.Tests;

public sealed class DatabasePreviewServiceTests : IDisposable
{
    private readonly string _tempDirectory = Path.Combine(
        Path.GetTempPath(),
        $"nine-import-tests-{Guid.NewGuid():N}");
    private readonly SqliteConnection _activeConnection = new("DataSource=:memory:");
    private readonly TestApplicationDbContext _activeContext;

    public DatabasePreviewServiceTests()
    {
        _activeConnection.Open();
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseSqlite(_activeConnection)
            .Options;
        _activeContext = new TestApplicationDbContext(options);
        _activeContext.Database.EnsureCreated();
    }

    [Fact]
    public async Task ImportFromPreviewAsync_ExcludesSampleData()
    {
        var backupPath = Path.Combine(_tempDirectory, "Backups", "sample-data.db");
        Directory.CreateDirectory(Path.GetDirectoryName(backupPath)!);

        await using (var backupContext = CreateFileContext(backupPath))
        {
            await backupContext.Database.EnsureCreatedAsync();
            var sourceOrganizationId = Guid.NewGuid();
            var sourceUserId = "source-user";

            backupContext.Users.Add(new ApplicationUser
            {
                Id = sourceUserId,
                UserName = "source",
                Email = "source@example.com",
                ActiveOrganizationId = sourceOrganizationId
            });
            backupContext.Organizations.Add(new Organization
            {
                Id = sourceOrganizationId,
                Name = "Source Organization",
                OwnerId = sourceUserId,
                CreatedBy = sourceUserId,
                CreatedOn = DateTime.UtcNow
            });
            backupContext.Properties.AddRange(
                NewProperty(sourceOrganizationId, "1 User Data St", sourceUserId, isSampleData: false),
                NewProperty(sourceOrganizationId, "2 Sample Data St", sourceUserId, isSampleData: true));
            await backupContext.SaveChangesAsync();
        }

        var activeOrganizationId = Guid.NewGuid();
        var activeUserId = "active-user";
        var pathService = new Mock<IPathService>();
        pathService.Setup(service => service.GetDatabasePathAsync())
            .ReturnsAsync(Path.Combine(_tempDirectory, "active.db"));
        var userContext = new Mock<IUserContextService>();
        userContext.Setup(service => service.GetActiveOrganizationIdAsync())
            .ReturnsAsync(activeOrganizationId);
        userContext.Setup(service => service.GetUserIdAsync())
            .ReturnsAsync(activeUserId);

        var service = new DatabasePreviewService(
            pathService.Object,
            Mock.Of<IKeychainService>(),
            _activeContext,
            userContext.Object,
            NullLogger<DatabasePreviewService>.Instance);

        var result = await service.ImportFromPreviewAsync("sample-data.db", null);

        Assert.True(result.Success, result.Message);
        Assert.Equal(1, result.PropertiesImported);
        Assert.Equal(1, result.SampleDataSkipped);
        Assert.Collection(
            await _activeContext.Properties.IgnoreQueryFilters().ToListAsync(),
            property =>
            {
                Assert.Equal("1 User Data St", property.Address);
                Assert.Equal(activeOrganizationId, property.OrganizationId);
                Assert.False(property.IsActive);
                Assert.True(property.IsArchived);
                Assert.False(property.IsSampleData);
            });
    }

    private static TestApplicationDbContext CreateFileContext(string databasePath)
    {
        var connectionString = new SqliteConnectionStringBuilder
        {
            DataSource = databasePath,
            Pooling = false
        }.ToString();
        var options = new DbContextOptionsBuilder<ApplicationDbContext>()
            .UseSqlite(connectionString)
            .Options;
        return new TestApplicationDbContext(options);
    }

    private static Property NewProperty(
        Guid organizationId,
        string address,
        string createdBy,
        bool isSampleData)
        => new()
        {
            Id = Guid.NewGuid(),
            OrganizationId = organizationId,
            Address = address,
            City = "Test City",
            State = "TS",
            ZipCode = "12345",
            PropertyType = "House",
            Status = Nine.Core.Constants.ApplicationConstants.PropertyStatuses.Available,
            IsActive = true,
            IsSampleData = isSampleData,
            CreatedBy = createdBy,
            CreatedOn = DateTime.UtcNow
        };

    public void Dispose()
    {
        _activeContext.Dispose();
        _activeConnection.Dispose();
        if (Directory.Exists(_tempDirectory))
            Directory.Delete(_tempDirectory, recursive: true);
    }
}
