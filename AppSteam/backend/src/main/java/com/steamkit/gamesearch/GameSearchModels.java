package com.steamkit.gamesearch;

import java.util.List;

/**
 * Modelos de respuesta de GET /api/v1/games/search (busqueda por nombre).
 */
public final class GameSearchModels {

	private GameSearchModels() {
	}

	public record SearchResponse(String query, List<GameResult> results) {
	}

	public record GameResult(long appId, String name, String imageUrl) {
	}
}
