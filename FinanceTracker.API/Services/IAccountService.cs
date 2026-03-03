using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;

namespace FinanceTracker.API.Services
{
    public interface IAccountService
    {
        Task<List<AccountDTOs.AccountResponse>> GetUserAccountsAsync(Guid userId);
        Task<AccountDTOs.AccountResponse> CreateAccountAsync(Guid userId, AccountDTOs.CreateAccountRequest request);
        Task<AccountDTOs.AccountResponse> UpdateAccountAsync(Guid userId, Guid accountId, AccountDTOs.UpdateAccountRequest request);
        Task DeleteAccountAsync(Guid userId, Guid accountId);
    }
}