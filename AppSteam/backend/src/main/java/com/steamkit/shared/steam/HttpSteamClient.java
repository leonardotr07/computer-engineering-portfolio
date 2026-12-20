package com.steamkit.shared.steam;

import java.net.URI;
import java.util.List;

import com.steamkit.config.SteamProperties;
import com.steamkit.shared.steam.dto.NewsForAppResponse;
import com.steamkit.shared.steam.dto.OwnedGamesResponse;
import com.steamkit.shared.steam.dto.RecentlyPlayedGamesResponse;
import com.steamkit.shared.steam.dto.StoreSearchResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.util.UriComponentsBuilder;

/**
 * Unica implementacion de SteamClient. Usa el bean RestClient configurado en
 * RestClientConfig (baseUrl = steam.api-base-url, timeouts 5s/10s).
 *
 * Regla de seguridad: nunca se loguean URLs completas, porque la API key
 * viaja como query parameter en las llamadas que la necesitan.
 */
@Component
public class HttpSteamClient implements SteamClient {

	private static final Logger log = LoggerFactory.getLogger(HttpSteamClient.class);

	static final String NEWS_PATH = "/ISteamNews/GetNewsForApp/v0002/";
	static final String OWNED_GAMES_PATH = "/IPlayerService/GetOwnedGames/v0001/";
	static final String RECENTLY_PLAYED_PATH = "/IPlayerService/GetRecentlyPlayedGames/v0001/";
	static final String STORE_SEARCH_PATH = "/storesearch/";

	private final RestClient restClient;
	private final SteamProperties properties;

	public HttpSteamClient(RestClient steamRestClient, SteamProperties properties) {
		this.restClient = steamRestClient;
		this.properties = properties;
	}

	@Override
	public List<NewsForAppResponse.NewsItem> getNewsForApp(long appId, int count) {
		NewsForAppResponse response;
		try {
			response = restClient.get()
					.uri(uriBuilder -> uriBuilder
							.path(NEWS_PATH)
							.queryParam("appid", appId)
							.queryParam("count", count)
							.queryParam("maxlength", 0)
							.queryParam("format", "json")
							.build())
					.retrieve()
					.body(NewsForAppResponse.class);
		} catch (RestClientException ex) {
			log.warn("Error llamando a GetNewsForApp appId={}: {}", appId, ex.getClass().getSimpleName());
			throw new SteamApiException("No se pudieron obtener las noticias de Steam", ex);
		}
		if (response == null || response.appnews() == null || response.appnews().newsitems() == null) {
			return List.of();
		}
		return response.appnews().newsitems();
	}

	@Override
	public OwnedGamesResponse.Response getOwnedGames(long steamId) {
		if (properties.apiKey() == null || properties.apiKey().isBlank()) {
			throw new IllegalStateException("STEAM_API_KEY no esta configurada");
		}
		OwnedGamesResponse response;
		try {
			response = restClient.get()
					.uri(uriBuilder -> uriBuilder
							.path(OWNED_GAMES_PATH)
							.queryParam("key", properties.apiKey())
							.queryParam("steamid", steamId)
							.queryParam("include_appinfo", 1)
							.queryParam("include_played_free_games", 1)
							.queryParam("include_family_licenses", 1)
							.queryParam("format", "json")
							.build())
					.retrieve()
					.body(OwnedGamesResponse.class);
		} catch (RestClientException ex) {
			log.warn("Error llamando a GetOwnedGames steamId={}: {}", steamId, ex.getClass().getSimpleName());
			throw new SteamApiException("No se pudo obtener la biblioteca de Steam", ex);
		}
		if (response == null || response.response() == null
				|| response.response().games() == null || response.response().games().isEmpty()) {
			throw new IllegalArgumentException(
					"El perfil de Steam no es publico o no tiene juegos visibles");
		}
		return response.response();
	}

	@Override
	public RecentlyPlayedGamesResponse.Response getRecentlyPlayedGames(long steamId, int count) {
		if (properties.apiKey() == null || properties.apiKey().isBlank()) {
			throw new IllegalStateException("STEAM_API_KEY no esta configurada");
		}
		RecentlyPlayedGamesResponse response;
		try {
			response = restClient.get()
					.uri(uriBuilder -> uriBuilder
							.path(RECENTLY_PLAYED_PATH)
							.queryParam("key", properties.apiKey())
							.queryParam("steamid", steamId)
							.queryParam("count", count)
							.queryParam("format", "json")
							.build())
					.retrieve()
					.body(RecentlyPlayedGamesResponse.class);
		} catch (RestClientException ex) {
			log.warn("Error llamando a GetRecentlyPlayedGames steamId={}: {}", steamId,
					ex.getClass().getSimpleName());
			throw new SteamApiException("No se pudo obtener la actividad reciente de Steam", ex);
		}
		if (response == null || response.response() == null) {
			return new RecentlyPlayedGamesResponse.Response(0L, List.of());
		}
		RecentlyPlayedGamesResponse.Response body = response.response();
		if (body.games() == null) {
			return new RecentlyPlayedGamesResponse.Response(
					body.total_count() == null ? 0L : body.total_count(), List.of());
		}
		return body;
	}

	@Override
	public List<StoreSearchResponse.Item> searchStore(String term) {
		String storeBaseUrl = properties.storeApiBaseUrl();
		if (storeBaseUrl == null || storeBaseUrl.isBlank()) {
			throw new IllegalStateException("steam.store-api-base-url no esta configurada");
		}
		URI uri = UriComponentsBuilder.fromUriString(storeBaseUrl)
				.path(STORE_SEARCH_PATH)
				.queryParam("term", term)
				.queryParam("cc", properties.storeCountry())
				.queryParam("l", properties.storeLanguage())
				.build()
				.encode()
				.toUri();
		StoreSearchResponse response;
		try {
			response = restClient.get()
					.uri(uri)
					.retrieve()
					.body(StoreSearchResponse.class);
		} catch (RestClientException ex) {
			log.warn("Error llamando a Store Search: {}", ex.getClass().getSimpleName());
			throw new SteamApiException("No se pudo buscar en la tienda de Steam", ex);
		}
		if (response == null || response.items() == null) {
			return List.of();
		}
		return response.items();
	}
}
