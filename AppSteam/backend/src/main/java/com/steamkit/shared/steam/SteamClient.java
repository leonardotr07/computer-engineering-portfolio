package com.steamkit.shared.steam;

/**
 * Cliente de la Steam Web API. El backend es el unico que habla con Steam
 * (ver CONTEXTO.md §8.3). La implementacion real es HttpSteamClient.
 */
public interface SteamClient {

	/**
	 * Ultimas noticias (notas de parche) de una app.
	 * No requiere API key.
	 */
	java.util.List<com.steamkit.shared.steam.dto.NewsForAppResponse.NewsItem> getNewsForApp(long appId, int count);

	/**
	 * Biblioteca de un usuario con perfil publico. Requiere API key.
	 *
	 * @throws IllegalArgumentException si el perfil no es publico o no tiene juegos visibles
	 */
	com.steamkit.shared.steam.dto.OwnedGamesResponse.Response getOwnedGames(long steamId);

	/**
	 * Juegos con actividad reciente (ultimas 2 semanas) de un usuario con perfil
	 * publico. Steam no incluye rtime_last_played, pero si playtime_2weeks.
	 * Requiere API key.
	 */
	com.steamkit.shared.steam.dto.RecentlyPlayedGamesResponse.Response getRecentlyPlayedGames(long steamId, int count);

	/**
	 * Busca apps/juegos por nombre en la tienda de Steam. No requiere API key.
	 */
	java.util.List<com.steamkit.shared.steam.dto.StoreSearchResponse.Item> searchStore(String term);
}
