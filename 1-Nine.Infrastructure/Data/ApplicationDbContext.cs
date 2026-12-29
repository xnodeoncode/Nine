using Microsoft.EntityFrameworkCore;
using Nine.Core.Entities;
using Nine.Core.Interfaces;

namespace Nine.Infrastructure.Data
{
    /// <summary>
    /// Main application database context for business entities only.
    /// Identity management is handled by product-specific contexts.
    /// Products can extend via partial classes following the Portable Feature pattern.
    /// </summary>
    public partial class ApplicationDbContext : DbContext, IApplicationDbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }

        public override int SaveChanges()
        {
            SanitizeStringProperties();
            return base.SaveChanges();
        }

        public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
        {
            SanitizeStringProperties();
            return base.SaveChangesAsync(cancellationToken);
        }

        private void SanitizeStringProperties()
        {
            var entries = ChangeTracker.Entries()
                .Where(e => e.State == EntityState.Added || e.State == EntityState.Modified);

            foreach (var entry in entries)
            {
                foreach (var property in entry.Properties)
                {
                    if (property.Metadata.ClrType == typeof(string) && property.CurrentValue != null)
                    {
                        var value = property.CurrentValue as string;
                        if (!string.IsNullOrEmpty(value))
                        {
                            // Trim leading/trailing whitespace
                            property.CurrentValue = value.Trim();
                        }
                    }
                }
            }
        }

        protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
        {
            base.OnConfiguring(optionsBuilder);
            
            // Suppress pending model changes warning - bidirectional Document-Invoice/Payment relationship issue
            // TODO: Fix the Document-Invoice and Document-Payment bidirectional relationships properly
            optionsBuilder.ConfigureWarnings(warnings =>
                warnings.Ignore(Microsoft.EntityFrameworkCore.Diagnostics.RelationalEventId.PendingModelChangesWarning));
        }

        public DbSet<Property> Properties { get; set; }
        public DbSet<Lease> Leases { get; set; }
        public DbSet<Tenant> Tenants { get; set; }
        public DbSet<Invoice> Invoices { get; set; }
        public DbSet<Payment> Payments { get; set; }
        public DbSet<Document> Documents { get; set; }
        public DbSet<Inspection> Inspections { get; set; }
        public DbSet<Repair> Repairs { get; set; }
        public DbSet<PropertyExpense> PropertyExpenses { get; set; }
        public DbSet<ExpenseDue> ExpenseDues { get; set; }
        public DbSet<ExpensePayment> ExpensePayments { get; set; }
        public DbSet<OrganizationSettings> OrganizationSettings { get; set; }
        public DbSet<SchemaVersion> SchemaVersions { get; set; }
        public DbSet<DatabaseSettings> DatabaseSettings { get; set; }
        public DbSet<CalendarEvent> CalendarEvents { get; set; }
        public DbSet<CalendarSettings> CalendarSettings { get; set; }
        public DbSet<Note> Notes { get; set; }
        public DbSet<SecurityDeposit> SecurityDeposits { get; set; }
        
        // Multi-organization support
        public DbSet<Organization> Organizations { get; set; }
        public DbSet<OrganizationUser> OrganizationUsers { get; set; }
        
        // User profiles (business context - separate from Identity)
        public DbSet<UserProfile> UserProfiles { get; set; }
        
        // Workflow audit logging
        public DbSet<WorkflowAuditLog> WorkflowAuditLogs { get; set; }


        // Notification system
        public DbSet<Notification> Notifications { get; set; }
        public DbSet<NotificationPreferences> NotificationPreferences { get; set; }

         protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Configure Property entity
            modelBuilder.Entity<Property>(entity =>
            {
                entity.HasIndex(e => e.Address);
                entity.Property(e => e.MonthlyRent).HasPrecision(18, 2);
                
                // Configure relationship with Organization
                entity.HasOne<Organization>()
                    .WithMany(o => o.Properties)
                    .HasForeignKey(e => e.OrganizationId)
                    .OnDelete(DeleteBehavior.NoAction);
            });

            // Configure Tenant entity
            modelBuilder.Entity<Tenant>(entity =>
            {
                entity.HasIndex(e => e.Email).IsUnique();
                entity.HasIndex(e => e.IdentificationNumber).IsUnique();
                
                // Configure relationship with Organization
                entity.HasOne<Organization>()
                    .WithMany(o => o.Tenants)
                    .HasForeignKey(e => e.OrganizationId)
                    .OnDelete(DeleteBehavior.NoAction);
            });

            // Configure Lease entity
            modelBuilder.Entity<Lease>(entity =>
            {
                entity.HasOne(l => l.Property)
                    .WithMany(p => p.Leases)
                    .HasForeignKey(l => l.PropertyId)
                    .OnDelete(DeleteBehavior.Restrict);

                entity.HasOne(l => l.Tenant)
                    .WithMany(t => t.Leases)
                    .HasForeignKey(l => l.TenantId)
                    .OnDelete(DeleteBehavior.Restrict);

                entity.Property(e => e.MonthlyRent).HasPrecision(18, 2);
                entity.Property(e => e.SecurityDeposit).HasPrecision(18, 2);

                entity.HasIndex(e => e.IsActive);
                
                // Configure relationship with Organization
                entity.HasOne<Organization>()
                    .WithMany(o => o.Leases)
                    .HasForeignKey(e => e.OrganizationId)
                    .OnDelete(DeleteBehavior.Cascade);
            });

            // Configure Invoice entity
            modelBuilder.Entity<Invoice>(entity =>
            {
                entity.HasOne(i => i.Lease)
                    .WithMany(l => l.Invoices)
                    .HasForeignKey(i => i.LeaseId)
                    .OnDelete(DeleteBehavior.Restrict);

                entity.HasOne(i => i.Document)
                    .WithMany()
                    .HasForeignKey(i => i.DocumentId)
                    .OnDelete(DeleteBehavior.SetNull);

                // Unique constraint on (OrganizationId, InvoiceNumber) for multi-tenant isolation
                entity.HasIndex(e => new { e.OrganizationId, e.InvoiceNumber })
                    .IsUnique()
                    .HasDatabaseName("IX_Invoice_OrgId_InvoiceNumber");
                    
                entity.Property(e => e.Amount).HasPrecision(18, 2);
                entity.Property(e => e.AmountPaid).HasPrecision(18, 2);
                
                // Configure relationship with User
                entity.HasOne<Organization>()
                    .WithMany()
                    .HasForeignKey(e => e.OrganizationId)
                    .OnDelete(DeleteBehavior.Cascade);
            });

            // Configure Payment entity
            modelBuilder.Entity<Payment>(entity =>
            {
                entity.HasOne(p => p.Invoice)
                    .WithMany(i => i.Payments)
                    .HasForeignKey(p => p.InvoiceId)
                    .OnDelete(DeleteBehavior.Restrict);

                entity.HasOne(p => p.Document)
                    .WithMany()
                    .HasForeignKey(p => p.DocumentId)
                    .OnDelete(DeleteBehavior.SetNull);

                // Unique constraint on (OrganizationId, PaymentNumber) for multi-tenant isolation
                entity.HasIndex(e => new { e.OrganizationId, e.PaymentNumber })
                    .IsUnique()
                    .HasDatabaseName("IX_Payment_OrgId_PaymentNumber");

                entity.Property(e => e.Amount).HasPrecision(18, 2);
                
                // Configure relationship with User
                entity.HasOne<Organization>()
                    .WithMany()
                    .HasForeignKey(e => e.OrganizationId)
                    .OnDelete(DeleteBehavior.Cascade);
            });

            // Configure Document entity
            modelBuilder.Entity<Document>(entity =>
            {
                entity.HasOne(d => d.Property)
                    .WithMany(p => p.Documents)
                    .HasForeignKey(d => d.PropertyId)
                    .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(d => d.Tenant)
                    .WithMany()
                    .HasForeignKey(d => d.TenantId)
                    .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(d => d.Lease)
                    .WithMany(l => l.Documents)
                    .HasForeignKey(d => d.LeaseId)
                    .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(d => d.Invoice)
                    .WithMany()
                    .HasForeignKey(d => d.InvoiceId)
                    .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(d => d.Payment)
                    .WithMany()
                    .HasForeignKey(d => d.PaymentId)
                    .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(d => d.Repair)
                    .WithMany(r => r.Documents)
                    .HasForeignKey(d => d.RepairId)
                    .OnDelete(DeleteBehavior.SetNull);

                // FileData is automatically stored as BLOB in SQLite
                // No need to specify column type
                
                // Configure relationship with User
                entity.HasOne<Organization>()
                    .WithMany()
                    .HasForeignKey(e => e.OrganizationId)
                    .OnDelete(DeleteBehavior.Cascade);
            });

            // Configure Inspection entity
            modelBuilder.Entity<Inspection>(entity =>
            {
                entity.HasOne(i => i.Property)
                    .WithMany()
                    .HasForeignKey(i => i.PropertyId)
                    .OnDelete(DeleteBehavior.Restrict);

                entity.HasOne(i => i.Lease)
                    .WithMany()
                    .HasForeignKey(i => i.LeaseId)
                    .OnDelete(DeleteBehavior.SetNull);

                entity.HasOne(i => i.Document)
                    .WithMany()
                    .HasForeignKey(i => i.DocumentId)
                    .OnDelete(DeleteBehavior.SetNull);
                
                entity.HasIndex(e => e.PropertyId);
                entity.HasIndex(e => e.CompletedOn);
            });

            // Configure Repair entity
            modelBuilder.Entity<Repair>(entity =>
            {
                // Required relationship: Property (Restrict - can't delete property with repairs)
                entity.HasOne(r => r.Property)
                    .WithMany(p => p.Repairs)
                    .HasForeignKey(r => r.PropertyId)
                    .OnDelete(DeleteBehavior.Restrict);

                // Optional relationship: Lease (SetNull - repairs can outlive lease)
                entity.HasOne(r => r.Lease)
                    .WithMany()
                    .HasForeignKey(r => r.LeaseId)
                    .OnDelete(DeleteBehavior.SetNull);

                // Decimal precision for Cost field
                entity.Property(e => e.Cost).HasPrecision(18, 2);
                
                // Indexes for query optimization
                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.PropertyId);
                entity.HasIndex(e => e.LeaseId);
                entity.HasIndex(e => e.CompletedOn);
                entity.HasIndex(e => e.RepairType);
            });

            // Configure PropertyExpense entity
            modelBuilder.Entity<PropertyExpense>(entity =>
            {
                // Required relationship: Property (Restrict - can't delete property with expenses)
                entity.HasOne(e => e.Property)
                    .WithMany(p => p.Expenses)
                    .HasForeignKey(e => e.PropertyId)
                    .OnDelete(DeleteBehavior.Restrict);

                // Decimal precision for Amount field
                entity.Property(e => e.Amount).HasPrecision(18, 2);

                // Mandatory 1:1 recurrence definition, owned by PropertyExpense and
                // stored in the same table (shared primary key, no independent
                // existence or identity of its own).
                entity.OwnsOne(e => e.RecurrencePattern, pattern =>
                {
                    pattern.Property(p => p.Frequency).HasColumnName("RecurrenceFrequency").IsRequired().HasMaxLength(20);
                    pattern.Property(p => p.DueDayOfMonth).HasColumnName("RecurrenceDueDayOfMonth");
                    pattern.Property(p => p.AnchorMonth).HasColumnName("RecurrenceAnchorMonth");
                });
                entity.Navigation(e => e.RecurrencePattern).IsRequired();

                // Indexes for query optimization
                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.PropertyId);
                entity.HasIndex(e => e.ExpenseType);
                entity.HasIndex(e => e.EffectiveDate);
            });

            // Configure ExpenseDue entity
            modelBuilder.Entity<ExpenseDue>(entity =>
            {
                // Cascade on delete: PropertyExpense is only ever hard-deleted via
                // VoidExpenseAsync (an expense entered in error), which is intended
                // to remove the expense and all its ExpenseDue/ExpensePayment
                // history as if it never existed. CancelExpenseAsync (the normal
                // "this expense has ended" path) never deletes the row, so this
                // cascade cannot be triggered by anything other than Void.
                entity.HasOne(e => e.PropertyExpense)
                    .WithMany(p => p.ExpenseDues)
                    .HasForeignKey(e => e.PropertyExpenseId)
                    .OnDelete(DeleteBehavior.Cascade);

                entity.Property(e => e.AmountDue).HasPrecision(18, 2);

                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.PropertyExpenseId);
                entity.HasIndex(e => e.PropertyId);
                entity.HasIndex(e => e.DueDate);
            });

            // Configure ExpensePayment entity
            modelBuilder.Entity<ExpensePayment>(entity =>
            {
                entity.HasOne(e => e.ExpenseDue)
                    .WithMany(d => d.Payments)
                    .HasForeignKey(e => e.ExpenseDueId)
                    .OnDelete(DeleteBehavior.Cascade);

                entity.Property(e => e.AmountPaid).HasPrecision(18, 2);

                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.ExpenseDueId);
                entity.HasIndex(e => e.PaidOn);
            });

            // Configure OrganizationSettings entity
            modelBuilder.Entity<OrganizationSettings>(entity =>
            {
                entity.Property(e => e.OrganizationId).HasConversion<string>();
                entity.HasIndex(e => e.OrganizationId).IsUnique();
                entity.Property(e => e.LateFeePercentage).HasPrecision(5, 4);
                entity.Property(e => e.MaxLateFeeAmount).HasPrecision(18, 2);
                entity.Property(e => e.SecurityDepositMultiplier).HasPrecision(18, 2);
            });

            // Configure CalendarEvent entity
            modelBuilder.Entity<CalendarEvent>(entity =>
            {
                entity.HasOne(ce => ce.Property)
                    .WithMany()
                    .HasForeignKey(ce => ce.PropertyId)
                    .OnDelete(DeleteBehavior.SetNull);

                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.StartOn);
                entity.HasIndex(e => e.EventType);
                entity.HasIndex(e => e.SourceEntityId);
                entity.HasIndex(e => new { e.SourceEntityType, e.SourceEntityId });
            });

            // Configure CalendarSettings entity
            modelBuilder.Entity<CalendarSettings>(entity =>
            {
                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => new { e.OrganizationId, e.EntityType }).IsUnique();
            });

            // Configure SecurityDeposit entity
            modelBuilder.Entity<SecurityDeposit>(entity =>
            {
                entity.HasOne(sd => sd.Lease)
                    .WithMany()
                    .HasForeignKey(sd => sd.LeaseId)
                    .OnDelete(DeleteBehavior.Restrict);

                entity.HasOne(sd => sd.Tenant)
                    .WithMany()
                    .HasForeignKey(sd => sd.TenantId)
                    .OnDelete(DeleteBehavior.Restrict);

                entity.Property(e => e.Amount).HasPrecision(18, 2);
                entity.Property(e => e.RefundAmount).HasPrecision(18, 2);
                entity.Property(e => e.DeductionsAmount).HasPrecision(18, 2);

                entity.HasIndex(e => e.LeaseId).IsUnique();
                entity.HasIndex(e => e.TenantId);
                entity.HasIndex(e => e.Status);
            });

            // Configure Organization entity
            modelBuilder.Entity<Organization>(entity =>
            {
                entity.HasKey(e => e.Id);
                
                entity.HasIndex(e => e.OwnerId);
                entity.HasIndex(e => e.IsActive);
                
                // OwnerId is a string foreign key to AspNetUsers (managed by NineDbContext)
                // No navigation property configured here
            });

            // Configure OrganizationUser entity
            modelBuilder.Entity<OrganizationUser>(entity =>
            {
                entity.HasKey(e => e.Id);
                
                entity.HasOne(uo => uo.Organization)
                    .WithMany(o => o.OrganizationUsers)
                    .HasForeignKey(uo => uo.OrganizationId)
                    .OnDelete(DeleteBehavior.Cascade);
                
                // UserId and GrantedBy are string foreign keys to AspNetUsers (managed by NineDbContext)
                // No navigation properties configured here

                // Unique constraint: one role per user per organization
                entity.HasIndex(e => new { e.UserId, e.OrganizationId }).IsUnique();
                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.Role);
                entity.HasIndex(e => e.IsActive);
            });

            // Configure WorkflowAuditLog entity
            modelBuilder.Entity<WorkflowAuditLog>(entity =>
            {
                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.EntityType);
                entity.HasIndex(e => e.EntityId);
                entity.HasIndex(e => new { e.EntityType, e.EntityId });
                entity.HasIndex(e => e.Action);
                entity.HasIndex(e => e.PerformedOn);
                entity.HasIndex(e => e.PerformedBy);
            });

            // Configure Notification entity
            modelBuilder.Entity<Notification>(entity =>
            {
                entity.HasKey(e => e.Id);
                
                entity.HasIndex(e => e.RecipientUserId);
                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.SentOn);
                entity.HasIndex(e => e.IsRead);
                entity.HasIndex(e => e.Category);
                
                // Organization relationship
                entity.HasOne(n => n.Organization)
                    .WithMany()
                    .HasForeignKey(n => n.OrganizationId)
                    .OnDelete(DeleteBehavior.Cascade);
                
                // RecipientUserId is a string foreign key to AspNetUsers (managed by NineDbContext)
                // No navigation property configured here
            });

            // Configure NotificationPreferences entity
            modelBuilder.Entity<NotificationPreferences>(entity =>
            {
                entity.HasKey(e => e.Id);
                
                entity.HasIndex(e => e.UserId);
                entity.HasIndex(e => e.OrganizationId);
                
                // Unique constraint: one preference record per user per organization
                entity.HasIndex(e => new { e.UserId, e.OrganizationId })
                    .IsUnique();
                
                // Organization relationship
                entity.HasOne(np => np.Organization)
                    .WithMany()
                    .HasForeignKey(np => np.OrganizationId)
                    .OnDelete(DeleteBehavior.Cascade);
                
                // UserId is a string foreign key to AspNetUsers (managed by NineDbContext)
                // No navigation property configured here
            });

            // Configure UserProfile entity
            modelBuilder.Entity<UserProfile>(entity =>
            {
                entity.HasKey(e => e.Id);
                
                // Unique constraint: one profile per user
                entity.HasIndex(e => e.UserId).IsUnique();
                
                // Additional indexes for common queries
                entity.HasIndex(e => e.Email);
                entity.HasIndex(e => e.OrganizationId);
                entity.HasIndex(e => e.ActiveOrganizationId);
                entity.HasIndex(e => e.IsArchived);

                // Note: No navigation property to AspNetUsers (different context)
                // UserId is a string FK to Identity context, but no EF relationship configured
            });

            OnModelCreatingPartial(modelBuilder);
        }

        /// <summary>
        /// Partial method hook for features to add custom model configuration.
        /// Features can implement this in their partial ApplicationDbContext classes.
        /// </summary>
        partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
    }
}