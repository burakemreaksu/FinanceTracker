using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace FinanceTracker.API.DTOs
{
    public class CategoryDTOs
    {
        public class CreateCategoryRequest
        {
            public string Name { get; set; } = null!;
            public string Type { get; set; } = null!;
            public string? Color { get; set; }
            public string? Icon { get; set; }

        }

        public class UpdateCategoryRequest
        {
            public string Name { get; set; } = null!;
            public string? Color { get; set; }
            public string? Icon { get; set; }
        }

            public class CategoryResponse
            {
                public Guid Id { get; set; }
                public string Name { get; set; } = null!;
                public string Type { get; set; } = null!;
                public string? Color { get; set; }
                public string? Icon { get; set; }
                public bool IsSystem { get; set; }
            }
    }
}