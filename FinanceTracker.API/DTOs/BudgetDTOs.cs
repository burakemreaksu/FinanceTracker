using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FinanceTracker.API.DTOs
{
    public class BudgetDTOs
    {
        public class CreateBudgetRequest
        {
           public Guid CategoryId { get; set; }
            public string Period { get; set; } = null!;
            public decimal LimitAmount { get; set; }
            public DateOnly StartDate { get; set; }
            public DateOnly EndDate { get; set; }
        }

        public class BudgetResponse
        {
            public Guid Id { get; set; }
            public Guid CategoryId { get; set; }
            public string CategoryName { get; set; } = null!;
            public string Period { get; set; } = null!;
            public decimal LimitAmount { get; set; }
            public DateOnly StartDate { get; set; }
            public DateOnly EndDate { get; set; }
        }

        public class BudgetStatusResponse
        {
            public Guid BudgetId { get; set; }
            public string CategoryName { get; set; } = null!;
            public decimal LimitAmount { get; set; }
            public decimal SpentAmount { get; set; }
            public decimal RemainingAmount { get; set; }
            public decimal SpentPercentage { get; set; }
            public string WarningLevel { get; set; } = null!;
        }
    }
}