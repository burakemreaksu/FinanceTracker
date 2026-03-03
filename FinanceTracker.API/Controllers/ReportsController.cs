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
    [Route("reports")]
    [Authorize]
    public class ReportsController : ControllerBase
    {

        private readonly IReportService _reportService;
        
        public ReportsController(IReportService reportService)
        {
            _reportService = reportService;
        }

        [HttpGet("monthly")]
        public async Task<IActionResult> GetMonthlyReport([FromQuery] int year, [FromQuery] int month)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var report = await _reportService.GetMonthlyReportAsync(userId, year, month);
                return Ok(report);
            }
            catch (InvalidOperationException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
        }

        [HttpGet("category")]
        public async Task<IActionResult> GetCategoryReport([FromQuery] DateOnly startDate, [FromQuery] DateOnly endDate)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var report = await _reportService.GetCategoryReportAsync(userId, startDate, endDate);
                return Ok(report);
                

            }

            catch (InvalidOperationException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
        }

        [HttpGet("trend")]
        public async Task<IActionResult> GetTrend([FromQuery] int months = 6)
        {
            try
            {
                var userId = ClaimHelper.GetUserId(User);
                var trend = await _reportService.GetTrendAsync(userId, months);
                return Ok(trend);
            }
            catch (InvalidOperationException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
        }
    }
}