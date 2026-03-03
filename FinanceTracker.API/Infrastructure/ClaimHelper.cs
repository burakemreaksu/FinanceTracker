using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;

namespace FinanceTracker.API.Infrastructure
{
    public static class ClaimHelper
    {
        public static Guid GetUserId(ClaimsPrincipal user)
        {
            var value = user.FindFirstValue(ClaimTypes.NameIdentifier);

            if (string.IsNullOrEmpty(value))
            {
                throw new UnauthorizedAccessException("Token geçersiz.");
            }

            return Guid.Parse(value);
        }
        
    }
}