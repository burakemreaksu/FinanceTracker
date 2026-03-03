using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;

namespace FinanceTracker.API.Services
{
    public interface ICategoryService
    {
        Task<List<CategoryDTOs.CategoryResponse>> GetCategoriesAsync(Guid userId);
        Task<CategoryDTOs.CategoryResponse> CreateCategoryAsync(Guid userId, CategoryDTOs.CreateCategoryRequest request);
        Task<CategoryDTOs.CategoryResponse> UpdateCategoryAsync(Guid userId, Guid categoryId, CategoryDTOs.UpdateCategoryRequest request);
        Task DeleteCategoryAsync(Guid userId, Guid categoryId);
    }
}