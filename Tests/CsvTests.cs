using System.Text;
using TimescaleWebApi.Services;
using Xunit;

namespace Tests;

public class CsvTests
{
    private static async Task<CsvImportService.ReadAggregateResult> Read(string csv)
    {
        using var stream = new MemoryStream(Encoding.UTF8.GetBytes(csv));
        return await CsvImportService.ReadValidateAndAggregateAsync(stream, default);
    }

    [Fact]
    public async Task ReadsTwoRows()
    {
        var result = await Read("2025-01-01;1.5;10\n2025-01-02;2.5;20");
        Assert.Equal(2, result.Rows.Count);
        Assert.Equal(4, result.SumExecutionTime);
        Assert.Equal(30, result.SumValue);
        Assert.Equal(15, CsvImportService.CalculateMedianInPlace(result.ValuesForMedian));
    }

    [Fact]
    public async Task RejectsEmptyFile()
    {
        var error = await Assert.ThrowsAsync<CsvValidationException>(() => Read(""));
        Assert.Equal(0, error.LineNumber);
    }

    [Fact]
    public void MedianUsesSortedValues()
    {
        Assert.Equal(7, CsvImportService.CalculateMedianInPlace([9, 2, 7]));
    }

    [Theory]
    [InlineData("2025-01-01;-1;3")]
    [InlineData("2025-01-01;1;NaN")]
    [InlineData("2025-01-01;1;Infinity")]
    [InlineData("1999-12-31;1;2")]
    [InlineData("2025-01-01;1")]
    public async Task ReportsInvalidRowNumber(string row)
    {
        var error = await Assert.ThrowsAsync<CsvValidationException>(() => Read("2025-01-01;1;2\n" + row));
        Assert.Equal(2, error.LineNumber);
    }
}
