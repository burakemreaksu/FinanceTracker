using System;

namespace FinanceTracker.API.DTOs
{
    public class UserDTOs
    {
        public class UserProfileResponse
        {
            public Guid Id { get; set; }
            public string FullName { get; set; } = null!;
            public string Email { get; set; } = null!;
            public string Currency { get; set; } = null!;
        }

        public class UpdateProfileRequest
        {
            public string? FullName { get; set; }
            public string? Currency { get; set; }
            public string? CurrentPassword { get; set; }
            public string? NewPassword { get; set; }
        }
    }
}
