using Nine.Application.Services;
using Nine.Application.Services.PdfGenerators;
using Nine.Application.Services.Workflows;
using Nine.Core.Interfaces.Services;
using Nine.Infrastructure;
using Nine.Infrastructure.Data;
using Microsoft.Extensions.DependencyInjection;

namespace Nine.Application;

public static class DependencyInjection
{
    /// <summary>
    /// Register Application layer services and Infrastructure internally.
    /// This is the ONLY method products should call for dependency registration.
    /// Note: IDatabaseService must be registered by the product layer since it requires
    /// the product-specific Identity context (e.g., NineDbContext).
    /// </summary>
    public static IServiceCollection AddApplication(
        this IServiceCollection services,
        string connectionString,
        string? encryptionPassword = null,
        SqlCipherConnectionInterceptor? interceptor = null)
    {
        // Call Infrastructure registration internally with encryption interceptor
        services.AddInfrastructure(connectionString, encryptionPassword, interceptor);
        
        // Register all Application services
        services.AddScoped<ApplicationService>();
        services.AddScoped<CalendarEventService>();
        services.AddScoped<CalendarSettingsService>();
        services.AddScoped<DigestService>();
        services.AddScoped<DocumentNotificationService>();
        services.AddScoped<DocumentService>();
        services.AddScoped<DatabasePreviewService>();
        services.AddScoped<ExpenseDueService>();
        services.AddScoped<ExpenseGenerationService>();
        services.AddScoped<ExpensePaymentService>();
        services.AddScoped<FinancialReportService>();
        services.AddScoped<InspectionService>();
        services.AddScoped<InvoiceService>();
        services.AddScoped<LeaseNotificationService>();
        services.AddScoped<LeasePdfGenerator>();
        services.AddScoped<LeaseService>();
        services.AddScoped<LeaseWorkflowService>();
        services.AddScoped<MaintenanceNotificationService>();
        services.AddScoped<NoteService>();
        services.AddScoped<NotificationService>();
        services.AddScoped<OrganizationService>();
        services.AddScoped<PaymentService>();
        services.AddScoped<PropertyService>();
        services.AddScoped<RepairService>();
        services.AddScoped<PropertyExpenseService>();
        services.AddScoped<SampleDataWorkflowService>();
        services.AddScoped<ScheduledTaskService>();
        services.AddScoped<SchemaValidationService>();
        services.AddScoped<SecurityDepositService>();
        services.AddScoped<TenantService>();
        
        return services;
    }
}
