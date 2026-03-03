using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
//using System.Transactions;
using FinanceTracker.API.Infrastructure;
using FinanceTracker.API.Models;
using Microsoft.EntityFrameworkCore;

namespace FinanceTracker.API.Repositories
{
    public class TransactionRepository : ITransactionRepository
    {
        private readonly AppDbContext _context;

        public TransactionRepository(AppDbContext context)
        {
            _context = context;
        }

        public async Task<(List<Transaction> Items, int TotalCount)> GetPagedAsync(
            Guid userId, 
            Guid? accountId, 
            Guid? categoryId, 
            DateOnly? startDate, 
            DateOnly? endDate, 
            string? type,
            Guid? cursor,
            int limit)
        {
            var query = _context.Transactions.Include(t => t.Account).Include(t => t.Category).Where(t => t.Account.UserId == userId && !t.Account.IsDeleted);

            if (accountId.HasValue)
                query = query.Where(t => t.AccountId == accountId.Value);
            if (categoryId.HasValue)
                query = query.Where(t => t.CategoryId == categoryId.Value);
            if (startDate.HasValue)
                query = query.Where(t => t.TransactionDate >= startDate.Value);
            if (endDate.HasValue)
                query = query.Where(t => t.TransactionDate <= endDate.Value);
            if (!string.IsNullOrEmpty(type))
                query = query.Where(t => t.Type == type);

            var totalCount = await query.CountAsync();

            if (cursor.HasValue)
            {
                query = query.Where(t => t.Id.CompareTo(cursor.Value) > 0);
            }

            var items = await query.OrderBy(t => t.Id).Take(limit).ToListAsync();
            
            return (items, totalCount);
        }


        public async Task<Transaction?> GetByIdAsync(Guid id)
        {
            return await _context.Transactions.Include(t => t.Account).Include(t => t.Category).FirstOrDefaultAsync(t => t.Id == id);
        }

        public async Task CreateAsync(Transaction transaction)
        { 
            _context.Transactions.Add(transaction);
            await _context.SaveChangesAsync();
        }

        public async Task UpdateAsync(Transaction transaction)
        {
            _context.Transactions.Update(transaction);
            await _context.SaveChangesAsync();
        }

        public async Task DeleteAsync(Transaction transaction)
        {
            _context.Transactions.Remove(transaction);
            await _context.SaveChangesAsync();
        }

        public async Task CreateRangeAsnync(List<Transaction> transactions)
        {
            await _context.Transactions.AddRangeAsync(transactions);
            await _context.SaveChangesAsync();

        }

        
    }
}