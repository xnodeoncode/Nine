using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Nine.Core.Validation;

namespace Nine.Core.Entities;
public class NotificationPreferences : BaseModel
{
    [Required]
    public string UserId { get; set; } = string.Empty;

    // In-App Notification Preferences
    public bool EnableInAppNotifications { get; set; } = true;

    // Digest Preferences
    public bool EnableDailyDigest { get; set; } = false;
    public TimeSpan DailyDigestTime { get; set; } = new TimeSpan(9, 0, 0); // 9 AM

    public bool EnableWeeklyDigest { get; set; } = false;
    public DayOfWeek WeeklyDigestDay { get; set; } = DayOfWeek.Monday;

    // Navigation
    [ForeignKey(nameof(OrganizationId))]
    public virtual Organization? Organization { get; set; }
}