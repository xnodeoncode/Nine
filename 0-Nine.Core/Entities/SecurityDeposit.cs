using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Text.Json.Serialization;

namespace Nine.Core.Entities
{
    /// <summary>
    /// Security deposit tracking for each lease with complete lifecycle management.
    /// Tracks deposit collection and refund disposition.
    /// </summary>
    public class SecurityDeposit : BaseModel
    {
        [Required]
        [JsonInclude]
        public Guid LeaseId { get; set; }

        [Required]
        [JsonInclude]
        public Guid TenantId { get; set; }

        [Required]
        [Column(TypeName = "decimal(18,2)")]
        [Range(0.01, double.MaxValue, ErrorMessage = "Deposit amount must be greater than 0")]
        public decimal Amount { get; set; }

        [Required]
        public DateTime DateReceived { get; set; } = DateTime.UtcNow;

        [Required]
        [StringLength(50)]
        public string PaymentMethod { get; set; } = string.Empty; // Check, Cash, Bank Transfer, etc.

        [StringLength(100)]
        public string? TransactionReference { get; set; } // Check number, transfer ID, etc.

        [Required]
        [StringLength(50)]
        public string Status { get; set; } = "Held"; // Held, Released, Refunded, Forfeited, PartiallyRefunded

        // Refund Tracking
        public DateTime? RefundProcessedDate { get; set; }

        [Column(TypeName = "decimal(18,2)")]
        public decimal? RefundAmount { get; set; }

        [Column(TypeName = "decimal(18,2)")]
        public decimal? DeductionsAmount { get; set; }

        [StringLength(1000)]
        public string? DeductionsReason { get; set; }

        [StringLength(50)]
        public string? RefundMethod { get; set; } // Check, Bank Transfer, Applied to Balance

        [StringLength(100)]
        public string? RefundReference { get; set; } // Check number, transfer ID

        [StringLength(500)]
        public string? Notes { get; set; }

        // Navigation properties
        [ForeignKey("LeaseId")]
        public virtual Lease Lease { get; set; } = null!;

        [ForeignKey("TenantId")]
        public virtual Tenant Tenant { get; set; } = null!;

        // Computed properties
        public bool IsRefunded => Status == "Refunded" || Status == "PartiallyRefunded";
        public bool IsActive => Status == "Held";
        public decimal NetRefundDue => Amount - (DeductionsAmount ?? 0);
    }
}
