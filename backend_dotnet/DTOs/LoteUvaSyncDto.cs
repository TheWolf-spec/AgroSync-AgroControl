namespace AgroControl.Api.DTOs;

public record LoteUvaSyncDto(
    Guid Id,
    string Productor,
    string Parcela,
    string Variedad,
    decimal KilosCosechados,
    decimal GradosBrix,
    string EstadoCalidad,
    string FechaRegistro,
    long UpdatedAtMs,
    bool IsDeleted
);