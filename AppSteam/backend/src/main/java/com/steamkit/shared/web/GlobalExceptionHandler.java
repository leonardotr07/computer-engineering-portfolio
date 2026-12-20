package com.steamkit.shared.web;

import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.ErrorResponse;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import com.steamkit.shared.steam.SteamApiException;

/**
 * Manejo centralizado de errores de la API.
 * Los mensajes nunca incluyen URLs de Steam (podrian filtrar la API key).
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

	private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

	@ExceptionHandler(IllegalArgumentException.class)
	public ResponseEntity<Map<String, String>> handleBadRequest(IllegalArgumentException ex) {
		return ResponseEntity.badRequest().body(Map.of(
				"error", "bad_request",
				"message", ex.getMessage() == null ? "Peticion invalida" : ex.getMessage()));
	}

	@ExceptionHandler(SteamApiException.class)
	public ResponseEntity<Map<String, String>> handleSteamUnavailable(SteamApiException ex) {
		log.warn("Steam no disponible: {}", ex.getMessage());
		return ResponseEntity.status(HttpStatus.BAD_GATEWAY).body(Map.of(
				"error", "steam_unavailable",
				"message", ex.getMessage() == null
						? "No se pudieron obtener datos de Steam"
						: ex.getMessage()));
	}

	@ExceptionHandler(Exception.class)
	public ResponseEntity<Map<String, String>> handleUnexpected(Exception ex) {
		// Errores estandar de Spring MVC (404, 405, ...): respetar su codigo.
		if (ex instanceof ErrorResponse errorResponse) {
			int status = errorResponse.getStatusCode().value();
			String error = errorResponse.getBody().getTitle();
			return ResponseEntity.status(status).body(Map.of(
					"error", error == null ? "request_error" : error,
					"message", ex.getMessage() == null ? "Peticion invalida" : ex.getMessage()));
		}
		log.error("Error no controlado: {}", ex.getClass().getName(), ex);
		return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of(
				"error", "internal_error",
				"message", "Ha ocurrido un error inesperado"));
	}
}
