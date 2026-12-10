package com.epicentrogourmet.test.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Detalle de la liquidación de haberes de un empleado en un festival:
 * sueldo según su rol y los días trabajados durante el evento.
 *
 * @param porcentaje porcentaje del sueldo que corresponde por los días trabajados
 *                   (hasta 15 días 50%, de 16 a 30 días 100%, más de 30: (días / 15 + 1) × 50%).
 * @param adicional  plus de cocina por categoría o antigüedad del cajero.
 */
public record LiquidacionHaberDTO(
        Long empleadoId,
        String empleado,
        Long dni,
        String rol,
        boolean activo,
        LocalDate desde,
        LocalDate hasta,
        long diasTrabajados,
        BigDecimal sueldoBase,
        String conceptoAdicional,
        BigDecimal adicional,
        BigDecimal porcentaje,
        BigDecimal total
) {
}
