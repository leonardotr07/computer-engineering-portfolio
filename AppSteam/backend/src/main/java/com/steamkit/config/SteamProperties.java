package com.steamkit.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Propiedades de la Steam Web API y de la Store API.
 * Se rellenan desde application.yml, que a su vez lee las variables del .env
 * o las variables de entorno del sistema (STEAM_*).
 */
@ConfigurationProperties(prefix = "steam")
public record SteamProperties(
		String apiKey,
		String apiBaseUrl,
		String storeApiBaseUrl,
		String storeCountry,
		String storeLanguage
) {
}
