# AgroControl — Primera Versión Funcional (v1)

Aplicación móvil **offline-first** desarrollada en **Flutter y Dart 3** para la gestión, trazabilidad de cosecha de uva y capacitación operativa en el municipio de **Uriondo, Tarija (Bolivia)**.

**Asignatura:** Aplicaciones Móviles I (SIS-0180) — Universidad Privada Domingo Savio (UPDS), Sede Tarija.

## Equipo de Desarrollo
* **Franz Jhonatan Rivera Garcia**
* **Luis Manuel Paniagua Barrios**
* **Abigail Teresa Rivera Illanes**
* **Ricardo Javier Ramires Guerrero**

## Problemática en Tarija
En las zonas vitivinícolas de Uriondo (Calamuchita, El Valle de la Concepción y comunidades aledañas), la conectividad móvil en parcela es intermitente o nula durante la vendimia. El registro en papel provoca pérdida de trazabilidad por productor, errores en el control de grados °Brix y falta de estandarización de protocolos de campo. **AgroControl** permite registrar y gestionar lotes completamente sin conexión en SQLite local marcando cada registro como `PENDIENTE` de sincronización, e incorpora un módulo de verificación de protocolos mediante **Active Recall**.

## Esquema de Base de Datos Local (SQLite)
Base de datos: `agrocontrol_uriondo.db` — Tabla: `lotes_uva` (implementada en `lib/data/agro_database.dart` y `lib/data/lote_repository.dart`).

| Columna | Tipo SQLite | Restricciones / Propósito |
| :--- | :--- | :--- |
| `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` |
| `productor` | `TEXT` | `NOT NULL` — Nombre del viticultor |
| `parcela` | `TEXT` | `NOT NULL` — Comunidad o parcela en Uriondo |
| `variedad` | `TEXT` | `NOT NULL` — Variedad de uva (Moscatel, Syrah, Cabernet, Malbec, Tannat) |
| `kilos_cosechados` | `REAL` | `NOT NULL` — Peso validado (> 0 kg) |
| `grados_brix` | `REAL` | `NOT NULL` — Nivel de azúcar validado (0 a 40 °Brix) |
| `estado_calidad` | `TEXT` | `NOT NULL` — `Aprobado`, `En revisión` u `Observado` |
| `estado_sync` | `TEXT` | `NOT NULL DEFAULT 'PENDIENTE'` — Bandera offline-first |
| `fecha_registro` | `TEXT` | `NOT NULL` — Marca temporal de registro |

## Arquitectura UDF (Unidirectional Data Flow)
Toda la aplicación opera bajo el principio declarativo **UI = f(Estado)** con flujo estrictamente unidireccional:

```text
Vista (LotesScreen / ProtocolosRecallScreen)
   │  despacha eventos inmutables (sealed class AgroEvent)
   ▼
AgroBloc (lib/bloc/agro_bloc.dart)
   │  ejecuta validaciones y operaciones CRUD en LoteRepository (SQLite)
   ▼
AgroState inmutable (lib/bloc/agro_state.dart)
   │  se emite por StreamController hacia StreamBuilder
   ▼
Reconstrucción declarativa de la UI
```

Las vistas nunca acceden directamente a SQLite ni mutan listas en memoria.

## Módulo Active Recall (Protocolos de Campo)
Integrado dentro del mismo ciclo UDF (`RecallState` dentro de `AgroState`) en la pestaña **Protocolos** (`lib/screens/protocolos_recall_screen.dart`):
1. Presenta 6 protocolos críticos de Uriondo (grados °Brix en Moscatel, horario de vendimia, peso por caja cosechera, periodos de carencia fitosanitaria, prevención de heladas y criterio de rechazo sanitario) manteniendo oculta la respuesta oficial.
2. Bloquea el botón **Comprobar / Revelar** mientras el campo de evocación esté vacío o solo contenga espacios.
3. Al revelar, oculta el teclado automáticamente, fija el intento en solo lectura, muestra la comparación (*Tu respuesta* vs. *Protocolo oficial* + *Nota de campo*) y exige autoevaluación (*Olvidado*, *Bien* o *Fácil*).
4. Al cerrar la sesión muestra el porcentaje recordado y habilita **Repasar solo olvidadas** cuando existan protocolos fallados.

## Estructura del Proyecto
```text
lib/
├── bloc/
│   ├── agro_bloc.dart
│   ├── agro_event.dart
│   └── agro_state.dart
├── data/
│   ├── agro_database.dart
│   ├── lote_repository.dart
│   └── protocolos_data.dart
├── models/
│   ├── lote_uva.dart
│   ├── protocolo_card.dart
│   └── recall_state.dart
├── screens/
│   ├── lotes_screen.dart
│   └── protocolos_recall_screen.dart
├── widgets/
│   ├── lote_card.dart
│   └── lote_form_sheet.dart
└── main.dart
```

## Instrucciones para Clonar y Ejecutar
Requisitos previos: Flutter SDK instalado y dispositivo Android (o emulador) conectado.

```bash
git clone https://github.com/TheWolf-spec/AgroSync-AgroControl.git
cd AgroSync-AgroControl
flutter pub get
flutter run
```
## Pruebas Realizadas en Dispositivo Físico
La primera versión funcional (`v1`) fue validada directamente en un teléfono físico Android mediante `flutter run`, verificando los siguientes escenarios:

* **CREATE:** Registro de lotes de uva mediante formulario modal con validaciones de campos obligatorios, kilos mayores a `0` y grados °Brix entre `0` y `40`, guardando cada registro con `estado_sync = 'PENDIENTE'`.
* **READ y Persistencia Offline:** Cierre completo de la aplicación desde las tareas recientes de Android y reapertura posterior, confirmando la recuperación íntegra de los registros desde SQLite (`agrocontrol_uriondo.db`) junto con la búsqueda por texto y el filtrado por variedad.
* **UPDATE:** Edición de kilos cosechados y estado de calidad sobre un lote existente con actualización inmediata de contadores e interfaz mediante `AgroBloc`.
* **DELETE:** Eliminación de registros previa confirmación en diálogo modal, despachando `EliminarLoteEvent` sin acceso directo de la vista a la base de datos.
* **Active Recall:** Comprobación del bloqueo del botón *Comprobar / Revelar* con campo vacío, escritura obligatoria de la evocación, revelación comparativa con *Nota de campo*, autoevaluación (*Olvidado / Bien / Fácil*) y opción *Repasar solo olvidadas* en el resumen final.



## Concurrencia, Isolates y Control de Errores (Actividad 6)
Sobre la arquitectura UDF existente (`AgroBloc` + `StreamController`), se incorporaron controles de resiliencia, paralelismo real y manejo seguro de concurrencia orientados a teléfonos Android de gama de entrada en Uriondo, Tarija:

* **Procesamiento paralelo en CPU (`Isolate.run`):** `lib/services/lote_isolate_processor.dart` ejecuta la función pura `generarYValidarLotesEnIsolate(4000)` en un Isolate separado sin memoria compartida, aislando automáticamente los registros corruptos (kilos $\le 0$, productor vacío o °Brix fuera de `0–40`) sin detener el lote ni bloquear el *Main Isolate*.
* **Inserción en lote (`Batch`) y flujo reactivo:** `LoteRepository.insertarLotesEnBloque()` persiste bloques de 200 registros dentro de transacciones asíncronas de SQLite (`db.transaction` + `txn.batch()`), mientras `AgroBloc` emite el progreso y totales agregados (`obtenerResumen`) por `StreamController` hacia `StreamBuilder<AgroState>`.
* **Control de red y timeouts:** `NetworkSyncService.sincronizarPendientes()` aplica `.timeout(Duration(seconds: 2))` y `AgroBloc` captura explícitamente `TimeoutException` y `SocketException`, mostrando en `lib/widgets/concurrencia_panel.dart` un panel de error recuperable con botón **Reintentar** sin perder los datos locales.
* **Protección de ciclo de vida (`mounted` / `dispose`):** `LotesScreen` valida `if (!mounted) return;` después de cada `await` y libera su `TextEditingController` en `dispose()`; `AgroBloc` verifica `_controller.isClosed` antes de cada emisión, eliminando excepciones `setState() called after dispose()` al cambiar de pantalla durante cargas activas.


## Ecosistema Híbrido Offline-First (Actividad 7)
Evolución de **AgroControl** a una arquitectura distribuida resiliente de 3 nodos adaptada a la entidad `LoteUva`:

* **Nodo 1 — BD Central en Windows (`PostgreSQL`):** Base de datos `agrocontrol_central` con tabla `lotes_uva` generada automáticamente por EF Core (`Guid` como PK global, `UpdatedAtMs` en Epoch UTC y `IsDeleted` para borrado lógico).
* **Nodo 2 — Web API Intermediaria (`backend_dotnet/`):** ASP.NET Core con separación estricta (`Models`, `DTOs`, `Data`, `Repositories`, `Controllers`). Endpoints `GET /api/sync/pull` y `POST /api/sync/push` con transacciones atómicas, idempotencia por UUID y resolución de conflictos *Last-Write-Wins* (LWW).
* **Nodo 3 — App Cliente Local (`lib/offline_sync/`):** Flutter + Drift (SQLite como Única Fuente de Verdad) con los 5 metadatos (`id`, `remoteId`, `syncStatus`, `updatedAtMs`, `isDeleted`), interfaz reactiva mediante `StreamBuilder` filtrando `isDeleted == false`, y motor `SyncEngine` con transacciones atómicas fuera de las llamadas HTTP.