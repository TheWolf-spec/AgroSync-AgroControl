using AgroControl.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace AgroControl.Api.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    public DbSet<LoteUva> LotesUva => Set<LoteUva>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<LoteUva>(entity =>
        {
            entity.ToTable("lotes_uva");
            entity.HasKey(e => e.Id);
            entity.Property(e => e.Productor).HasMaxLength(150).IsRequired();
            entity.Property(e => e.Parcela).HasMaxLength(150).IsRequired();
            entity.Property(e => e.Variedad).HasMaxLength(100).IsRequired();
            entity.Property(e => e.EstadoCalidad).HasMaxLength(50).IsRequired();
            entity.Property(e => e.FechaRegistro).HasMaxLength(50).IsRequired();
        });
    }
}