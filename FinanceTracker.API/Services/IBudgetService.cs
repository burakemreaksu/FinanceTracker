using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FinanceTracker.API.Services
{
    public interface IBudgetService
    {
        Task<List<DTOs.BudgetDTOs.BudgetResponse>> GetBudgetsAsync(Guid userId);
        Task<DTOs.BudgetDTOs.BudgetResponse> CreateBudgetAsync(Guid userId, DTOs.BudgetDTOs.CreateBudgetRequest request);
        Task DeleteBudgetAsync(Guid userId, Guid budgetId);
        Task<DTOs.BudgetDTOs.BudgetStatusResponse> GetBudgetStatusAsync(Guid userId, Guid budgetId);
    }
}