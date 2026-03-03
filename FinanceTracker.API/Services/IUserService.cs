using System;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;

namespace FinanceTracker.API.Services
{
    public interface IUserService
    {
        Task<UserDTOs.UserProfileResponse> GetProfileAsync(Guid userId);
        Task<UserDTOs.UserProfileResponse> UpdateProfileAsync(Guid userId, UserDTOs.UpdateProfileRequest request);
    }
}
