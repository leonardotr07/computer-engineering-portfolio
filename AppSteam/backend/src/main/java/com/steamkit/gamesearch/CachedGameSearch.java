package com.steamkit.gamesearch;

import java.util.List;

import com.steamkit.config.CacheConfig;
import com.steamkit.shared.steam.SteamClient;
import com.steamkit.shared.steam.dto.StoreSearchResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Component;

/**
 * Envoltorio con @Cacheable de la busqueda en Steam Store (bean separado para
 * que Spring aplique el proxy de cache). Cache Caffeine "gameSearch".
 * Solo se cachean respuestas correctas; los errores no.
 */
@Component
public class CachedGameSearch {

	private static final Logger log = LoggerFactory.getLogger(CachedGameSearch.class);

	private final SteamClient steamClient;

	public CachedGameSearch(SteamClient steamClient) {
		this.steamClient = steamClient;
	}

	@Cacheable(cacheNames = CacheConfig.GAME_SEARCH, key = "#term")
	public List<StoreSearchResponse.Item> search(String term) {
		log.info("Cache miss: buscando en Steam Store term={}", term);
		return steamClient.searchStore(term);
	}
}
