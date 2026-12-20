package com.steamkit.gamesearch;

import com.steamkit.gamesearch.GameSearchModels.SearchResponse;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * GET /api/v1/games/search?q=left+4+dead+2
 *
 * Devuelve hasta game-search.max-results candidatos (appId, nombre, imagen)
 * para que el usuario elija y luego se consulte /api/v1/patches?appIds=...
 */
@RestController
@RequestMapping("/api/v1/games")
public class GameSearchController {

	private final GameSearchService service;

	public GameSearchController(GameSearchService service) {
		this.service = service;
	}

	@GetMapping("/search")
	public SearchResponse search(@RequestParam(name = "q", required = false) String q) {
		return service.search(q);
	}
}
