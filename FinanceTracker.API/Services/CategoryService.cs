using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.DTOs;
using FinanceTracker.API.Models;
using FinanceTracker.API.Repositories;

namespace FinanceTracker.API.Services
{
    public class CategoryService : ICategoryService
    {
        
        private readonly ICategoryRepository _categoryRepository;

        public CategoryService(ICategoryRepository categoryRepository)
        {
            _categoryRepository = categoryRepository;
        }


        private static CategoryDTOs.CategoryResponse MapToResponse(Category category)
        {
            return new CategoryDTOs.CategoryResponse
            {
                Id = category.Id,
                Name = category.Name,
                Type = category.Type,
                Color = category.Color,
                Icon = category.Icon,
                IsSystem = category.UserId == null
            };
        }
        public async Task<List<CategoryDTOs.CategoryResponse>> GetCategoriesAsync(Guid userId)
        {
            var categories = await _categoryRepository.GetByUserIdAsync(userId);
            return categories.Select(MapToResponse).ToList();
        }

        public async Task<CategoryDTOs.CategoryResponse> CreateCategoryAsync(Guid userId, CategoryDTOs.CreateCategoryRequest request)
        {
            var category = new Category
            {
                UserId = userId,
                Name = request.Name,
                Type = request.Type,
                Color = request.Color,
                Icon = request.Icon
            };

            await _categoryRepository.CreateAsync(category);
            return MapToResponse(category);
        }

        public async Task<CategoryDTOs.CategoryResponse> UpdateCategoryAsync(Guid userId, Guid categoryId, CategoryDTOs.UpdateCategoryRequest request)
        {
            var category = await _categoryRepository.GetByIdAsync(categoryId);
            if (category == null)
                throw new KeyNotFoundException("Kategori bulunamadı.");

            if (category.UserId == null)
                throw new InvalidOperationException("Sistem kategorisi düzenlenemez.");


            if (category.UserId != userId)
                throw new UnauthorizedAccessException("Bu kategoriye erişim izniniz yok.");

            if(request.Name != null ) category.Name = request.Name;
            if(request.Color != null ) category.Color = request.Color;
            if(request.Icon != null ) category.Icon = request.Icon;

            await _categoryRepository.UpdateAsync(category);
            return MapToResponse(category);
        }

        public async Task DeleteCategoryAsync(Guid userId, Guid categoryId)
        {
            var category = await _categoryRepository.GetByIdAsync(categoryId);
            if (category == null)
                throw new KeyNotFoundException("Kategori bulunamadı.");

            if (category.UserId == null)
                throw new InvalidOperationException("Sistem kategorisi silinemez.");

            if (category.UserId != userId)
                throw new UnauthorizedAccessException("Bu kategoriye erişim izniniz yok.");

            await _categoryRepository.DeleteAsync(category);
        }
    }
}