package com.epicentrogourmet.test.controller.api;

import com.epicentrogourmet.test.config.OpenApiConfig;
import com.epicentrogourmet.test.entity.Empleado;
import com.epicentrogourmet.test.entity.Plato;
import com.epicentrogourmet.test.service.EmpleadoService;
import com.epicentrogourmet.test.service.PlatoService;
import com.epicentrogourmet.test.service.UnidadVentaService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/platos")
@Tag(name = "Platos", description = "API para consultar platos y agregarlos al menú de una unidad")
public class PlatoRestController {

    private final PlatoService platoService;
    private final UnidadVentaService unidadService;
    private final EmpleadoService empleadoService;

    public PlatoRestController(PlatoService platoService, UnidadVentaService unidadService, EmpleadoService empleadoService) {
        this.platoService = platoService;
        this.unidadService = unidadService;
        this.empleadoService = empleadoService;
    }

    @GetMapping("/buscar")
    @Operation(summary = "Buscar platos de una unidad por nombre y rango de precios")
    public List<PlatoResumenDTO> buscar(
            @Parameter(description = "ID de la unidad de venta", example = "1") @RequestParam Long unidadId,
            @Parameter(description = "Texto contenido en el nombre del plato", example = "a") @RequestParam String nombre,
            @Parameter(description = "Precio mínimo", example = "0") @RequestParam Double precioMin,
            @Parameter(description = "Precio máximo", example = "100000") @RequestParam Double precioMax) {

        if (precioMin < 0 || precioMax < precioMin) {
            throw new IllegalArgumentException("El rango de precios no es válido.");
        }

        var unidad = unidadService.traer(unidadId);
        if (unidad == null) {
            throw new IllegalArgumentException("Unidad inexistente.");
        }

        return unidad.getPlatos().stream()
                .filter(p -> p.getNombre() != null && p.getNombre().toLowerCase().contains(nombre.toLowerCase()))
                .filter(p -> p.getPrecioVenta() != null && p.getPrecioVenta() >= precioMin
                        && p.getPrecioVenta() <= precioMax)
                .map(PlatoRestController::aDTO)
                .toList();
    }

    @PostMapping
    @Operation(summary = "Agregar un nuevo plato al menú de una unidad",
            description = "Requiere usuario Responsable (solo de su propia unidad) o Administrador.",
            security = @SecurityRequirement(name = OpenApiConfig.BASIC_AUTH))
    public ResponseEntity<PlatoResumenDTO> registrar(@RequestBody PlatoRequestDTO datos, Authentication auth) {
        if (datos == null || datos.unidadId() == null) {
            throw new IllegalArgumentException("unidadId es obligatorio.");
        }
        validarUnidadPropia(auth, datos.unidadId());
        Plato plato = platoService.agregarAUnidad(
                datos.unidadId(),
                datos.nombre(),
                datos.precioVenta(),
                datos.costoProduccion()
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(aDTO(plato));
    }

    private void validarUnidadPropia(Authentication auth, Long unidadId) {
        if (auth == null) throw new AccessDeniedException("Se requiere iniciar sesión.");
        boolean admin = auth.getAuthorities().stream().anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
        if (admin) return;
        Empleado responsable = empleadoService.traerPorUsername(auth.getName());
        if (responsable == null || !responsable.isActivo() || responsable.getUnidadVenta() == null
                || !unidadId.equals(responsable.getUnidadVenta().getId())) {
            throw new AccessDeniedException("Solo podés agregar platos al menú de tu propia unidad.");
        }
    }

    private static PlatoResumenDTO aDTO(Plato plato) {
        return new PlatoResumenDTO(
                plato.getId(),
                plato.getNombre(),
                plato.getPrecioVenta(),
                plato.getCostoProduccion()
        );
    }

    public record PlatoRequestDTO(Long unidadId, String nombre, Double precioVenta, Double costoProduccion) {}

    public record PlatoResumenDTO(Long id, String nombre, Double precioVenta, Double costoProduccion) {}
}
