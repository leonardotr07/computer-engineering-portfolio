package com.steamkit.gamesearch;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

import com.steamkit.config.GameSearchProperties;
import com.steamkit.gamesearch.GameSearchModels.GameResult;
import com.steamkit.gamesearch.GameSearchModels.SearchResponse;
import com.steamkit.shared.steam.dto.StoreSearchResponse;

import org.springframework.stereotype.Service;

/**
 * Busca juegos por nombre en la tienda de Steam y devuelve solo los campos
 * que necesita el frontend (appId, nombre e imagen pequena).
 */
@Service
public class GameSearchService {

	static final int MIN_QUERY_LENGTH = 2;
	static final int MAX_QUERY_LENGTH = 80;

	private final CachedGameSearch cachedGameSearch;
	private final GameSearchProperties properties;

	public GameSearchService(CachedGameSearch cachedGameSearch, GameSearchProperties properties) {
		this.cachedGameSearch = cachedGameSearch;
		this.properties = properties;
	}

	public SearchResponse search(String rawQuery) {
		if (rawQuery == null || rawQuery.isBlank()) {
			throw new IllegalArgumentException("q es obligatorio para buscar juegos");
		}
		String query = rawQuery.trim().replaceAll("\\s+", " ");
		if (query.length() < MIN_QUERY_LENGTH) {
			throw new IllegalArgumentException(
					"q debe tener al menos " + MIN_QUERY_LENGTH + " caracteres");
		}
		if (query.length() > MAX_QUERY_LENGTH) {
			throw new IllegalArgumentException(
					"q no puede superar los " + MAX_QUERY_LENGTH + " caracteres");
		}

		List<StoreSearchResponse.Item> items = cachedGameSearch.search(query.toLowerCase(Locale.ROOT));
		int limit = Math.max(1, properties.maxResults());
		List<GameResult> results = new ArrayList<>();
		Set<Long> seenIds = new HashSet<>();
		for (StoreSearchResponse.Item item : items) {
			if (item == null || item.id() == null || item.id() <= 0
					|| item.name() == null || item.name().isBlank()) {
				continue;
			}
			if (item.type() != null && !"app".equalsIgnoreCase(item.type())) {
				continue;
			}
			if (!seenIds.add(item.id())) {
				continue;
			}
			String imageUrl = item.tiny_image() == null || item.tiny_image().isBlank()
					? null
					: item.tiny_image();
			results.add(new GameResult(item.id(), item.name().trim(), imageUrl));
			if (results.size() >= limit) {
				break;
			}
		}
		return new SearchResponse(query, results);
	}
}
