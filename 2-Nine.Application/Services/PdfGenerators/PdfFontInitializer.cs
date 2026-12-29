using QuestPDF.Drawing;
using QuestPDF.Infrastructure;

namespace Nine.Application.Services.PdfGenerators;

public static class PdfFontInitializer
{
    public const string DefaultFontFamily = "DejaVu Sans";
    public const string AlternateFontFamily = "Lato";

    private static readonly Lazy<bool> Initialization = new(
        Initialize,
        LazyThreadSafetyMode.ExecutionAndPublication);

    public static void EnsureInitialized()
    {
        _ = Initialization.Value;
    }

    private static bool Initialize()
    {
        QuestPDF.Settings.License = LicenseType.Community;

        string fontsPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Fonts");
        string latoPath = Path.Combine(fontsPath, "LatoFont");
        string dejaVuPath = Path.Combine(fontsPath, "DejaVu");

        RegisterDirectory(latoPath);
        RegisterDirectory(dejaVuPath);

        var registeredFamilies = FontManager.GetRegisteredFonts()
            .Select(font => font.FamilyName)
            .ToHashSet(StringComparer.OrdinalIgnoreCase);
        foreach (string requiredFamily in new[] { DefaultFontFamily, AlternateFontFamily })
        {
            if (!registeredFamilies.Contains(requiredFamily))
            {
                throw new InvalidOperationException(
                    $"Required QuestPDF font family '{requiredFamily}' was not registered.");
            }
        }

        return true;
    }

    private static void RegisterDirectory(string path)
    {
        if (!Directory.Exists(path))
        {
            throw new DirectoryNotFoundException(
                $"QuestPDF font directory was not found: {path}");
        }

        FontManager.RegisterFontsFromDirectory(path);
    }
}
