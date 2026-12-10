package com.epicentrogourmet.test.controller.api;

import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.MissingServletRequestParameterException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.time.LocalDateTime;

/**
 * Manejo de errores de la API REST: responde JSON (en lugar de la página HTML de error)
 * para que Swagger muestre el motivo del rechazo.
 */
@RestControllerAdvice(basePackages = "com.epicentrogourmet.test.controller.api")
@Order(Ordered.HIGHEST_PRECEDENCE)
public class ApiExceptionHandler {

    public record ErrorApiDTO(int status, String error, LocalDateTime fecha) {}

    @ExceptionHandler({IllegalArgumentException.class, IllegalStateException.class})
    public ResponseEntity<ErrorApiDTO> datosInvalidos(RuntimeException ex) {
        return respuesta(HttpStatus.BAD_REQUEST, ex.getMessage());
    }

    @ExceptionHandler(MissingServletRequestParameterException.class)
    public ResponseEntity<ErrorApiDTO> parametroFaltante(MissingServletRequestParameterException ex) {
        return respuesta(HttpStatus.BAD_REQUEST, "Falta el parámetro obligatorio '" + ex.getParameterName() + "'.");
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<ErrorApiDTO> tipoInvalido(MethodArgumentTypeMismatchException ex) {
        return respuesta(HttpStatus.BAD_REQUEST, "El valor del parámetro '" + ex.getName() + "' no es válido"
                + (ex.getName().toLowerCase().contains("desde") || ex.getName().toLowerCase().contains("hasta")
                ? " (formato de fecha esperado: AAAA-MM-DD)." : "."));
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ErrorApiDTO> cuerpoInvalido(HttpMessageNotReadableException ex) {
        return respuesta(HttpStatus.BAD_REQUEST, "El cuerpo JSON de la solicitud no es válido. Revisá los nombres de los campos, números y fechas (AAAA-MM-DD).");
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<ErrorApiDTO> sinPermiso(AccessDeniedException ex) {
        return respuesta(HttpStatus.FORBIDDEN, ex.getMessage());
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ErrorApiDTO> conflicto(DataIntegrityViolationException ex) {
        return respuesta(HttpStatus.CONFLICT, "La operación entra en conflicto con datos existentes.");
    }

    private static ResponseEntity<ErrorApiDTO> respuesta(HttpStatus status, String mensaje) {
        return ResponseEntity.status(status).body(new ErrorApiDTO(status.value(), mensaje, LocalDateTime.now()));
    }
}
