using AgroControl.Api.DTOs;

namespace AgroControl.Api.Repositories;

public interface ISyncRepository
{
    Task<List<LoteUvaSyncDto>> ObtenerCambiosDesdeAsync(long sinceMs);
    Task<(int Insertados, int Actualizados, int RechazadosPorLww)> ProcesarLoteAsync(
        List<LoteUvaSyncDto> lote
    );
}