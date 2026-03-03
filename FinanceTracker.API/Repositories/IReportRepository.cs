using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;

namespace FinanceTracker.API.Repositories
{
    public interface IReportRepository
    {
        Task<ReportDTOs.MonthlyReportResponse> GetMonthlyReportAsync(Guid userId, int year, int month);
        Task<List<ReportDTOs.CategoryReportItem>> GetCategoryReportAsync(Guid userId, DateOnly startDate, DateOnly endDate);
        Task<List<ReportDTOs.TrendItem>> GetTrendAsync(Guid userId, int months);

    }
}