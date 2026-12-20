package com.steamkit.shared.steam.dto;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

/**
 * Respuesta de IPlayerService/GetOwnedGames/v0001.
 * Si el perfil es privado, Steam devuelve {"response":{}} (sin games).
 *
 * Los campos numericos son boxed a proposito: Jackson 3 rechaza null en
 * primitivos y Steam omite campos como game_count o rtime_last_played.
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public record OwnedGamesResponse(Response response) {

	@JsonIgnoreProperties(ignoreUnknown = true)
	public record Response(Long game_count, List<Game> games) {
	}

	@JsonIgnoreProperties(ignoreUnknown = true)
	public record Game(
			Long appid,
			String name,
			Long playtime_forever,
			Long rtime_last_played,
			Boolean family_shared
	) {
	}
}
