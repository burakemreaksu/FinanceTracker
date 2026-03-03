using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Repositories;

namespace FinanceTracker.API.Services
{
    public class ReportService : IReportService
    {
        private readonly IReportRepository _reportRepository;
        public ReportService(IReportRepository reportRepository)
        {
            _reportRepository = reportRepository;
        }

        public async Task<ReportDTOs.MonthlyReportResponse> GetMonthlyReportAsync(Guid userId, int year, int month)
        {
            if (month < 1 || month > 12)
                throw new ArgumentException("Ay 1 ile 12 arasında olmalıdır.");
            return await _reportRepository.GetMonthlyReportAsync(userId, year, month);
        }
        
        public async Task<List<ReportDTOs.CategoryReportItem>> GetCategoryReportAsync(Guid userId, DateOnly startDate, DateOnly endDate)
        {
            if (startDate >= endDate)
                throw new InvalidOperationException("Başlangıç tarihi bitiş tarihinden önce olmalıdır.");
            return await _reportRepository.GetCategoryReportAsync(userId, startDate, endDate);
        }

        public async Task<List<ReportDTOs.TrendItem>> GetTrendAsync(Guid userId, int months)
        {
            if (months < 1 || months > 24)
                throw new InvalidOperationException("Ay sayısı 1 ile 24 arasında olmalıdır.");
            return await _reportRepository.GetTrendAsync(userId, months);
        }
    }
}