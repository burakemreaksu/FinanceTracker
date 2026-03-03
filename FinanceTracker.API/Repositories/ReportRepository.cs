using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Infrastructure;
using Microsoft.EntityFrameworkCore;

namespace FinanceTracker.API.Repositories
{
    public class ReportRepository : IReportRepository
    {
        private readonly AppDbContext _context;

        public ReportRepository(AppDbContext context)
        {
            _context = context;
        }

        public async Task<ReportDTOs.MonthlyReportResponse> GetMonthlyReportAsync(Guid userId, int year, int month)
        {
            var startDate = new DateOnly(year, month, 1);
            var endDate = startDate.AddMonths(1).AddDays(-1);

            var result = await _context.Transactions
                .Where(t => 
                t.Account.UserId == userId && 
                !t.Account.IsDeleted &&
                t.TransactionDate >= startDate &&
                t.TransactionDate <= endDate)
                .GroupBy(_ => 1)
                .Select(g => new

                {
                    TotalIncome = g.Where(t => t.Type == "income").Sum(t => (decimal?)t.Amount) ?? 0,
                    TotalExpense = g.Where(t => t.Type == "expense").Sum(t => (decimal?)t.Amount) ?? 0
                }
                )
                .FirstOrDefaultAsync();

            var income = result?.TotalIncome ?? 0;
            var expense = result?.TotalExpense ?? 0;
            return new ReportDTOs.MonthlyReportResponse
            {
                Year = year,
                Month = month,
                TotalIncome = income,
                TotalExpense = expense,
                NetBalance = income - expense
            };



        }

        public async Task<List<ReportDTOs.CategoryReportItem>> GetCategoryReportAsync(Guid userId, DateOnly startDate, DateOnly endDate)
        {
            var items = await _context.Transactions
                .Where(t =>
                    t.Account.UserId == userId &&
                    !t.Account.IsDeleted &&
                    t.TransactionDate >= startDate &&
                    t.TransactionDate <= endDate)
                .GroupBy(t => new { t.CategoryId, t.Category.Name })
                .Select(g => new
                {
                    CategoryId = g.Key.CategoryId,
                    CategoryName = g.Key.Name,
                    TotalAmount = g.Sum(t => t.Amount)
                })
                .OrderByDescending(x => x.TotalAmount)
                .ToListAsync();

            var total = items.Sum(x => x.TotalAmount);

            return items.Select(x => new ReportDTOs.CategoryReportItem
            {
                CategoryId = x.CategoryId,
                CategoryName = x.CategoryName,
                TotalAmount = x.TotalAmount,
                Percentage = total > 0 ?
                    Math.Round(x.TotalAmount / total * 100, 2) 
                    : 0
            }).ToList();
        }

        public async Task<List<ReportDTOs.TrendItem>> GetTrendAsync(Guid userId, int months)
        {
            var startDate = DateOnly.FromDateTime(DateTime.UtcNow.AddMonths(-months + 1));
            startDate = new DateOnly(startDate.Year, startDate.Month, 1);

            var results = await _context.Transactions
                .Where(t =>
                    t.Account.UserId == userId &&
                    !t.Account.IsDeleted &&
                    t.TransactionDate >= startDate)
                .GroupBy(t => new { t.TransactionDate.Year, t.TransactionDate.Month })
                .Select(g => new 
                {
                    g.Key.Year,
                    g.Key.Month,
                    TotalIncome = g.Where(t => t.Type == "income").Sum(t => (decimal?)t.Amount) ?? 0,
                    TotalExpense = g.Where(t => t.Type == "expense").Sum(t => (decimal?)t.Amount) ?? 0
                })
                .OrderBy(x => x.Year)
                .ThenBy(x => x.Month)
                .ToListAsync();

           
                return results.Select(x => new ReportDTOs.TrendItem
                {
                    Year = x.Year,
                    Month = x.Month,
                    TotalIncome = x.TotalIncome,
                    TotalExpense = x.TotalExpense
                }).ToList();
        }


        
    }
}   