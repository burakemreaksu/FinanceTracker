using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;

namespace FinanceTracker.API.Services
{
    public interface ITransactionService
    {
        Task<TransactionDTOs.PagedResponse<TransactionDTOs.TransactionResponse>> GetTransactionsAsync(
            Guid userId,
            Guid? accountId,
            Guid? categoryId,
            DateOnly? startDate, 
            DateOnly? endDate,
            string? type,
            Guid? cursor,
            int limit
        );

        Task<TransactionDTOs.TransactionResponse> CreateTransactionAsync(Guid userId, TransactionDTOs.CreateTransactionRequest request);
        Task<TransactionDTOs.TransactionResponse> UpdateTransactionAsync(Guid userId, Guid transactionId, TransactionDTOs.UpdateTransactionRequest request);
        Task DeleteTransactionAsync(Guid userId, Guid transactionId);
        Task<List<TransactionDTOs.TransactionResponse>> TransferAsync(Guid userId, TransactionDTOs.TransferRequest request);
    }
}