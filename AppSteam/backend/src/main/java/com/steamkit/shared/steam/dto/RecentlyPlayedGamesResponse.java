package com.steamkit.shared.steam.dto;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

/**
 * Respuesta de IPlayerService/GetRecentlyPlayedGames/v0001.
 * Devuelve los juegos con actividad en las ultimas 2 semanas, ordenados por
 * playtime_2weeks descendente. Si la cuenta no expone actividad, Steam omite
 * games o devuelve una lista vacia.
 *
 * Los campos numericos son boxed a proposito: Jackson 3 rechaza null en
 * primitivos y Steam omite campos opcionales.
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public record RecentlyPlayedGamesResponse(Response response) {

	@JsonIgnoreProperties(ignoreUnknown = true)
	public record Response(Long total_count, List<Game> games) {
	}

	@JsonIgnoreProperties(ignoreUnknown = true)
	public record Game(
			Long appid,
			String name,
			Long playtime_2weeks,
			Long playtime_forever
	) {
	}
}
