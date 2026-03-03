using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.Infrastructure;
using FinanceTracker.API.Models;
using Microsoft.EntityFrameworkCore;

namespace FinanceTracker.API.Repositories
{
    public class BudgetRepository : IBudgetRepository
    {
        private readonly AppDbContext _context;

        public BudgetRepository(AppDbContext context)
        {
            _context = context;
        }

        public async Task<List<Budget>> GetByUserIdAsync(Guid userId)
        {
           return await _context.Budgets.Include(b => b.Category).Where(b => b.UserId == userId).OrderBy(b => b.StartDate).ToListAsync();
        }

        public async Task<Budget?> GetByIdAsync(Guid id)
        {
            return await _context.Budgets.Include(b => b.Category).FirstOrDefaultAsync(b => b.Id == id);
        }

        public async Task<bool> HasOverlapAsync(Guid userId, Guid categoryId, string period, DateOnly startDate, DateOnly endDate, Guid? excludeId = null)
        {
            return await _context.Budgets.AnyAsync(b =>
                b.UserId == userId &&
                b.CategoryId == categoryId &&
                b.Period == period &&
                b.Id != excludeId &&
                b.StartDate <= endDate &&
                b.EndDate >= startDate);

        }

        public async Task CreateAsync(Budget budget)
        {
            _context.Budgets.Add(budget);
            await _context.SaveChangesAsync();
        }

        public async Task DeleteAsync(Budget budget)
        {
            _context.Budgets.Remove(budget);
            await _context.SaveChangesAsync();
        }

        public async Task<decimal> GetSpentAmountAsync(Guid budgetId)
        {
            var budget = await _context.Budgets.FindAsync(budgetId);
            if (budget == null)
                return 0;

            return await _context.Transactions
                .Where(t => t.CategoryId == budget.CategoryId &&
                            t.TransactionDate >= budget.StartDate &&
                            t.TransactionDate <= budget.EndDate &&
                            t.Type == "expense" &&
                            t.Account.UserId == budget.UserId)
                .SumAsync(t => t.Amount);

            
        }
        
    }
}