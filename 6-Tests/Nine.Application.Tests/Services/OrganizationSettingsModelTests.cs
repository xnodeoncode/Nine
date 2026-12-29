using Nine.Features.Administration.Settings.Pages;

namespace Nine.Application.Tests.Services;

public class OrganizationSettingsModelTests
{
    [Theory]
    [InlineData("5", "0.05")]
    [InlineData("3.5", "0.035")]
    [InlineData("0", "0")]
    [InlineData("100", "1")]
    public void LateFeeRate_ConvertsPercentagePointsToFraction(
        string percentageText,
        string expectedRateText)
    {
        decimal percentage = decimal.Parse(percentageText);
        decimal expectedRate = decimal.Parse(expectedRateText);
        var model = new ApplicationSettings.OrganizationSettingsModel
        {
            LateFeePercent = percentage
        };

        Assert.Equal(expectedRate, model.LateFeeRate);
    }

    [Fact]
    public void MaxLateFeeAmountText_PreservesAndParsesCurrencyPrecision()
    {
        var model = new ApplicationSettings.OrganizationSettingsModel
        {
            MaxLateFeeAmountText = "50.00"
        };

        Assert.Equal("50.00", model.MaxLateFeeAmountText);
        Assert.Equal(50.00m, model.MaxLateFeeAmount);
    }
}
