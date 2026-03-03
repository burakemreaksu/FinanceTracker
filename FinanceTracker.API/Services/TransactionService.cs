using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Infrastructure;
using FinanceTracker.API.Models;
using FinanceTracker.API.Repositories;
using Microsoft.EntityFrameworkCore;

namespace FinanceTracker.API.Services
{
    public class TransactionService : ITransactionService
    {
        private readonly ITransactionRepository _transactionRepository;
        private readonly IAccountRepository _accountRepository;
        private readonly AppDbContext _context;

        public TransactionService(ITransactionRepository transactionRepository, IAccountRepository accountRepository, AppDbContext context)
        {
            _transactionRepository = transactionRepository;
            _accountRepository = accountRepository;
            _context = context;
        }

        private TransactionDTOs.TransactionResponse MapToResponse(Transaction t)
        {
            return new TransactionDTOs.TransactionResponse
            {
                Id = t.Id,
                AccountId = t.AccountId,
                AccountName = t.Account.Name,
                CategoryId = t.CategoryId,
                CategoryName = t.Category.Name,
                Amount = t.Amount,
                Type = t.Type,
                Note = t.Note,
                TransactionDate = t.TransactionDate,
                CreatedAt = t.CreatedAt

            };
        }

        public async Task<TransactionDTOs.PagedResponse<TransactionDTOs.TransactionResponse>> GetTransactionsAsync(
            Guid userId,
            Guid? accountId,
            Guid? categoryId,
            DateOnly? startDate,
            DateOnly? endDate,
            string? type,
            Guid? cursor,
            int limit
        )
        {
            var (items, totalCount) = await _transactionRepository.GetPagedAsync(userId, accountId, categoryId, startDate, endDate, type, cursor, limit);

            var nextCursor = items.Count == limit ? items.Last().Id : (Guid?)null;

            return new TransactionDTOs.PagedResponse<TransactionDTOs.TransactionResponse>
            {
                Data = items.Select(MapToResponse).ToList(),
                TotalCount = totalCount,
                NextCursor = nextCursor
            };

        }

        public async Task<TransactionDTOs.TransactionResponse> CreateTransactionAsync(Guid userId, TransactionDTOs.CreateTransactionRequest request)
        {
            var account = await _accountRepository.GetByIdAsync(request.AccountId);
            if (account == null || account.IsDeleted)
                throw new KeyNotFoundException("Hesap bulunamadı.");

            if (account.UserId != userId)
                throw new UnauthorizedAccessException("Bu hesaba erişim izniniz yok.");

            if (request.Amount <= 0)
                throw new InvalidOperationException("Tutar sıfırdan büyük olmalıdır.");

            if (request.Type == "expense" && account.Balance < request.Amount)
                throw new InvalidOperationException("Yetersiz bakiye.");

            using var t = await _context.Database.BeginTransactionAsync();
            try
            {
                if (request.Type == "income")
                    account.Balance += request.Amount;
                else
                    account.Balance -= request.Amount;

                _context.Accounts.Update(account);

                var transaction = new Transaction
                {
                    Id = Guid.NewGuid(),
                    AccountId = request.AccountId,
                    CategoryId = request.CategoryId,
                    Amount = request.Amount,
                    Type = request.Type,
                    Note = request.Note,
                    TransactionDate = request.TransactionDate,
                    CreatedAt = DateTime.UtcNow
                };

                _context.Transactions.Add(transaction);
                await _context.SaveChangesAsync();
                await t.CommitAsync();

                await _context.Entry(transaction).Reference(t => t.Account).LoadAsync();
                await _context.Entry(transaction).Reference(t => t.Category).LoadAsync();



                return MapToResponse(transaction);
            }

            catch
            {
                await t.RollbackAsync();
                throw;
            }
        }

        public async Task<List<TransactionDTOs.TransactionResponse>> TransferAsync(Guid userId, TransactionDTOs.TransferRequest request)
        {
            if (request.FromAccountId == request.ToAccountId)
                throw new InvalidOperationException("Gönderilen ve alınan hesap aynı olamaz.");
            if (request.Amount <= 0)
                throw new InvalidOperationException("Tutar sıfırdan büyük olmalıdır.");

            var fromAccount = await _accountRepository.GetByIdAsync(request.FromAccountId);
            var toAccount = await _accountRepository.GetByIdAsync(request.ToAccountId);

            if (fromAccount == null || fromAccount.IsDeleted)
                throw new KeyNotFoundException("Hesap bulunamadı.");

            if (toAccount == null || toAccount.IsDeleted)
                throw new KeyNotFoundException("Hedef hesap bulunamadı.");

            if (fromAccount.UserId != userId)
                throw new UnauthorizedAccessException("Bu hesaba erişim izniniz yok.");

            if (fromAccount.Balance < request.Amount)
                throw new InvalidOperationException("Yetersiz bakiye.");



            var transferCategory = await _context.Categories.FirstOrDefaultAsync(c => c.UserId == null && c.Type == "expense");
            if (transferCategory == null)
                throw new InvalidOperationException(
                    "Transfer kategorisi bulunamadı. Lütfen sistem kategorisi ekleyin.");

            using var t = await _context.Database.BeginTransactionAsync();
            try
            {
                fromAccount.Balance -= request.Amount;
                _context.Accounts.Update(fromAccount);

                toAccount.Balance += request.Amount;
                _context.Accounts.Update(toAccount);



                var fromTransaction = new Transaction
                {

                    AccountId = request.FromAccountId,
                    CategoryId = transferCategory.Id,
                    Amount = request.Amount,
                    Type = "transfer",
                    IsOutgoing = true,
                    Note = request.Note ?? $"Transfer to {toAccount.Name}",
                    TransactionDate = request.TransactionDate,

                };

                var toTransaction = new Transaction
                {
                    Id = Guid.NewGuid(),
                    AccountId = request.ToAccountId,
                    CategoryId = transferCategory.Id,
                    Amount = request.Amount,
                    Type = "transfer",
                    IsOutgoing = false,
                    Note = request.Note ?? $"Transfer from {fromAccount.Name}",
                    TransactionDate = request.TransactionDate,

                };

                _context.Transactions.AddRange(fromTransaction, toTransaction);
                await _context.SaveChangesAsync();
                await t.CommitAsync();

                await _context.Entry(fromTransaction).Reference(t => t.Account).LoadAsync();
                await _context.Entry(fromTransaction).Reference(t => t.Category).LoadAsync();

                await _context.Entry(toTransaction).Reference(t => t.Account).LoadAsync();
                await _context.Entry(toTransaction).Reference(t => t.Category).LoadAsync();

                return new List<TransactionDTOs.TransactionResponse>
                {
                    MapToResponse(fromTransaction),
                    MapToResponse(toTransaction)

                };
            }
            catch
            {
                await t.RollbackAsync();
                throw;
            }
        }

        public async Task<TransactionDTOs.TransactionResponse> UpdateTransactionAsync(Guid userId, Guid transactionId, TransactionDTOs.UpdateTransactionRequest request)
        {
            var transaction = await _transactionRepository.GetByIdAsync(transactionId);

            if (transaction == null)
                throw new KeyNotFoundException("İşlem bulunamadı.");

            if (transaction.Account.UserId != userId)
                throw new UnauthorizedAccessException("Bu işleme erişim izniniz yok.");


            using var t = await _context.Database.BeginTransactionAsync();
            try
            {
                var account = transaction.Account;

                if (transaction.Type == "income")
                    account.Balance -= transaction.Amount;
                else if (transaction.Type == "expense")
                    account.Balance += transaction.Amount;

                var newAmount = request.Amount ?? transaction.Amount;

                if (transaction.Type == "income")
                {
                    account.Balance += newAmount;
                }

                else if (transaction.Type == "expense")
                {
                    if (account.Balance < newAmount)
                        throw new InvalidOperationException("Yetersiz bakiye.");
                    account.Balance -= newAmount;
                }
                _context.Accounts.Update(account);

                if (request.Amount.HasValue) transaction.Amount = request.Amount.Value;
                if (request.CategoryId.HasValue) transaction.CategoryId = request.CategoryId.Value;
                if (request.Note != null) transaction.Note = request.Note;
                if (request.TransactionDate.HasValue) transaction.TransactionDate = request.TransactionDate.Value;

                _context.Transactions.Update(transaction);
                await _context.SaveChangesAsync();
                await t.CommitAsync();

                return MapToResponse(transaction);
            }
            catch
            {
                await t.RollbackAsync();
                throw;
            }

        }

        public async Task DeleteTransactionAsync(Guid userId, Guid transactionId)
        {
            var transaction = await _transactionRepository.GetByIdAsync(transactionId);

            if (transaction == null)
                throw new KeyNotFoundException("İşlem bulunamadı.");

            if (transaction.Account.UserId != userId)
                throw new UnauthorizedAccessException("Bu işleme erişim izniniz yok.");

            using var t = await _context.Database.BeginTransactionAsync();
            try
            {
                if (transaction.Type == "transfer")
                {
                    // Karşı transaction'ı bul
                    var paired = await _context.Transactions
                        .Include(t => t.Account)
                        .FirstOrDefaultAsync(t =>
                            t.Id != transaction.Id &&
                            t.Amount == transaction.Amount &&
                            t.Type == "transfer" &&
                            t.TransactionDate == transaction.TransactionDate &&
                            t.Account.UserId == userId);

                    if (paired != null)
                    {
                        // Karşı hesabın bakiyesini geri al
                        if (paired.IsOutgoing)
                            paired.Account.Balance += paired.Amount;
                        else
                            paired.Account.Balance -= paired.Amount;

                        _context.Accounts.Update(paired.Account);
                        _context.Transactions.Remove(paired);
                    }

                    // Ana transaction'ın bakiyesini geri al
                    if (transaction.IsOutgoing)
                        transaction.Account.Balance += transaction.Amount;
                    else
                        transaction.Account.Balance -= transaction.Amount;
                }
                else
                {
                    if (transaction.Type == "income")
                        transaction.Account.Balance -= transaction.Amount;
                    else if (transaction.Type == "expense")
                        transaction.Account.Balance += transaction.Amount;
                }

                _context.Accounts.Update(transaction.Account);
                _context.Transactions.Remove(transaction);
                await _context.SaveChangesAsync();
                await t.CommitAsync();
            }
            catch
            {
                await t.RollbackAsync();
                throw;
            }
        }


    }
}