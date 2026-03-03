using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.Models;

namespace FinanceTracker.API.Repositories
{
    public interface IBudgetRepository
    {
        Task<List<Budget>> GetByUserIdAsync(Guid userId);
        Task<Budget?> GetByIdAsync(Guid id);
        Task<bool> HasOverlapAsync(Guid userId, Guid categoryId, string period, DateOnly startDate, DateOnly endDate, Guid? excludeId = null);
        Task CreateAsync(Budget budget);
        Task DeleteAsync(Budget budget);
        Task<decimal> GetSpentAmountAsync(Guid budgetId);
    }
}