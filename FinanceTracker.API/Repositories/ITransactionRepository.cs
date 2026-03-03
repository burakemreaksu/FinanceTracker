using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.Models;

//using System.Transactions;

namespace FinanceTracker.API.Repositories
{
    public interface ITransactionRepository
    {
        Task<(List<Transaction> Items, int TotalCount)> GetPagedAsync(
            Guid userId, 
            Guid? accountId, 
            Guid? categoryId, 
            DateOnly? startDate, 
            DateOnly? endDate, 
            string? type,
            Guid? cursor,
            int limit);

        Task<Transaction?> GetByIdAsync(Guid id);
        Task CreateAsync(Transaction transaction);
        Task UpdateAsync(Transaction transaction);
        Task DeleteAsync(Transaction transaction);
        Task CreateRangeAsnync(List<Transaction> transactions);
    }
}