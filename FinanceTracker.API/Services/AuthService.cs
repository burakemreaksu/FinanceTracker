using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Infrastructure;
using FinanceTracker.API.Models;
using FinanceTracker.API.Repositories;

namespace FinanceTracker.API.Services
{
    public class AuthService : IAuthService
    {
        private readonly IUserRepository _userRepository;
        private readonly JwtHelper _jwtHelper;
        private readonly IConfiguration _configuration;


        public AuthService(IUserRepository userRepository, JwtHelper jwtHelper, IConfiguration configuration)
        {
            _userRepository = userRepository;
            _jwtHelper = jwtHelper;
            _configuration = configuration;
        }

        public async Task<AuthResponse> RegisterAsync(RegisterRequest request)
        {
            var existingUser = await _userRepository.GetByEmailAsync(request.Email);
            if (existingUser != null)
                throw new InvalidOperationException("Bu Email xaten kayıtlı.");


            var refreshToken = _jwtHelper.GenerateRefreshToken();
            var refreshTokenDays = int.Parse(_configuration["Jwt:RefreshTokenDays"]!);

            var user = new User
            {
                Email = request.Email.ToLower().Trim(),
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password),
                FullName = request.FullName,
                Currency = request.Currency,
                RefreshToken = refreshToken,
                RefreshTokenExpiry = DateTime.UtcNow.AddDays(refreshTokenDays)

            };

            await _userRepository.CreateAsync(user);
            return BuildAuthResponse(user, refreshToken);
        }

        public async Task<AuthResponse> LoginAsync(LoginRequest request)
        {
            var user = await _userRepository.GetByEmailAsync(request.Email.ToLower().Trim());
            if (user == null || !BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
                throw new UnauthorizedAccessException("Email veya şifre hatalı.");

            var refreshToken = _jwtHelper.GenerateRefreshToken();
            var refreshTokenDays = int.Parse(_configuration["Jwt:RefreshTokenDays"]!);

            user.RefreshToken = refreshToken;
            user.RefreshTokenExpiry = DateTime.UtcNow.AddDays(refreshTokenDays);

            await _userRepository.UpdateAsync(user);

            return BuildAuthResponse(user, refreshToken);
        }
        
        public async Task<AuthResponse> RefreshTokenAsync(string refreshToken)
        {
            var user = await _userRepository.GetByRefreshTokenAsync(refreshToken);
            if (user == null || user.RefreshTokenExpiry < DateTime.UtcNow)
                throw new UnauthorizedAccessException("Geçersiz veya süresi dolmuş refresh token.");

            var newRefreshToken = _jwtHelper.GenerateRefreshToken();
            var refreshTokenDays = int.Parse(_configuration["Jwt:RefreshTokenDays"]!);

            user.RefreshToken = newRefreshToken;
            user.RefreshTokenExpiry = DateTime.UtcNow.AddDays(refreshTokenDays);

            await _userRepository.UpdateAsync(user);

            return BuildAuthResponse(user, newRefreshToken);
        }

        private AuthResponse BuildAuthResponse(User user, string refreshToken)
        {
            var accessTokenMinutes = double.Parse(_configuration["Jwt:AccessTokenMinutes"]!);
            return new AuthResponse
            {
                AccessToken = _jwtHelper.GenerateAccessToken(user),
                RefreshToken = refreshToken,
                ExpiresAt = DateTime.UtcNow.AddMinutes(accessTokenMinutes),
                FullName = user.FullName,
                Email = user.Email
            };
        }
    }
}