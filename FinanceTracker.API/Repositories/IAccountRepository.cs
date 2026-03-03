using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.Models;

namespace FinanceTracker.API.Repositories
{
    public interface IAccountRepository
    {
        Task<List<Account>> GetByUserIdAsync(Guid userId);
        Task<Account?> GetByIdAsync(Guid id);
        Task CreateAsync(Account account);
        Task UpdateAsync(Account account);
    }
}