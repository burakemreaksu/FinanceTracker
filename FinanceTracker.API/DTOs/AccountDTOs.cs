using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FinanceTracker.API.DTOs
{
    public class AccountDTOs
    {
        public class CreateAccountRequest
        {
            public string Name { get; set; } = null!;
            public string Type { get; set; } = null!;
            public double InitialBalance { get; set; } = 0;
        }

        public class AccountResponse
        {
            public Guid Id { get; set; }
            public string Name { get; set; } = null!;
            public string Type { get; set; } = null!;
            public decimal Balance { get; set; }
            public DateTime CreatedAt { get; set; }
        }

        public class UpdateAccountRequest
        {
            public string Name { get; set; } = null!;
            public string Type { get; set; } = null!;
        }
    }
}