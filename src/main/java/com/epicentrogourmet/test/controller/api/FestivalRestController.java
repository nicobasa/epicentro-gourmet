package com.epicentrogourmet.test.controller.api;

import com.epicentrogourmet.test.config.OpenApiConfig;
import com.epicentrogourmet.test.dto.FestivalForm;
import com.epicentrogourmet.test.entity.Festival;
import com.epicentrogourmet.test.service.FestivalService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/festivales")
@Tag(name = "Festivales", description = "API para consultar y registrar festivales")
public class FestivalRestController {

    private final FestivalService festivalService;

    public FestivalRestController(FestivalService festivalService) {
        this.festivalService = festivalService;
    }

    @GetMapping("/buscar")
    @Operation(summary = "Buscar festivales por nombre, temporada y período",
            description = "Devuelve los festivales cuyo nombre contiene el texto, de la temporada indicada "
                    + "y cuyas fechas están dentro del período desde/hasta.")
    public List<FestivalResumenDTO> buscar(
            @Parameter(description = "Texto contenido en el nombre", example = "Festival") @RequestParam String nombre,
            @Parameter(description = "Temporada (exacta, sin distinguir mayúsculas)", example = "Verano") @RequestParam String temporada,
            @Parameter(description = "Fecha mínima de inicio (AAAA-MM-DD)", example = "2026-01-01")
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate desde,
            @Parameter(description = "Fecha máxima de fin (AAAA-MM-DD)", example = "2026-12-31")
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate hasta) {

        if (desde.isAfter(hasta)) {
            throw new IllegalArgumentException("La fecha inicial no puede ser posterior a la fecha final.");
        }

        return festivalService.traer().stream()
                .filter(f -> f.getNombre() != null && f.getNombre().toLowerCase().contains(nombre.toLowerCase()))
                .filter(f -> f.getTemporada() != null && f.getTemporada().equalsIgnoreCase(temporada))
                .filter(f -> f.getFechaInicio() != null && !f.getFechaInicio().isBefore(desde))
                .filter(f -> f.getFechaFin() != null && !f.getFechaFin().isAfter(hasta))
                .map(FestivalRestController::aDTO)
                .toList();
    }

    @PostMapping
    @Operation(summary = "Registrar un nuevo festival con su tabla de costos",
            description = "Requiere usuario Administrador. Valida fechas (fin no anterior al inicio) e importes no negativos.",
            security = @SecurityRequirement(name = OpenApiConfig.BASIC_AUTH))
    public ResponseEntity<FestivalResumenDTO> registrar(@RequestBody FestivalForm datos) {
        Festival festival = festivalService.crear(datos);
        return ResponseEntity.status(HttpStatus.CREATED).body(aDTO(festival));
    }

    private static FestivalResumenDTO aDTO(Festival festival) {
        return new FestivalResumenDTO(
                festival.getId(),
                festival.getNombre(),
                festival.getTemporada(),
                festival.getFechaInicio(),
                festival.getFechaFin()
        );
    }

    public record FestivalResumenDTO(
            Long id,
            String nombre,
            String temporada,
            LocalDate fechaInicio,
            LocalDate fechaFin
    ) {}
}
