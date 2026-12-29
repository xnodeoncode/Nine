using Microsoft.EntityFrameworkCore;
using Nine.Core.Constants;
using Nine.Core.Entities;
using Nine.Core.Interfaces.Services;

namespace Nine.Application.Services;

/// <summary>
/// Manages security deposit collection, lookup, and refund processing.
/// </summary>
public class SecurityDepositService
{
    private readonly ApplicationDbContext _context;
    private readonly IUserContextService _userContext;

    public SecurityDepositService(ApplicationDbContext context, IUserContextService userContext)
    {
        _context = context;
        _userContext = userContext;
    }

    public async Task<SecurityDeposit> CollectSecurityDepositAsync(
        Guid leaseId,
        decimal amount,
        string paymentMethod,
        string? transactionReference,
        Guid? tenantId = null)
    {
        string? userId = await _userContext.GetUserIdAsync();
        Guid? organizationId = await _userContext.GetActiveOrganizationIdAsync();
        if (!organizationId.HasValue)
            throw new InvalidOperationException("Organization context is required");

        Lease? lease = await _context.Leases
            .Include(l => l.Tenant)
            .FirstOrDefaultAsync(l =>
                l.Id == leaseId &&
                l.OrganizationId == organizationId &&
                !l.IsArchived);
        if (lease == null)
            throw new InvalidOperationException($"Lease {leaseId} not found");

        SecurityDeposit? existingDeposit = await _context.SecurityDeposits
            .FirstOrDefaultAsync(sd =>
                sd.LeaseId == leaseId &&
                sd.OrganizationId == organizationId &&
                !sd.IsArchived);
        if (existingDeposit != null)
            throw new InvalidOperationException($"Security deposit already exists for lease {leaseId}");

        Guid depositTenantId = tenantId ?? lease.TenantId;
        if (depositTenantId == Guid.Empty)
            throw new InvalidOperationException($"Tenant ID is required for lease {leaseId}");

        SecurityDeposit deposit = new()
        {
            OrganizationId = organizationId.Value,
            LeaseId = leaseId,
            TenantId = depositTenantId,
            Amount = amount,
            DateReceived = DateTime.UtcNow,
            PaymentMethod = paymentMethod,
            TransactionReference = transactionReference,
            Status = ApplicationConstants.SecurityDepositStatuses.Held,
            CreatedBy = userId ?? string.Empty,
            CreatedOn = DateTime.UtcNow
        };

        _context.SecurityDeposits.Add(deposit);
        await _context.SaveChangesAsync();
        return deposit;
    }

    public async Task<SecurityDeposit?> GetSecurityDepositByLeaseIdAsync(Guid leaseId)
    {
        Guid? organizationId = await _userContext.GetActiveOrganizationIdAsync();
        return await _context.SecurityDeposits
            .Include(sd => sd.Lease)
            .Include(sd => sd.Tenant)
            .FirstOrDefaultAsync(sd =>
                sd.LeaseId == leaseId &&
                sd.OrganizationId == organizationId &&
                !sd.IsArchived);
    }

    public async Task<List<SecurityDeposit>> GetSecurityDepositsAsync(string? status = null)
    {
        Guid? organizationId = await _userContext.GetActiveOrganizationIdAsync();
        IQueryable<SecurityDeposit> query = _context.SecurityDeposits
            .Where(sd => sd.OrganizationId == organizationId && !sd.IsArchived);

        if (!string.IsNullOrEmpty(status))
            query = query.Where(sd => sd.Status == status);

        return await query
            .Include(sd => sd.Lease)
                .ThenInclude(l => l.Property)
            .Include(sd => sd.Tenant)
            .OrderByDescending(sd => sd.DateReceived)
            .ToListAsync();
    }

    public async Task<decimal> CalculateRefundAmountAsync(
        Guid securityDepositId,
        decimal deductionsAmount)
    {
        Guid? organizationId = await _userContext.GetActiveOrganizationIdAsync();
        SecurityDeposit? deposit = await _context.SecurityDeposits
            .FirstOrDefaultAsync(sd =>
                sd.Id == securityDepositId &&
                sd.OrganizationId == organizationId &&
                !sd.IsArchived);

        return deposit == null ? 0 : deposit.Amount - deductionsAmount;
    }

    public async Task<SecurityDeposit> ProcessRefundAsync(
        Guid securityDepositId,
        decimal deductionsAmount,
        string? deductionsReason,
        string refundMethod,
        string? refundReference)
    {
        string? userId = await _userContext.GetUserIdAsync();
        if (string.IsNullOrEmpty(userId))
            throw new UnauthorizedAccessException("User is not authenticated.");

        Guid? organizationId = await _userContext.GetActiveOrganizationIdAsync();
        SecurityDeposit? deposit = await _context.SecurityDeposits
            .FirstOrDefaultAsync(sd =>
                sd.Id == securityDepositId &&
                sd.OrganizationId == organizationId &&
                !sd.IsArchived);
        if (deposit == null)
            throw new InvalidOperationException($"Security deposit {securityDepositId} not found");
        if (deposit.IsRefunded)
            throw new InvalidOperationException($"Security deposit {securityDepositId} has already been refunded");

        decimal refundAmount = await CalculateRefundAmountAsync(securityDepositId, deductionsAmount);
        deposit.DeductionsAmount = deductionsAmount;
        deposit.DeductionsReason = deductionsReason;
        deposit.RefundAmount = refundAmount;
        deposit.RefundMethod = refundMethod;
        deposit.RefundReference = refundReference;
        deposit.RefundProcessedDate = DateTime.UtcNow;
        deposit.Status = refundAmount < deposit.Amount
            ? ApplicationConstants.SecurityDepositStatuses.PartiallyRefunded
            : ApplicationConstants.SecurityDepositStatuses.Refunded;
        deposit.LastModifiedBy = userId;
        deposit.LastModifiedOn = DateTime.UtcNow;

        await _context.SaveChangesAsync();
        return deposit;
    }

    public async Task<List<SecurityDeposit>> GetPendingRefundsAsync()
    {
        Guid? organizationId = await _userContext.GetActiveOrganizationIdAsync();
        return await _context.SecurityDeposits
            .Include(sd => sd.Lease)
                .ThenInclude(l => l.Property)
            .Include(sd => sd.Tenant)
            .Where(sd =>
                !sd.IsArchived &&
                sd.OrganizationId == organizationId &&
                sd.Status == ApplicationConstants.SecurityDepositStatuses.Held &&
                sd.Lease.EndDate < DateTime.UtcNow)
            .OrderBy(sd => sd.Lease.EndDate)
            .ToListAsync();
    }
}
