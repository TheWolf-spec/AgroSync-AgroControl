using AgroControl.Api.DTOs;
using AgroControl.Api.Repositories;
using Microsoft.AspNetCore.Mvc;

namespace AgroControl.Api.Controllers;

[ApiController]
[Route("api/sync")]
public class SyncController : ControllerBase
{
    private readonly ISyncRepository _syncRepo;

    public SyncController(ISyncRepository syncRepo)
    {
        _syncRepo = syncRepo;
    }

    [HttpGet("pull")]
    public async Task<IActionResult> Pull([FromQuery] long since = 0)
    {
        var cambios = await _syncRepo.ObtenerCambiosDesdeAsync(since);
        return Ok(cambios);
    }

    [HttpPost("push")]
    public async Task<IActionResult> Push([FromBody] List<LoteUvaSyncDto> lote)
    {
        var (ins, act, lww) = await _syncRepo.ProcesarLoteAsync(lote);
        return Ok(new
        {
            insertados = ins,
            actualizados = act,
            conflictosServidorGana = lww
        });
    }
}