using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Infrastructure;
using FinanceTracker.API.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FinanceTracker.API.Controllers
{
    [ApiController]
    [Route("accounts")]
    [Authorize]

    public class AccountsController : ControllerBase
    {
        private readonly IAccountService _accountService;

        public AccountsController(IAccountService accountService)
        {
            _accountService = accountService;
        }


        [HttpGet]
        public async Task<IActionResult> GetAccounts()
        {
            var userId = ClaimHelper.GetUserId(User);
            var accounts = await _accountService.GetUserAccountsAsync(userId);
            return Ok(accounts);
        }

        [HttpPost]
        public async Task<IActionResult> CreateAccount([FromBody] AccountDTOs.CreateAccountRequest request)
        {
            var userId = ClaimHelper.GetUserId(User);
            var account = await _accountService.CreateAccountAsync(userId, request);
            return CreatedAtAction(nameof(GetAccounts), new { id = account.Id }, account);
        }

        [HttpPatch("{id}")]
        public async Task<IActionResult> UpdateAccount(Guid id, [FromBody] AccountDTOs.UpdateAccountRequest request)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var account = await _accountService.UpdateAccountAsync(userId, id, request);
                return Ok(account);
            }
            catch (KeyNotFoundException ex)
            {
                return NotFound(new { message = ex.Message });
            }
            catch (UnauthorizedAccessException ex)
            {
                return StatusCode(403, new { message = ex.Message });
            }
           
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteAccount(Guid id)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                await _accountService.DeleteAccountAsync(userId, id);
                return NoContent();
            }
            catch (KeyNotFoundException ex)
            {
                return NotFound(new { message = ex.Message });
            }
            catch (UnauthorizedAccessException ex)
            {
                return StatusCode(403, new { message = ex.Message });
            }

        }
    }
}