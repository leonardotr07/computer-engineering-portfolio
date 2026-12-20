package com.steamkit.config;

import java.time.Duration;
import java.util.List;

import com.github.benmanes.caffeine.cache.Caffeine;

import org.springframework.cache.CacheManager;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.cache.caffeine.CaffeineCache;
import org.springframework.cache.support.SimpleCacheManager;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Caches en proceso (Caffeine) con TTL por cache.
 * En la Fase 4 se anadira la cache persistente en Postgres por detras.
 */
@Configuration
@EnableCaching
public class CacheConfig {

	public static final String APPDETAILS = "appdetails";
	public static final String NEWS = "news";
	public static final String OWNED_GAMES = "ownedGames";
	public static final String GAME_SEARCH = "gameSearch";

	private static final long MAX_ENTRIES = 10_000;

	@Bean
	CacheManager cacheManager(CacheProperties properties) {
		CacheProperties.Ttl ttl = properties.ttl();
		SimpleCacheManager manager = new SimpleCacheManager();
		manager.setCaches(List.of(
				caffeineCache(APPDETAILS, ttl.appdetailsSeconds()),
				caffeineCache(NEWS, ttl.newsSeconds()),
				caffeineCache(OWNED_GAMES, ttl.ownedGamesSeconds()),
				caffeineCache(GAME_SEARCH, ttl.gameSearchSeconds())));
		return manager;
	}

	private static CaffeineCache caffeineCache(String name, long ttlSeconds) {
		return new CaffeineCache(name, Caffeine.newBuilder()
				.maximumSize(MAX_ENTRIES)
				.expireAfterWrite(Duration.ofSeconds(ttlSeconds))
				.build());
	}
}
