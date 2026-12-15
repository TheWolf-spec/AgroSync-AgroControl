using Microsoft.EntityFrameworkCore;

namespace AgroControl.Api.Models;

/// Entidad central de AgroControl adaptada al ecosistema Offline-First.
public class LoteUva
{
    public Guid Id { get; set; } // PK global (UUID generado en Flutter)
    public string Productor { get; set; } = string.Empty;
    public string Parcela { get; set; } = string.Empty;
    public string Variedad { get; set; } = string.Empty;

    [Precision(18, 2)]
    public decimal KilosCosechados { get; set; }

    [Precision(18, 2)]
    public decimal GradosBrix { get; set; }

    public string EstadoCalidad { get; set; } = "Aprobado";
    public string FechaRegistro { get; set; } = string.Empty;

    // Metadatos de Resiliencia (LWW + Soft Delete)
    public long UpdatedAtMs { get; set; } // Epoch UTC en milisegundos
    public bool IsDeleted { get; set; }   // Borrado lógico
}