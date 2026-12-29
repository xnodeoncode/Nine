using Nine.Application.Services;
using Nine.Core.Constants;
using Nine.Core.Entities;
using Nine.Core.Interfaces.Services;
using Nine.Entities;
using Nine.Infrastructure.Data;
using Nine.Infrastructure.Hubs;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;
using Moq;
using Xunit;

namespace Nine.Application.Tests
{
    public class NotificationServiceTests : IDisposable
    {
        private readonly SqliteConnection _connection;
        private readonly TestApplicationDbContext _context;
        private readonly NotificationService _service;
        private readonly Mock<IUserContextService> _mockUserContext;
        private readonly Guid _testOrgId;
        private readonly string _testUserId;

        public NotificationServiceTests()
        {
            // Setup SQLite in-memory database
            _connection = new SqliteConnection("Data Source=:memory:");
            _connection.Open();

            var options = new DbContextOptionsBuilder<ApplicationDbContext>()
                .UseSqlite(_connection)
                .Options;

            _context = new TestApplicationDbContext(options);
            _context.Database.EnsureCreated();

            // Setup test organization and user
            _testUserId = Guid.NewGuid().ToString();
            _testOrgId = Guid.NewGuid();

            var testUser = new ApplicationUser
            {
                Id = _testUserId,
                UserName = "testuser",
                Email = "test@example.com",
                ActiveOrganizationId = _testOrgId
            };

            var testOrg = new Organization
            {
                Id = _testOrgId,
                Name = "Test Organization",
                OwnerId = _testUserId,
                IsActive = true,
                CreatedBy = _testUserId,
                CreatedOn = DateTime.UtcNow
            };

            _context.Users.Add(testUser);
            _context.Organizations.Add(testOrg);
            _context.SaveChanges();

            // Mock IUserContextService
            _mockUserContext = new Mock<IUserContextService>();
            _mockUserContext.Setup(x => x.GetUserIdAsync())
                .ReturnsAsync(_testUserId);
            _mockUserContext.Setup(x => x.GetActiveOrganizationIdAsync())
                .ReturnsAsync(_testOrgId);
            _mockUserContext.Setup(x => x.GetUserNameAsync())
                .ReturnsAsync("testuser");
            _mockUserContext.Setup(x => x.GetUserEmailAsync())
                .ReturnsAsync("test@example.com");
            _mockUserContext.Setup(x => x.GetOrganizationIdAsync())
                .ReturnsAsync(_testOrgId);


            // Setup ApplicationSettings
            var settings = Options.Create(new ApplicationSettings
            {
                AppName = "Nine",
                Version = "0.3.0"
            });

            // Create NotificationService
            _service = new NotificationService(
                _context,
                _mockUserContext.Object,
                settings,
                Mock.Of<IHubContext<NotificationHub>>(),
                new NullLogger<NotificationService>());
        }

        [Fact]
        public async Task SendNotificationAsync_CreatesInAppNotification()
        {
            // Arrange
            var title = "Test Notification";
            var message = "Test message content";

            // Act
            var notification = await _service.SendNotificationAsync(
                _testUserId,
                title,
                message,
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.System);

            // Assert
            Assert.NotNull(notification);
            Assert.Equal(title, notification.Title);
            Assert.Equal(message, notification.Message);
            Assert.Equal(NotificationConstants.Types.Info, notification.Type);
            Assert.Equal(NotificationConstants.Categories.System, notification.Category);
            Assert.False(notification.IsRead);
            Assert.Null(notification.ReadOn);
            Assert.True(notification.SendInApp);
            Assert.Equal(_testOrgId, notification.OrganizationId);
            Assert.Equal(_testUserId, notification.RecipientUserId);
        }

        [Fact]
        public async Task SendNotificationAsync_WithRelatedEntity_SavesReference()
        {
            // Arrange
            var relatedEntityId = Guid.NewGuid();
            var relatedEntityType = "Lease";

            // Act
            var notification = await _service.SendNotificationAsync(
                _testUserId,
                "Entity Notification",
                "Related to lease",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.Lease,
                relatedEntityId,
                relatedEntityType);

            // Assert
            Assert.NotNull(notification);
            Assert.Equal(relatedEntityId, notification.RelatedEntityId);
            Assert.Equal(relatedEntityType, notification.RelatedEntityType);
        }

        [Fact]
        public async Task SendNotificationAsync_WithSampleProperty_InheritsSampleData()
        {
            var property = new Property
            {
                Id = Guid.NewGuid(),
                OrganizationId = _testOrgId,
                Address = "1 Sample Street",
                City = "Test City",
                State = "TS",
                ZipCode = "12345",
                PropertyType = ApplicationConstants.PropertyTypes.House,
                Status = ApplicationConstants.PropertyStatuses.Available,
                CreatedBy = ApplicationConstants.SystemUser.Id,
                CreatedOn = DateTime.UtcNow,
                IsSampleData = true
            };
            _context.Properties.Add(property);
            await _context.SaveChangesAsync();

            var notification = await _service.SendNotificationAsync(
                _testUserId,
                "Sample property event",
                "Sample message",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.Property,
                property.Id,
                ApplicationConstants.EntityTypes.Property);

            Assert.True(notification.IsSampleData);
        }

        [Fact]
        public async Task NotifyAllUsersAsync_WithSampleAggregate_MarksEachNotificationAsSampleData()
        {
            _context.OrganizationUsers.Add(new OrganizationUser
            {
                OrganizationId = _testOrgId,
                UserId = _testUserId,
                Role = ApplicationConstants.OrganizationRoles.Owner,
                GrantedBy = _testUserId,
                GrantedOn = DateTime.UtcNow,
                CreatedBy = _testUserId
            });
            await _context.SaveChangesAsync();

            await _service.NotifyAllUsersAsync(
                _testOrgId,
                "Sample aggregate",
                "Sample message",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.Lease,
                null,
                ApplicationConstants.EntityTypes.Lease,
                isSampleData: true);

            Notification notification = await _context.Notifications
                .SingleAsync(n => n.Title == "Sample aggregate");
            Assert.True(notification.IsSampleData);
        }


        [Fact]
        public async Task MarkAsReadAsync_UpdatesNotificationStatus()
        {
            // Arrange
            var notification = await _service.SendNotificationAsync(
                _testUserId,
                "Test",
                "Message",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.System);

            Assert.False(notification.IsRead);
            Assert.Null(notification.ReadOn);

            // Act
            await _service.MarkAsReadAsync(notification.Id);

            // Assert
            var updated = await _context.Notifications.FindAsync(notification.Id);
            Assert.NotNull(updated);
            Assert.True(updated.IsRead);
            Assert.NotNull(updated.ReadOn);
        }

        [Fact]
        public async Task MarkAsReadAsync_HandlesNonExistentNotification()
        {
            // Arrange
            var nonExistentId = Guid.NewGuid();

            // Act & Assert - should not throw
            await _service.MarkAsReadAsync(nonExistentId);
        }

        [Fact]
        public async Task GetUnreadNotificationsAsync_ReturnsOnlyUnreadForCurrentUser()
        {
            // Arrange
            await _service.SendNotificationAsync(
                _testUserId,
                "Unread 1",
                "Message 1",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.System);

            var notification2 = await _service.SendNotificationAsync(
                _testUserId,
                "Unread 2",
                "Message 2",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.System);

            await _service.MarkAsReadAsync(notification2.Id);

            // Act
            var unread = await _service.GetUnreadNotificationsAsync();

            // Assert
            Assert.Single(unread);
            Assert.Equal("Unread 1", unread[0].Title);
            Assert.False(unread[0].IsRead);
        }

        [Fact]
        public async Task GetNotificationHistoryAsync_ReturnsAllNotificationsForCurrentUser()
        {
            // Arrange
            var notification1 = await _service.SendNotificationAsync(
                _testUserId,
                "Notification 1",
                "Message 1",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.System);

            var notification2 = await _service.SendNotificationAsync(
                _testUserId,
                "Notification 2",
                "Message 2",
                NotificationConstants.Types.Warning,
                NotificationConstants.Categories.Payment);

            await _service.MarkAsReadAsync(notification1.Id);

            // Act
            var history = await _service.GetNotificationHistoryAsync(100);

            // Assert
            Assert.Equal(2, history.Count);
            Assert.Contains(history, n => n.Title == "Notification 1" && n.IsRead);
            Assert.Contains(history, n => n.Title == "Notification 2" && !n.IsRead);
        }

        [Fact]
        public async Task GetNotificationHistoryAsync_RespectsCountLimit()
        {
            // Arrange
            for (int i = 0; i < 5; i++)
            {
                await _service.SendNotificationAsync(
                    _testUserId,
                    $"Notification {i}",
                    $"Message {i}",
                    NotificationConstants.Types.Info,
                    NotificationConstants.Categories.System);
            }

            // Act
            var history = await _service.GetNotificationHistoryAsync(3);

            // Assert
            Assert.Equal(3, history.Count);
        }

        [Fact]
        public async Task Notifications_AreIsolatedByOrganization()
        {
            // Arrange
            var otherOrgId = Guid.NewGuid();
            var otherUserId = "other-user-456";

            var otherUser = new ApplicationUser
            {
                Id = otherUserId,
                UserName = "otheruser",
                Email = "other@example.com",
                ActiveOrganizationId = otherOrgId
            };

            var otherOrg = new Organization
            {
                Id = otherOrgId,
                Name = "Other Organization",
                OwnerId = otherUserId,
                IsActive = true,
                CreatedBy = otherUserId,
                CreatedOn = DateTime.UtcNow
            };

            _context.Users.Add(otherUser);
            _context.Organizations.Add(otherOrg);
            await _context.SaveChangesAsync();

            // Create notification for test user
            await _service.SendNotificationAsync(
                _testUserId,
                "Test User Notification",
                "Message for test user",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.System);

            // Create notification for other user's org directly
            var otherNotification = new Notification
            {
                Id = Guid.NewGuid(),
                OrganizationId = otherOrgId,
                RecipientUserId = otherUserId,
                Title = "Other User Notification",
                Message = "Message for other user",
                Type = NotificationConstants.Types.Info,
                Category = NotificationConstants.Categories.System,
                SentOn = DateTime.UtcNow,
                CreatedBy = otherUserId,
                CreatedOn = DateTime.UtcNow
            };
            _context.Notifications.Add(otherNotification);
            await _context.SaveChangesAsync();

            // Act
            var unread = await _service.GetUnreadNotificationsAsync();

            // Assert
            Assert.Single(unread);
            Assert.Equal("Test User Notification", unread[0].Title);
            Assert.Equal(_testOrgId, unread[0].OrganizationId);
        }

        [Fact]
        public async Task SendNotificationAsync_CreatesDefaultPreferencesForNewUser()
        {
            // Arrange
            var newUserId = "new-user-789";
            var newUser = new ApplicationUser
            {
                Id = newUserId,
                UserName = "newuser",
                Email = "new@example.com",
                ActiveOrganizationId = _testOrgId
            };
            _context.Users.Add(newUser);
            await _context.SaveChangesAsync();

            // Act
            var notification = await _service.SendNotificationAsync(
                newUserId,
                "First Notification",
                "Welcome",
                NotificationConstants.Types.Info,
                NotificationConstants.Categories.System);

            // Assert
            var prefs = await _context.NotificationPreferences
                .FirstOrDefaultAsync(p => p.UserId == newUserId && p.OrganizationId == _testOrgId);

            Assert.NotNull(prefs);
            Assert.True(prefs.EnableInAppNotifications);
        }

        public void Dispose()
        {
            _context?.Dispose();
            _connection?.Dispose();
        }
    }
}