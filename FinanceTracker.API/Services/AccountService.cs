using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Models;
using FinanceTracker.API.Repositories;

namespace FinanceTracker.API.Services
{
    public class AccountService : IAccountService
    {
        private readonly IAccountRepository _accountRepository;

        public AccountService(IAccountRepository accountRepository)
        {
            _accountRepository = accountRepository;
        }


        
        
        private static AccountDTOs.AccountResponse MapToResponse(Account account)
        {
            return new AccountDTOs.AccountResponse
            {
                Id = account.Id,
                Name = account.Name,
                Type = account.Type,
                Balance = account.Balance,
                CreatedAt = account.CreatedAt
            };
        }
        
        public async Task<List<AccountDTOs.AccountResponse>> GetUserAccountsAsync(Guid userId)
        {
            var accounts = await _accountRepository.GetByUserIdAsync(userId);
            return accounts.Select(MapToResponse).ToList();
        }

        public async Task<AccountDTOs.AccountResponse> CreateAccountAsync(Guid userId, AccountDTOs.CreateAccountRequest request)
        {
            var account = new Account
            {
                UserId = userId,
                Name = request.Name,
                Type = request.Type,
                Balance = (decimal)request.InitialBalance
            };

            await _accountRepository.CreateAsync(account);
            return MapToResponse(account);
        }

        public async Task<AccountDTOs.AccountResponse> UpdateAccountAsync(Guid userId, Guid accountId, AccountDTOs.UpdateAccountRequest request)
        {
            var account = await _accountRepository.GetByIdAsync(accountId);
            if (account == null || account.IsDeleted)
                throw new KeyNotFoundException("Hesap bulunamadı.");

            if (account.UserId != userId)
                throw new UnauthorizedAccessException("Bu hesaba erişim izniniz yok.");

            if(request.Name != null) account.Name = request.Name;
            if(request.Type != null) account.Type = request.Type;

            await _accountRepository.UpdateAsync(account);
            return MapToResponse(account);
        }

        public async Task DeleteAccountAsync(Guid userId, Guid accountId)
        {
            var account = await _accountRepository.GetByIdAsync(accountId);
            if (account == null || account.IsDeleted)
                throw new KeyNotFoundException("Hesap bulunamadı.");

            if (account.UserId != userId)
                throw new UnauthorizedAccessException("Bu hesaba erişim izniniz yok.");

            account.IsDeleted = true;
            await _accountRepository.UpdateAsync(account);

        }
    }


}