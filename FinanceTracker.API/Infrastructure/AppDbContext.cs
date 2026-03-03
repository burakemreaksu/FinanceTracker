using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using FinanceTracker.API.Models;
using Microsoft.EntityFrameworkCore;

namespace FinanceTracker.API.Infrastructure
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
        {
        }

        public DbSet<User> Users => Set<User>();
        public DbSet<Account> Accounts => Set<Account>();
        public DbSet<Category> Categories => Set<Category>();
        public DbSet<Transaction> Transactions => Set<Transaction>();
        public DbSet<Budget> Budgets => Set<Budget>();

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {

            modelBuilder.Entity<User>(e =>
            {
                e.HasKey(u => u.Id);
                e.Property(u => u.Id).HasDefaultValueSql("gen_random_uuid()");
                e.HasIndex(u => u.Email).IsUnique();
                e.Property(u => u.Currency).HasDefaultValue("TRY");
            });

            modelBuilder.Entity<Account>(e =>
            {
                e.HasKey(a => a.Id);
                e.Property(a => a.Id).HasDefaultValueSql("gen_random_uuid()");
                e.Property(a => a.Balance).HasColumnType("numeric(18,2)");
                e.HasIndex(a => a.UserId);
                e.HasOne(a => a.User)
                    .WithMany(u => u.Accounts)
                    .HasForeignKey(a => a.UserId);


            });

            modelBuilder.Entity<Category>(e =>
            {
                e.HasKey(c => c.Id);
                e.Property(c => c.Id).HasDefaultValueSql("gen_random_uuid()");
                e.HasIndex(c => c.UserId);
                e.HasOne(c => c.User)
                    .WithMany(u => u.Categories)
                    .HasForeignKey(c => c.UserId)
                    .IsRequired(false);
            });

            modelBuilder.Entity<Transaction>(e =>
            {
                e.HasKey(t => t.Id);
                e.Property(t => t.Id).HasDefaultValueSql("gen_random_uuid()");
                e.Property(t => t.Amount).HasColumnType("numeric(18,2)");
                e.HasIndex(t => new { t.AccountId, t.TransactionDate });

                e.HasOne(t => t.Account)
                    .WithMany(a => a.Transactions)
                    .HasForeignKey(t => t.AccountId);

                e.HasOne(t => t.Category)
                    .WithMany(c => c.Transactions)
                    .HasForeignKey(t => t.CategoryId);
            });

            modelBuilder.Entity<Budget>(e =>
            {
                e.HasKey(b => b.Id);
                e.Property(b => b.Id).HasDefaultValueSql("gen_random_uuid()");
                e.Property(b => b.LimitAmount).HasColumnType("numeric(18,2)");


                e.HasOne(b => b.User)
                    .WithMany(u => u.Budgets)
                    .HasForeignKey(b => b.UserId);

                e.HasOne(b => b.Category)
                    .WithMany(c => c.Budgets)
                    .HasForeignKey(b => b.CategoryId);
            });

            // Sistem kategorileri — seed data
            modelBuilder.Entity<Category>().HasData(
                new Category
                {
                    Id = Guid.Parse("00000000-0000-0000-0000-000000000001"),
                    Name = "Transfer",
                    Type = "expense",
                    Color = "#95A5A6",
                    Icon = "swap_horiz",
                    UserId = null
                },
                new Category
                {
                    Id = Guid.Parse("00000000-0000-0000-0000-000000000002"),
                    Name = "Maaş",
                    Type = "income",
                    Color = "#27AE60",
                    Icon = "work",
                    UserId = null
                },
                new Category
                {
                    Id = Guid.Parse("00000000-0000-0000-0000-000000000003"),
                    Name = "Market",
                    Type = "expense",
                    Color = "#E74C3C",
                    Icon = "shopping_cart",
                    UserId = null
                }
            );


        }


    }
}