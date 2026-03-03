using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FinanceTracker.API.DTOs
{
    public class ReportDTOs
    {
        public class MonthlyReportResponse
        {
            public int Year { get; set; }
            public int Month { get; set; }
            public decimal TotalIncome { get; set; }
            public decimal TotalExpense { get; set; }
            public decimal NetBalance { get; set; }
        }

        public class CategoryReportItem
        {
            public Guid CategoryId { get; set; }
            public string CategoryName { get; set; } = null!;
            public decimal TotalAmount { get; set; }
            public decimal Percentage { get; set; }
        }

        public class TrendItem
        {
            public int Year { get; set; }
            public int Month { get; set; }
            public decimal TotalIncome { get; set; }
            public decimal TotalExpense { get; set; }
           
        }
    }
}