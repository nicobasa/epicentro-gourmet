package com.epicentrogourmet.test.dto;

import java.time.LocalDateTime;

public record PedidoResumenDTO(
        Long id,
        LocalDateTime fechaTransaccion,
        String festival,
        String unidadVenta
) {
}