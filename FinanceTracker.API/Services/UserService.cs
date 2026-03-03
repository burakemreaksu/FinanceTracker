using System;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Repositories;

namespace FinanceTracker.API.Services
{
    public class UserService : IUserService
    {
        private readonly IUserRepository _userRepository;

        public UserService(IUserRepository userRepository)
        {
            _userRepository = userRepository;
        }

        public async Task<UserDTOs.UserProfileResponse> GetProfileAsync(Guid userId)
        {
            var user = await _userRepository.GetByIdAsync(userId)
                ?? throw new KeyNotFoundException("Kullanıcı bulunamadı.");

            return new UserDTOs.UserProfileResponse
            {
                Id = user.Id,
                FullName = user.FullName,
                Email = user.Email,
                Currency = user.Currency,
            };
        }

        public async Task<UserDTOs.UserProfileResponse> UpdateProfileAsync(Guid userId, UserDTOs.UpdateProfileRequest request)
        {
            var user = await _userRepository.GetByIdAsync(userId)
                ?? throw new KeyNotFoundException("Kullanıcı bulunamadı.");

            if (!string.IsNullOrWhiteSpace(request.FullName))
                user.FullName = request.FullName.Trim();

            if (!string.IsNullOrWhiteSpace(request.Currency))
                user.Currency = request.Currency.Trim().ToUpper();

            if (!string.IsNullOrWhiteSpace(request.NewPassword))
            {
                if (string.IsNullOrWhiteSpace(request.CurrentPassword))
                    throw new InvalidOperationException("Mevcut şifre gereklidir.");

                if (!BCrypt.Net.BCrypt.Verify(request.CurrentPassword, user.PasswordHash))
                    throw new UnauthorizedAccessException("Mevcut şifre hatalı.");

                user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.NewPassword);
            }

            await _userRepository.UpdateAsync(user);

            return new UserDTOs.UserProfileResponse
            {
                Id = user.Id,
                FullName = user.FullName,
                Email = user.Email,
                Currency = user.Currency,
            };
        }
    }
}
