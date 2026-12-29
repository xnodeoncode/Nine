using System.Security.Cryptography.X509Certificates;

namespace Nine.Core.Constants
{
    public static class ApplicationConstants
    {
        /// <summary>
        /// System service account for background jobs and automated processes
        /// </summary>
        public static class SystemUser
        {
            /// <summary>
            /// Well-known GUID for system service account.
            /// Used by background jobs, scheduled tasks, and automated processes.
            /// </summary>
            public static readonly string Id = "00000000-0000-0000-0000-000000000001";

            public const string Email = "system@aquiis.local";
            public const string UserName = "system@aquiis.local"; // UserName = Email in this system
            public const string DisplayName = "System";

            // Service account details
            public const string FirstName = "System User";
            public const string LastName = "Account";
        }

        // DEPRECATED: Legacy Identity roles - kept for backward compatibility but not used for authorization
        public static string DefaultSuperAdminRole { get; } = "SuperAdministrator";
        public static string DefaultAdminRole { get; } = "Administrator";
        public static string DefaultPropertyManagerRole { get; } = "PropertyManager";
        public static string DefaultTenantRole { get; } = "Tenant";
        public static string DefaultUserRole { get; } = "User";
        public static string DefaultGuestRole { get; } = "Guest";

        /// <summary>
        /// Organization-scoped roles for multi-organization support
        /// </summary>
        public static class OrganizationRoles
        {
            /// <summary>
            /// Owner - Full data sovereignty (create/delete orgs, backup/delete data, all features)
            /// </summary>
            public const string Owner = "Owner";
            
            /// <summary>
            /// Administrator - Delegated owner access (all features except org creation/deletion/data management)
            /// </summary>
            public const string Administrator = "Administrator";
            
            /// <summary>
            /// PropertyManager - Full property management features (no admin/settings access)
            /// </summary>
            public const string PropertyManager = "PropertyManager";

            /// <summary>
            /// User - Limited feature access (view-only or basic operations)
            /// </summary>
            public const string User = "User";

            public static readonly string[] AllRoles = { Owner, Administrator, PropertyManager, User };

            public static bool IsValid(string role) => AllRoles.Contains(role);

            public static bool CanManageUsers(string role) => role == Owner || role == Administrator;

            public static bool CanEditSettings(string role) => role == Owner || role == Administrator;

            public static bool CanManageOrganizations(string role) => role == Owner;

            public static bool CanManageProperties(string role) => role == Owner || role == Administrator || role == PropertyManager;

            public static bool CanManageTenants(string role) => role == Owner || role == Administrator || role == PropertyManager;

            public static bool CanManageLeases(string role) => role == Owner || role == Administrator || role == PropertyManager;

            public static bool CanManageInvoices(string role) => role == Owner || role == Administrator || role == PropertyManager;

            public static bool CanManagePayments(string role) => role == Owner || role == Administrator || role == PropertyManager;

            public static bool CanManageSecurityDeposits(string role) => role == Owner || role == Administrator || role == PropertyManager;

            public static bool CanManageDocuments(string role) => role == Owner || role == Administrator || role == PropertyManager;


            public static bool CanManageInspections(string role) => role == Owner || role == Administrator || role == PropertyManager;



            public static bool CanViewRecords(string role) => AllRoles.Contains(role);

            public static bool CanEditRecords(string role) => role == Owner || role == Administrator || role == PropertyManager;
        }

        public static string DefaultSuperAdminPassword { get; } = "SuperAdmin@123!";
        public static string DefaultAdminPassword { get; } = "Admin@123!";
        public static string DefaultPropertyManagerPassword { get; } = "PropertyManager@123!";
        public static string DefaultTenantPassword { get; } = "Tenant@123!";
        public static string DefaultUserPassword { get; } = "User@123!";
        public static string DefaultGuestPassword { get; } = "Guest@123!";

        public static string AdministrationPath { get; } = "/Administration";
        public static string PropertyManagementPath { get; } = "/PropertyManagement";
        public static string TenantPortalPath { get; } = "/TenantPortal";


        public static string SuperAdminUserName { get; } = "superadmin";
        public static string SuperAdminEmail { get; } = "superadmin@example.local";

        public static IReadOnlyList<string> DefaultRoles { get; } = new List<string>
        {
            DefaultSuperAdminRole,
            DefaultAdminRole,
            DefaultPropertyManagerRole,
            DefaultTenantRole,
            DefaultUserRole,
            DefaultGuestRole
        };

        public static IReadOnlyList<string> DefaultPasswords { get; } = new List<string>
        {
            DefaultSuperAdminPassword,
            DefaultAdminPassword,
            DefaultPropertyManagerPassword,
            DefaultTenantPassword,
            DefaultUserPassword,
            DefaultGuestPassword
        };

        public static string[] USStateAbbreviations { get; } = States.Abbreviations();
        public static string[] USStateNames { get; } = States.Names();

        public static State[] USStates { get; } = States.StatesArray();

        public static class PaymentMethods
        { 
            public const string OnlinePayment = "Online Payment";
            public const string DebitCard = "Debit Card";
            public const string CreditCard = "Credit Card";
            public const string BankTransfer = "Bank Transfer";
            public const string Cash = "Cash";
            public const string Check = "Check";
            public const string Other = "Other";

            public static IReadOnlyList<string> AllPaymentMethods { get; } = new List<string>
            {
                OnlinePayment,
                DebitCard,
                CreditCard,
                BankTransfer,
                Cash,
                Check,
                Other
            };
        }

        public static class InvoiceStatuses
        {
            public const string Pending = "Pending";
            public const string PaidPartial = "Paid Partial";
            public const string Paid = "Paid";
            public const string Overdue = "Overdue";
            public const string Cancelled = "Cancelled";
            public const string Voided = "Voided";

            public static IReadOnlyList<string> AllInvoiceStatuses { get; } = new List<string>
            {
                Pending,
                PaidPartial,
                Paid,
                Overdue,
                Cancelled,
                Voided
            };
        }

        public static class PaymentStatuses
        {
            public const string Completed = "Completed";
            public const string Pending = "Pending";
            public const string Failed = "Failed";
            public const string Refunded = "Refunded";
            public const string Voided = "Voided";

            public static IReadOnlyList<string> AllPaymentStatuses { get; } = new List<string>
            {
                Completed,
                Pending,
                Failed,
                Refunded,
                Voided
            };
        }
        public static class InspectionTypes
        { 
            public const string MoveIn = "Move-In";
            public const string MoveOut = "Move-Out";
            public const string Routine = "Routine";
            public const string Maintenance = "Maintenance";
            public const string Other = "Other";

            public static IReadOnlyList<string> AllInspectionTypes { get; } = new List<string>
            {
                MoveIn,
                MoveOut,
                Routine,
                Maintenance,
                Other
            };
        }
       
        public static class LeaseTypes {
            public const string Term         = "Term";           // Fixed start/end date (replaces "Fixed-Term")
            public const string MonthToMonth = "Month-to-Month"; // No fixed end, rolls monthly
            public const string Sublease     = "Sublease";
            public const string Other        = "Other";

            public static IReadOnlyList<string> AllLeaseTypes { get; } = new List<string>
            {
                Term,
                MonthToMonth,
                Sublease,
                Other
            };

        }

        public static class LeaseStatuses {
            public const string Pending     = "Pending";       // Offered/awaiting start (pre-active)
            public const string Active      = "Active";        // Lease is in force
            public const string NoticeGiven = "Notice Given";  // Notice to vacate has been given
            public const string Expired     = "Expired";       // Term end date passed, tenant still in place
            public const string Terminated  = "Terminated";    // Fully ended (any reason)
            public const string Declined    = "Declined";      // Offer rejected before activation
            public const string Interrupted = "Interrupted";   // Administrative hold/interruption

            public static IReadOnlyList<string> RenewalStatuses { get; } = new List<string>
            {
                "NotRequired",
                "Pending",
                "Offered",
                "Accepted",
                "Declined",
                "Expired"
            };

            /// <summary>Active leases: IsActive = true</summary>
            public static IReadOnlyList<string> ActiveStatuses { get; } = new List<string>
            {
                Pending,
                Active,
                NoticeGiven,
            };

            /// <summary>Inactive leases: IsActive = false</summary>
            public static IReadOnlyList<string> InactiveStatuses { get; } = new List<string>
            {
                Declined,
                Interrupted,
                Terminated,
                Expired,
            };

            public static IReadOnlyList<string> AllLeaseStatuses { get; } = new List<string>
            {
                Pending,
                Active,
                NoticeGiven,
                Expired,
                Terminated,
                Declined,
                Interrupted,
            };
        }

        
      
        public static class PropertyTypes
        {
            public const string House = "House";
            public const string Apartment = "Apartment";
            public const string Condo = "Condo";
            public const string Townhouse = "Townhouse";
            public const string Duplex = "Duplex";
            public const string Studio = "Studio";
            public const string Loft = "Loft";
            public const string Other = "Other";

            public static IReadOnlyList<string> AllPropertyTypes { get; } = new List<string>
            {
                House,
                Apartment,
                Condo,
                Townhouse,
                Duplex,
                Studio,
                Loft,
                Other
            };

        }
        
        public static class PropertyStatuses
        {
            public const string Available = "Available";
            public const string Occupied = "Occupied";
            public const string UnderRenovation = "Under Renovation";
            public const string OffMarket = "Off Market";
            
            public static IReadOnlyList<string> OccupiedStatuses { get; } = new List<string>
            {
                Occupied
            };

            /// <summary>
            /// Inactive operational states. These properties still remain in the active
            /// portfolio and count toward the property limit unless archived.
            /// </summary>
            public static IReadOnlyList<string> InactiveStatuses { get; } = new List<string>
            {
                OffMarket,
                UnderRenovation
            };

            public static IReadOnlyList<string> AllPropertyStatuses { get; } = new List<string>
            {
                Available,
                Occupied,
                UnderRenovation,
                OffMarket
            };
        }

        /// <summary>
        /// Fixed/recurring expense categories for a property (e.g. mortgage, insurance,
        /// maintenance). Used by the PropertyExpense entity.
        /// </summary>
        public static class PropertyExpenseTypes
        {
            public const string Mortgage = "Mortgage";
            public const string Insurance = "Insurance";
            public const string PropertyTax = "Property Tax";
            public const string HOA = "HOA";
            // Also covers Cleaning for Schedule E purposes — no dedicated type for it.
            public const string Maintenance = "Maintenance";
            public const string Utilities = "Utilities";
            // Also covers Advertising, Legal/professional fees, Supplies, and Management
            // fees for Schedule E purposes — no dedicated type for these, by design.
            public const string Other = "Other";

            public static IReadOnlyList<string> AllPropertyExpenseTypes { get; } = new List<string>
            {
                Mortgage,
                Insurance,
                PropertyTax,
                HOA,
                Maintenance,
                Utilities,
                Other
            };
        }

        /// <summary>
        /// Recurrence frequency for a PropertyExpense. Used to normalize expenses of
        /// differing cadences (e.g. an annual insurance premium) into a common monthly
        /// equivalent for reporting/rollup purposes.
        /// </summary>
        public static class ExpenseFrequencies
        {
            public const string Monthly = "Monthly";
            public const string Quarterly = "Quarterly";
            public const string Annual = "Annual";
            public const string OneTime = "One-Time";

            public static IReadOnlyList<string> AllExpenseFrequencies { get; } = new List<string>
            {
                Monthly,
                Quarterly,
                Annual,
                OneTime
            };
        }

        /// <summary>
        /// Repair type categories for logging work performed on properties.
        /// Used by the Repair entity (work WITHOUT workflow).
        /// </summary>
        public static class RepairTypes
        {
            public const string Plumbing = "Plumbing";
            public const string Electrical = "Electrical";
            public const string HeatingCooling = "Heating/Cooling";
            public const string Appliance = "Appliance";
            public const string Structural = "Structural";
            public const string Landscaping = "Landscaping";
            public const string PestControl = "Pest Control";
            public const string Painting = "Painting";
            public const string Carpentry = "Carpentry";
            public const string Flooring = "Flooring";
            public const string Roofing = "Roofing";
            public const string Windows = "Windows/Doors";
            public const string Other = "Other";

            public static IReadOnlyList<string> AllRepairTypes { get; } = new List<string>
            {
                Plumbing,
                Electrical,
                HeatingCooling,
                Appliance,
                Structural,
                Landscaping,
                PestControl,
                Painting,
                Carpentry,
                Flooring,
                Roofing,
                Windows,
                Other
            };
        }


        public static class TenantStatuses
        {
            public const string Pending = "Pending";
            public const string MoveInPending = "Move-In Pending";
            public const string Active = "Active";
            public const string MoveOutPending = "Move-Out Pending";
            public const string Inactive = "Inactive";

            public static IReadOnlyList<string> AllTenantStatuses { get; } = new List<string>
            {
                Pending,       
                MoveInPending,
                Active,
                MoveOutPending,
                Inactive,
            };

        }

        public static class DocumentTypes
        {
            public const string LeaseApplication = "Lease Application";
            public const string LeaseAgreement = "Lease Agreement";
            public const string InspectionReport = "Inspection Report";
            public const string MaintenanceRecord = "Maintenance Record";
            public const string Invoice = "Invoice";
            public const string PaymentReceipt = "Payment Receipt";
            public const string Receipt = "Receipt";
            public const string Warranty = "Warranty";
            public const string UserGuide = "User Guide";
            public const string Photo = "Photo";
            public const string Other = "Other";

            public static IReadOnlyList<string> AllDocumentTypes { get; } = new List<string>
            {
                LeaseApplication,
                LeaseAgreement,
                InspectionReport,
                MaintenanceRecord,
                Invoice,
                PaymentReceipt,
                Receipt,
                Warranty,
                UserGuide,
                Photo,
                Other
            };

            /// <summary>
            /// Curated subset of document types relevant when attaching supporting
            /// documentation to a Repair — anything the user would like to keep a
            /// record of alongside the repair (e.g., the contractor's receipt or
            /// invoice, a product warranty, a user guide for a replaced appliance/
            /// fixture, or before/after photos). "Other" remains as a catch-all.
            /// </summary>
            public static IReadOnlyList<string> RepairDocumentTypes { get; } = new List<string>
            {
                Receipt,
                Invoice,
                Warranty,
                UserGuide,
                Photo,
                Other
            };

        }

        public static class SecurityDepositStatuses
        {
            public const string Held = "Held";
            public const string Released = "Released";
            public const string Refunded = "Refunded";
            public const string Forfeited = "Forfeited";
            public const string PartiallyRefunded = "Partially Refunded";

            public static IReadOnlyList<string> AllSecurityDepositStatuses { get; } = new List<string>
            {
                Held,
                Released,
                Refunded,
                Forfeited,
                PartiallyRefunded
            };
        }

        public static class EntityTypes
        {
            public const string Property = "Property";
            public const string Tenant = "Tenant";
            public const string Lease = "Lease";
            public const string Invoice = "Invoice";
            public const string Payment = "Payment";
            public const string Document = "Document";
            public const string Inspection = "Inspection";
            public const string Repair = "Repair";
            public const string Note = "Note";
        }

        

    }
    public static class States
    {

        static List<State> _states = new List<State>(50);

        static States()
        {
        _states.Add(new State("AL", "Alabama"));
        _states.Add(new State("AK", "Alaska"));
        _states.Add(new State("AZ", "Arizona"));
        _states.Add(new State("AR", "Arkansas"));
        _states.Add(new State("CA", "California"));
        _states.Add(new State("CO", "Colorado"));
        _states.Add(new State("CT", "Connecticut"));
        _states.Add(new State("DE", "Delaware"));
        _states.Add(new State("DC", "District Of Columbia"));
        _states.Add(new State("FL", "Florida"));
        _states.Add(new State("GA", "Georgia"));
        _states.Add(new State("HI", "Hawaii"));
        _states.Add(new State("ID", "Idaho"));
        _states.Add(new State("IL", "Illinois"));
        _states.Add(new State("IN", "Indiana"));
        _states.Add(new State("IA", "Iowa"));
        _states.Add(new State("KS", "Kansas"));
        _states.Add(new State("KY", "Kentucky"));
        _states.Add(new State("LA", "Louisiana"));
        _states.Add(new State("ME", "Maine"));
        _states.Add(new State("MD", "Maryland"));
        _states.Add(new State("MA", "Massachusetts"));
        _states.Add(new State("MI", "Michigan"));
        _states.Add(new State("MN", "Minnesota"));
        _states.Add(new State("MS", "Mississippi"));
        _states.Add(new State("MO", "Missouri"));
        _states.Add(new State("MT", "Montana"));
        _states.Add(new State("NE", "Nebraska"));
        _states.Add(new State("NV", "Nevada"));
        _states.Add(new State("NH", "New Hampshire"));
        _states.Add(new State("NJ", "New Jersey"));
        _states.Add(new State("NM", "New Mexico"));
        _states.Add(new State("NY", "New York"));
        _states.Add(new State("NC", "North Carolina"));
        _states.Add(new State("ND", "North Dakota"));
        _states.Add(new State("OH", "Ohio"));
        _states.Add(new State("OK", "Oklahoma"));
        _states.Add(new State("OR", "Oregon"));
        _states.Add(new State("PA", "Pennsylvania"));
        _states.Add(new State("RI", "Rhode Island"));
        _states.Add(new State("SC", "South Carolina"));
        _states.Add(new State("SD", "South Dakota"));
        _states.Add(new State("TN", "Tennessee"));
        _states.Add(new State("TX", "Texas"));
        _states.Add(new State("UT", "Utah"));
        _states.Add(new State("VT", "Vermont"));
        _states.Add(new State("VA", "Virginia"));
        _states.Add(new State("WA", "Washington"));
        _states.Add(new State("WV", "West Virginia"));
        _states.Add(new State("WI", "Wisconsin"));
        _states.Add(new State("WY", "Wyoming"));
        }

        public static string[] Abbreviations()
        {
        List<string> abbrevList = new List<string>(_states.Count);
        foreach (var state in _states)
        {
            abbrevList.Add(state.Abbreviation);
        }
        return abbrevList.ToArray();
        }

        public static string[] Names()
        {
        List<string> nameList = new List<string>(_states.Count);
        foreach (var state in _states)
        {
            nameList.Add(state.Name);
        }
        return nameList.ToArray();
        }

        public static State[] StatesArray()
        {
        return _states.ToArray();
        }

    }

    public class State
    {
        public State(string ab, string name)
        {
        Name = name;
        Abbreviation = ab;
        }

        public string Name { get; set; }

        public string Abbreviation { get; set; }

        public override string ToString()
        {
        return string.Format("{0} - {1}", Abbreviation, Name);
        }

    }
}