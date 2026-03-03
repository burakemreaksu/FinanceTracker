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
    [Route("transactions")]
    [Authorize]
    public class TransactionsController : ControllerBase
    {
        private readonly ITransactionService _transactionService;

        public TransactionsController(ITransactionService transactionService)
        {
            _transactionService = transactionService;
        }

        [HttpGet]
        public async Task<IActionResult> GetTransactions(
            [FromQuery] Guid? accountId,
            [FromQuery] Guid? categoryId,
            [FromQuery] DateOnly? startDate,
            [FromQuery] DateOnly? endDate,
            [FromQuery] string? type,
            [FromQuery] Guid? cursor,
            [FromQuery] int limit = 20)

        {
            var userId = ClaimHelper.GetUserId(User);
            var result = await _transactionService.GetTransactionsAsync(userId, accountId, categoryId, startDate, endDate, type, cursor, limit);
            
            Response.Headers["X-Total-Count"] = result.TotalCount.ToString();
            return Ok(result);
        }

        [HttpPost]
        public async Task<IActionResult> CreateTransaction([FromBody] TransactionDTOs.CreateTransactionRequest request)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var transaction = await _transactionService.CreateTransactionAsync(userId, request);
                return CreatedAtAction(nameof(GetTransactions), new { id = transaction.Id }, transaction);
            }
            catch (KeyNotFoundException ex)
            {
                return NotFound(new { message = ex.Message });
            }
            catch (UnauthorizedAccessException ex)
            {
                return StatusCode(403, new { message = ex.Message });
            }
            catch (InvalidOperationException ex)
            {
                return UnprocessableEntity(new { message = ex.Message });
            }

        }

        [HttpPost("transfer")]
        public async Task<IActionResult> Transfer([FromBody] TransactionDTOs.TransferRequest request)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var result = await _transactionService.TransferAsync(userId, request);
                return Ok(result);
            }
            catch (KeyNotFoundException ex)
            {
                return NotFound(new { message = ex.Message });
            }
            catch (UnauthorizedAccessException ex)
            {
                return StatusCode(403, new { message = ex.Message });
            }
            catch (InvalidOperationException ex)
            {
                return UnprocessableEntity(new { message = ex.Message });
            }
        }

        [HttpPatch("{id}")]
        public async Task<IActionResult> UpdateTransaction(Guid id, [FromBody] TransactionDTOs.UpdateTransactionRequest request)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var transaction = await _transactionService.UpdateTransactionAsync(userId, id, request);
                return Ok(transaction);
            
            }

            catch (KeyNotFoundException ex)
            {
                return NotFound(new { message = ex.Message });
            }
            catch (UnauthorizedAccessException ex)
            {
                return StatusCode(403, new { message = ex.Message });
            }
            catch (InvalidOperationException ex)
            {
                return UnprocessableEntity(new { message = ex.Message });
            }

        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteTransaction(Guid id)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                await _transactionService.DeleteTransactionAsync(userId, id);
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