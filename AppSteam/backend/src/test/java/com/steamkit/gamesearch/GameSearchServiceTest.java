package com.steamkit.gamesearch;

import java.util.List;

import com.steamkit.config.GameSearchProperties;
import com.steamkit.gamesearch.GameSearchModels.SearchResponse;
import com.steamkit.shared.steam.SteamClient;
import com.steamkit.shared.steam.dto.NewsForAppResponse;
import com.steamkit.shared.steam.dto.OwnedGamesResponse;
import com.steamkit.shared.steam.dto.RecentlyPlayedGamesResponse;
import com.steamkit.shared.steam.dto.StoreSearchResponse;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;

class GameSearchServiceTest {

	@Test
	void filtraResultadosNoValidosDuplicadosYRespetaElLimite() {
		FakeSteamClient steamClient = new FakeSteamClient(List.of(
				new StoreSearchResponse.Item(550L, "Left 4 Dead 2", "app", "https://img/550.jpg"),
				new StoreSearchResponse.Item(550L, "Left 4 Dead 2 duplicado", "app", null),
				new StoreSearchResponse.Item(5638L, "Left 4 Dead 2 Four-Pack", "sub", "https://img/sub.jpg"),
				new StoreSearchResponse.Item(null, "Sin id", "app", null),
				new StoreSearchResponse.Item(999L, "   ", "app", null),
				new StoreSearchResponse.Item(1174581L, "Dying Light - Left 4 Dead 2 Weapon Pack", "app", ""),
				new StoreSearchResponse.Item(700L, "Tercero", "app", "https://img/700.jpg")));
		GameSearchService service = new GameSearchService(
				new CachedGameSearch(steamClient), new GameSearchProperties(2));

		SearchResponse response = service.search("  Left 4 Dead 2  ");

		assertEquals("Left 4 Dead 2", response.query());
		assertEquals(2, response.results().size());
		assertEquals(550L, response.results().get(0).appId());
		assertEquals("https://img/550.jpg", response.results().get(0).imageUrl());
		assertEquals(1174581L, response.results().get(1).appId());
		assertNull(response.results().get(1).imageUrl());
		assertEquals("left 4 dead 2", steamClient.lastTerm());
	}

	@Test
	void validaLaConsulta() {
		GameSearchService service = new GameSearchService(
				new CachedGameSearch(new FakeSteamClient(List.of())), new GameSearchProperties(8));

		assertThrows(IllegalArgumentException.class, () -> service.search(null));
		assertThrows(IllegalArgumentException.class, () -> service.search("   "));
		assertThrows(IllegalArgumentException.class, () -> service.search("a"));
		assertThrows(IllegalArgumentException.class, () -> service.search("x".repeat(81)));
	}

	private static final class FakeSteamClient implements SteamClient {

		private final List<StoreSearchResponse.Item> items;
		private String lastTerm;

		FakeSteamClient(List<StoreSearchResponse.Item> items) {
			this.items = items;
		}

		String lastTerm() {
			return lastTerm;
		}

		@Override
		public List<NewsForAppResponse.NewsItem> getNewsForApp(long appId, int count) {
			throw new UnsupportedOperationException();
		}

		@Override
		public OwnedGamesResponse.Response getOwnedGames(long steamId) {
			throw new UnsupportedOperationException();
		}

		@Override
		public RecentlyPlayedGamesResponse.Response getRecentlyPlayedGames(long steamId, int count) {
			throw new UnsupportedOperationException();
		}

		@Override
		public List<StoreSearchResponse.Item> searchStore(String term) {
			this.lastTerm = term;
			return items;
		}
	}
}
