namespace Nine.Core.Constants
{
    public class ApplicationSettings
    {
        public string AppName { get; set; } = string.Empty;
        public string ProductName { get; set; } = string.Empty;
        public string Version { get; set; } = string.Empty;
        public string Company { get; set; } = string.Empty;
        public string Copyright { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
        public string Website { get; set; } = string.Empty;
        public string Author { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string Repository { get; set; } = string.Empty;
        public string DatabaseFileName { get; set; } = string.Empty;
        public string PreviousDatabaseFileName { get; set; } = string.Empty;
        public string SchemaVersion { get; set; } = string.Empty;
        public int MaxOrganizationUsers { get; set; } = 0; // 0 = unlimited (Professional); Nine sets 3 login accounts, excluding the system account
        public string License { get; set; } = string.Empty;
        public string LicenseUrl { get; set; } = string.Empty;
        public string HelpUrl { get; set; } = string.Empty;
    }

}