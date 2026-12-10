package com.epicentrogourmet.test.controller.api;

import com.epicentrogourmet.test.config.OpenApiConfig;
import com.epicentrogourmet.test.entity.Festival;
import com.epicentrogourmet.test.entity.UnidadVenta;
import com.epicentrogourmet.test.service.FestivalService;
import com.epicentrogourmet.test.service.UnidadVentaService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/unidades")
@Tag(name = "Unidades de venta", description = "API para consultar y vincular unidades a festivales")
public class UnidadVentaRestController {

    private final UnidadVentaService unidadService;
    private final FestivalService festivalService;

    public UnidadVentaRestController(UnidadVentaService unidadService, FestivalService festivalService) {
        this.unidadService = unidadService;
        this.festivalService = festivalService;
    }

    @GetMapping("/buscar")
    @Operation(summary = "Buscar unidades por nombre, código y festival")
    public List<UnidadResumenDTO> buscar(
            @Parameter(description = "Texto contenido en el nombre comercial", example = "a") @RequestParam String nombre,
            @Parameter(description = "Texto contenido en el código de 10 caracteres", example = "FT") @RequestParam String codigo,
            @Parameter(description = "ID del festival en el que participa", example = "1") @RequestParam Long festivalId) {

        return unidadService.traer().stream()
                .filter(u -> u.getNombreComercial() != null
                        && u.getNombreComercial().toLowerCase().contains(nombre.toLowerCase()))
                .filter(u -> u.getCodigo() != null
                        && u.getCodigo().toLowerCase().contains(codigo.toLowerCase()))
                .filter(u -> u.getFestivales().stream().anyMatch(f -> f.getId().equals(festivalId)))
                .map(UnidadVentaRestController::aDTO)
                .toList();
    }

    @PostMapping("/vincular")
    @Operation(summary = "Vincular una unidad de venta existente a un festival existente",
            description = "Requiere usuario Administrador. Al vincular se conserva el canon calculado para ese festival.",
            security = @SecurityRequirement(name = OpenApiConfig.BASIC_AUTH))
    public ResponseEntity<VinculacionDTO> vincular(
            @Parameter(description = "ID del festival", example = "1") @RequestParam Long festivalId,
            @Parameter(description = "ID de la unidad de venta", example = "1") @RequestParam Long unidadId) {

        Festival festival = festivalService.traer(festivalId);
        UnidadVenta unidad = unidadService.traer(unidadId);
        if (festival == null || unidad == null) {
            throw new IllegalArgumentException("No se encontró el festival o la unidad indicada.");
        }

        festivalService.vincularUnidad(festivalId, unidadId);

        return ResponseEntity.ok(new VinculacionDTO(
                festival.getId(),
                festival.getNombre(),
                unidad.getId(),
                unidad.getNombreComercial(),
                "La unidad quedó vinculada al festival."
        ));
    }

    private static UnidadResumenDTO aDTO(UnidadVenta unidad) {
        return new UnidadResumenDTO(
                unidad.getId(),
                unidad.getNombreComercial(),
                unidad.getCodigo(),
                unidad.getSuperficie()
        );
    }

    public record UnidadResumenDTO(Long id, String nombreComercial, String codigo, Double superficie) {}

    public record VinculacionDTO(
            Long festivalId,
            String festival,
            Long unidadId,
            String unidad,
            String mensaje
    ) {}
}
