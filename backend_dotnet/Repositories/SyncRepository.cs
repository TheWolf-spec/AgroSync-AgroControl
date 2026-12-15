using AgroControl.Api.Data;
using AgroControl.Api.DTOs;
using AgroControl.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace AgroControl.Api.Repositories;

public class SyncRepository : ISyncRepository
{
    private readonly ApplicationDbContext _context;

    public SyncRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    /// PULL: Devuelve cambios ocurridos en Windows después de 'sinceMs'
    /// (incluye registros con IsDeleted = true para propagar borrados lógicos).
    public async Task<List<LoteUvaSyncDto>> ObtenerCambiosDesdeAsync(long sinceMs)
    {
        return await _context.LotesUva
            .AsNoTracking()
            .Where(l => l.UpdatedAtMs > sinceMs)
            .OrderBy(l => l.UpdatedAtMs)
            .Select(l => new LoteUvaSyncDto(
                l.Id,
                l.Productor,
                l.Parcela,
                l.Variedad,
                l.KilosCosechados,
                l.GradosBrix,
                l.EstadoCalidad,
                l.FechaRegistro,
                l.UpdatedAtMs,
                l.IsDeleted
            ))
            .ToListAsync();
    }

    /// PUSH: Procesa el lote del cliente de forma idempotente, atómica y con LWW.
    public async Task<(int Insertados, int Actualizados, int RechazadosPorLww)> ProcesarLoteAsync(
        List<LoteUvaSyncDto> lote)
    {
        int ins = 0, act = 0, lwwRechazados = 0;

        await using var tx = await _context.Database.BeginTransactionAsync();

        foreach (var dto in lote)
        {
            var existente = await _context.LotesUva
                .FirstOrDefaultAsync(l => l.Id == dto.Id);

            if (existente == null)
            {
                // Si el cliente lo creó y borró offline antes de sincronizar, no se inserta.
                if (dto.IsDeleted) continue;

                _context.LotesUva.Add(new LoteUva
                {
                    Id = dto.Id,
                    Productor = dto.Productor,
                    Parcela = dto.Parcela,
                    Variedad = dto.Variedad,
                    KilosCosechados = dto.KilosCosechados,
                    GradosBrix = dto.GradosBrix,
                    EstadoCalidad = dto.EstadoCalidad,
                    FechaRegistro = dto.FechaRegistro,
                    UpdatedAtMs = dto.UpdatedAtMs,
                    IsDeleted = false
                });
                ins++;
            }
            else
            {
                // IDEMPOTENCIA + LWW: Solo sobrescribe si el registro entrante es más reciente.
                if (dto.UpdatedAtMs > existente.UpdatedAtMs)
                {
                    existente.Productor = dto.Productor;
                    existente.Parcela = dto.Parcela;
                    existente.Variedad = dto.Variedad;
                    existente.KilosCosechados = dto.KilosCosechados;
                    existente.GradosBrix = dto.GradosBrix;
                    existente.EstadoCalidad = dto.EstadoCalidad;
                    existente.FechaRegistro = dto.FechaRegistro;
                    existente.UpdatedAtMs = dto.UpdatedAtMs;
                    existente.IsDeleted = dto.IsDeleted;
                    act++;
                }
                else
                {
                    // El servidor tiene una versión más nueva o es un reintento idempotente.
                    lwwRechazados++;
                }
            }
        }

        await _context.SaveChangesAsync();
        await tx.CommitAsync();

        return (ins, act, lwwRechazados);
    }
}