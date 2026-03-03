using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using FinanceTracker.API.Infrastructure;
using FinanceTracker.API.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FinanceTracker.API.Controllers
{
    [ApiController]
    [Route("budgets")]
    [Authorize]
    public class BudgetsController : ControllerBase
    {
        private readonly IBudgetService _budgetService;
        
        public BudgetsController(IBudgetService budgetService)
        {
            _budgetService = budgetService;
        }

        [HttpGet]
        public async Task<IActionResult> GetBudgets()
        {
            var userId = ClaimHelper.GetUserId(User);
            var budgets = await _budgetService.GetBudgetsAsync(userId);
            return Ok(budgets);
        }

        [HttpPost]
        public async Task<IActionResult> CreateBudget([FromBody] DTOs.BudgetDTOs.CreateBudgetRequest request)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var budget = await _budgetService.CreateBudgetAsync(userId, request);
                return CreatedAtAction(nameof(GetBudgets), new { id = budget.Id }, budget);
            }
            catch (InvalidOperationException ex)
            {
                return Conflict(new { message = ex.Message });
            }
        }

        [HttpGet("{id}/status")]
        public async Task<IActionResult> GetBudgetStatus(Guid id)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var status = await _budgetService.GetBudgetStatusAsync(userId, id);
                return Ok(status);
            }
            catch (KeyNotFoundException ex)
            {
                return NotFound(new { message = ex.Message });
            }
            catch(UnauthorizedAccessException ex)
            {
                return StatusCode(403, new { message = ex.Message });
            }
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteBudget(Guid id)
        {
            try
            {                
                var userId = ClaimHelper.GetUserId(User);
                await _budgetService.DeleteBudgetAsync(userId, id);
                return NoContent();
            }
            catch (KeyNotFoundException ex)
            {
                return NotFound(new { message = ex.Message });
            }
            catch(UnauthorizedAccessException ex)
            {
                return StatusCode(403, new { message = ex.Message });
            }
        }
    }
    
}