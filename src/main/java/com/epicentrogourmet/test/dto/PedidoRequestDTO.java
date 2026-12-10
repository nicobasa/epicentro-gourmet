package com.epicentrogourmet.test.dto;

public record PedidoRequestDTO(
        Long festivalId,
        Long unidadVentaId,
        Long plato1Id,
        Integer cantidad1,
        Long plato2Id,
        Integer cantidad2
) {
}