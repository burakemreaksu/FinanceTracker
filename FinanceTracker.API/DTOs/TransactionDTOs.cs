using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FinanceTracker.API.DTOs
{
    public class TransactionDTOs
    {
        public class CreateTransactionRequest
        {
            public Guid AccountId { get; set; }
            public Guid CategoryId { get; set; }
            public decimal Amount { get; set; }
            public string Type { get; set; } = null!;
            public string? Note { get; set; }
            public DateOnly TransactionDate { get; set; }
        }

        public class TransferRequest
        {
            public Guid FromAccountId { get; set; }
            public Guid ToAccountId { get; set; }
            public decimal Amount { get; set; }
            public string? Note { get; set; }
            public DateOnly TransactionDate { get; set; }
        }

        public class UpdateTransactionRequest
        {
            public Guid? CategoryId { get; set; }
            public decimal? Amount { get; set; }
            public string? Note { get; set; }
            public DateOnly? TransactionDate { get; set; }
        }

        public class TransactionResponse
        {
            public Guid Id { get; set; }
            public Guid AccountId { get; set; }
            public string AccountName { get; set; } = null!;
            public Guid CategoryId { get; set; }
            public string CategoryName { get; set; } = null!;
            public decimal Amount { get; set; }
            public string Type { get; set; } = null!;
            public string? Note { get; set; }
            public DateOnly TransactionDate { get; set; }
            public DateTime CreatedAt { get; set; }
        }

        public class PagedResponse<T>
        {
            public List<T> Data { get; set; } = new();
            public int TotalCount { get; set; }
            public Guid? NextCursor { get; set; }
        }
    }
}