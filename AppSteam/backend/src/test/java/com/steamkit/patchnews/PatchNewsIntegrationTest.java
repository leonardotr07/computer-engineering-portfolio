package com.steamkit.patchnews;

import java.time.Instant;

import com.github.tomakehurst.wiremock.WireMockServer;
import com.github.tomakehurst.wiremock.client.WireMock;
import com.github.tomakehurst.wiremock.core.WireMockConfiguration;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import static com.github.tomakehurst.wiremock.client.WireMock.aResponse;
import static com.github.tomakehurst.wiremock.client.WireMock.equalTo;
import static com.github.tomakehurst.wiremock.client.WireMock.getRequestedFor;
import static com.github.tomakehurst.wiremock.client.WireMock.urlPathEqualTo;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Prueba de integracion de la idea 17: Controller -> Service -> CachedNewsFetcher
 * -> HttpSteamClient -> WireMock (haciendo de Steam).
 */
@SpringBootTest
class PatchNewsIntegrationTest {

	private static final String NEWS_PATH = "/ISteamNews/GetNewsForApp/v0002/";
	private static final String OWNED_GAMES_PATH = "/IPlayerService/GetOwnedGames/v0001/";
	private static final String RECENTLY_PLAYED_PATH = "/IPlayerService/GetRecentlyPlayedGames/v0001/";
	private static final String STEAM_ID = "76561197960287930";

	private static final WireMockServer SERVER = new WireMockServer(WireMockConfiguration.options().dynamicPort());

	static {
		SERVER.start();
	}

	@DynamicPropertySource
	static void steamProperties(DynamicPropertyRegistry registry) {
		registry.add("steam.api-base-url", () -> "http://localhost:" + SERVER.port());
		registry.add("steam.api-key", () -> "test-key");
	}

	@AfterAll
	static void stopServer() {
		SERVER.stop();
	}

	@Autowired
	private WebApplicationContext context;

	private MockMvc mockMvc;

	@BeforeEach
	void setUp() {
		SERVER.resetAll();
		mockMvc = MockMvcBuilders.webAppContextSetup(context).build();
	}

	@Test
	void appIdsDevuelveNoticiasLimpiasYResumidas() throws Exception {
		long now = Instant.now().getEpochSecond();
		stubNews(730, newsJson(730,
				newsItem("1001", "Nota reciente",
						"<p>Se corrige un fallo &amp; se mejora el rendimiento.</p>"
								+ "<ul><li>Arreglo del matchmaking</li></ul>",
						now - 3_600)
						+ ","
						+ newsItem("1000", "Nota antigua", "<p>Contenido viejo.</p>", now - 40L * 86_400)));

		var result = mockMvc.perform(get("/api/v1/patches").param("appIds", "730"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.attribution").value("Datos de Steam"))
				.andExpect(jsonPath("$.days").value(30))
				.andExpect(jsonPath("$.games.length()").value(1))
				.andExpect(jsonPath("$.games[0].appId").value(730))
				.andExpect(jsonPath("$.games[0].name").isEmpty())
				.andExpect(jsonPath("$.games[0].note").isEmpty())
				.andExpect(jsonPath("$.games[0].patches.length()").value(1))
				.andExpect(jsonPath("$.games[0].patches[0].title").value("Nota reciente"))
				.andExpect(jsonPath("$.games[0].patches[0].automatic").value(true))
				.andExpect(jsonPath("$.games[0].patches[0].truncated").value(false))
				.andExpect(jsonPath("$.games[0].patches[0].url")
						.value("https://store.steampowered.com/news/app/730/view/1001"))
				.andReturn();

		String body = result.getResponse().getContentAsString();
		assertTrue(body.contains("Se corrige un fallo & se mejora el rendimiento."), body);
		assertTrue(body.contains("• Arreglo del matchmaking"), body);
		assertFalse(body.contains("<p>"), "El resumen no debe contener HTML");
	}

	@Test
	void appSinNoticiasDevuelveListaVacia() throws Exception {
		stubNews(731, "{\"appnews\":{\"appid\":731,\"newsitems\":[]}}");

		mockMvc.perform(get("/api/v1/patches").param("appIds", "731"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.games[0].patches").isEmpty())
				.andExpect(jsonPath("$.games[0].note").isEmpty());
	}

	@Test
	void appIdNoNumericoDevuelve400() throws Exception {
		mockMvc.perform(get("/api/v1/patches").param("appIds", "abc"))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"));
	}

	@Test
	void sinParametrosOConAmbosDevuelve400() throws Exception {
		mockMvc.perform(get("/api/v1/patches"))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"));

		mockMvc.perform(get("/api/v1/patches")
						.param("appIds", "730")
						.param("steamId", STEAM_ID))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"));
	}

	@Test
	void steamIdInvalidoDevuelve400() throws Exception {
		mockMvc.perform(get("/api/v1/patches").param("steamId", "123"))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"));
	}

	@Test
	void falloDeSteamDevuelve502() throws Exception {
		SERVER.stubFor(WireMock.get(urlPathEqualTo(NEWS_PATH))
				.withQueryParam("appid", equalTo("733"))
				.willReturn(aResponse().withStatus(500)));

		mockMvc.perform(get("/api/v1/patches").param("appIds", "733"))
				.andExpect(status().isBadGateway())
				.andExpect(jsonPath("$.error").value("steam_unavailable"));
	}

	@Test
	void falloParcialDevuelve200ConNotaEnElJuegoQueFalla() throws Exception {
		long now = Instant.now().getEpochSecond();
		stubNews(732, newsJson(732, newsItem("2001", "Parche OK", "<p>Todo bien.</p>", now - 600)));
		SERVER.stubFor(WireMock.get(urlPathEqualTo(NEWS_PATH))
				.withQueryParam("appid", equalTo("733"))
				.willReturn(aResponse().withStatus(500)));

		mockMvc.perform(get("/api/v1/patches").param("appIds", "732,733"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.games.length()").value(2))
				.andExpect(jsonPath("$.games[0].appId").value(732))
				.andExpect(jsonPath("$.games[0].patches.length()").value(1))
				.andExpect(jsonPath("$.games[1].appId").value(733))
				.andExpect(jsonPath("$.games[1].patches").isEmpty())
				.andExpect(jsonPath("$.games[1].note").isNotEmpty());
	}

	@Test
	void cacheEvitaSegundaLlamadaASteam() throws Exception {
		long now = Instant.now().getEpochSecond();
		stubNews(734, newsJson(734, newsItem("3001", "Cacheable", "<p>Contenido.</p>", now - 120)));

		for (int i = 0; i < 2; i++) {
			mockMvc.perform(get("/api/v1/patches").param("appIds", "734"))
					.andExpect(status().isOk())
					.andExpect(jsonPath("$.games[0].patches.length()").value(1));
		}

		SERVER.verify(1, getRequestedFor(urlPathEqualTo(NEWS_PATH)).withQueryParam("appid", equalTo("734")));
	}

	@Test
	void steamIdUsaLaBibliotecaYRespetaElOrdenDeUltimoJugado() throws Exception {
		long now = Instant.now().getEpochSecond();
		SERVER.stubFor(WireMock.get(urlPathEqualTo(OWNED_GAMES_PATH))
				.withQueryParam("key", equalTo("test-key"))
				.withQueryParam("steamid", equalTo(STEAM_ID))
				.withQueryParam("include_family_licenses", equalTo("1"))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody("""
								{"response":{"game_count":3,"games":[
								  {"appid":735,"name":"Juego Reciente","playtime_forever":10,"rtime_last_played":%d},
								  {"appid":736,"name":"Juego Antiguo","playtime_forever":10,"rtime_last_played":%d,"family_shared":true},
								  {"appid":737,"name":"Juego Sin Noticias","playtime_forever":10,"rtime_last_played":%d}
								]}}
								""".formatted(now, now - 1_000, now - 2_000))));

		stubNews(735, newsJson(735, newsItem("4001", "Parche del juego reciente",
				"<p>Novedades del parche.</p>", now - 300)));
		// El juego 736 tiene una noticia mas reciente que el 735, pero se jugo antes:
		// debe seguir apareciendo despues del 735.
		stubNews(736, newsJson(736, newsItem("4002", "Parche del juego antiguo",
				"<p>Novedades antiguas.</p>", now - 60)));
		stubNews(737, "{\"appnews\":{\"appid\":737,\"newsitems\":[]}}");

		mockMvc.perform(get("/api/v1/patches").param("steamId", STEAM_ID))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.games.length()").value(3))
				.andExpect(jsonPath("$.games[0].appId").value(735))
				.andExpect(jsonPath("$.games[0].name").value("Juego Reciente"))
				.andExpect(jsonPath("$.games[0].familyShared").value(false))
				.andExpect(jsonPath("$.games[0].patches.length()").value(1))
				.andExpect(jsonPath("$.games[0].patches[0].title").value("Parche del juego reciente"))
				.andExpect(jsonPath("$.games[1].appId").value(736))
				.andExpect(jsonPath("$.games[1].name").value("Juego Antiguo"))
				.andExpect(jsonPath("$.games[1].familyShared").value(true))
				.andExpect(jsonPath("$.games[1].patches.length()").value(1))
				.andExpect(jsonPath("$.games[1].patches[0].title").value("Parche del juego antiguo"))
				.andExpect(jsonPath("$.games[2].appId").value(737))
				.andExpect(jsonPath("$.games[2].familyShared").value(false))
				.andExpect(jsonPath("$.games[2].patches").isEmpty());

		SERVER.verify(1, getRequestedFor(urlPathEqualTo(OWNED_GAMES_PATH))
				.withQueryParam("key", equalTo("test-key"))
				.withQueryParam("steamid", equalTo(STEAM_ID))
				.withQueryParam("include_family_licenses", equalTo("1")));
	}

	@Test
	void steamIdSinRtimeUsaActividadRecienteYDevuelveNotaDeOrdenAproximado() throws Exception {
		long now = Instant.now().getEpochSecond();
		String otherSteamId = "76561198338274005";
		SERVER.stubFor(WireMock.get(urlPathEqualTo(OWNED_GAMES_PATH))
				.withQueryParam("key", equalTo("test-key"))
				.withQueryParam("steamid", equalTo(otherSteamId))
				.withQueryParam("include_family_licenses", equalTo("1"))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody("""
								{"response":{"game_count":3,"games":[
								  {"appid":70,"name":"Half-Life","playtime_forever":0,"rtime_last_played":0},
								  {"appid":5037200,"name":"just volleyball (owned)","playtime_forever":1148,"rtime_last_played":0,"family_shared":true},
								  {"appid":230410,"name":"Warframe","playtime_forever":38185}
								]}}
								""")));
		SERVER.stubFor(WireMock.get(urlPathEqualTo(RECENTLY_PLAYED_PATH))
				.withQueryParam("key", equalTo("test-key"))
				.withQueryParam("steamid", equalTo(otherSteamId))
				.withQueryParam("count", equalTo("0"))
				.withQueryParam("format", equalTo("json"))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody("""
								{"response":{"total_count":3,"games":[
								  {"appid":70,"name":"Half-Life","playtime_2weeks":5,"playtime_forever":0},
								  {"appid":5037200,"name":"just volleyball","playtime_2weeks":774,"playtime_forever":1148},
								  {"appid":230410,"name":"Warframe","playtime_2weeks":469,"playtime_forever":38185}
								]}}
								""")));
		stubNews(5037200, newsJson(5037200, newsItem("5001", "Parche de volleyball",
				"<p>Novedades.</p>", now - 120)));
		stubNews(230410, newsJson(230410, newsItem("5002", "Parche de Warframe",
				"<p>Novedades.</p>", now - 60)));

		mockMvc.perform(get("/api/v1/patches").param("steamId", otherSteamId))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.note").value(PatchNewsService.RECENT_ORDER_NOTE))
				.andExpect(jsonPath("$.games.length()").value(3))
				.andExpect(jsonPath("$.games[0].appId").value(5037200))
				.andExpect(jsonPath("$.games[0].name").value("just volleyball"))
				.andExpect(jsonPath("$.games[0].familyShared").value(true))
				.andExpect(jsonPath("$.games[1].appId").value(230410))
				.andExpect(jsonPath("$.games[1].name").value("Warframe"))
				.andExpect(jsonPath("$.games[1].familyShared").value(false))
				.andExpect(jsonPath("$.games[2].appId").value(70))
				.andExpect(jsonPath("$.games[2].patches").isEmpty());

		SERVER.verify(1, getRequestedFor(urlPathEqualTo(RECENTLY_PLAYED_PATH))
				.withQueryParam("steamid", equalTo(otherSteamId))
				.withQueryParam("count", equalTo("0")));
	}

	@Test
	void steamIdSinActividadRecienteDevuelveListaVaciaConAviso() throws Exception {
		String otherSteamId = "76561199239119536";
		SERVER.stubFor(WireMock.get(urlPathEqualTo(OWNED_GAMES_PATH))
				.withQueryParam("steamid", equalTo(otherSteamId))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody("""
								{"response":{"game_count":2,"games":[
								  {"appid":70,"name":"Half-Life","playtime_forever":0},
								  {"appid":220,"name":"Half-Life 2","playtime_forever":0}
								]}}
								""")));
		SERVER.stubFor(WireMock.get(urlPathEqualTo(RECENTLY_PLAYED_PATH))
				.withQueryParam("steamid", equalTo(otherSteamId))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody("{\"response\":{}}")));

		mockMvc.perform(get("/api/v1/patches").param("steamId", otherSteamId))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.games").isEmpty())
				.andExpect(jsonPath("$.note").value(PatchNewsService.NO_RECENT_ACTIVITY_NOTE));

		SERVER.verify(0, getRequestedFor(urlPathEqualTo(NEWS_PATH)));
	}

	@Test
	void perfilPrivadoDevuelve400ConMensajeClaro() throws Exception {
		String privateSteamId = "76561197960287931";
		SERVER.stubFor(WireMock.get(urlPathEqualTo(OWNED_GAMES_PATH))
				.withQueryParam("steamid", equalTo(privateSteamId))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody("{\"response\":{}}")));

		mockMvc.perform(get("/api/v1/patches").param("steamId", privateSteamId))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"))
				.andExpect(jsonPath("$.message").value("El perfil de Steam no es publico o no tiene juegos visibles"));
	}

	private static void stubNews(long appId, String body) {
		SERVER.stubFor(WireMock.get(urlPathEqualTo(NEWS_PATH))
				.withQueryParam("appid", equalTo(String.valueOf(appId)))
				.withQueryParam("maxlength", equalTo("0"))
				.withQueryParam("format", equalTo("json"))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody(body)));
	}

	private static String newsJson(long appId, String items) {
		return "{\"appnews\":{\"appid\":" + appId + ",\"newsitems\":[" + items + "]}}";
	}

	private static String newsItem(String gid, String title, String contents, long date) {
		return "{\"gid\":\"" + gid + "\",\"title\":\"" + title + "\","
				+ "\"url\":\"https://store.steampowered.com/news/app/730/view/" + gid + "\","
				+ "\"contents\":\"" + contents + "\",\"date\":" + date + "}";
	}
}
