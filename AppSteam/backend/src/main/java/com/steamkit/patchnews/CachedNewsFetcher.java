package com.steamkit.patchnews;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Component;

import com.steamkit.config.CacheConfig;
import com.steamkit.shared.steam.SteamClient;
import com.steamkit.shared.steam.dto.NewsForAppResponse;

/**
 * Envoltorio con @Cacheable de las noticias de Steam.
 * Es un bean separado de PatchNewsService para que Spring aplique el proxy
 * de cache (evitar el problema de self-invocation).
 *
 * Cache Caffeine "news" con TTL configurable (por defecto 1 h).
 * Solo se cachean respuestas correctas; los errores no.
 */
@Component
public class CachedNewsFetcher {

	private static final Logger log = LoggerFactory.getLogger(CachedNewsFetcher.class);

	private final SteamClient steamClient;

	public CachedNewsFetcher(SteamClient steamClient) {
		this.steamClient = steamClient;
	}

	@Cacheable(cacheNames = CacheConfig.NEWS, key = "#appId")
	public List<NewsForAppResponse.NewsItem> fetch(long appId, int count) {
		// Solo se ejecuta en cache miss: util para comprobar en logs que la cache funciona.
		log.info("Cache miss: solicitando noticias a Steam appId={} count={}", appId, count);
		return steamClient.getNewsForApp(appId, count);
	}
}
