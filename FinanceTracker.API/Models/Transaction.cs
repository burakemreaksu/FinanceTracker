using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FinanceTracker.API.Models
{
    public class Transaction
    {
        public Guid Id { get; set; }
        public Guid AccountId { get; set; }
        public Guid CategoryId { get; set; }
        public decimal Amount { get; set; }
        public string Type { get; set; } = null!;
        public string? Note { get; set; }
        public DateOnly TransactionDate { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public bool IsOutgoing { get; set; } = true;

        public Account Account { get; set; } = null!;
        public Category Category { get; set; } = null!;
    }
}