package com.steamkit.shared.steam;

import java.nio.charset.StandardCharsets;
import java.util.List;

import com.github.tomakehurst.wiremock.WireMockServer;
import com.github.tomakehurst.wiremock.core.WireMockConfiguration;
import com.steamkit.config.SteamProperties;
import com.steamkit.shared.steam.dto.NewsForAppResponse;
import com.steamkit.shared.steam.dto.OwnedGamesResponse;
import com.steamkit.shared.steam.dto.RecentlyPlayedGamesResponse;
import com.steamkit.shared.steam.dto.StoreSearchResponse;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;

import static com.github.tomakehurst.wiremock.client.WireMock.aResponse;
import static com.github.tomakehurst.wiremock.client.WireMock.equalTo;
import static com.github.tomakehurst.wiremock.client.WireMock.get;
import static com.github.tomakehurst.wiremock.client.WireMock.okJson;
import static com.github.tomakehurst.wiremock.client.WireMock.urlPathEqualTo;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class HttpSteamClientTest {

	private static final String STEAM_ID = "76561197960287930";
	private static WireMockServer server;
	private static HttpSteamClient client;

	@BeforeAll
	static void startServer() {
		server = new WireMockServer(WireMockConfiguration.options().dynamicPort());
		server.start();
		SteamProperties properties = new SteamProperties(
				"test-key",
				"http://localhost:" + server.port(),
				"http://localhost:" + server.port() + "/store",
				"US",
				"english");
		RestClient restClient = RestClient.builder().baseUrl(properties.apiBaseUrl()).build();
		client = new HttpSteamClient(restClient, properties);
	}

	@AfterAll
	static void stopServer() {
		server.stop();
	}

	@BeforeEach
	void resetStubs() {
		server.resetAll();
	}

	@Test
	void getNewsForAppLlamaConLosParametrosCorrectosYNoEnviaKey() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.NEWS_PATH))
				.withQueryParam("appid", equalTo("730"))
				.withQueryParam("count", equalTo("10"))
				.withQueryParam("maxlength", equalTo("0"))
				.withQueryParam("format", equalTo("json"))
				.willReturn(okJson(fixture("steam-news-730.json"))));

		List<NewsForAppResponse.NewsItem> news = client.getNewsForApp(730, 10);

		assertEquals(2, news.size());
		assertEquals("Release Notes for 12/17/2026", news.getFirst().title());
		assertEquals(1797537600L, news.getFirst().date());
		assertTrue(news.getFirst().contents().contains("<p>"));
		String requestedUrl = server.getAllServeEvents().getFirst().getRequest().getUrl();
		assertFalse(requestedUrl.contains("key="), "GetNewsForApp no debe enviar la API key");
	}

	@Test
	void getNewsForAppConListaVaciaDevuelveListaVacia() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.NEWS_PATH))
				.withQueryParam("appid", equalTo("731"))
				.willReturn(okJson(fixture("steam-news-empty.json"))));

		assertTrue(client.getNewsForApp(731, 10).isEmpty());
	}

	@Test
	void getNewsForAppSinAppnewsDevuelveListaVacia() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.NEWS_PATH))
				.withQueryParam("appid", equalTo("732"))
				.willReturn(okJson(fixture("steam-news-no-appnews.json"))));

		assertTrue(client.getNewsForApp(732, 10).isEmpty());
	}

	@Test
	void getNewsForAppConErrorHttpLanzaSteamApiException() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.NEWS_PATH))
				.withQueryParam("appid", equalTo("999"))
				.willReturn(aResponse().withStatus(500)));

		SteamApiException ex = assertThrows(SteamApiException.class, () -> client.getNewsForApp(999, 10));
		assertFalse(ex.getMessage().contains("http"), "El mensaje no debe incluir URLs");
	}

	@Test
	void getOwnedGamesEnviaLaKeyYPareseaElFixture() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.OWNED_GAMES_PATH))
				.withQueryParam("key", equalTo("test-key"))
				.withQueryParam("steamid", equalTo(STEAM_ID))
				.withQueryParam("include_appinfo", equalTo("1"))
				.withQueryParam("include_played_free_games", equalTo("1"))
				.withQueryParam("include_family_licenses", equalTo("1"))
				.withQueryParam("format", equalTo("json"))
				.willReturn(okJson(fixture("steam-owned-games.json"))));

		OwnedGamesResponse.Response response = client.getOwnedGames(Long.parseLong(STEAM_ID));

		assertEquals(2L, response.game_count());
		assertEquals(2, response.games().size());
		assertEquals("Counter-Strike 2", response.games().getFirst().name());
		assertEquals(Boolean.FALSE, response.games().getFirst().family_shared());
		assertEquals(Boolean.TRUE, response.games().get(1).family_shared());
	}

	@Test
	void getOwnedGamesConPerfilPrivadoLanzaIllegalArgumentException() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.OWNED_GAMES_PATH))
				.withQueryParam("steamid", equalTo(STEAM_ID))
				.willReturn(okJson(fixture("steam-owned-games-private.json"))));

		IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
				() -> client.getOwnedGames(Long.parseLong(STEAM_ID)));
		assertTrue(ex.getMessage().contains("publico"));
	}

	@Test
	void getRecentlyPlayedGamesEnviaLaKeyYParseaElFixture() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.RECENTLY_PLAYED_PATH))
				.withQueryParam("key", equalTo("test-key"))
				.withQueryParam("steamid", equalTo(STEAM_ID))
				.withQueryParam("count", equalTo("15"))
				.withQueryParam("format", equalTo("json"))
				.willReturn(okJson(fixture("steam-recently-played.json"))));

		RecentlyPlayedGamesResponse.Response response =
				client.getRecentlyPlayedGames(Long.parseLong(STEAM_ID), 15);

		assertEquals(3L, response.total_count());
		assertEquals(3, response.games().size());
		assertEquals(5037200L, response.games().get(1).appid());
		assertEquals("just volleyball", response.games().get(1).name());
		assertEquals(774L, response.games().get(1).playtime_2weeks());
		assertEquals(1148L, response.games().get(1).playtime_forever());
	}

	@Test
	void getRecentlyPlayedGamesSinActividadDevuelveListaVacia() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.RECENTLY_PLAYED_PATH))
				.withQueryParam("steamid", equalTo(STEAM_ID))
				.willReturn(okJson("{\"response\":{}}")));

		RecentlyPlayedGamesResponse.Response response =
				client.getRecentlyPlayedGames(Long.parseLong(STEAM_ID), 0);

		assertEquals(0L, response.total_count());
		assertTrue(response.games().isEmpty());
	}

	@Test
	void getRecentlyPlayedGamesConErrorHttpLanzaSteamApiException() {
		server.stubFor(get(urlPathEqualTo(HttpSteamClient.RECENTLY_PLAYED_PATH))
				.withQueryParam("steamid", equalTo(STEAM_ID))
				.willReturn(aResponse().withStatus(500)));

		SteamApiException ex = assertThrows(SteamApiException.class,
				() -> client.getRecentlyPlayedGames(Long.parseLong(STEAM_ID), 0));
		assertFalse(ex.getMessage().contains("http"), "El mensaje no debe incluir URLs");
	}

	@Test
	void searchStoreLlamaAlaStoreApiConTerminoPaisEIdioma() {
		server.stubFor(get(urlPathEqualTo("/store/storesearch/"))
				.withQueryParam("term", equalTo("left 4 dead 2"))
				.withQueryParam("cc", equalTo("US"))
				.withQueryParam("l", equalTo("english"))
				.willReturn(okJson(fixture("steam-store-search-l4d2.json"))));

		List<StoreSearchResponse.Item> items = client.searchStore("left 4 dead 2");

		assertEquals(3, items.size());
		assertEquals(550L, items.getFirst().id());
		assertEquals("Left 4 Dead 2", items.getFirst().name());
		assertEquals("app", items.getFirst().type());
		String requestedUrl = server.getAllServeEvents().getFirst().getRequest().getUrl();
		assertFalse(requestedUrl.contains("key="), "La busqueda de tienda no debe enviar la API key");
	}

	@Test
	void searchStoreConErrorHttpLanzaSteamApiException() {
		server.stubFor(get(urlPathEqualTo("/store/storesearch/"))
				.withQueryParam("term", equalTo("fallo"))
				.willReturn(aResponse().withStatus(500)));

		assertThrows(SteamApiException.class, () -> client.searchStore("fallo"));
	}

	private static String fixture(String name) {
		try (var in = HttpSteamClientTest.class.getResourceAsStream("/fixtures/" + name)) {
			if (in == null) {
				throw new IllegalStateException("No existe el fixture " + name);
			}
			return new String(in.readAllBytes(), StandardCharsets.UTF_8);
		} catch (java.io.IOException ex) {
			throw new IllegalStateException("No se pudo leer el fixture " + name, ex);
		}
	}
}
