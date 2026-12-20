package com.steamkit.shared.steam;

/**
 * Error al comunicarse con la Steam Web API.
 * El mensaje es seguro para devolver al cliente: nunca incluye la URL ni la API key.
 */
public class SteamApiException extends RuntimeException {

	public SteamApiException(String message) {
		super(message);
	}

	public SteamApiException(String message, Throwable cause) {
		super(message, cause);
	}
}
