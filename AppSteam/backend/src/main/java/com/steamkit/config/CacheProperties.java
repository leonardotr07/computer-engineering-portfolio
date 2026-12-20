package com.steamkit.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * TTL (en segundos) de las caches en proceso / persistentes.
 * Ver CONTEXTO.md §10.
 */
@ConfigurationProperties(prefix = "cache")
public record CacheProperties(Ttl ttl) {

	public record Ttl(long appdetailsSeconds, long newsSeconds, long ownedGamesSeconds,
			long gameSearchSeconds) {
	}
}
