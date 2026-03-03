using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Models;
using FinanceTracker.API.Repositories;

namespace FinanceTracker.API.Services
{
    public class BudgetService : IBudgetService
    {
        private readonly IBudgetRepository _budgetRepository;
        
        public BudgetService(IBudgetRepository budgetRepository)
        {
            _budgetRepository = budgetRepository;
        }

        private static BudgetDTOs.BudgetResponse MapToResponse(Budget budget)
        {
            return new BudgetDTOs.BudgetResponse
            {
                Id = budget.Id,
                CategoryId = budget.CategoryId,
                CategoryName = budget.Category.Name,
                Period = budget.Period,
                LimitAmount = budget.LimitAmount,
                StartDate = budget.StartDate,
                EndDate = budget.EndDate
                
            };
        }

        public async Task<List<BudgetDTOs.BudgetResponse>> GetBudgetsAsync(Guid userId)
        {
            var budgets = await _budgetRepository.GetByUserIdAsync(userId);
            return budgets.Select(MapToResponse).ToList();
        }

        public async Task<BudgetDTOs.BudgetResponse> CreateBudgetAsync(Guid userId, BudgetDTOs.CreateBudgetRequest request)
        {
            if(request.LimitAmount <= 0)
                throw new InvalidOperationException("Limit sıfırdan büyük olmalıdır.");

            if(request.StartDate >= request.EndDate)
                throw new InvalidOperationException("Başlangıç tarihi bitiş tarihinden önce olmalıdır.");

            var hasOverlap = await _budgetRepository.HasOverlapAsync(userId, request.CategoryId, request.Period, request.StartDate, request.EndDate);
            if (hasOverlap)
                throw new InvalidOperationException("Bu kategori ve dönem için çakışan bir bütçe zaten mevcut.");

            var budget = new Budget
            {
                
                UserId = userId,
                CategoryId = request.CategoryId,
                Period = request.Period,
                LimitAmount = request.LimitAmount,
                StartDate = request.StartDate,
                EndDate = request.EndDate

            };

            await _budgetRepository.CreateAsync(budget);

            var created = await _budgetRepository.GetByIdAsync(budget.Id);
            return MapToResponse(created!);
        }

        public async Task DeleteBudgetAsync(Guid userId, Guid budgetId)
        {
            var budget = await _budgetRepository.GetByIdAsync(budgetId);

            if (budget == null)
                throw new KeyNotFoundException("Bütçe bulunamadı.");

            if (budget.UserId != userId)
                throw new UnauthorizedAccessException("Bu bütçeye erişim yetkiniz yok.");

            await _budgetRepository.DeleteAsync(budget);
        }

        public async Task<BudgetDTOs.BudgetStatusResponse> GetBudgetStatusAsync(Guid userId, Guid budgetId)
        {
            var budget = await _budgetRepository.GetByIdAsync(budgetId);

            if (budget == null)
                throw new KeyNotFoundException("Bütçe bulunamadı.");

            if (budget.UserId != userId)
                throw new UnauthorizedAccessException("Bu bütçeye erişim yetkiniz yok.");

            var spentAmount = await _budgetRepository.GetSpentAmountAsync(budgetId);
            var remainingAmount = budget.LimitAmount - spentAmount;
            var spentPercentage = budget.LimitAmount > 0 ? Math.Round(spentAmount /budget.LimitAmount * 100, 2) : 0;

            var warningLevel = spentPercentage >= 100 ? "exceeded" 
                    :spentPercentage >= 80 ? "warning" 
                    :"ok";
                                

            return new BudgetDTOs.BudgetStatusResponse
            {
                BudgetId = budget.Id,
                CategoryName = budget.Category.Name,
                LimitAmount = budget.LimitAmount,
                SpentAmount = spentAmount,
                RemainingAmount = remainingAmount,
                SpentPercentage = spentPercentage,
                WarningLevel = warningLevel
            };
        }


    }
}