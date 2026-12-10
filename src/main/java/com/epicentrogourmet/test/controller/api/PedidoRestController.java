package com.epicentrogourmet.test.controller.api;

import com.epicentrogourmet.test.config.OpenApiConfig;
import com.epicentrogourmet.test.dto.PedidoRequestDTO;
import com.epicentrogourmet.test.dto.PedidoResumenDTO;
import com.epicentrogourmet.test.entity.Pedido;
import com.epicentrogourmet.test.service.PedidoService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/pedidos")
@Tag(name = "Pedidos", description = "API para consultar y registrar pedidos")
public class PedidoRestController {

    private final PedidoService pedidoService;

    public PedidoRestController(PedidoService pedidoService) {
        this.pedidoService = pedidoService;
    }

    @GetMapping("/buscar")
    @Operation(summary = "Buscar pedidos por festival, unidad y rango de fecha/hora")
    public List<PedidoResumenDTO> buscar(
            @Parameter(description = "ID del festival", example = "1") @RequestParam Long festivalId,
            @Parameter(description = "ID de la unidad de venta", example = "1") @RequestParam Long unidadId,
            @Parameter(description = "Desde (fecha y hora)", example = "2026-01-01T00:00:00")
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime desde,
            @Parameter(description = "Hasta (fecha y hora)", example = "2026-12-31T23:59:59")
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime hasta) {

        if (desde.isAfter(hasta)) {
            throw new IllegalArgumentException("La fecha inicial no puede ser posterior a la fecha final.");
        }
        return pedidoService.buscar(festivalId, unidadId, desde, hasta);
    }

    @PostMapping
    @Operation(summary = "Registrar un nuevo pedido con la fecha y hora actual",
            description = "Requiere usuario Cajero o Responsable de la unidad (o Administrador). "
                    + "Solo se aceptan pedidos de un festival en curso el día de hoy, con platos del menú de la unidad "
                    + "y si la caja del día no fue cerrada.",
            security = @SecurityRequirement(name = OpenApiConfig.BASIC_AUTH))
    public ResponseEntity<PedidoResumenDTO> registrar(@RequestBody PedidoRequestDTO datos, Authentication auth) {
        if (auth == null || !auth.isAuthenticated()) {
            throw new AccessDeniedException("Se requiere iniciar sesión para registrar pedidos.");
        }
        if (datos == null || datos.festivalId() == null || datos.unidadVentaId() == null || datos.plato1Id() == null) {
            throw new IllegalArgumentException("festivalId, unidadVentaId y plato1Id son obligatorios.");
        }
        boolean administrador = auth.getAuthorities().stream()
                .anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));

        Pedido pedido = pedidoService.registrar(
                datos.festivalId(),
                datos.unidadVentaId(),
                datos.plato1Id(),
                datos.cantidad1(),
                datos.plato2Id(),
                datos.cantidad2(),
                auth.getName(),
                administrador
        );

        PedidoResumenDTO respuesta = new PedidoResumenDTO(
                pedido.getId(),
                pedido.getFechaTransaccion(),
                pedido.getFestival().getNombre(),
                pedido.getUnidadDeVenta().getNombreComercial()
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(respuesta);
    }
}
