package com.steamkit.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Limites de la busqueda de juegos por nombre (Steam Store Search).
 */
@ConfigurationProperties(prefix = "game-search")
public record GameSearchProperties(int maxResults) {
}
